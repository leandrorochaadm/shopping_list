# /// script
# requires-python = ">=3.12"
# dependencies = ["httpx"]
# ///
"""Recreates the shared demo account on the PRODUCTION PocketBase and fills it with sample data.

    uv run tool/seed_demo.py              # recreate the account and seed it (anchors on today, Brasília)
    uv run tool/seed_demo.py --dry-run    # prints what it would do; no network, no sudo

Runs ON the VPS, next to the server (http://127.0.0.1:8097, `/opt/pocketbase/shop`).
No SSH tunnel. The daily reset is `tool/systemd/shopping-list-demo-reset.timer`.

Steps:
1. a temporary superuser, created with the PocketBase binary as the `pocketbase`
   user (`sudo runuser -u pocketbase --`, or `runuser` alone when already root);
2. with it, ONLY the records of the demo account are deleted (filtered by owner),
   then the account itself, and the account is created again;
3. every sample record is written AS the demo account, so the owner rules of the
   API apply exactly as in the app;
4. the temporary superuser is deleted, even when a step above fails.

Idempotent: every run ends in the same state. The credentials are the public
`DemoAccount` of the app (`lib/domain/models/demo_account.dart`).
"""

from __future__ import annotations

import argparse
import os
import secrets
import subprocess
import sys
import time
from dataclasses import dataclass
from datetime import date, datetime, timedelta
from enum import IntEnum
from pathlib import Path
from urllib.parse import urlparse
from zoneinfo import ZoneInfo

import httpx

# Same folder: `uv run` puts the script's directory on sys.path.
from pb_seed import (
    BATCH_SIZE,
    COLLECTION_ORDER,
    LOCAL_HOSTS,
    REGISTRATIONS,
    RELATIONS,
    Api,
    Packaging,
    Registration,
    SeedRecord,
    SeedWriteError,
    build_records,
    check_records,
    record_id,
    write,
)

DEMO_EMAIL = "demo@tektonsoftware.com.br"
DEMO_PASSWORD = "demo1234"
DEMO_NAME = "Conta de demonstração"

PB_VERSION = "0.40.5"
DEFAULT_URL = "http://127.0.0.1:8097"
DEFAULT_PB_BIN = Path(f"/opt/pocketbase/versions/{PB_VERSION}/pocketbase")
DEFAULT_PB_DIR = Path("/opt/pocketbase/shop/pb_data")
PB_SYSTEM_USER = "pocketbase"
TEMP_SUPERUSER_EMAIL = "seed-demo@localhost.local"

BRASILIA = ZoneInfo("America/Sao_Paulo")
USERS = "users"
SUPERUSERS = "_superusers"
AUTH_RETRY_WAIT_S = 3.5  # the `*:auth` rate limit is 2 requests per 3 s, for everyone

DEMO_BUYERS = ["Ana", "Carlos"]
# Days before today with a purchase: weekly, over four months, with a recent
# one so "hoje ou ontem" and the current month always have something.
DEMO_SHOPPING_DAYS_AGO = (1, 6, 13, 20, 27, 34, 41, 48, 62, 76, 90, 104, 118)

# Added to the registrations of `pb_seed.py`: a fuller cart for the visitor.
# Prices in CENTS per leaf, per store; `bump` gives the price-increase alert
# something to find.
DEMO_REGISTRATIONS: list[Registration] = [
    Registration(
        key="demo-arroz",
        type_name="Arroz",
        brand="Tio João",
        description="tipo 1",
        packagings=[Packaging(1, 5000, "gram")],
        prices={"Supermercado Central": [2890], "Feira do Bairro": [3190]},
    ),
    Registration(
        key="demo-feijao",
        type_name="Feijão",
        brand="Camil",
        description="carioca",
        packagings=[Packaging(1, 1000, "gram")],
        prices={"Supermercado Central": [849], "Feira do Bairro": [899]},
        bump=70,
    ),
    Registration(
        key="demo-cafe",
        type_name="Café",
        brand="Pilão",
        description="tradicional",
        packagings=[Packaging(1, 500, "gram")],
        prices={"Supermercado Central": [1990], "Feira do Bairro": [2190]},
        bump=250,
    ),
    Registration(
        key="demo-ovo",
        type_name="Ovo",
        brand=None,
        description="branco",
        packagings=[Packaging(30, 1, "unit")],
        prices={"Supermercado Central": [2290], "Feira do Bairro": [1990]},
    ),
    Registration(
        key="demo-papel",
        type_name="Papel higiênico",
        brand="Neve",
        description="folha dupla",
        # 12 rolls of 30 m, in centimetres.
        packagings=[Packaging(12, 3000, "centimeter")],
        prices={"Supermercado Central": [2490], "Feira do Bairro": [2690]},
    ),
    Registration(
        key="demo-frango",
        type_name="Peito de frango",
        brand=None,
        description="sem osso",
        packagings=[None],
        prices={"Supermercado Central": [2190], "Feira do Bairro": [1990]},
    ),
    Registration(
        key="demo-tomate",
        type_name="Tomate",
        brand=None,
        description="italiano",
        packagings=[None],
        prices={"Supermercado Central": [899], "Feira do Bairro": [699]},
    ),
]


class ExitCode(IntEnum):
    OK = 0
    BAD_DATA = 2
    BAD_TARGET = 3
    BINARY_MISSING = 4
    SERVER_UNREACHABLE = 5
    SUPERUSER_FAILED = 6
    DEMO_LOGIN_FAILED = 7
    WRITE_FAILED = 8


@dataclass(frozen=True)
class Target:
    url: str
    pb_bin: Path
    pb_dir: Path
    # True only to rehearse against a local throwaway server: the binary runs as
    # the current user, without runuser.
    direct: bool = False


def demo_id(seed_id: str) -> str:
    """The seed ids are deterministic; the demo gets its own, so it never collides with them."""
    return record_id("demo", seed_id)


def demo_records(anchor: date) -> list[SeedRecord]:
    registrations = REGISTRATIONS + DEMO_REGISTRATIONS
    days = sorted(anchor - timedelta(days=ago) for ago in DEMO_SHOPPING_DAYS_AGO)
    records = build_records(anchor, registrations=registrations, buyers=DEMO_BUYERS, days=days)
    remapped: list[SeedRecord] = []
    for record in records:
        body = dict(record.body)
        for rel_field in RELATIONS.get(record.collection, {}):
            value = body.get(rel_field)
            if isinstance(value, str) and value:
                body[rel_field] = demo_id(value)
        remapped.append(SeedRecord(record.collection, demo_id(record.id), body))
    check_records(remapped, registrations)
    return remapped


def counts(records: list[SeedRecord]) -> dict[str, int]:
    return {c: sum(1 for r in records if r.collection == c) for c in COLLECTION_ORDER}


def pocketbase_command(target: Target, *args: str) -> list[str]:
    """The binary as the `pocketbase` user, owner of `pb_data`."""
    prefix = ["runuser", "-u", PB_SYSTEM_USER, "--"]
    if target.direct:
        prefix = []
    elif os.geteuid() != 0:
        prefix = ["sudo", "-n", *prefix]
    return [*prefix, str(target.pb_bin), *args, f"--dir={target.pb_dir}"]


def run_pocketbase(target: Target, *args: str) -> None:
    result = subprocess.run(pocketbase_command(target, *args), capture_output=True, text=True, check=False)
    if result.returncode != 0:
        raise RuntimeError((result.stderr or result.stdout).strip())


class DemoApi(Api):
    """`pb_seed.Api` plus what only the superuser does here."""

    def login(self, collection: str, email: str, password: str) -> tuple[str, str] | None:
        for attempt in range(2):
            try:
                return self.auth(collection, email, password)
            except httpx.HTTPStatusError as error:
                if error.response.status_code != 429 or attempt == 1:
                    raise
                time.sleep(AUTH_RETRY_WAIT_S)
        return None

    def find_users(self, superuser_token: str, email: str) -> list[str]:
        response = self._client.get(
            f"/api/collections/{USERS}/records",
            params={"filter": f'email = "{email}"', "fields": "id"},
            headers={"Authorization": superuser_token},
        )
        response.raise_for_status()
        return [item["id"] for item in response.json()["items"]]

    def owned_ids(self, superuser_token: str, collection: str, user_id: str) -> list[str]:
        """ONLY the records of `user_id`: the superuser sees everybody's."""
        ids: list[str] = []
        page = 1
        while True:
            response = self._client.get(
                f"/api/collections/{collection}/records",
                params={"filter": f'user = "{user_id}"', "fields": "id", "perPage": 500, "page": page, "skipTotal": 1},
                headers={"Authorization": superuser_token},
            )
            response.raise_for_status()
            items = response.json()["items"]
            ids.extend(item["id"] for item in items)
            if len(items) < 500:
                return ids
            page += 1

    def wipe_owned(self, superuser_token: str, user_id: str) -> int:
        """Children first: the relations between collections do not cascade."""
        removed = 0
        for collection in reversed(COLLECTION_ORDER):
            ids = self.owned_ids(superuser_token, collection, user_id)
            for start in range(0, len(ids), BATCH_SIZE):
                self.batch(
                    superuser_token,
                    [
                        {"method": "DELETE", "url": f"/api/collections/{collection}/records/{rid}"}
                        for rid in ids[start : start + BATCH_SIZE]
                    ],
                )
            removed += len(ids)
        return removed

    def delete_user(self, superuser_token: str, user_id: str) -> None:
        response = self._client.delete(
            f"/api/collections/{USERS}/records/{user_id}", headers={"Authorization": superuser_token}
        )
        response.raise_for_status()

    def create_demo_user(self, superuser_token: str) -> str:
        response = self._client.post(
            f"/api/collections/{USERS}/records",
            json={
                "email": DEMO_EMAIL,
                "password": DEMO_PASSWORD,
                "passwordConfirm": DEMO_PASSWORD,
                "name": DEMO_NAME,
                "verified": True,
                "emailVisibility": False,
            },
            headers={"Authorization": superuser_token},
        )
        response.raise_for_status()
        return response.json()["id"]


def _fail(code: ExitCode, *lines: str) -> int:
    for line in lines:
        print(line, file=sys.stderr)
    return int(code)


def print_plan(target: Target, anchor: date, records: list[SeedRecord]) -> None:
    print(f"Servidor: {target.url}")
    print("1. Criar o superusuário temporário:")
    print(
        "   " + " ".join(pocketbase_command(target, "superuser", "upsert", TEMP_SUPERUSER_EMAIL, "<senha aleatória>"))
    )
    print(f"2. Apagar só os registros de {DEMO_EMAIL} e a conta, e criar a conta de novo (senha {DEMO_PASSWORD}).")
    print(f"3. Gravar como {DEMO_EMAIL}, com as regras de dono do app:")
    for collection, count in counts(records).items():
        print(f"   {collection}: {count}")
    print("4. Apagar o superusuário temporário:")
    print("   " + " ".join(pocketbase_command(target, "superuser", "delete", TEMP_SUPERUSER_EMAIL)))
    print(f"Âncora: {anchor.isoformat()}")


def seed(target: Target, records: list[SeedRecord]) -> int:
    api = DemoApi(target.url)
    unreachable = f"O PocketBase não respondeu em {target.url}."
    if not api.health():
        return _fail(ExitCode.SERVER_UNREACHABLE, unreachable)

    password = secrets.token_urlsafe(24)
    try:
        run_pocketbase(target, "superuser", "upsert", TEMP_SUPERUSER_EMAIL, password)
    except FileNotFoundError as error:
        return _fail(ExitCode.BINARY_MISSING, str(error))
    except RuntimeError as error:
        return _fail(ExitCode.SUPERUSER_FAILED, "Não foi possível criar o superusuário temporário.", str(error))

    try:
        superuser = api.login(SUPERUSERS, TEMP_SUPERUSER_EMAIL, password)
        if superuser is None:
            return _fail(
                ExitCode.SUPERUSER_FAILED, f"O superusuário temporário não entrou. Confira --pb-dir={target.pb_dir}."
            )
        su_token = superuser[0]

        removed = 0
        for user_id in api.find_users(su_token, DEMO_EMAIL):
            removed += api.wipe_owned(su_token, user_id)
            api.delete_user(su_token, user_id)
        api.create_demo_user(su_token)

        demo = api.login(USERS, DEMO_EMAIL, DEMO_PASSWORD)
        if demo is None:
            return _fail(ExitCode.DEMO_LOGIN_FAILED, f"A conta {DEMO_EMAIL} não entrou depois de criada.")
        token, user_id = demo

        write(api, token, user_id, records)
        for collection, expected in counts(records).items():
            if len(api.list_ids(token, collection)) != expected:
                return _fail(ExitCode.WRITE_FAILED, f"A contagem de {collection} no servidor não bate com o seed.")
    except SeedWriteError as error:
        return _fail(ExitCode.WRITE_FAILED, f"Não foi possível gravar: {error}")
    except httpx.TransportError:
        return _fail(ExitCode.SERVER_UNREACHABLE, unreachable)
    except httpx.HTTPStatusError as error:
        return _fail(
            ExitCode.WRITE_FAILED,
            f"O servidor recusou o pedido ({error.response.status_code}) em {error.request.url.path}.",
        )
    finally:
        try:
            run_pocketbase(target, "superuser", "delete", TEMP_SUPERUSER_EMAIL)
        except (RuntimeError, OSError) as error:
            print(
                f"ATENÇÃO: o superusuário temporário {TEMP_SUPERUSER_EMAIL} não foi apagado: {error}", file=sys.stderr
            )

    print(f"Registros antigos apagados: {removed}")
    for collection, count in counts(records).items():
        print(f"{collection}: {count}")
    print(f"Pronto: {DEMO_EMAIL} / {DEMO_PASSWORD}")
    return int(ExitCode.OK)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--anchor", type=date.fromisoformat, help="dia de referência (padrão: hoje em Brasília)")
    parser.add_argument("--url", default=DEFAULT_URL)
    parser.add_argument("--pb-bin", type=Path, default=DEFAULT_PB_BIN)
    parser.add_argument("--pb-dir", type=Path, default=DEFAULT_PB_DIR)
    parser.add_argument("--dry-run", action="store_true", help="só mostra o que faria")
    parser.add_argument("--direct", action="store_true", help="roda o binário sem runuser (ensaio num servidor local)")
    args = parser.parse_args(argv)

    target = Target(args.url, args.pb_bin, args.pb_dir, args.direct)
    parsed = urlparse(target.url)
    if parsed.scheme != "http" or parsed.hostname not in LOCAL_HOSTS:
        return _fail(ExitCode.BAD_TARGET, "Rode na VPS, contra http://127.0.0.1:<porta> (sem túnel).")

    anchor = args.anchor or datetime.now(BRASILIA).date()
    try:
        records = demo_records(anchor)
    except (ValueError, OSError) as error:
        return _fail(ExitCode.BAD_DATA, str(error))

    if args.dry_run:
        print_plan(target, anchor, records)
        return int(ExitCode.OK)
    return seed(target, records)


if __name__ == "__main__":
    sys.exit(main())
