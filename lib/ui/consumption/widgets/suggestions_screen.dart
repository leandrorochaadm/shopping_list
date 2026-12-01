import 'package:fast_immutable_collections/fast_immutable_collections.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/barcode_owner.dart';
import '../../../domain/models/monthly_average.dart';
import '../../../domain/models/pantry_scan.dart';
import '../../../domain/models/shopping_list.dart';
import '../../../domain/models/shopping_list_item.dart';
import '../../../routing/routes.dart';
import '../../barcode/view_model/barcode_lookup_view_model.dart';
import '../../barcode/widgets/barcode_reader_sheet.dart';
import '../../barcode/widgets/scan_notice.dart';
import '../../catalog/view_model/catalog_view_model.dart';
import '../../core/app_failure.dart';
import '../../core/error_translation.dart';
import '../../core/widgets/entrance_stagger.dart';
import '../../core/widgets/main_bottom_bar.dart';
import '../../core/widgets/main_menu.dart';
import '../../core/widgets/message_view.dart';
import '../../shopping_list/view_model/shopping_list_view_model.dart';
import '../view_model/monthly_average_view_model.dart';

/// Screen 2 — `/suggestions`, the pantry check: what ran out at home, walked
/// through before leaving, with nothing to type — no quantity, the same shape
/// the `#1a` panel already creates. Reimagined 25/09/2026, mock approved the
/// same day (`temp/plan/plano-mock-conferir-despensa-2026-09-25.md`), feature
/// landed by `temp/plan/plano-feature-conferir-despensa-2026-09-27.md`.
///
/// It offers every type bought at least once in the closed window, plus the
/// one born in the month in progress — nothing is filtered for being a rare
/// purchase, because "quem decide o que é rotina é ele, olhando a lista".
///
/// **It opens with everything unticked** — ticking it all would tip the whole
/// pantry into the list with one tap.
///
/// No Back button: since 27/09/2026 `/suggestions` is one of the three
/// permanent destinations of the bottom bar, in the slot screen 6 held, and
/// switching between them is not going back. For the same reason adding does
/// not leave the screen: the lines just added lock themselves on the next
/// frame, and `addMany` already wrote them into screen 1's ViewModel.
///
/// It also reads a barcode (`[▥]`), and the read only TICKS the line of the
/// type and scrolls to it: nothing is written until the floating button.
class SuggestionsScreen extends ConsumerStatefulWidget {
  const SuggestionsScreen({super.key});

  @override
  ConsumerState<SuggestionsScreen> createState() => _SuggestionsScreenState();
}

class _SuggestionsScreenState extends ConsumerState<SuggestionsScreen> {
  /// The chosen type ids. It is state of the SCREEN: which lines are ticked
  /// survives no reload and is nobody else's business.
  final _selected = <String>{};

  bool _adding = false;

  /// Screen state: the entrance cascade plays once, on the first list shown.
  bool _firstLoad = true;

  /// The sentence of the last read, above the list. Outside the area that
  /// scrolls, so it is visible wherever the list is.
  String? _notice;

  /// The owner of a code whose type the pantry does not show: with it the
  /// sentence gets `[ Pôr na lista ]`.
  BarcodeOwner? _absent;

  /// One key per line, so a read can scroll to the line it ticked.
  final _lineKeys = <String, GlobalKey>{};

  GlobalKey _lineKeyOf(String typeId) => _lineKeys.putIfAbsent(typeId, GlobalKey.new);

  void _say(String message, {BarcodeOwner? absent}) => setState(() {
    _notice = message;
    _absent = absent;
  });

  /// Which types are already on the list — repeating an item helps nobody in
  /// an aisle, and it is the `{–}` of the wireframe. It includes the one
  /// marked "não encontrei", which is still on the list.
  IMap<String, ShoppingListItem> _onTheList() {
    final items = ref.watch(shoppingListViewModelProvider).value ?? const IList<ShoppingListItem>.empty();
    return {
      for (final item in items)
        if (item.isOpen && item.type.id != null) item.type.id!: item,
    }.lock;
  }

  Future<void> _add(IList<MonthlyAverage> lines) async {
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _adding = true);
    // One action, ONE guard: `add` in a loop would be swallowed by the
    // reentrancy guard from the second call on, and a `null` back would read
    // as success.
    final error = await ref.read(shoppingListViewModelProvider.notifier).addMany(lines);
    if (!mounted) return;

    setState(() => _adding = false);
    if (error != null) {
      // What went in stayed in — the lines that made it come back locked on
      // the next frame, so there is nothing to count here.
      messenger.showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    // The ticks go with the write: the lines are locked now, and a tick left
    // on a locked line would be counted by the next tap.
    setState(_selected.clear);
    final count = lines.length;
    messenger.showSnackBar(
      SnackBar(content: Text(count == 1 ? '1 item adicionado à lista.' : '$count itens adicionados à lista.')),
    );
  }

  Future<void> _scan() async {
    final messenger = ScaffoldMessenger.of(context);

    final raw = await BarcodeReaderSheet.show(context);
    if (!mounted || raw == null) return;

    final outcome = await ref.read(barcodeLookupViewModelProvider.notifier).lookUp(raw);
    if (!mounted) return;

    switch (outcome) {
      case null:
        return;
      case BarcodeFound(:final owner):
        _mark(owner);
      // The pantry only ticks what exists: no `[ Cadastrar produto ]` here.
      case BarcodeUnknown():
        _say('Nenhum produto com esse código.');
      case ScaleLabelRejected(:final message):
        _say(message);
      case BarcodeLookupFailed(:final message):
        messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  /// The decision is the domain's (`pantryScanOf`); the screen only obeys.
  /// `ref.read`, never `_onTheList()`: that one watches, and a handler is not
  /// `build`.
  void _mark(BarcodeOwner owner) {
    final lines = ref.read(monthlyAverageViewModelProvider).value ?? const IList<MonthlyAverage>.empty();
    final items = ref.read(shoppingListViewModelProvider).value ?? const IList<ShoppingListItem>.empty();

    switch (pantryScanOf(lines, items, owner.type)) {
      case TypeNotInPantry():
        _say('Esse produto ainda não aparece na despensa.', absent: owner);
      case LineAlreadyOnList(:final typeId):
        _say('Já está na lista.');
        _reveal(typeId);
      case TickLine(:final typeId):
        setState(() {
          _selected.add(typeId);
          _notice = null;
          _absent = null;
        });
        _reveal(typeId);
    }
  }

  /// Scrolls the line to the middle, away from the floating button.
  void _reveal(String typeId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _lineKeys[typeId]?.currentContext;
      if (target == null || !target.mounted) return;
      Scrollable.ensureVisible(target, alignment: 0.5, duration: const Duration(milliseconds: 300));
    });
  }

  Future<void> _putAbsentOnList() async {
    final owner = _absent;
    if (owner == null) return;
    final messenger = ScaffoldMessenger.of(context);

    setState(() => _adding = true);
    final category = await ref.read(catalogViewModelProvider.notifier).categoryOf(owner.type);
    if (!mounted) return;
    if (category == null) {
      setState(() => _adding = false);
      messenger.showSnackBar(const SnackBar(content: Text('Não foi possível pôr na lista. Tente de novo.')));
      return;
    }

    final error = await ref
        .read(shoppingListViewModelProvider.notifier)
        .addWithRegistration(owner.type, category, registration: owner.registration, brand: owner.brand);
    if (!mounted) return;

    setState(() {
      _adding = false;
      if (error == null) {
        _notice = null;
        _absent = null;
      }
    });
    messenger.showSnackBar(SnackBar(content: Text(error ?? '1 item adicionado à lista.')));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(monthlyAverageViewModelProvider);
    // The button floats only over a list with something to tick: loading,
    // error and the empty pantry have nothing a tap could do.
    final lines = state.hasValue ? state.value! : null;
    final animateEntrance = _firstLoad;
    if (_firstLoad && lines != null && lines.isNotEmpty) {
      // No setState: a rebuild now would cut the cascade in the middle.
      WidgetsBinding.instance.addPostFrameCallback((_) => _firstLoad = false);
    }
    final chosen = lines?.where((line) => _selected.contains(line.type.id)).toIList();

    return Scaffold(
      appBar: AppBar(
        // No BackButton: this is a permanent destination, and a control that
        // navigates to the screen already on display does nothing.
        leading: IconButton(icon: const Icon(Icons.menu), tooltip: 'Menu', onPressed: () => MainMenu.show(context)),
        title: const Text('Conferir despensa'),
        actions: [
          // Off while loading and on error; on for the empty pantry, where
          // an absent type can still go to the list.
          IconButton(
            key: const ValueKey('scan-pantry'),
            icon: const Icon(Icons.qr_code_scanner),
            tooltip: 'Ler código',
            onPressed: lines == null || _adding ? null : _scan,
          ),
        ],
      ),
      // A Builder so the SnackBar finds a context BELOW the Scaffold.
      body: Builder(
        builder: (context) => Column(
          children: [
            if (_notice case final notice?)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: ScanNotice(
                  message: notice,
                  actionLabel: _absent == null ? null : 'Pôr na lista',
                  onAction: _adding ? null : _putAbsentOnList,
                ),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final error = await ref.read(monthlyAverageViewModelProvider.notifier).refresh();
                  if (error != null) {
                    messenger.showSnackBar(SnackBar(content: Text(error)));
                  }
                },
                // Scrollable in EVERY state — that is what MessageView is
                // for; a plain Center kills the pull to refresh exactly on
                // the error state, where it is used most.
                child: switch (state) {
                  AsyncLoading() when !state.hasValue => const _LoadingBody(),
                  AsyncError(:final error) when !state.hasValue => _ErrorBody(error: error),
                  _ => _Body(
                    lines: state.value!,
                    animateEntrance: animateEntrance,
                    onTheList: _onTheList(),
                    listItems: ref.watch(shoppingListViewModelProvider).value ?? const IList<ShoppingListItem>.empty(),
                    selected: _selected,
                    adding: _adding,
                    lineKeyOf: _lineKeyOf,
                    onToggle: (typeId, chosen) => setState(() {
                      _notice = null;
                      _absent = null;
                      if (chosen) {
                        _selected.add(typeId);
                      } else {
                        _selected.remove(typeId);
                      }
                    }),
                  ),
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: lines == null || lines.isEmpty
          ? null
          : _AddSelectedButton(chosen: chosen!, adding: _adding, onAdd: _add),
      bottomNavigationBar: const MainBottomBar(current: Routes.suggestions),
    );
  }
}

class _LoadingBody extends StatelessWidget {
  const _LoadingBody();

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: const [
      MessageView('Carregando a despensa...'),
      Center(child: CircularProgressIndicator()),
    ],
  );
}

class _ErrorBody extends ConsumerWidget {
  const _ErrorBody({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    children: [
      // The raw exception NEVER reaches the screen — it goes to debugPrint.
      MessageView(translateFailure(AppFailure.from(error), 'carregar a despensa')),
      Center(
        child: FilledButton(
          key: const ValueKey('retry-suggestions'),
          onPressed: () => ref.read(monthlyAverageViewModelProvider.notifier).refresh(),
          child: const Text('Tentar de novo'),
        ),
      ),
    ],
  );
}

class _Body extends StatelessWidget {
  const _Body({
    required this.lines,
    required this.animateEntrance,
    required this.onTheList,
    required this.listItems,
    required this.selected,
    required this.adding,
    required this.lineKeyOf,
    required this.onToggle,
  });

  final IList<MonthlyAverage> lines;
  final bool animateEntrance;
  final IMap<String, ShoppingListItem> onTheList;
  final IList<ShoppingListItem> listItems;
  final Set<String> selected;
  final bool adding;
  final GlobalKey Function(String typeId) lineKeyOf;
  final void Function(String typeId, bool chosen) onToggle;

  @override
  Widget build(BuildContext context) {
    if (lines.isEmpty) {
      // No action button here, and it is what the wireframe draws: there is
      // nothing to suggest and nothing a tap could do about it.
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [MessageView('Ainda não há compras suficientes para conferir a despensa.')],
      );
    }

    // Not a ListView: it only builds the rows near the viewport, and
    // `Scrollable.ensureVisible` needs the context of the row that was read.
    // The pantry is short (the types bought in three months).
    var index = 0;
    return SingleChildScrollView(
      key: const ValueKey('pantry-lines'),
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 8), child: Text('Marque o que acabou em casa.')),
          // By CATEGORY and alphabetical inside it — the same organization
          // screen 1 uses, so the suggestion is read in the order the aisle is
          // walked. Never "do mais comprado para o menos comprado": 12 unidades
          // de papel higiênico não são "mais" que 5 kg de arroz.
          for (final group in groupAveragesByCategory(lines)) ...[
            EntranceStagger(
              index: index++,
              enabled: animateEntrance,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(group.category.name, style: Theme.of(context).textTheme.titleSmall),
              ),
            ),
            for (final line in group.lines)
              EntranceStagger(index: index++, enabled: animateEntrance, child: _tile(line)),
          ],
          // Room for the floating button, so it never hides the last row.
          const SizedBox(height: 88),
        ],
      ),
    );
  }

  Widget _tile(MonthlyAverage line) {
    final typeId = line.type.id;
    final tile = _SuggestionTile(
      line: line,
      title: typeLabelWithOpenItems(listItems, line.type),
      // Null because a type with no id has not been written yet.
      listItem: typeId == null ? null : onTheList[typeId],
      selected: selected.contains(typeId),
      enabled: !adding,
      onToggle: onToggle,
    );
    return typeId == null ? tile : KeyedSubtree(key: lineKeyOf(typeId), child: tile);
  }
}

/// The add action, floating over the list instead of closing it: with a long
/// pantry the button at the end of the list was a scroll away.
class _AddSelectedButton extends StatelessWidget {
  const _AddSelectedButton({required this.chosen, required this.adding, required this.onAdd});

  final IList<MonthlyAverage> chosen;
  final bool adding;
  final void Function(IList<MonthlyAverage>) onAdd;

  @override
  Widget build(BuildContext context) {
    // Nothing ticked is nothing to do — and a tap that does nothing and does
    // not say why is what the `handoff` forbids, so the button is plainly
    // disabled instead. A FAB has no disabled look of its own: these are the
    // colors of a disabled FilledButton.
    final enabled = chosen.isNotEmpty && !adding;
    final scheme = Theme.of(context).colorScheme;

    return FloatingActionButton.extended(
      key: const ValueKey('add-selected'),
      // Screens 1 and 2 each mount a FAB, and `go` animates one into the
      // other: a shared default hero tag would fly it.
      heroTag: null,
      onPressed: enabled ? () => onAdd(chosen) : null,
      backgroundColor: enabled ? null : scheme.onSurface.withValues(alpha: 0.12),
      foregroundColor: enabled ? null : scheme.onSurface.withValues(alpha: 0.38),
      elevation: enabled ? null : 0,
      icon: const Icon(Icons.playlist_add),
      label: Text(
        adding
            ? 'Adicionando...'
            : chosen.isEmpty
            ? 'Adicionar à lista'
            : 'Adicionar ${chosen.length} à lista',
      ),
    );
  }
}

/// One line: the type, the suggested quantity, and a tick — unless it is
/// already on the list, and then it is locked.
class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({
    required this.line,
    required this.title,
    required this.listItem,
    required this.selected,
    required this.enabled,
    required this.onToggle,
  });

  final MonthlyAverage line;
  final String title;
  final ShoppingListItem? listItem;
  final bool selected;
  final bool enabled;
  final void Function(String typeId, bool chosen) onToggle;

  @override
  Widget build(BuildContext context) {
    final onTheList = listItem != null;
    final typeId = line.type.id;

    return CheckboxListTile(
      key: typeId == null ? null : ValueKey('suggestion-$typeId'),
      title: Text(title),
      subtitle: switch (listItem) {
        // The `{–}` of the wireframe, in its two shapes. The one marked "não
        // encontrei" is still on the list, so it is locked all the same.
        final item? when item.notFound => const Text('(não encontrei)'),
        final _? => const Text('(já está na lista)'),
        null => null,
      },
      value: onTheList ? false : selected,
      // Locked: it does not answer the tap and cannot be added again.
      onChanged: onTheList || !enabled || typeId == null ? null : (chosen) => onToggle(typeId, chosen ?? false),
    );
  }
}
