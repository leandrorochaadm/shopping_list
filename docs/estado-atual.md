# Estado atual do projeto

Recortado do `CLAUDE.md` em 03/09/2026, palavra por palavra. **Atualizar a cada entrega.**

**Atualizado em 25/11/2026 — granel no cadastro (N-a)** — **acréscimo fora das 19 histórias**
(`temp/plan/plano-granel-no-cadastro-2026-11-24.md`, executado em 9 partes de
`temp/plan/plano-granel-no-cadastro-2026-11-24/`): o cadastro deixou de declarar "Vendido:
Peso/Unidade". Na Tela 4 cada cartão é **Embalagem** ou **A granel**, com no máximo um granel
ativo por cadastro, e a coluna `selling_mode` saiu do banco. As decisões H-a, H-b, J-d e o "Vendido
segue travado" da M-b estão revogadas pela **N-a** (`docs/decisoes-divergencias.md`).

- **(1) Domínio:** `Product.isLoose`/`takesScaleCodes`/`acceptsBarcodes`/`checkScaleCode`
  (`product.dart`); `checkNewLeaves`, `activeLooseOf`, `LooseAlreadyExists`, `MissingPackaging`,
  `UnexpectedScaleCode` (`registration_leaves.dart`); `ProductOption.isLoose` lê a folha;
  `ProductRegistration.fromJson` ignora `selling_mode`, e o `toJson` não o escreve.
- **(2) Dados:** o repository do catálogo recebe `loose`/`scaleCodes` (`saveRegistrationWithProducts`,
  `addPackagings`); o remote não manda `selling_mode`; `tool/pb_seed.py` sem a coluna.
- **(3) ViewModel:** `CatalogViewModel.save/addPackagings/editRegistration` com `loose`/`existing` e
  `checkNewLeaves`; `addScaleCode(leaf:)`; `BarcodeLookupViewModel.linkScaleCode(option:)`.
- **(4) Tela 4:** cartão Embalagem/A granel no `PackagingRow` (`PackagingDraft.loose`, `withLoose`,
  `isComplete`); a tela monta cartões granel + embalagens, `_savedLooseLeaf` = `activeLooseOf(_existing)`,
  substituição da folha pelo id.
- **(5) Banco:** `pocketbase/pb_migrations/1792800400_drop_selling_mode.js` (up apaga a coluna; down
  recria preenchida).
- **Limpeza feita em 25/11/2026** (`temp/plan/plano-limpeza-granel-no-cadastro-2026-11-25.md`): saíram
  `SellingMode`, o campo `sellingMode`, `isSoldByWeight`, `checkPackagings`, `checkScaleCodes`,
  `UnexpectedPackaging`, `selling_choice.dart` e o campo Vendido da Tela 4; o granel vem só do cartão, e os
  rótulos dizem "por kg" (`'Café Pilão por kg'`, `'Vendido por kg'`, `'Só o granel tem código de balança.'`).
- **Pendência:** conferir no PWA instalado o caso do bug: Café sem marca com granel gravado aceita o pacote
  de 300 g com o código lido.
- **ORDEM DE DEPLOY:** a migration `1792800400_drop_selling_mode.js` vai na **mesma tag** do app. O
  app antigo lê `selling_mode` com `as String` e quebra depois dela: publicar e abrir o app novo nos
  **dois iPhones** logo após o deploy. O down da migration recria a coluna preenchida (`by_weight` no
  cadastro em que todas as folhas estão sem `total_content`, `by_piece` nos demais).

**Atualizado em 24/11/2026 — cadastro pelo leitor** — **acréscimo fora das 19 histórias**
(`temp/plan/plano-cadastro-pelo-leitor-2026-11-24.md`, executado em 7 passos de
`temp/plan/cadastro-pelo-leitor/`): o `[▥]` agora também cadastra e corrige produto. Na Tela 4
nova, ler o código o põe na embalagem ou avisa de quem ele já é; `[ Salvar e ler outro ]` grava e
abre a câmera para o próximo; na manutenção do cadastro, a leitura abre o produto ou oferece
cadastrar. A etiqueta de balança é lida nos dois lugares.

- **(1) Domínio:** `SellingMode.takesScaleCodes`, `SellingChoice.modeFor` (substituídos por `Product.takesScaleCodes` e pelo cartão granel na N-a, apagados na limpeza de 25/11/2026), `scaleCodesMovedTo`
  (`scale_label.dart`), `scaleHoldersOf` (`product.dart`).
- **(2) Telas:** novos `known_code_dialog.dart` e `unknown_code_dialog.dart`
  (`lib/ui/barcode/widgets/`); alterados `new_product_screen.dart` (`[▥]`, etiqueta, mercado
  lembrado, `[ Salvar e ler outro ]`, `initialScaleCode`), `catalog_maintenance_screen.dart`,
  `catalog_maintenance_view_model.dart` (`activeScaleHoldersOf`), `scale_store_dialog.dart`
  (`title`), `new_purchase_screen.dart` (passa a usar o `UnknownCodeDialog`),
  `lib/routing/router.dart` (repassa `initialScaleCode`).
- **Sem migration, sem repository, sem provider, sem rota nova.**
- **Pendências:** conferir no PWA instalado a câmera lendo EAN-13 e a etiqueta no `[▥]` da Tela 4
  e da manutenção; etiqueta de balança de outro mercado segue aberta; o modo caixa
  (`checkout_screen.dart`) mantém o `_askToRegister` próprio.
- **Testes tocados:** `test/domain/product_registration_test`, `selling_choice_test`,
  `scale_label_test`; `test/ui/new_product_screen_test`, `catalog_maintenance_screen_test`,
  `catalog_maintenance_view_model_test`, `scale_store_dialog_test`, `unknown_code_dialog_test`
  (novo).

**Atualizado em 10/10/2026 — M-c, M-d, M-e e M-f** — **acréscimo fora das 19 histórias**
(`temp/plan/plano-codigo-de-barras-2026-10-10.md`, executado em 16 passos de
`temp/plan/plano-codigo-de-barras-2026-10-10/`): o casal lê o **código de barras** da
embalagem e a **etiqueta da balança** pela câmera (ou digitando), e acha o produto sem
rolar o seletor. **M-c**: código por embalagem, único no app. **M-d**: etiqueta de
balança presa ao mercado, só no formato da tâmara. **M-e**: o `#3a` lê códigos e
`[ Adicionar … à compra ]` põe o item direto na compra. **M-f**: o modo caixa `#3b` lê
sem parar, com o preço da última compra marcado "preço anterior".

- **(1) Banco.** `supabase/migrations/20261010120000_product_barcode.sql`: tabela
  `product_barcode`, índice único `product_barcode_code_key`, os dois `check`, RLS +
  grants, `create_product_registration` aceitando `barcodes`/`scale_codes` e a RPC
  nova `add_packagings`. Asserções em `supabase/checks/product_barcode_cases.sql`
  (entrou na lista do `tool/checks.sh`). Aplicada e conferida no `postgresql@17` local.
  **No `prod`:** em 11/10/2026 `supabase migration list --linked` já a mostrava
  aplicada e `supabase db push --linked --dry-run` respondeu *"Remote database is up to
  date"*; os sete arquivos do `tool/checks.sh` rodaram contra o `prod` no mesmo dia e
  todos os casos de `product_barcode_cases.sql` deram `ok`, terminando em `rollback`.
- **(2) Domínio** (`lib/domain/models/`). Novos: `barcode.dart` (`Barcode`),
  `scale_label.dart` (`ScaleLabel`, `ScaleCode`), `scan_resolution.dart`
  (`resolveScan`), `barcode_owner.dart` (`BarcodeOwner`, `conflictOf`,
  `inactiveHoldersOf`), `checkout.dart` (`checkoutScan`), `pantry_scan.dart`
  (`PantryScan`). Alterados: `product.dart` (`barcodes`, `scaleCodes`,
  `acceptsBarcodes`), `product_option.dart` (busca por código),
  `product_registration.dart` (`checkScaleCodes`), `proportional_cost.dart`
  (`pickedId`, `CostPick`, `admitScan`), `purchase_item.dart` (`PriceOrigin`),
  `purchase_draft.dart` (preços a conferir), `shopping_list.dart`
  (`isRegistrationTaken`).
- **(3) Repository e serviços.** `catalog_repository.dart`, `_local` e `_remote`:
  `findOwners`, `addBarcode`/`removeBarcode`, `addScaleCode`/`removeScaleCode`,
  `PackagingWithBarcodes`. `purchase_repository_remote.dart`: o embed dos códigos
  em `fetchProductOptions`. `data/services/beep/` (`beep_platform`, `beep_stub`,
  `beep_web`) e `lib/ui/core/beep.dart`: o bipe do modo caixa.
- **(4) Telas.** `lib/ui/barcode/` (`BarcodeLookupViewModel`, `BarcodeCameraView`,
  `BarcodeReaderSheet`, `ScanNotice`). Tela 4: `packaging_row.dart`,
  `new_product_screen.dart`, `scale_codes_section.dart`, `catalog_view_model.dart`.
  Lápis da manutenção: `packaging_edit_dialog.dart`,
  `catalog_maintenance_view_model.dart`. `#1a`: `add_item_panel.dart`,
  `shopping_list_view_model.dart`. Tela 2: `suggestions_screen.dart`. Tela 3:
  `new_purchase_screen.dart`, `purchase_item_row.dart`, `scale_link_dialog.dart`,
  `scale_store_dialog.dart`, `purchase_draft_view_model.dart`. `#3a`:
  `cost_comparison_panel.dart`. Modo caixa: `checkout_screen.dart`.
- **(5) Pacote.** `mobile_scanner` `7.4.2` (versão exata, `pubspec.yaml`).
- **Sem rota nova**: o leitor e o modo caixa são diálogos.
- **Pendências:**
  - **as policies RLS da tabela nova não foram testadas pela chave anon**;
  - **conferir no PWA instalado** que a câmera lê um EAN-13 real e o QR da balança, e
    o que acontece sem rede (o zxing-wasm vem do jsDelivr na primeira leitura).
- **Testes tocados** (`test/`): `data/catalog_repository_local_test`,
  `catalog_repository_remote_test`, `catalog_types_test`,
  `purchase_repository_remote_test`; `domain/barcode_owner_test`, `barcode_test`,
  `checkout_test`, `pantry_scan_test`, `product_option_test`,
  `product_registration_test`, `product_test`, `proportional_cost_test`,
  `purchase_draft_test`, `purchase_item_test`, `scale_label_test`,
  `scan_resolution_test`, `shopping_list_grouping_test`; `helpers/barcode_camera`,
  `barcode_owners`, `beep`, `purchase`; `ui/add_item_panel_test`,
  `barcode_camera_view_test`, `barcode_lookup_view_model_test`,
  `barcode_reader_sheet_test`, `catalog_maintenance_screen_test`,
  `catalog_maintenance_view_model_test`, `catalog_view_model_test`,
  `checkout_screen_test`, `cost_comparison_panel_test`, `new_product_screen_test`,
  `new_purchase_screen_test`, `packaging_edit_dialog_test`,
  `purchase_draft_view_model_test`, `scale_link_dialog_test`,
  `scale_store_dialog_test`, `shopping_list_view_model_test`,
  `suggestions_screen_test`.

**Atualizado em 01/10/2026 — M-b** — **acréscimo fora das 19 histórias**
(`temp/plan/plano-editar-cadastro-na-tela-4-2026-10-01.md`): a Tela 4 aberta pela
manutenção (lápis → `[ Abrir e acrescentar embalagem ]`) vira **"Editar produto"**, com
**Descrição, Marca e Tipo editáveis** e um único `[ Salvar alterações ]` que grava a
identidade e as embalagens novas; a Categoria segue travada (o campo Vendido existiu até a N-a, 24/11/2026), o Tipo só oferece
tipos da mesma unidade base e a lista de embalagens começa vazia. O caminho do cadastro
barrado por repetição continua travado. **(1)** Domínio: `checkTypeMove` (em
`catalog_maintenance.dart`), `ProductRegistration.changesIdentityOf` e
`registrationConflictMessage`, usados pelos dois ViewModels; **(2)**
`CatalogViewModel.editRegistration` com o `sealed` `RegistrationEditOutcome` (três
desfechos — o terceiro, `PackagingsFailedAfterEdit`, é a identidade gravada e as
embalagens recusadas) e `checkIdentity(excludingId:)`; **(3)** a preferência da linha da
lista **cai na leitura** quando o cadastro muda de tipo (`effectivePreferredRegistration`),
como o D7; **(4)** no `RegistrationEditDialog`, `[ Abrir e acrescentar embalagem ]` fica
desabilitado com mudança não salva. **Sem migration, sem repository, sem provider, sem
rota.** Testes tocados: `test/domain/catalog_maintenance_test.dart`,
`product_registration_test.dart`, `shopping_list_item_test.dart`,
`test/ui/catalog_view_model_test.dart`, `new_product_screen_test.dart` e
`catalog_maintenance_screen_test.dart`.

**Atualizado em 01/10/2026** — **acréscimo fora das 19 histórias**, decisão **M-a**
(`temp/plan/plano-varios-produtos-do-mesmo-tipo-na-lista-2026-10-01.md`): a lista aceita
**várias linhas do mesmo tipo**, cada uma pedindo um **produto** (o cadastro: tipo + marca
+ descrição), e a compra dá baixa **pelo produto** quando a linha tem um. **(1)**
`ShoppingListItem` trocou `preferredBrand` + `preferredProduct` por
`preferredRegistration` + `preferredRegistrationBrand`, com `acceptsRegistration`;
**(2)** `planWriteOffs` faz duas passadas por tipo — primeiro as linhas com produto, só
nas linhas da compra daquele cadastro, depois as sem produto no que sobrou;
`PurchasedAmount` e `AvailableAmount` ganharam o id do cadastro; **(3)** o painel `#1a`
destrava o tipo que já está na lista e abre o diálogo do item em modo criar; **(4)** o
diálogo tem um campo único **"Produto"**, com o produto já pedido por outra linha aberta
desabilitado (`takenRegistrationsOfType`), e o modo criar **grava** o produto (a E-k foi
revogada). A lista ordena dentro da categoria pelo `effectiveLabel`. **Migration nova:**
`20261001120000_list_preferred_registration.sql` — coluna `preferred_registration_id`,
preenchida a partir de `preferred_product_id` e, quando a marca tem um só cadastro no
tipo, de `preferred_brand_id`. Aplicada e conferida no Postgres local, com o embed
novo testado contra o PostgREST local, e **aplicada no `prod` em 01/10/2026**
(`supabase db push --linked`, confirmada por `supabase migration list --linked`). **Pendência:** uma migration posterior apaga
`preferred_brand_id` e `preferred_product_id`, depois que os dois iPhones abrirem a
versão nova — até lá o app velho continua lendo o embed antigo. O seed grava
`preferred_registration_id`. Telas 2 e 6 seguem por tipo.

**Atualizado em 27/09/2026** — **acréscimo fora das 19 histórias**: a Tela 2 (`/suggestions`)
vira "Conferir despensa" de verdade, fechando o mock aprovado em 25/09/2026
(`temp/plan/plano-mock-conferir-despensa-2026-09-25.md`), com o comportamento validado ali
levado para a `SuggestionsScreen` real (`temp/plan/plano-feature-conferir-despensa-2026-09-27.md`).
Quatro mudanças: **(1)** a tela para de mostrar e de gravar quantidade — `addMany` agora
grava sempre `quantity: null`, e o item novo sai da despensa "sem número", deixando a lista
na primeira compra do tipo, a mesma forma que o painel `#1a` já cria; **(2)** os textos
mudam para o tom "conferir despensa" (título, frase de topo, estados de
carregando/vazio/erro, rótulo do botão `[ Adicionar N à lista ]`); **(3)** as quatro saídas
da tela — Voltar, gesto de voltar do iOS, ícone de casa e depois de adicionar — agora
recarregam a Tela 1 (`PopScope` + `_reloadList`, que limpa a faixa de aviso e chama
`refresh()` sem esperar); **(4)** um SnackBar confirma quantos itens entraram, antes de
sair. `MonthlyAverage.suggestedQuantity` e `MonthlyAverage.averageLabel` saíram do
domínio — nenhum uso restava em produção depois da mudança (1). A fonte dos dados não
mudou: continua `MonthlyAverageViewModel` → `ConsumptionRepository` → `type_consumption`.
Nenhuma migration, nenhum repository novo, nenhuma rota nova.

**Atualizado em 19/09/2026** — ajuste pedido pelo usuário: o `[ Lançar compra ]` saiu do
rodapé da Tela 1 e virou um **botão redondo no centro da barra de baixo** (`Lançar`), nas
Telas 1, 5 e 6 (decisão **I-d**, que revoga a I-b). É ação, não destino: a Tela 3 segue
sem barra. `MainBottomBar` deixou de ser um `NavigationBar` e desenha os destinos à mão;
a `ValueKey('new-purchase')` foi junto para o botão. Sem rota, sem domínio, sem migration.

**Atualizado em 09/09/2026**, ao fim da Entrega 16 — **acréscimo fora das 19
histórias**, pedido pelo usuário em 09/09/2026: a Tela 3 ganhou o campo **Valor por kg**,
e ele é o preço da etiqueta do açougue. **Só aparece no vendido a peso** (desde a N-a, na folha a granel) (peso, volume e
tamanho): vendido por peça o preço já é o da embalagem, e um segundo campo de dinheiro
seria só mais um campo para preencher. O rótulo é dinâmico — 'Valor por kg', 'Valor por L',
'Valor por m' —, saindo de `BaseUnit.priceLabel`, o único portal para a unidade de
leitura. Os dois campos de dinheiro andam **nos dois sentidos**: digitar o valor por kg
refaz o valor total pago, digitar o total refaz o valor por kg, e **mudar a quantidade
refaz aquele que a pessoa NÃO digitou**. Quem decide é `domain/models/unit_price.dart`
(`pricePerLargeUnitOf` / `paidAtPricePerLargeUnit`), com arredondamento meio-para-cima em
inteiros, como `PriceReference.estimateFor` — nenhum `double` entra. Na tela, o booleano
`_valueTouched` deu lugar ao enum `_PriceSource` (`none`/`total`/`unitPrice`): com dois
campos a pergunta deixou de ser "a sugestão ainda pode escrever aqui?" e passou a ser
"quem é a fonte agora?", que um booleano não responde. **Trocar o produto no seletor zera os três campos** — quantidade, valor total pago e
valor por kg: produto diferente é linha diferente, e um valor herdado do anterior é
plausível e errado. A volta do painel `#3a` é a exceção, e de propósito: lá o produto
muda DENTRO do mesmo tipo, com a quantidade já digitada, e o requisito 17 manda a volta
cair na quantidade. **Sem migration, sem repository,
sem provider, sem rota** — a compra continua gravando quantidade e valor total pago, e o
alerta ⚠ da H15 continua saindo do total. A Tela de correção (`/purchases/:id/edit`) e o
diálogo de item **não** ganharam o campo.

**Atualizado em 08/09/2026**, ao fim da Entrega 15
(`temp/plan/plano-manutencao-criar-cadastro-2026-09-07.md`) — **acréscimo fora das 19
histórias**, pedido pelo usuário em 07/09/2026: a tela `/catalog` ganhou a **terceira
ação**. Ela editava, desativava e reativava os seis cadastros, mas não criava nenhum: um
`+` no `AppBar` agora cria uma linha do cadastro que o seletor mostra, com o `tooltip`
concordando em gênero (`CatalogKind.createLabel`). Criar **não ganhou código novo de
escrita**: os quatro nomeados reusam os diálogos que já existiam
(`NewCategoryDialog`, `NewProductTypeDialog`, `NewBrandDialog`, `NewStoreDialog`), o
cadastro de produto abre a Tela 4 em branco e a embalagem passa por um
`PickRegistrationDialog` novo — a pergunta "de qual produto é a embalagem?" — antes de
abrir a Tela 4 com o cadastro carregado. **Nenhuma migration, nenhum repository, nenhum
provider, nenhuma rota e nenhuma regra de domínio.** Fora da tela dela mudaram duas
coisas: **salvar na Tela 4 volta para quem a empilhou** (`canPop() ? pop() : go`), o que
já conserta o lápis → embalagem que despejava a pessoa na Tela 1; e
`RegistrationEditDialog.show` passou a devolver `Future<String?>` — o id, quando o
`[ Abrir e acrescentar embalagem ]` foi tocado — em vez de navegar por dentro de si.
Junto veio a correção de um defeito que ninguém tinha exercitado: a Tela 4 aberta com
`registrationId` deixava a primeira linha de embalagem **sem grandeza**, e ela nunca
parseava — as duas caixas preenchidas e o botão salvar morto.

Antes dela veio a Entrega 14
(`temp/plan/plano-unidade-base-tamanho-2026-09-07.md`) — **acréscimo fora das 19
histórias**, pedido pelo usuário em 07/09/2026: **as unidades base passaram de três para
quatro, e cada uma virou a unidade pequena e inteira da sua grandeza** — `gram` (g),
`milliliter` (ml), `unit` (un) e a nova `centimeter` (cm), que é o que faltava para
cadastrar papel-alumínio, filme plástico e barbante. O enum `MeasureUnit` foi **apagado**,
e com ele o seletor "g ou kg?" da Tela 4 e do diálogo de embalagem: a grandeza do tipo já
responde isso. `Packaging.pieceSizeUnit` virou `Packaging.baseUnit` (a chave JSON e a
coluna continuam `piece_size_unit`), `smallestUnits` virou `unitsPerLargeUnit` — **o mesmo
número, e nenhum preço mudou** — e o enum ganhou `priceLabel`, `typedText`,
`magnitudeLabel`, `formatQuantityPair` e `usesLargeUnit`, com `_formatAmount`,
`_largeLabel` e `_largeDecimalPlaces` **privados**, para o compilador impedir uma tela de
escolher entre 'kg' e 'g'. **Todo campo de quantidade e de conteúdo passou a `digitsOnly`**
(os de valor pago continuam decimais), `AmountTooPrecise` virou `AmountMustBeWhole`, e a
leitura ficou **adaptativa**: `900 g`, `1,5 kg`, `1,25 L`, `30 m`. `SellingChoice` (apagado em 25/11/2026) ganhou
`length` ("Tamanho") e o `SegmentedButton` do campo **Vendido**, que existiu até a N-a, passou a montar **só as
palavras da grandeza** — quatro segmentos espremem o rótulo para 35 pt nos 390 pt do
iPhone 12. Uma migration nova (`20260907120000_base_unit_centimeter.sql`) converte os
rótulos gravados e amplia os dois `check`; **nenhum inteiro gravado mudou**. Decisão
congelada **26** e divergências **J-a** a **J-e** registradas.

Antes dela veio a Entrega 13
(`temp/plan/plano-conteudo-digitado-comparar-custo-2026-09-07.md`) — **acréscimo fora das
19 histórias**, pedido pelo usuário em 07/09/2026: o painel `#3a` dividia o preço digitado
por um conteúdo que **só vinha do cadastro**, e por isso a bandeja de frango de 800 g não
tinha como ser confrontada com a de 1 kg — as duas são a **mesma folha** vendida a peso.
A linha **sem embalagem cadastrada**, e só ela, ganhou um **campo de quantidade** ao lado
do preço, que abre em `1 kg` / `1 L` / `1 un` e recalcula custo, `★`, `−%` e rodapé
**enquanto se digita**. **Apagar o campo deixa a linha esperando** — nunca volta a valer
1 kg em silêncio, que seria um custo plausível e errado. No domínio nasceu
`acceptsTypedContentOf` (**o único lugar** que responde quem tem campo),
`contentPricedOf` ganhou `typedContent:`, `CostLine` ganhou o getter
`acceptsTypedContent` (getter, não campo: o `==` não muda) e `rankCosts` passou a receber
`contents: IMap<String, int?>`, onde **`null` é resposta e a ausência da chave é outra
coisa**. No painel, `_controllers` virou `_priceControllers` e ganhou o irmão
`_contentControllers`, criado só para quem o domínio deixa digitar. **Sem migration, sem
repository, sem provider e sem rota**, e **nada digitado sai do painel**: `[ Usar… ]`
continua devolvendo só a folha. Decisões **F-m** e **F-n** registradas.

Antes dela veio a Entrega 12
(`temp/plan/plano-campos-no-topo-iphone-2026-09-04.md`) — **acréscimo fora das 19
histórias**, pedido pelo usuário em 04/09/2026: o alvo é um PWA instalado num **iPhone
12, 390 × 844 pontos**, e com o teclado aberto sobram cerca de 500. A regra nova de
`.claude/rules/ui-conventions.md` — **todo campo digitável fica no topo**, antes de
lista, resumo, total ou botão — foi aplicada onde três telas não a cumpriam. **A Tela 3
foi a maior:** "Itens desta compra" saiu de entre o Mercado e o Produto e desceu para
depois do `[ + Adicionar à compra ]`; era ela que empurrava Produto, Quantidade e Valor
para baixo a cada item lançado. **Na Tela 4**, as embalagens **já cadastradas** desceram
para depois das linhas editáveis e do `[ + Adicionar embalagem ]` — estado que só o
caminho da manutenção (`registrationId`) enxerga. **O `SingleFieldDialog` ganhou
`SingleChildScrollView`**, e com ele os três diálogos de um campo só (categoria, marca,
mercado): era o único dos sete diálogos do app sem rolagem. **Sem migration, sem
repository, sem provider, sem rota e sem domínio** — é reordenação de widget, documento e
teste. O wireframe subiu para a **versão 2.1**, com a subseção "O tamanho da tela" nas
Convenções de notação, o quadro da Tela 3 redesenhado e as **duas exceções** declaradas:
o campo dentro de linha repetível e a frase que explica o campo vazio.

**Duas coisas do plano NÃO foram feitas, e por decisão:** a seção do teto de gasto ficou
como estava — a frase acima do campo é a **explicação do campo vazio**, e abaixo dele
seria legenda órfã (exceção registrada na regra) —, e o `Scrollable.ensureVisible` do
painel `#3a` não entrou porque o achado que o motivava **não se reproduz**: o painel já
se levanta pelo `viewInsets`, e nenhuma linha dele cai sob o teclado. O que entrou no
lugar foi o **teste** que prova isso, e que falha se aquele `padding` for removido.

Antes dela veio a Entrega 11
(`temp/plan/plano-porta-lancar-compra-no-menu-2026-09-01.md`, os 6 passos) — **acréscimo
fora das 19 histórias**, pedido pelo usuário em 01/09/2026: *"quero lançar uma compra, sem
precisar ter o produto na lista de compras"*. **Lançar compra nunca exigiu o produto na
lista** — `fetchProductOptions` traz o catálogo inteiro e `planWriteOffs` só dá baixa no
que por acaso estiver lá. O que faltava era a **porta**: `/purchases/new` só era alcançável
pelo botão do rodapé da Tela 1, então lançar obrigava a passar pela tela da lista. A única
mudança de produção é a **quarta entrada de `MainMenu._entries`**, na primeira posição, que
chega de uma vez às três telas que montam o `≡` — Telas 1, 5 e 6. A **barra de baixo
continua com três destinos** (decisão **I-a**) e continuam **onze** telas: nenhuma rota
nasceu. Sem migration, sem repository, sem provider, sem rota e sem domínio. Os testes
crescem **dois** casos: a **ordem** das quatro portas em `main_menu_test.dart`, que é a
decisão I-a virando teste, e o `≡` da Tela 6 em `remaining_screen_test.dart`, que nunca
tinha prova de fora. A armadilha desta entrega mora na Tela 1, que com o menu aberto
escreve "Lançar compra" **duas** vezes — o `OutlinedButton` do rodapé e o `ListTile` do
menu —, e a desambiguação é `find.widgetWithText(ListTile, …)`, nunca um `findsWidgets`
que o rodapé sozinho satisfaria. E o conjunto de verificação **não** é
`grep -rl 'MainMenu' test/`, que devolve um arquivo só: os dois testes que a entrega
quebra abrem o menu por `find.byTooltip('Menu')`. O padrão que fecha o conjunto é
`grep -rlE "MainMenu|byTooltip\('Menu'\)" test/`, e ele devolve quatro.

Antes dela veio a Entrega 10
(`temp/plan/plano-percentuais-tipo-e-marca-2026-08-31.md`, os 14 passos).
Ao fim dela, `flutter analyze` limpo, **1387 testes verdes**, cobertura de linha **94,1%** — acima do
piso de 90% do `deploy.yml`, com a maior margem que o projeto já teve, e **os cinco
arquivos tocados por esta entrega estão em 100%**. **As dezenove histórias estão
fechadas, e com elas os 18 requisitos Essenciais** — a Entrega 10 é **acréscimo fora
delas**, pedido pelo usuário em 31/08/2026: nenhuma H e nenhum requisito pedem o
percentual de **tipo dentro da categoria** e de **marca dentro do tipo**, e a casa
decimal que veio junto (decisão **G-d**) alcança de volta a H12. Sem migration, sem
repository, sem provider e sem rota — a fatia é uma divisão em Dart sobre as três
agregações que a `report_period` já devolve.

Antes dela veio a Entrega 9
(`plano-h19-calculadora-de-custo-2026-08-31.md`, os 15 passos — H19), que fechou a
última história. As onze telas já existiam desde a Entrega 8 — nem a H19 nem a Entrega
10 criam tela: o `#3a` é um painel, e os percentuais são texto nas duas visões da Tela
5. Antes veio a Entrega 8
(`plano-h17-h18-planejar-2026-08-30.md`, os 32 passos), onde morreram
`pending_destinations.dart` e `under_construction_screen.dart`; a Entrega 7
(`plano-h15-h16-estou-pagando-caro-2026-08-30.md`, os 27 passos), a Entrega 6 (`plano-h13-h14-teto-e-item-repetido-2026-08-30.md`, os 30 passos), a
Entrega 5 (`plano-h11-h12-relatorio-do-periodo-2026-08-30.md`, os 27 passos), e antes a
Entrega 1 (`plano-fundacao-e-entrega-1-2026-08-27.md`), a Entrega 2
(`plano-entrega-2-lista-no-corredor-2026-08-28.md`), a Entrega 3
(`plano-h7-h8-lancar-compra-2026-08-28.md`, os 28 passos), a doutrina de erro
(`plano-doutrina-de-erro-e-fim-dos-records-2026-08-29.md`) e a Entrega 4
(`plano-entrega-4-consertar-2026-08-28.md`, os 33 passos).

**O que o plano de 29/08 mudou, e não é feature:** a doutrina de erro passou a estar
escrita — as **regras 16 e 17** e a seção "A corrente da igualdade" (`.claude/rules/equality-chain.md`) —, os **15
records** do projeto (11 `typedef` e 4 inline, um deles de tipo inferido) viraram 12
`final class` mais 2 hierarquias `sealed`, o `OnlineStatus` saiu de `data/services/` para
`ui/core/` porque um `Notifier` é estado, `groupTypesByCategory` saiu de dentro do
`add_item_panel` para `domain/models/product_type_group.dart`, e o `AppFailure.from`
ficou idempotente. Junto veio a correção de **um bug de tela**: `CatalogViewModel.save`
devolvia `(error: null, saved: null)` quando a guarda de reentrância disparava, e a Tela 4
lia isso como sucesso — dizia *"Produto salvo."* e saía da tela **sem ter salvo nada**. A
causa foi removida junto com o sintoma: `save` e `addPackagings` ganharam o
`_writingRegistration`, e deixaram de cair na guarda das três criações de cadastro.

**A verificação de que nenhum record voltou** é o grep de **literais**, não o de
`^typedef` — um record de tipo inferido (`final x = [(id: ..., left: ...)]`) não tem
`({...})` escrito em lugar nenhum:

```
grep -rnE "(^|[^A-Za-z0-9_])\(\s*[a-z][A-Za-z0-9_]*:" lib/ \
  | grep -vE "\b[A-Za-z_][A-Za-z0-9_]*\("
```

Ele devolve hoje uma linha só, e ela é falso positivo: `Radio<int>(value: ...)`, cujo
`<int>` é o que engana a segunda metade do comando.

**A cobertura passou o piso de 90% do `deploy.yml` na Entrega 4, e a dívida que a segurava
foi paga.** Era de dois arquivos da Entrega 2 sem teste de widget nenhum —
`ui/shopping_list/widgets/item_dialog.dart` (0 de 140 linhas) e `add_item_panel.dart`
(1 de 130) —, e os dois ganharam o seu na linha 1 daquela entrega, **antes** de qualquer
código dela. Hoje o projeto está em **94,1%**, e **todo arquivo de `ui/report/` está em
100%**. A margem continua estreita: uma tela nova sem teste volta a derrubá-la.

**Existe:** o esqueleto — `pubspec` (com o Flutter 3.44.0 pinado), `config/`, `routing/`
com as 11 rotas mais a 12ª descartável do spike, `ui/core/` (tema Material 3 claro,
`MessageView`, `AppFailure`, tradução de erro, `SingleFieldDialog`, `formatting.dart`,
`MenuEntry`, o `MainMenu` e o `OnlineStatus`), `data/services/` (exceções, o tradutor do
Supabase e a leitura de plataforma do online/offline — o estado que a expõe é
`ui/core/online_status.dart`) — e
**as onze telas**:

- **H1 — `DeviceUser`:** `device_user_repository` (abstract + `_local` + `_hive`),
  `DeviceUserViewModel`, a tela de boas-vindas, uma `/settings` mínima e o **único
  `redirect` do app**.
- **H2 — cadastro de produto em cinco níveis:** o domínio inteiro (`BaseUnit`/
  `MeasureUnit`, `Packaging`, `Category`, `ProductType`, `Brand`, `ProductRegistration`,
  `Product`, `normalizeName`, `findNameConflict`), o `catalog_repository`
  (abstract + `_local` + `_remote`), o **`CatalogViewModel`** (não `NewProductViewModel`,
  como este parágrafo dizia até 30/08), a **Tela 4** e os três diálogos que ela abre
  (categoria, marca e o mini-cadastro de tipo).
- **H3 — mercados:** `Store`, `store_repository` (abstract + `_local` + `_remote`),
  `StoreViewModel` e o `NewStoreDialog`. **Sem tela própria** — o diálogo mora dentro da
  Tela 3, e é ela quem finalmente o abre.
- **H4/H5/H6 — a lista no corredor (Entrega 2):** `ShoppingListItem`, `groupByCategory`,
  `calendar_day.dart`, `uuid.dart`, o `shopping_list_repository` (abstract + `_local` +
  `_remote`, este com o canal Realtime e o descarte do próprio eco), o
  `ShoppingListViewModel`, o `PendingChangesNotifier` e a **Tela 1** com o painel `#1a` e
  o diálogo do item.
- **H7/H8 — lançar a compra (Entrega 3):** o domínio novo (`Money`, `PriceReference`,
  `ProductOption`, `Purchase`, `PurchaseItem`, `ListWriteOff`, `planWriteOffs`,
  `PurchaseDraft`), o `purchase_repository` e o `purchase_draft_repository`, os três
  ViewModels (`NewPurchaseViewModel`, `PurchaseDraftViewModel`,
  `PendingPurchaseSubmitter`) e a **Tela 3** — que é também quem abre o `NewStoreDialog`
  da H3 e quem manda a Tela 4 devolver a folha escolhida.
- **H9/H10 — consertar (Entrega 4):** o domínio novo (`undoWriteOffs`/`UndoResult`/
  `RestoredListItem` em `write_off_undo.dart`, `PurchaseSummary`, `catalog_maintenance.dart`
  com `typesCompatibleWith`, `canChangeBaseUnit` e as três exceções de regra), a leitura e
  a correção no `PurchaseRepository` (`fetchPage`, `fetchDetail`, `correct`, `delete`), os
  três métodos novos da lista (`fetchItemsByIds`, `countOpenItemsOfType`,
  `removeOpenItemsOfType`) mais o `expectEcho` público, os **oito** métodos de manutenção
  do `CatalogRepository` e o `StoreRepository.update`, três ViewModels
  (`PurchaseHistoryViewModel`, `EditPurchaseViewModel` — um `family` —,
  `CatalogMaintenanceViewModel`), o `ProductField` **extraído** da Tela 3 e as **três
  telas atrás do `≡`**: o histórico paginado, a correção e a manutenção do cadastro.
- **H11/H12 — para onde foi o dinheiro (Entrega 5):** o domínio novo (`ReportPeriod` com
  `monthOf`/`shiftedByMonths`/`canShiftForward`/`latestSelectableDay`, `PeriodReport` com
  as três agregações e o `percentageInTenthsOf` da H12, e `buildReportSections` com a ordenação
  de três níveis e a regra C2), o `report_repository` (abstract + `_local` + `_remote`), a
  função `report_period(p_from, p_to)`, dois notifiers (`ReportPeriodNotifier` —
  **onde o relógio entra no sistema** — e `ReportViewModel`) e a **Tela 5, aba Resumo**,
  com a `PeriodBar`, o `ReportSummary` e o `ReportDetail`.
- **H13/H14 — o controle do mês (Entrega 6):** o domínio novo (`CapThreshold` com os
  **dois únicos números da regra**, `SpendingCap` com `usagePercent`, `CapAlerts`,
  `MonthCapStatus`, `SpendingCapEvaluation` e a função pura `evaluateSpendingCap` — a
  regra inteira da H13, chamada pelas **quatro portas**; mais `SameDayAlert` e
  `isWithinRepeatWindow`, e o `ReportPeriod.wholeMonth` e o `firstDayOfMonth` que
  nasceram junto), o `spending_cap_repository` (abstract + `_local` + `_remote`), a
  migration com `apply_cap_alerts`, `cap_states`, `save_spending_cap`, `same_day_types` e
  o `drop`+`create` das três funções de escrita, o `SpendingCapViewModel` (um `family`
  por `ReportPeriod`), o `showWarnings` de `ui/core/widgets/`, a **tela de
  Configurações completa** com a `SpendingCapSection`, e a `SpendingCapLine` da Tela 5.
- **H15/H16 — estou pagando caro? (Entrega 7):** o domínio novo
  (`reference_window.dart` com a **janela rolante**, para onde o `threeMonthsBefore` da
  Tela 3 se mudou; `price_increase.dart` com `priceIncreaseThreshold`, `PriceBaseline`,
  `PriceIncrease`, `evaluatePriceIncrease`, `PriceBaselines` e `buildPriceBaselines` —
  a regra inteira da H15, **em inteiros e sem uma divisão em ponto flutuante**;
  `PriceQuote`; e `price_comparison.dart` com `ComparisonScope`, `ComparisonLine`,
  `buildComparison`, `distinctOptionsOf`, `categoryNamesOf` e `buildComparisonGroups`),
  o `ReportRepository.fetchPriceQuotes` (**sem migration nova** — decisão D-q), o
  `PriceComparisonViewModel`, o `PriceIncreaseWarning` da Tela 3, o `ReportSummaryTab`
  extraído de `reports_screen.dart` e a **Tela 5 com a `TabBar`**, cuja segunda aba é o
  `PriceComparisonTab`.
- **H17/H18 — planejar (Entrega 8):** o domínio novo (`closedWindow` em
  `reference_window.dart`, ao lado da rolante e no arquivo que já reservava o lugar dela;
  `type_consumption.dart` com `TypeConsumption`; e `monthly_average.dart` com
  `averageDecimalPlaces`, `averageStepOf`, `roundToAverageStep`, `closedMonthsOfLife`,
  `monthlyAverageAmount`, `MonthlyAverage`, `MonthlyAverageGroup`, `monthlyAverages` e
  `groupAveragesByCategory` — **a regra inteira do requisito 8, em inteiros e sem uma
  divisão em ponto flutuante**), mais o `listStatusLabel` de `ShoppingListItem` e o
  `findOpenItemOfType` de `shopping_list.dart`; o `consumption_repository`
  (abstract + `_local` + `_remote`), a migration `type_consumption(date,date,date,date)`,
  o `MonthlyAverageViewModel` — **um só para as duas telas** —, o `add(quantity:)` e o
  `addMany` do `ShoppingListViewModel`, os **dois modos** do `ItemDialog`
  (`.editing`/`.creating`), a **Tela 2** e a **Tela 6**.
- **Entrega 10 — os percentuais de tipo e de marca (fora das 19 histórias):**
  `spendingShareInTenths` em `period_report.dart` — a aritmética meio-para-cima **em
  inteiros**, o único lugar do projeto onde o `1000` da G-d existe, e para onde a conta
  da H12 se mudou (`percentageOf` virou `percentageInTenthsOf` e **delega**) —, o
  `ReportBrandLine` e o `percentageInTenths` de `ReportTypeLine` e `ReportSection` em
  `report_section.dart`, e o `formatPercent` de `ui/core/formatting.dart`, que é o
  **único** lugar que escreve a vírgula do percentual. As duas visões da Tela 5 passaram
  a desenhar os três números; nada em `data/` foi tocado.
- **H19 — a calculadora de custo proporcional (Entrega 9):** o domínio novo
  (`proportional_cost.dart` com `costTieThreshold`, `contentPricedOf`, `openingPriceOf`,
  `CostCandidates`/`costCandidatesOf`, `CostLine`, `CostRanking`, `rankCosts` e
  `costHeaderFor` — **a regra inteira do requisito 17, em inteiros e sem uma divisão em
  ponto flutuante**) e o `CostComparisonPanel`, o painel `#3a` que a Tela 3 abre pelo
  `[ Comparar custo ]`. **Sem migration, sem repository, sem provider e sem rota**
  (decisões F-a e F-f): o painel abre sobre o `priceReference` que `rankOptions` já
  anexou a cada folha, e nada digitado nele vira registro — o que
  `PurchaseDraftRepositoryLocal.writes` prova em teste. **A Entrega 13 acrescentou a esse
  domínio o `acceptsTypedContentOf`, o `typedContent:` de `contentPricedOf`, o getter
  `CostLine.acceptsTypedContent` e o `contents` de `rankCosts` — o campo de quantidade da
  linha vendida a peso (F-m/F-n).** **O acabamento visual do painel veio depois
  (`plano-comparar-custo-visual-2026-09-07.md`, só `ui/`): a linha vencedora ganhou fundo
  tinto e o selo `MELHOR CUSTO` (F-p), os dois campos ganharam borda e os rótulos `Preço`
  e `Quanto vem` (F-q), e a coluna da diferença deixou de escrever `−28%` para escrever
  `a melhor economiza 28%`, com `melhor` na linha do `★` (F-o) — mesma conta, leitura
  invertida. Nenhuma chave `cost-*` mudou, e `new_purchase_screen_test.dart` passou sem
  uma linha de edição.**

O `main.dart` tem **cinco saídas**, e nenhuma delas é tela branca — deixar uma exceção
escapar do `main` pinta exatamente isso, e o PWA instalado não tem console para
explicá-la. São elas: o app; `MisconfiguredApp()` quando um build fora de debug saiu sem
os dois `--dart-define`; `MisconfiguredApp.startupFailed()` quando eles vieram e o
`Supabase.initialize` recusou; `MisconfiguredApp.formattingUnavailable()` quando o `intl`
não carregou o pt-BR; e `MisconfiguredApp.storageUnavailable()` quando o navegador negou o
IndexedDB que o Hive usa (janela privada, dados de site bloqueados). As duas últimas
dividiam um `try` até 28/08 — e a falha do `intl` culpava o armazenamento. Qual delas
depende dos defines é decisão de `config/startup.dart` — função pura, porque `main()` não
é testável e essa escolha é a que só falha em deploy.

`Supabase.initialize` roda com `persistSession`, `autoRefreshToken` e `detectSessionInUri`
**desligados**: não há login, e os defaults punham o `localStorage` no caminho aguardado —
o que fazia uma janela privada acusar `SUPABASE_URL` errada, com a URL certa.

Em debug sem os defines o app roda nos fakes com a faixa **DADOS FAKE** na tela: nada do
que for digitado chega ao banco, e não há outro lugar onde isso apareça.

O `web/` deixou de ser o do `flutter create`: nome, descrição e `lang` em pt-BR, cores
do tema do `tekton_core` (`theme_color` e meta `theme-color` em `#1B5E3B`, o verde-pinho que
substituiu o `#3B6939` da semente antiga; `test/web_assets_test.dart` falha se divergirem do tema),
ícones gerados por `uv run tool/make_icons.py` (cor em `GREEN`), que **é preciso rodar de novo se a
paleta `tekton_core/lib/src/theme/tekton_palette.dart` mudar**, e as metas `apple-mobile-web-app-capable` e `robots: noindex` mais o
`web/robots.txt`, porque a URL não divulgada é a única barreira do sistema.

O `.github/workflows/deploy.yml` **já rodou, e passou** — duas vezes em 31/08/2026, nos
dois últimos pushes de `main`: analisa, testa com cobertura (**piso de 90%**, verificado
em script), constrói com os dois `--dart-define` e publica no Cloudflare Pages, e a
publicação é **pulada, não falhada**, quando as credenciais faltam. O remote existe
(`origin`, `leandrorochaadm/shopping_list`, privado) e `main` é a branch padrão.

**O rodapé do menu `≡` diz qual build está no aparelho** — `Versão 1.0.0 (build 42)` e
`Commit a1b2c3d`, e um toque copia as duas linhas em uma só, para colar numa mensagem.
O número do build é o `github.run_number` do `deploy.yml`, **não** o `+N` do
`pubspec.yaml`, que segue em `1.0.0+1`: ele cresce sozinho a cada execução, sem commit
de volta no repositório, e por isso **pula** entre dois deploys de `main` (o workflow
roda em push de qualquer branch). Rodando local, sem os `--dart-define`, o label mostra
só `Versão 1.0.0 (local)`. O `1.0.0` existe em **dois lugares** — o `pubspec.yaml` e
`Environment.fallbackVersionName` —, porque web não lê o pubspec em runtime e o pacote
que leria está fora da lista congelada; quem impede a divergência é
`test/config/environment_test.dart`, que lê o pubspec e falha quando os dois se separam.
Como o service worker só entrega o build novo na abertura seguinte do PWA, esse label é
também a forma de saber se o aparelho já pegou o deploy.

**Aquelas duas execuções verdes não provam que a publicação funciona, e o motivo é um bug
que só se corrigiu em 31/08:** o `if:` dos dois últimos steps lia `env.CLOUDFLARE_API_TOKEN`,
mas **o `env:` de um step não é visível ao `if:` daquele mesmo step** — a condição é
avaliada antes de o step ser montado. O `if` do publish dava falso para sempre e o do
"nada foi publicado" dava verdadeiro para sempre, o que com o A3 aberto é indistinguível
do comportamento correto. Hoje quem decide é o step `pick the environment`, que **lê o
próprio env** e devolve `publish=yes|no` como output; os dois steps finais leem esse
output. **A lição vale para todo `if:` de step que dependa de secret.**

A regra escrita no arquivo: **`main` aponta para o `prod`, qualquer outra branch publica
um preview contra o `dev`** — e ela está **suspensa desde 31/08/2026**, com a nota dentro
do próprio workflow: não existe `dev` (A1), então os quatro secrets do Supabase carregam
o **mesmo par**, o do `prod`. Enquanto isso valer, **branch nenhuma protege o banco** —
todo build escreve no `prod`, e o que protege é ele estar vazio. Nada no workflow muda
quando o `dev` nascer: os dois secrets `_DEV` deixam de repetir a produção.

O `supabase/` existe com o `config.toml`, **nove migrations** (a função `normalize_name`
`IMMUTABLE`; as 12 tabelas com a função transacional de cadastro; a RLS permissiva com os
`grant`; a view `product_type_purchase_count`; a escrita da compra com `fulfilled_on`,
`removed_on` e `create_purchase`; a correção com `update_purchase`, `delete_purchase` e
o índice do histórico paginado; a `report_period` da Entrega 5; a `spending_cap` da
Entrega 6; e a `type_consumption` da Entrega 8) e o **seed de 4 meses**,
gerado por `uv run tool/make_seed.py` — reancorar é rodar de novo. Todas elas e o seed
foram **aplicados e verificados** no Postgres 17 local (ver o parágrafo seguinte): as
travas de duplicidade, o `NULLS NOT DISTINCT`, a igualdade de embalagem em inteiros, o
rollback das funções transacionais, os **sete casos de `purchase_correction_cases.sql`**,
os **catorze de `period_report_cases.sql`** e os **dezenove de
`spending_cap_cases.sql`** foram exercitados um a um — estes últimos também **pela chave
anon**, contra o PostgREST local, que é o único jeito de um `grant` perdido no `drop` e a
conversão de `uuid[]` aparecerem.
**As nove migrations foram aplicadas em `prod` em 31/08/2026** (`supabase db push --linked`, projeto `shopping_list` · `sxwyundsrbvbmmacgngs`, sa-east-1, PG 17.6.1). **O seed NÃO foi aplicado lá, e não deve ser** — ele é de desenvolvimento. **Não existe projeto `dev`**: a org está no teto de dois projetos ativos do plano Free, e a decisão de 31/08 foi aplicar direto no `prod` enquanto ele não tem histórico real — divergência consciente da decisão 9, a reabrir assim que o `dev` nascer. **Os seis arquivos de `supabase/checks/` rodaram contra o `prod` em 31/08/2026** (`bash tool/checks.sh`, pelo pooler de sessão) e **todos os casos passaram** — os cinco transacionais terminaram em `rollback`, então o `prod` não guardou linha nenhuma deles. Uma ressalva sobre o que isso prova: o `checks.sh` entra por `psql` como `postgres`, que **passa por cima dos `grant`** — ele confere o corpo das funções, nunca o alcance da role `anon`. Essa é a conferência com a chave anon, feita à mão no mesmo dia, e é ela que continua sendo a única que pega um `grant execute` perdido num `drop`.

**O seed ganhou na Entrega 4 o que a H9 e a H10 mostram** e as quatro linhas de lista
originais não cobriam: um item **fechado por compra** com o rastro correspondente (para
a exclusão ter o que devolver), uma **baixa parcial** (o "restam 4 litros" da tela) e
**um cadastro desativado de cada um dos seis** — sem eles o filtro "mostrar desativados"
abre vazio. Os dois rastros apontam para `purchase_item` reais da última compra gerada,
porque uma FK não perdoa e um rastro de outro dia devolveria a quantidade errada.

**Desde 28/09/2026 o catálogo do seed vem de `supabase/seed_catalog.md`**: 20
categorias, 255 tipos e ~300 cadastros genéricos sem marca, editáveis como lista em
Markdown. Cada cadastro ganha uma folha — vendido a peso sem embalagem nas grandezas
Peso, Volume e Tamanho, `1 × 1 un` na Contagem —, porque o banco exige uma folha (o campo **Vendido**,
que existiu até a N-a, ficava para o app). As compras sintéticas usam os tipos desse arquivo; o
`Papel-alumínio` virou `Papel alumínio`, e os desativados da H10 passaram a ser
`Bazar` e `Cerveja`, que o catálogo não tem.

**O mesmo catálogo foi aplicado no `prod` em 28/09/2026** por `supabase/catalog_import.sql`,
gerado por `uv run tool/import_catalog.py`. Diferente do seed, ele **só acrescenta**:
cada inserção é guardada por um "não existe" sobre o nome normalizado, e rodar de novo
não muda nada. Os 23 tipos e 14 categorias que o `prod` já tinha foram conciliados um a
um pelo usuário: 7 categorias renomeadas para o nome do catálogo (`Fruta` → `Frutas`,
`Merc seca` → `Grãos e massas`…), `açogue` **desativada** depois de os três tipos irem
para a categoria do bicho, e 7 tipos renomeados ou movidos (`Queijo` → `Mussarela`,
`Pão` → `Pão francês`, `Carne frango` → `Carne de frango`…). **O `Leite` passou de
grama para mililitro**, com os inteiros gravados intactos — 1 g passou a ser 1 ml. Resultado:
24 categorias, 264 tipos, 315 cadastros; compras e lista intocadas. A cópia do catálogo
anterior está em `temp/backup/prod_catalog_2026-09-28.sql` (fora do git).

**O banco local de desenvolvimento é o `postgresql@17` nativo do sistema, não o stack
Docker do Supabase** (decisão de 28/08/2026). É escolha, não limitação: o Docker Desktop
está instalado e funciona. A máquina de então era um Mac Intel i3-8100B de 4 núcleos com
~20 GB de disco livres, o `supabase start` sobe ~10 containers dentro de uma VM, e nada
do trabalho de schema em curso distingue Postgres em container de Postgres nativo.

**A máquina de desenvolvimento passou para Debian 13 (trixie) em 07/09/2026**, e a
decisão acima não mudou — o que mudou foi de onde os binários vêm. Os scripts de
`tool/local_dev/` não assumem mais o Homebrew: `setup.py` e `up.sh` escolhem a frase
("`brew services`", "`systemctl`" ou "`service`") a partir da máquina onde estão
rodando, porque um comando que nomeia o gerenciador de pacotes errado manda o leitor
procurar um `brew` que não existe ali.

| Peça | macOS | Debian 13 |
|---|---|---|
| Postgres 17 | `brew install postgresql@17` | `sudo apt install postgresql-17` |
| Subir o serviço | `brew services start postgresql@17` | `sudo systemctl start postgresql` |
| Caddy | `brew install caddy` | `sudo apt install caddy` |
| PostgREST | `brew install postgrest` | **não está no apt** — o binário estático `postgrest-v16.2-linux-static-x86-64.tar.xz` das releases do GitHub, descompactado em `~/.local/bin` |

O PostgREST do GitHub é a **16.2**, a mesma que o Homebrew instalava — então a ressalva
sobre versão divergente do formato de erro continua valendo igual, nem mais nem menos.

E duas armadilhas que só aparecem no Debian, as duas já corrigidas nas configs geradas:

- **`db-uri` precisa da senha.** O cluster do Homebrew confia em conexão TCP local; o
  do Debian pede `scram-sha-256`, e o PostgREST morre com `fe_sendauth: no password
  supplied` — que parece falta de configuração e é só a senha que o `bootstrap.sql` já
  dá ao `authenticator`. O host também virou `127.0.0.1`: `localhost` resolve para `::1`
  primeiro, que é outra linha do `pg_hba` e outra falha na mesma máquina.
- **O Caddyfile desliga a API de administração** (`admin off`). O pacote do apt deixa um
  `caddy` de serviço rodando, e ele segura a porta padrão 2019 — sem isso o segundo
  `caddy` recusa a subir com `address already in use`, num erro que não tem nada a ver
  com a porta 54321 que se estava tentando usar.

E há um passo que **só o Debian pede, uma vez por máquina**: o pacote do apt inicializa
o cluster como a role `postgres`, enquanto o Homebrew o inicializa como o próprio
desenvolvedor. Sem uma role com o nome do usuário do sistema, todo `psql` e todo
`createdb` do `setup.py` morre com `FATAL: role "<usuário>" does not exist`, que não
diz qual é a correção de uma linha:

```bash
sudo -u postgres createuser --superuser "$USER"
```

O `setup.py` passou a conferir isso logo depois do `pg_isready` e a imprimir esse
comando — pela mesma razão de já conferir se o servidor está de pé.

O que isso custa: **`supabase db reset` e `supabase db diff` não rodam** — os dois exigem
Docker. O `db reset` tem substituto, `uv run tool/local_dev/setup.py --reset` (ver
abaixo); o `db diff` **não tem**, então migration nova é SQL escrito à mão, que é como as
três primeiras nasceram. O que **não** custa: `supabase db push` não usa Docker, conecta
direto no banco hospedado. O passo 22 está liberado assim que o A1 sair.

**Subir o stack local só com gatilho**, e são dois: o Realtime da H5, ou o formato de
erro do PostgREST que o `supabase_error.dart` traduz numa versão diferente da 16.2 do
Homebrew. **A RLS não é gatilho**: a política é `for all ... using (true) with check
(true)` nas 12 tabelas — ela está ligada, mas não nega nada, porque não há login
(decisão 6). O que importa nela são os `grant`, sem os quais a role não alcança a
tabela, e isso o ambiente local já exercita. Quando o `dev` hospedado existir ele
já dá essa paridade — daí o stack local vira conveniência para não sujar o `dev`, não
obrigação. **Editar schema pelo dashboard do Supabase, em qualquer ambiente, está fora:**
o que se clica lá não vira arquivo, e o `supabase/migrations/` passa a mentir.

**O MCP do Supabase é a mesma armadilha com outra interface, e por isso a base é o CLI
mais o `curl`** (decisão de 31/08/2026). O `.mcp.json` do repositório declara o servidor
`mcp.supabase.com` apontando para o `project_ref` do `prod`, mas nada do que se aplicou ou
verificou no hospedado passou por ele. A regra é esta:

| | CLI + `curl` | MCP |
|---|---|---|
| O que aplica | `db push` aplica **os arquivos** de `supabase/migrations/` | `apply_migration` recebe SQL do prompt — o arquivo local não nasce dele |
| Reprodutível no CI | é o que o `deploy.yml` roda | não roda em Action nenhuma |
| Por onde entra | `curl` com a **anon key** passa pelos mesmos `grant` e RLS que o app | credencial de plataforma, que **pula** os grants da role `anon` |
| Rastro | comando e saída no terminal, repetíveis à mão | chamada opaca, uma por vez, consumindo contexto |

A terceira linha é a que decide, e o `drop`+`create` da Entrega 6 é o exemplo: um `grant
execute` perdido ali só aparece para quem bate na porta da role `anon` — pelo MCP a
chamada entra por cima e responde 200 com o grant faltando. Foi assim que as **onze
funções** foram conferidas em 31/08, uma a uma, com a chave anon (as cinco de escrita
chamadas com FK inexistente, que falham e sofrem rollback dentro da própria requisição do
PostgREST, sem gravar linha nenhuma).

**Onde o MCP ganha, e vale ligá-lo em somente-leitura:** `execute_sql` roda SQL **sem a
senha do banco**, `get_logs` e `get_advisors` trazem os avisos de segurança e performance
que nem o CLI nem o `curl` mostram, e `search_docs` evita chute de API. Nada disso
escreve — e escrita por MCP em `prod` continua fora, pelo mesmo motivo do dashboard.

**Uma armadilha do `.env` encontrada em 31/08:** `tool/checks.sh` e
`tool/local_dev/run.sh` leem o arquivo com `source`, que é **shell**, não um parser de
`.env`. Uma senha terminada em `;` chega ao `psql` sem o último caractere — o `;` separa
comandos — e o erro que volta é `password authentication failed`, que manda procurar no
lugar errado. **Aspas SIMPLES**, nunca duplas: dentro de aspas duplas o shell continua
expandindo `$` e crase, então elas resolveriam só o `;`. O jeito de ver o corte é comparar
`${#VAR}` depois do `source` com o comprimento da linha crua lida por outra ferramenta.

**Isso não era a causa do bloqueio daquele dia, e o registro erraria se sugerisse que
era:** com os 9 caracteres chegando inteiros, o pooler seguiu respondendo `password
authentication failed` nas duas portas. A senha guardada não era a do projeto, e o que
destrava é o *Reset database password* do painel. O truncamento era um segundo defeito,
que teria mordido depois.

**O app em desenvolvimento fala com o Postgres local, e o que torna isso possível é
`tool/local_dev/`** (montado em 28/08/2026). O app é Flutter Web: não abre socket de
Postgres, fala PostgREST por HTTP. Então "usar o banco local" são três peças —
o banco, o `postgrest` na frente dele e um `caddy` que reescreve o prefixo `/rest/v1`
que o `supabase_flutter` monta para a raiz onde o PostgREST serve. Ambos nativos, sem
container.

- `uv run tool/local_dev/setup.py` cria o `shopping_list_dev`, aplica bootstrap +
  as migrations pendentes + o seed, gera a chave e escreve as configs. Ele mantém o
  histórico em `supabase_migrations.schema_migrations`, **a mesma tabela e o mesmo
  nome de versão que o CLI usa**, então migration nova entra sobre um banco com dados
  em vez de exigir recriação. `--reset` recria do zero — é o `db reset` que o Docker
  levaria embora. O seed só é carregado num banco recém-criado; `--seed` força.
- `tool/local_dev/up.sh` sobe as duas peças; Ctrl+C derruba as duas.
- **`tool/local_dev/run.sh` é o atalho do dia a dia**: garante a API de pé e chama o
  `flutter run` já com os dois `--dart-define` lidos do `.env`. Sem argumento usa
  `-d chrome`; o que for passado atravessa para o `flutter run`. Se ele mesmo subiu a
  API, derruba ao sair; uma API que já estava de pé ele não toca.
- **`make phone` (`tool/local_dev/phone.sh`) leva o app ao iPhone**: build de release
  servido por HTTPS no Tailscale (`tailscale serve`), o app em `https://<mac>` e a API em
  `:8443`. É o HTTPS que libera a câmera. Exige o Serve ativado na conta e o Tailscale
  ligado no celular; `tailscale serve reset` desfaz.
- `setup.py` também imprime o `flutter run` completo, se preferir montar à mão.
- **A chave anon é um JWT HS256 com o claim `role: anon`** assinado por um segredo
  local. É esse claim que faz o PostgREST dar `SET ROLE anon`, que é o que sujeita a
  requisição aos `grant` do `rls.sql` — o mesmo mecanismo do projeto hospedado. Não
  espere que a RLS negue nada: a política é permissiva de propósito, mas a **assinatura
  é conferida**: chave forjada leva 401. A chave é **estável entre execuções** — o
  `setup.py` reaproveita a do `.env` enquanto ela casar com o segredo, e só emite outra
  quando o `.jwt_secret` muda. Segredo, chave e configs geradas são git-ignored, em 600.
- Com o Postgres fora do ar o `setup.py` para na primeira linha com a frase e o comando
  de subir o serviço **daquela máquina**, em vez de um traceback de `subprocess.py`. O
  `up.sh` faz o mesmo, e ainda confere se `postgrest` e `caddy` existem: sem isso o
  `command not found` acontece dentro de um job em segundo plano, e o que chega ao
  terminal é um código de saída sem frase nenhuma.
- `tool/local_dev/bootstrap.sql` existe porque as migrations assumem um projeto
  Supabase: o schema `extensions` (com `usage` para as roles), as roles `anon`,
  `authenticated` e `service_role`, o `authenticator` que o PostgREST usa para o
  `SET ROLE`, e a publication `supabase_realtime`. Um banco de `createdb` não tem
  nada disso.

**O que este ambiente não cobre: Realtime.** É uma app Elixir sem binário nativo, então
a H5 continua precisando do projeto hospedado ou do Docker. E o PostgREST instalado
localmente era o 16.2, que não é necessariamente a versão que o Supabase roda — o formato de erro pode
divergir do que `supabase_error.dart` espera. Verificado aqui contra ele: o SQLSTATE
`23505` chega como **HTTP 409**, e `normalize_name` passa os 11 casos de
`supabase/checks/normalize_cases.sql` chamada com a chave anon.

Uma coisa que este ambiente revelou e vale saber: **nem o Dart nem o SQL colapsam espaço
interno**. `normalizeName` faz `trim().toLowerCase()` mais a tabela de acentos, e o SQL
faz `lower(trim(unaccent(...)))` — os dois concordam, então o app não promete o que o
banco recusa, mas "Café  Pilão" com dois espaços é um cadastro diferente de
"Café Pilão".

**Os `_remote` continuam cobertos por `mocktail` na suíte**, e o que
`test/data/catalog_repository_remote_test.dart` e os seus dois irmãos fixam é o inviolável
que falha em silêncio: **todo método fecha em `rethrowAsKnownFailure`**, e o SQLSTATE
`23505` vira 409 em vez de "status 23505" lido como `>= 500`. Um teste por método.

No `purchase_repository_remote_test.dart` há uma armadilha a mais, e ela custa meia hora:
**`client.rpc` não devolve um `Future`** — devolve um `PostgrestFilterBuilder`, que apenas
*implementa* um. `thenAnswer((_) async => …)` não compila, e o caminho de sucesso precisa
de um dublê cujo `then` seja o que o `await` alcança. Só os casos de FALHA se resolvem com
`thenThrow`.

Isso não mudou com o `tool/local_dev/`, e a razão é uma armadilha que custa uma tarde:
**`flutter_test` instala um `HttpOverrides` que responde 400 a toda requisição**. Um teste
de integração contra a API local só roda com `HttpOverrides.global = null` depois do
`ensureInitialized()` — e mesmo assim **não pode entrar na suíte**, porque o
`deploy.yml` roda `flutter test` sem API de pé e o teste derrubaria o CI. O caminho real
**foi exercitado à mão** com uma sonda descartável em 28/08/2026: o
`StoreRepositoryRemote` de verdade, com o `SupabaseClient` de verdade, fez `fetchAll` e
`create` contra o PostgREST local. É o que prova que a montagem serve ao app, e não
só ao `curl`.

Nessa sonda apareceu uma segunda coisa, e ela é do app, não do ambiente:
**`Supabase.initialize` constrói um `SharedPreferencesGotrueAsyncStorage` mesmo com
`persistSession: false`** — é o storage do PKCE que o comentário do `environment.dart`
descreve como criado incondicionalmente. Na VM de teste, sem o plugin, ele **lançou**
`MissingPluginException`; no navegador o `shared_preferences` usa `localStorage` e o
caminho se resolve. Ou seja, o "no pior caso imprime uma linha no console" daquele
comentário é mais otimista do que o observado. Se um dia a
`MisconfiguredApp.storageUnavailable()` aparecer sem explicação, **comece por aqui**.

**O app está publicado desde 31/08/2026, em `https://shopping-list-ci3.pages.dev`** — o
projeto Cloudflare Pages `shopping-list`, criado por
`npx wrangler@3 pages project create`, com o `-ci3` **acrescentado pelo Cloudflare** porque
`shopping-list` já existia globalmente. São três caracteres no lugar do "subdomínio não
adivinhável" do `tecnico §9`, aceitos pelo usuário no dia. **Quem tem essa URL tem o banco**
— sem login, RLS permissiva e a chave anônima dentro do `main.dart.js` que o Pages serve —,
então ela é a barreira inteira do sistema, e é por isso que o repositório é privado. A
publicação é do CI: a **A3 está fechada**, os seis secrets e a variável
`CLOUDFLARE_PROJECT_NAME` estão gravados, e **todo push publica**.

**Não existe ainda:** o schema aplicado em `dev` e a S1 medida — não falta mais tela
nenhuma, e o deploy deixou de faltar. O que trava cada um está em
`docs/pendencias-lista-de-compras.md`: **o bloco B está fechado** (as cinco decisões de
28/08 mais a **B6**, que nasceu na H7), a **C1** e a **D3** foram respondidas na H7, a
**C2** na H11, a **C4 (L4)** na H13 — **America/Porto_Velho (UTC−4)**, que fica registrada
e não vira código —, a **A3** foi fechada em 31/08, e o que resta do **bloco A** são as
contas do Supabase (A1) e a medição no iPhone (A2) — esta **agora desbloqueada**, porque
era o HTTPS que ela esperava.

**Nove migrations esperam um banco hospedado.** As cinco últimas são as das Entregas 3,
4, 5, 6 e 8: a `20260828130000_purchase_write.sql` acrescenta `fulfilled_on` e `removed_on` a
`shopping_list_item`, relaxa o `check` de `list_write_off` para `>= 0` e cria a
`create_purchase`; a `20260828140000_purchase_correction.sql` cria o índice
`purchase_history_idx`, as funções `update_purchase` e `delete_purchase` e — **dentro dela
mesma, nunca no `rls.sql` já aplicado** — os dois `grant execute`; a
`20260830120000_period_report.sql` cria a `report_period(date, date)`, que devolve as
**três agregações do mesmo intervalo** num `jsonb` só; e a
`20260830130000_spending_cap.sql` cria as quatro funções do teto e da H14 **e dropa e
recria as três de escrita** com o `p_cap_alerts` novo; e a
`20260830140000_type_consumption.sql` cria a `type_consumption(date, date, date, date)`,
que responde as **duas janelas mais a data da primeira compra** de cada tipo num `jsonb`
só. Todas foram **aplicadas e conferidas** no `shopping_list_dev` local, com os cinco
arquivos de `supabase/checks/`; **`prod` recebeu as nove em 31/08/2026** e o `dev` continua sem existir.

**O `drop`+`create` da Entrega 6 é a coisa mais perigosa que já entrou numa migration
deste projeto, e vale saber por quê.** Parâmetro novo em Postgres é **assinatura nova**:
`create or replace` não a alcança, e criar sem dropar deixaria duas sobrecargas do mesmo
nome — com o PostgREST escolhendo por nome de parâmetro, o que falha **em silêncio**. Daí
as três serem recriadas inteiras, corpo por corpo. E o `drop` leva junto o `grant execute`
e o `comment on function`: os sete grants e os três comentários são refeitos na mesma
migration, e sem eles a role `anon` passaria a levar `42501` — que o `AppFailure` lê como
`AccessDenied` — numa tela que funcionava ontem. Foi por isso que o passo de verificação
chamou as sete funções **pela chave anon**, e não por `psql`.

**Dois arquivos de `supabase/checks/` estavam quebrados desde que nasceram**, e a Entrega
6 os consertou porque precisava rodá-los: `purchase_write_cases.sql` e
`purchase_correction_cases.sql` usavam ids como `…-0000000000t1` e `…-0000000000r1`, que
**não são hexadecimais** — o Postgres recusa o primeiro `insert` com *"sintaxe de entrada
é inválida para tipo uuid"*. Os oito ids afetados viraram `…b1` a `…b8`. Os dois arquivos
passam hoje, e é o que prova que os corpos copiados não perderam uma linha.

Três armadilhas da `report_period` estão escritas dentro dela e vale saber de cor:
**`::bigint` em cada `sum`** (`sum()` sobre `bigint` devolve `numeric`, que no `jsonb`
pode chegar `19200.00`), **`coalesce(…, '[]'::jsonb)` nas três chaves** (`jsonb_agg` de
zero linhas devolve `NULL`, e o período vazio é um estado a desenhar, não um erro) e
**nenhuma ordenação** (quem ordena é `buildReportSections`, em Dart).

**A rota `/spike` e `lib/ui/spike/` são descartáveis:** existem para a medição S1 no
iPhone 12 e são apagadas junto com o teste delas assim que a pendência A2 estiver
respondida (passo 25 do plano).

**A próxima entrega não tem código de feature nenhum:** o que resta são os passos que
dependem de você — publicar, medir a digitação no iPhone 12 (precisa de A1, A2 e A3) e
aplicar as nove migrations no `dev` (precisa de A1). **Não há mais história em aberto:**
a H19 fechou a última, e com ela o requisito 17.

**Um critério de aceite da H7 ficou deliberadamente de fora**, e está registrado para não
sumir: abrir a Tela 3 **a partir de um item da lista**, com a embalagem preferida já
escolhida (falta só a navegação da Tela 1 para a Tela 3, com o item como `extra`). O
outro — o alerta de alta de preço `⚠` — **foi entregue na Entrega 7**.

**Uma decisão tomada ao escrever a Tela 4, e registrada aqui porque muda texto de
usuário:** `Packaging.label` **não escreve o "1 ×" da embalagem de peça única** —
"350 ml", não "1 × 350 ml" —, porque é esse o nome da prateleira que se procura no
lançamento, e é o que o wireframe da Tela 4 desenha. Com duas peças ou mais ele volta:
"12 × 350 ml".

## Entrega 9 — os campos digitáveis viraram `AppTextField`

**Não é história nova**: nenhuma tela ganhou função, e nenhuma regra de negócio mudou de
lugar. O que mudou é **quem lê o texto de um campo**.

Os **19 campos** de `lib/ui/` deixaram de ser `TextField`/`TextFormField` do Material e
passaram a ser o **`AppTextField` do `tekton_core`**, com as máscaras `UnitSpec`. Ficaram
de fora, de propósito, os 3 campos de `lib/ui/spike/` (a tela descartável existe para
medir digitação crua) e o de `product_field.dart` (o `TextField` vem do `fieldViewBuilder`
do `Autocomplete`, que entrega controller e focus próprios).

O que se vê na tela:

- todo campo tem **botão `✕`**, **rótulo sempre flutuante** e **fundo preenchido**;
- **dinheiro é digitado em centavos** e desenhado `R$ 1.500,00` — o `R$` está **dentro do
  texto**, e o separador entre ele e o número é um NO-BREAK SPACE (`\u{A0}`);
- **quantidade continua digitada na unidade pequena** e passa a ser **lida na de leitura**:
  350 gramas mostram `0,350` com o sufixo `kg`. A exibição **fora** dos campos não mudou —
  `BaseUnit.formatQuantity` continua sendo a régua da J-c.

O que nasceu:

- `lib/ui/core/unit_specs.dart` — `specOf(BaseUnit)`, `unitCountSpec` e `countSpec`;
- `lib/ui/core/widgets/app_field_theme.dart` — `appDisabledFillColor`, porque o padrão do
  pacote é escuro e este app é claro. **Nenhum campo do app usa `readOnly` hoje**, então
  ele é a decisão tomada para o primeiro que nascer.

Três armadilhas que esta entrega revelou, e que a próxima vai encontrar de novo:

1. **A key fica no `AppTextField`, e o `TextField` é filho dele.** `tester.enterText` e
   `find.text` continuam funcionando pela key, mas todo
   `tester.widget<TextField>(find.byKey(...))` vira `_TypeError` — precisa de
   `find.descendant(of: …, matching: find.byType(TextField))`. São 8 arquivos de teste.
2. **`onChanged` é `void Function(String?)`.** O `✕` dispara `onChanged('')` **antes** de
   limpar o controller; um `copyWith(x: value)` que leia null como "não mexe" faria o
   botão parecer quebrado. Daí o `?? ''` em `catalog_maintenance_screen` e em
   `packaging_row`.
3. **`UnitSpec.parse('')` devolve `0` e nunca lança**, e `format(0)` devolve `'0,00'` —
   **não** vazio. Todo prefill que escrevia `''` para "sem valor" continua precisando do
   `if (x == null) ''`, ou a tela abre com um zero que ninguém pediu.

**Um teste do plano perdeu o objeto**: o `✕` do `PackagingRow` não existe — as duas colunas
da Tela 4 estão lado a lado num aparelho de 390 pt e ficaram com `showClearButton: false`,
como as duas do painel `#3a`. O `?? ''` continua lá, defensivo.

**Falta fazer, e é do CI, não do app:** a correção do `suffixIcon` do `AppTextField` está
aplicada no clone ao lado e **ainda não foi commitada nem publicada** no `main` do
`tekton_core`. Enquanto não for, o `pubspec.yaml` (que aponta para o git) resolve o commit
**com o bug**, e no `deploy.yml` os campos das colunas estreitas do painel `#3a` nascem com
48 pt a menos de texto. Localmente nada disso aparece: o `pubspec_overrides.yaml`
git-ignored aponta para o clone. **O `pubspec.lock` modificado é dessa mesma origem e não
deve ser commitado como está.**

## Entrega 10 — tema Financeiro sóbrio, escolha de tema e efeitos

- **Não é história nova**: nenhuma tela mudou de lugar nem de texto; mudaram cor, fonte, raio e efeitos.
- Tema no `tekton_core` 0.5.0 (paleta, Manrope, números tabulares, raio 12, kit de tokens e `AppMotion`); o app
  só repassa (`lib/ui/core/themes/app_theme.dart`). Decisão **O-a**.
- Claro e escuro: `ShoppingListApp` usa `themeModeOf(ThemePreference)`; `MisconfiguredApp` segue o iPhone.
- "Aparência" em Configurações (entre "Quem está usando este aparelho" e "Sair"), guardada na caixa Hive
  `theme_preference`. Decisão **O-c**.
- Efeitos: cascata na primeira carga da Tela 1, Despensa e Relatório; total animado na Tela 3 e no Relatório;
  item marcado riscado/esmaecido com animação. `flutter_animate` (**O-b**).
- Valores soltos trocados: `Colors.green` do caixa por `context.status.success`; raios por `AppRadius.all`;
  exceções marcadas com `// ui-lint: ignore` (vídeo da câmera, detalhes do `#3a`).
- Prévia (`lib/main_preview.dart`, `lib/preview/`) e testes-guarda de fonte grande das 3 telas da barra
  (`test/preview/*_ui_guard_test.dart`).
- **Falta fazer (manual):** `background_color` do `web/manifest.json` para `#F3F6F4` e a asserção de
  `test/web_assets_test.dart` comparando com `AppTheme.light.scaffoldBackgroundColor`; conferir claro e escuro
  no PWA instalado no iPhone. O push do `tekton_core` e o `pubspec.lock` foram feitos no deploy da 1.2.0
  (abaixo).

## Deploy da 1.2.0 — 01/12/2026

- **Tag `v1.2.0` em `a7dceb4`**, release verde (verify, migrations, web). Leva a Entrega 10 (tema, escolha de
  tema, efeitos), a conta de demonstração (`?demo=1`, timer de recriação diária na VPS) e a migration
  `pocketbase/pb_migrations/1792800500_demo_account_guard.js`. `pubspec.yaml` e `fallbackVersionName` em `1.2.0`.
- **`tekton_core` 0.5.0** (`dcebd9d`) publicado na `main` do kit no mesmo dia; o `pubspec.lock` do app aponta
  para ele (`chore(deps): bump tekton_core to 0.5.0`).
- **Armadilha:** a primeira tentativa (tag em `d9a0742`) falhou no `flutter analyze` do CI — o tema, os tokens e
  o `AppMotion` existiam só no clone local do kit, **sem commit**. O pre-push do app não pega isso: ele roda com o
  `pubspec_overrides.yaml` apontando para o clone. Antes de taggear, conferir `git status` no `~/projects/tekton_core`.
  A tag foi movida (`git push -f origin v1.2.0`) porque o release falho não publicou nada.
- **Falta:** abrir o PWA nos dois iPhones para pegar a versão nova.
