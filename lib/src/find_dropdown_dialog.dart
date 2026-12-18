import 'dart:async';
import 'dart:collection';

import 'package:flutter/material.dart';

/// Construtor do widget exibido quando a busca (`onFind`) falha.
typedef ErrorBuilderType<T> = Widget Function(
  BuildContext context,
  dynamic exception,
);

/// Construtor do botão de confirmação do modo multiSelect.
typedef ButtonBuilderType = Widget Function(
  BuildContext context,
  VoidCallback onPressed,
);

/// Construtor de cada item da lista do diálogo.
typedef FindDropdownDialogItemBuilder<T> = Widget Function(
  BuildContext context,
  T item,
  bool isSelected,
);

/// Converte um item em texto para exibição e busca.
typedef FindDropdownItemAsString<T> = String Function(T item);

/// Indica se dois itens representam o mesmo valor (útil para objetos vindos
/// de API que não sobrescrevem `==`).
typedef FindDropdownCompareFn<T> = bool Function(T a, T b);

/// Filtro customizado da busca local. Recebe o item e o texto digitado.
typedef FindDropdownFilterFn<T> = bool Function(T item, String query);

/// Forma de apresentação da lista de opções.
enum FindDropdownPresentation {
  /// Diálogo centralizado (padrão).
  dialog,

  /// Painel inferior (bottom sheet), mais confortável em celulares.
  bottomSheet,
}

/// Textos exibidos pelo componente. Todos têm padrão em português e podem
/// ser trocados para internacionalização.
@immutable
class FindDropdownLabels {
  const FindDropdownLabels({
    this.searchHint = 'Buscar',
    this.empty = 'Nenhum resultado encontrado',
    this.error = 'Não foi possível carregar os itens',
    this.confirm = 'Confirmar',
    this.cancel = 'Cancelar',
    this.selectAll = 'Selecionar todos',
    this.clearSelection = 'Limpar seleção',
    this.selectedCount = _defaultSelectedCount,
  });

  final String searchHint;
  final String empty;
  final String error;
  final String confirm;
  final String cancel;
  final String selectAll;

  /// Tooltip e rótulo de acessibilidade do botão limpar do campo.
  final String clearSelection;

  /// Texto do contador de selecionados no modo multiSelect.
  final String Function(int count) selectedCount;

  static String _defaultSelectedCount(int count) =>
      count == 1 ? '1 selecionado' : '$count selecionados';
}

/// Remove acentos e converte para minúsculas, para que "canada" encontre
/// "Canadá".
String normalizeForSearch(String value) {
  final lower = value.toLowerCase();
  final buffer = StringBuffer();
  for (final rune in lower.runes) {
    final char = String.fromCharCode(rune);
    buffer.write(_diacritics[char] ?? char);
  }
  return buffer.toString();
}

const Map<String, String> _diacritics = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', 'å': 'a', //
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', //
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', //
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', //
  'ç': 'c', 'ñ': 'n', 'ý': 'y', 'ÿ': 'y',
};

/// Configuração do diálogo de seleção, montada pelo FindDropdown.
class FindDropdownDialogConfig<T> {
  const FindDropdownDialogConfig({
    required this.isMultiple,
    required this.itemAsString,
    required this.labels,
    this.items,
    this.onFind,
    this.selectedValue,
    this.selectedValues = const [],
    this.compareFn,
    this.filterFn,
    this.title,
    this.titleStyle,
    this.itemBuilder,
    this.showSearchBox = true,
    this.searchBoxDecoration,
    this.searchBoxMinLines = 1,
    this.searchBoxMaxLines = 1,
    this.autofocus = false,
    this.backgroundColor,
    this.constraints,
    this.emptyBuilder,
    this.loadingBuilder,
    this.errorBuilder,
    this.okButtonBuilder,
    this.showSelectAll = false,
    this.searchDebounce = const Duration(milliseconds: 300),
  });

  final bool isMultiple;
  final List<T>? items;
  final Future<List<T>> Function(String text)? onFind;
  final T? selectedValue;
  final List<T> selectedValues;
  final FindDropdownItemAsString<T> itemAsString;
  final FindDropdownCompareFn<T>? compareFn;
  final FindDropdownFilterFn<T>? filterFn;
  final String? title;
  final TextStyle? titleStyle;
  final FindDropdownDialogItemBuilder<T>? itemBuilder;
  final bool showSearchBox;
  final InputDecoration? searchBoxDecoration;
  final int searchBoxMinLines;
  final int searchBoxMaxLines;
  final bool autofocus;
  final Color? backgroundColor;
  final BoxConstraints? constraints;
  final WidgetBuilder? emptyBuilder;
  final WidgetBuilder? loadingBuilder;
  final ErrorBuilderType<dynamic>? errorBuilder;
  final ButtonBuilderType? okButtonBuilder;
  final bool showSelectAll;
  final Duration searchDebounce;
  final FindDropdownLabels labels;
}

/// Resultado do diálogo: o item escolhido (single) ou a lista (multi).
/// `null` significa que o usuário fechou sem confirmar.
class FindDropdownDialogResult<T> {
  const FindDropdownDialogResult.single(this.value) : values = const [];
  const FindDropdownDialogResult.multiple(this.values) : value = null;

  final T? value;
  final List<T> values;
}

/// Abre a lista de opções na forma indicada por [presentation].
Future<FindDropdownDialogResult<T>?> showFindDropdownDialog<T>(
  BuildContext context, {
  required FindDropdownDialogConfig<T> config,
  FindDropdownPresentation presentation = FindDropdownPresentation.dialog,
}) {
  final content = FindDropdownDialog<T>(
    config: config,
    presentation: presentation,
  );
  switch (presentation) {
    case FindDropdownPresentation.dialog:
      return showDialog<FindDropdownDialogResult<T>>(
        context: context,
        builder: (_) => content,
      );
    case FindDropdownPresentation.bottomSheet:
      return showModalBottomSheet<FindDropdownDialogResult<T>>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        backgroundColor: config.backgroundColor,
        builder: (_) => content,
      );
  }
}

/// Lista de opções com busca. Normalmente aberta via [showFindDropdownDialog].
class FindDropdownDialog<T> extends StatefulWidget {
  const FindDropdownDialog({
    super.key,
    required this.config,
    this.presentation = FindDropdownPresentation.dialog,
  });

  final FindDropdownDialogConfig<T> config;
  final FindDropdownPresentation presentation;

  @override
  State<FindDropdownDialog<T>> createState() => _FindDropdownDialogState<T>();
}

class _FindDropdownDialogState<T> extends State<FindDropdownDialog<T>> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  FindDropdownDialogConfig<T> get _config => widget.config;

  /// Seleção do modo multi, preservando a ordem de escolha.
  late final List<T> _selected = List<T>.of(_config.selectedValues);

  /// Índice auxiliar O(1) usado quando não há `compareFn`.
  late final Set<T> _selectedSet = LinkedHashSet<T>.of(_selected);

  /// Texto normalizado de cada item local, calculado uma única vez.
  late final List<String> _normalizedItems = (_config.items ?? <T>[])
      .map((item) => normalizeForSearch(_config.itemAsString(item)))
      .toList(growable: false);

  List<T>? _visible;
  Object? _error;
  bool _loading = false;
  Timer? _debounce;
  int _requestId = 0;

  bool get _isOnline => _config.onFind != null;

  @override
  void initState() {
    super.initState();
    if (_isOnline) {
      _fetch('');
    } else {
      _visible = List<T>.of(_config.items ?? <T>[]);
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  bool _same(T a, T b) => _config.compareFn?.call(a, b) ?? a == b;

  bool _isSelected(T item) {
    if (_config.isMultiple) {
      return _config.compareFn == null
          ? _selectedSet.contains(item)
          : _selected.any((s) => _same(s, item));
    }
    final current = _config.selectedValue;
    return current != null && _same(current, item);
  }

  void _onQueryChanged(String query) {
    if (_isOnline) {
      _debounce?.cancel();
      _debounce = Timer(_config.searchDebounce, () => _fetch(query));
      return;
    }
    setState(() => _visible = _filterLocal(query));
  }

  List<T> _filterLocal(String query) {
    final items = _config.items ?? <T>[];
    if (query.isEmpty) return List<T>.of(items);
    final filterFn = _config.filterFn;
    if (filterFn != null) {
      return items.where((item) => filterFn(item, query)).toList();
    }
    final normalized = normalizeForSearch(query);
    final result = <T>[];
    for (var i = 0; i < items.length; i++) {
      if (_normalizedItems[i].contains(normalized)) result.add(items[i]);
    }
    return result;
  }

  Future<void> _fetch(String query) async {
    final id = ++_requestId;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await _config.onFind!(query);
      // Descarta respostas de buscas antigas que chegaram depois.
      if (!mounted || id != _requestId) return;
      setState(() {
        _visible = result;
        _loading = false;
      });
    } catch (error) {
      if (!mounted || id != _requestId) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  void _toggle(T item) {
    setState(() {
      if (_isSelected(item)) {
        _selected.removeWhere((s) => _same(s, item));
        _selectedSet.remove(item);
      } else {
        _selected.add(item);
        _selectedSet.add(item);
      }
    });
  }

  void _toggleAll(List<T> visible, bool select) {
    setState(() {
      for (final item in visible) {
        final selected = _isSelected(item);
        if (select && !selected) {
          _selected.add(item);
          _selectedSet.add(item);
        } else if (!select && selected) {
          _selected.removeWhere((s) => _same(s, item));
          _selectedSet.remove(item);
        }
      }
    });
  }

  void _confirm() {
    Navigator.of(context)
        .pop(FindDropdownDialogResult<T>.multiple(List<T>.of(_selected)));
  }

  Widget _buildItem(BuildContext context, T item) {
    final selected = _isSelected(item);
    final custom = _config.itemBuilder;
    if (custom != null) {
      return Semantics(
        selected: selected,
        button: true,
        child: InkWell(
          onTap: () => _onItemTap(item),
          child: custom(context, item, selected),
        ),
      );
    }
    final label = Text(_config.itemAsString(item));
    if (_config.isMultiple) {
      return CheckboxListTile(
        value: selected,
        title: label,
        controlAffinity: ListTileControlAffinity.leading,
        onChanged: (_) => _toggle(item),
      );
    }
    return ListTile(
      title: label,
      selected: selected,
      trailing: selected ? const Icon(Icons.check) : null,
      onTap: () => _onItemTap(item),
    );
  }

  void _onItemTap(T item) {
    if (_config.isMultiple) {
      _toggle(item);
    } else {
      Navigator.of(context).pop(FindDropdownDialogResult<T>.single(item));
    }
  }

  Widget _buildList(BuildContext context) {
    final labels = _config.labels;
    if (_error != null) {
      return _config.errorBuilder?.call(context, _error) ??
          _Message(text: labels.error, icon: Icons.error_outline);
    }
    final visible = _visible;
    if (visible == null || (_loading && visible.isEmpty)) {
      return _config.loadingBuilder?.call(context) ??
          const Center(child: CircularProgressIndicator());
    }
    if (visible.isEmpty) {
      return _config.emptyBuilder?.call(context) ??
          _Message(text: labels.empty, icon: Icons.search_off);
    }
    return Stack(
      children: [
        Scrollbar(
          controller: _scrollController,
          child: ListView.builder(
            controller: _scrollController,
            itemCount: visible.length,
            itemBuilder: (context, index) =>
                _buildItem(context, visible[index]),
          ),
        ),
        if (_loading)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(),
          ),
      ],
    );
  }

  Widget _buildSearchBox() {
    final decoration = (_config.searchBoxDecoration ?? const InputDecoration())
        .copyWith(
          hintText:
              _config.searchBoxDecoration?.hintText ??
              _config.labels.searchHint,
          prefixIcon:
              _config.searchBoxDecoration?.prefixIcon ??
              const Icon(Icons.search),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: TextField(
        controller: _searchController,
        autofocus: _config.autofocus,
        minLines: _config.searchBoxMinLines,
        maxLines: _config.searchBoxMaxLines,
        textInputAction: TextInputAction.search,
        decoration: decoration,
        onChanged: _onQueryChanged,
      ),
    );
  }

  Widget? _buildSelectAll() {
    if (!_config.isMultiple || !_config.showSelectAll) return null;
    final visible = _visible;
    if (visible == null || visible.isEmpty) return null;
    final selectedCount = visible.where(_isSelected).length;
    final bool? value = selectedCount == 0
        ? false
        : selectedCount == visible.length
        ? true
        : null;
    return CheckboxListTile(
      tristate: true,
      value: value,
      title: Text(_config.labels.selectAll),
      controlAffinity: ListTileControlAffinity.leading,
      onChanged: (_) => _toggleAll(visible, value != true),
    );
  }

  Widget _buildActions(BuildContext context) {
    final labels = _config.labels;
    final custom = _config.okButtonBuilder;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                labels.selectedCount(_selected.length),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ),
          if (custom != null)
            Flexible(child: custom(context, _confirm))
          else ...[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(labels.cancel),
            ),
            const SizedBox(width: 8),
            FilledButton(onPressed: _confirm, child: Text(labels.confirm)),
          ],
        ],
      ),
    );
  }

  BoxConstraints _constraints(Size screen) {
    if (_config.constraints != null) return _config.constraints!;
    if (widget.presentation == FindDropdownPresentation.bottomSheet) {
      return BoxConstraints(maxHeight: screen.height * 0.85);
    }
    return BoxConstraints(
      maxWidth: screen.width > 600 ? 480 : screen.width * 0.9,
      maxHeight: screen.height * 0.7,
    );
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final title = _config.title;
    final selectAll = _buildSelectAll();
    final body = ConstrainedBox(
      constraints: _constraints(screen),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
              child: Semantics(
                header: true,
                child: Text(
                  title,
                  style:
                      _config.titleStyle ??
                      Theme.of(context).textTheme.titleLarge,
                ),
              ),
            )
          else
            const SizedBox(height: 16),
          if (_config.showSearchBox) _buildSearchBox(),
          ?selectAll,
          Flexible(
            child: SizedBox(
              height: screen.height * 0.6,
              child: _buildList(context),
            ),
          ),
          if (_config.isMultiple)
            _buildActions(context)
          else
            const SizedBox(height: 8),
        ],
      ),
    );

    if (widget.presentation == FindDropdownPresentation.bottomSheet) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: body,
      );
    }
    return Dialog(
      backgroundColor: _config.backgroundColor,
      clipBehavior: Clip.antiAlias,
      child: body,
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Semantics(
          liveRegion: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(text, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
