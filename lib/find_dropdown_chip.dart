import 'package:flutter/material.dart';

import 'find_dropdown.dart';
import 'src/field_style.dart';

/// Construtor customizado do Chip para cada item selecionado.
typedef FindDropdownChipBuilderType<T> = Widget Function(
  BuildContext context,
  T item,
  VoidCallback? onDeleted,
);

/// Dropdown que exibe o(s) item(ns) selecionado(s) como [Chip] do Material.
///
/// Em modo single, exibe um único Chip. Em multiSelect, exibe múltiplos Chips
/// em um [Wrap], cada um com botão de remoção via [Chip.onDeleted].
///
/// Reutiliza [FindDropdown] internamente. Documentação do Chip:
/// https://api.flutter.dev/flutter/material/Chip-class.html
class FindDropdownChip<T> extends StatefulWidget {
  final String? label;
  final bool labelVisible;
  final bool showClearButton;
  final TextStyle? labelStyle;
  final List<T>? items;
  final T? selectedItem;
  final List<T>? multipleSelectedItems;
  final FindDropdownFindType<T>? onFind;
  final FindDropdownChangedType<T>? onChanged;
  final FindDropdownMultipleItemsChangedType<T>? onMultipleItemsChanged;
  final FindDropdownItemBuilderType<T>? dropdownItemBuilder;
  final FindDropdownValidationType<T>? validate;
  final FindDropdownValidationType<List<T>>? validateMultipleItems;
  final Color? backgroundColor;
  final WidgetBuilder? emptyBuilder;
  final WidgetBuilder? loadingBuilder;
  final ErrorBuilderType<dynamic>? errorBuilder;
  final bool? autofocus;
  final int? searchBoxMaxLines;
  final int? searchBoxMinLines;
  final ButtonBuilderType? okButtonBuilder;
  final bool showSearchBox;
  final InputDecoration? searchBoxDecoration;
  final TextStyle? titleStyle;
  final BoxConstraints? constraints;
  final FindDropdownThemeData? theme;
  final FindDropdownChipBuilderType<T>? chipBuilder;

  /// Tooltip e rótulo de acessibilidade do botão limpar.
  final String? clearButtonTooltip;

  /// Dica anunciada por leitores de tela ao focar o campo.
  final String? semanticHint;

  /// Texto exibido quando nada está selecionado.
  final String? hintText;

  /// Quando `false`, o campo fica desabilitado e os chips não podem ser
  /// removidos.
  final bool enabled;

  /// Quando validar automaticamente. Veja [FindDropdown.autovalidateMode].
  final AutovalidateMode autovalidateMode;

  /// Chamado por `Form.save()` (modo single).
  final FindDropdownChangedType<T>? onSaved;

  /// Chamado por `Form.save()` (modo multiSelect).
  final FindDropdownMultipleItemsChangedType<T>? onMultipleItemsSaved;

  /// Veja [FindDropdown.itemAsString].
  final FindDropdownItemAsString<T>? itemAsString;

  /// Veja [FindDropdown.compareFn].
  final FindDropdownCompareFn<T>? compareFn;

  /// Veja [FindDropdown.filterFn].
  final FindDropdownFilterFn<T>? filterFn;

  /// Veja [FindDropdown.searchDebounce].
  final Duration searchDebounce;

  /// Veja [FindDropdown.presentation].
  final FindDropdownPresentation presentation;

  /// Veja [FindDropdown.showSelectAll].
  final bool showSelectAll;

  /// Veja [FindDropdown.labels].
  final FindDropdownLabels labels;

  const FindDropdownChip({
    super.key,
    required FindDropdownChangedType<T?> onChanged,
    this.label,
    this.labelStyle,
    this.items,
    this.selectedItem,
    this.onFind,
    this.dropdownItemBuilder,
    this.showSearchBox = true,
    this.showClearButton = false,
    this.validate,
    this.searchBoxDecoration,
    this.backgroundColor,
    this.titleStyle,
    this.emptyBuilder,
    this.loadingBuilder,
    this.errorBuilder,
    this.constraints,
    this.autofocus,
    this.searchBoxMaxLines,
    this.searchBoxMinLines,
    this.okButtonBuilder,
    this.labelVisible = true,
    this.theme,
    this.chipBuilder,
    this.clearButtonTooltip,
    this.semanticHint,
    this.hintText,
    this.enabled = true,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    this.onSaved,
    this.itemAsString,
    this.compareFn,
    this.filterFn,
    this.searchDebounce = const Duration(milliseconds: 300),
    this.presentation = FindDropdownPresentation.dialog,
    this.labels = const FindDropdownLabels(),
    // ignore: prefer_initializing_formals
  }) : onChanged = onChanged,
       showSelectAll = false,
       onMultipleItemsSaved = null,
       validateMultipleItems = null,
       multipleSelectedItems = null,
       onMultipleItemsChanged = null;

  const FindDropdownChip.multiSelect({
    super.key,
    required FindDropdownMultipleItemsChangedType<T> onChanged,
    this.label,
    this.labelStyle,
    this.items,
    List<T>? selectedItems,
    this.onFind,
    this.dropdownItemBuilder,
    this.showSearchBox = true,
    this.showClearButton = false,
    FindDropdownValidationType<List<T>>? validate,
    this.searchBoxDecoration,
    this.backgroundColor,
    this.titleStyle,
    this.emptyBuilder,
    this.loadingBuilder,
    this.errorBuilder,
    this.constraints,
    this.autofocus,
    this.searchBoxMaxLines,
    this.searchBoxMinLines,
    this.okButtonBuilder,
    this.labelVisible = true,
    this.theme,
    this.chipBuilder,
    this.clearButtonTooltip,
    this.semanticHint,
    this.hintText,
    this.enabled = true,
    this.autovalidateMode = AutovalidateMode.onUserInteraction,
    FindDropdownMultipleItemsChangedType<T>? onSaved,
    this.showSelectAll = false,
    this.itemAsString,
    this.compareFn,
    this.filterFn,
    this.searchDebounce = const Duration(milliseconds: 300),
    this.presentation = FindDropdownPresentation.dialog,
    this.labels = const FindDropdownLabels(),
  }) : onChanged = null,
       onSaved = null,
       onMultipleItemsSaved = onSaved,
       validateMultipleItems = validate,
       multipleSelectedItems = selectedItems,
       onMultipleItemsChanged = onChanged,
       selectedItem = null,
       validate = null;

  @override
  FindDropdownChipState<T> createState() => FindDropdownChipState<T>();
}

/// Estado do [FindDropdownChip], expõe [clear] e [setSelectedItem].
class FindDropdownChipState<T> extends State<FindDropdownChip<T>> {
  final GlobalKey<FindDropdownState<T>> _dropdownKey =
      GlobalKey<FindDropdownState<T>>();

  /// Limpa a seleção (single: null, multiSelect: lista vazia).
  void clear() => _dropdownKey.currentState?.clear();

  /// Atualiza o item selecionado programaticamente.
  void setSelectedItem(dynamic item) =>
      _dropdownKey.currentState?.setSelectedItem(item);

  Widget _buildChip(
    BuildContext context,
    T item,
    VoidCallback? onDeleted,
    FindDropdownThemeData? themeData,
  ) {
    if (widget.chipBuilder != null) {
      return widget.chipBuilder!(context, item, onDeleted);
    }
    final labelStyle =
        themeData?.selectedItemStyle ??
        (themeData?.fontFamily != null
            ? TextStyle(fontFamily: themeData!.fontFamily)
            : null);
    return Chip(
      label: Text(
        widget.itemAsString?.call(item) ?? item.toString(),
        overflow: TextOverflow.ellipsis,
        style: labelStyle,
      ),
      onDeleted: onDeleted,
      deleteIconColor: themeData?.iconColor,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onMultipleItemsChanged != null) {
      return FindDropdown<T>.multiSelect(
        key: _dropdownKey,
        label: widget.label,
        labelStyle: widget.labelStyle,
        items: widget.items,
        selectedItems: widget.multipleSelectedItems,
        onChanged: widget.onMultipleItemsChanged!,
        dropdownItemBuilder: widget.dropdownItemBuilder,
        showSearchBox: widget.showSearchBox,
        showClearButton: widget.showClearButton,
        validate: widget.validateMultipleItems,
        searchBoxDecoration: widget.searchBoxDecoration,
        backgroundColor: widget.backgroundColor,
        titleStyle: widget.titleStyle,
        emptyBuilder: widget.emptyBuilder,
        loadingBuilder: widget.loadingBuilder,
        errorBuilder: widget.errorBuilder,
        constraints: widget.constraints,
        autofocus: widget.autofocus,
        searchBoxMaxLines: widget.searchBoxMaxLines,
        searchBoxMinLines: widget.searchBoxMinLines,
        okButtonBuilder: widget.okButtonBuilder,
        labelVisible: widget.labelVisible,
        theme: widget.theme,
        clearButtonTooltip: widget.clearButtonTooltip,
        semanticHint: widget.semanticHint,
        hintText: widget.hintText,
        enabled: widget.enabled,
        autovalidateMode: widget.autovalidateMode,
        onSaved: widget.onMultipleItemsSaved,
        showSelectAll: widget.showSelectAll,
        itemAsString: widget.itemAsString,
        compareFn: widget.compareFn,
        filterFn: widget.filterFn,
        searchDebounce: widget.searchDebounce,
        presentation: widget.presentation,
        labels: widget.labels,
        dropdownBuilder: (context, selectedItems) => _MultiChipContainer<T>(
          theme: widget.theme,
          items: selectedItems,
          dropdownKey: _dropdownKey,
          showClearButton: widget.showClearButton,
          hintText: widget.hintText,
          enabled: widget.enabled,
          hasError: _dropdownKey.currentState?.errorText != null,
          clearButtonTooltip:
              widget.clearButtonTooltip ?? widget.labels.clearSelection,
          compareFn: widget.compareFn,
          onMultipleItemsChanged: widget.onMultipleItemsChanged!,
          buildChip: _buildChip,
        ),
      );
    }
    return FindDropdown<T>(
      key: _dropdownKey,
      label: widget.label,
      labelStyle: widget.labelStyle,
      items: widget.items,
      selectedItem: widget.selectedItem,
      onChanged: widget.onChanged!,
      dropdownItemBuilder: widget.dropdownItemBuilder,
      showSearchBox: widget.showSearchBox,
      showClearButton: widget.showClearButton,
      validate: widget.validate,
      searchBoxDecoration: widget.searchBoxDecoration,
      backgroundColor: widget.backgroundColor,
      titleStyle: widget.titleStyle,
      emptyBuilder: widget.emptyBuilder,
      loadingBuilder: widget.loadingBuilder,
      errorBuilder: widget.errorBuilder,
      constraints: widget.constraints,
      autofocus: widget.autofocus,
      searchBoxMaxLines: widget.searchBoxMaxLines,
      searchBoxMinLines: widget.searchBoxMinLines,
      okButtonBuilder: widget.okButtonBuilder,
      labelVisible: widget.labelVisible,
      theme: widget.theme,
      clearButtonTooltip: widget.clearButtonTooltip,
      semanticHint: widget.semanticHint,
      hintText: widget.hintText,
      enabled: widget.enabled,
      autovalidateMode: widget.autovalidateMode,
      onSaved: widget.onSaved,
      itemAsString: widget.itemAsString,
      compareFn: widget.compareFn,
      filterFn: widget.filterFn,
      searchDebounce: widget.searchDebounce,
      presentation: widget.presentation,
      labels: widget.labels,
      dropdownBuilder: (context, selectedItem) => _SingleChipContainer<T>(
        theme: widget.theme,
        item: selectedItem,
        showClearButton: widget.showClearButton,
        hintText: widget.hintText,
        enabled: widget.enabled,
        hasError: _dropdownKey.currentState?.errorText != null,
        clearButtonTooltip:
            widget.clearButtonTooltip ?? widget.labels.clearSelection,
        onClear: () {
          _dropdownKey.currentState?.clear();
          widget.onChanged?.call(null);
        },
        buildChip: _buildChip,
      ),
    );
  }
}

class _SingleChipContainer<T> extends StatelessWidget {
  const _SingleChipContainer({
    this.theme,
    this.item,
    this.showClearButton = false,
    required this.clearButtonTooltip,
    this.hintText,
    this.enabled = true,
    this.hasError = false,
    this.onClear,
    required this.buildChip,
  });

  final FindDropdownThemeData? theme;
  final T? item;
  final bool showClearButton;
  final String clearButtonTooltip;
  final String? hintText;
  final bool enabled;
  final bool hasError;
  final VoidCallback? onClear;
  final Widget Function(
    BuildContext context,
    T item,
    VoidCallback? onDeleted,
    FindDropdownThemeData? themeData,
  )
  buildChip;

  @override
  Widget build(BuildContext context) {
    final style = FindDropdownFieldStyle.of(context, theme);

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 0, 4),
      constraints: const BoxConstraints(minHeight: kFindDropdownMinHeight),
      decoration: style.decoration(hasError: hasError, enabled: enabled),
      child: Row(
        children: <Widget>[
          Expanded(
            child: item != null
                ? buildChip(context, item as T, null, theme)
                : _Hint(text: hintText, style: style),
          ),
          if (enabled && showClearButton && item != null)
            FindDropdownClearButton(
              onPressed: onClear,
              color: style.iconColor,
              tooltip: clearButtonTooltip,
            )
          else
            _ArrowIcon(color: enabled ? style.iconColor : style.disabledColor),
        ],
      ),
    );
  }
}

class _MultiChipContainer<T> extends StatelessWidget {
  const _MultiChipContainer({
    this.theme,
    required this.items,
    required this.dropdownKey,
    this.showClearButton = false,
    required this.clearButtonTooltip,
    this.hintText,
    this.enabled = true,
    this.hasError = false,
    this.compareFn,
    required this.onMultipleItemsChanged,
    required this.buildChip,
  });

  final FindDropdownThemeData? theme;
  final List<T> items;
  final GlobalKey<FindDropdownState<T>> dropdownKey;
  final bool showClearButton;
  final String clearButtonTooltip;
  final String? hintText;
  final bool enabled;
  final bool hasError;
  final FindDropdownCompareFn<T>? compareFn;
  final FindDropdownMultipleItemsChangedType<T> onMultipleItemsChanged;
  final Widget Function(
    BuildContext context,
    T item,
    VoidCallback? onDeleted,
    FindDropdownThemeData? themeData,
  )
  buildChip;

  @override
  Widget build(BuildContext context) {
    final style = FindDropdownFieldStyle.of(context, theme);

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 0, 4),
      constraints: const BoxConstraints(minHeight: kFindDropdownMinHeight),
      decoration: style.decoration(hasError: hasError, enabled: enabled),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: items.isEmpty
                ? _Hint(text: hintText, style: style)
                : Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: items.map((item) {
                      return buildChip(
                        context,
                        item,
                        enabled
                            ? () {
                                final newList = items
                                    .where(
                                      (x) =>
                                          !(compareFn?.call(x, item) ??
                                              x == item),
                                    )
                                    .toList();
                                dropdownKey.currentState?.setSelectedItem(
                                  newList,
                                );
                                onMultipleItemsChanged(newList);
                              }
                            : null,
                        theme,
                      );
                    }).toList(),
                  ),
          ),
          if (enabled && showClearButton && items.isNotEmpty)
            FindDropdownClearButton(
              onPressed: () {
                dropdownKey.currentState?.setSelectedItem(<T>[]);
                onMultipleItemsChanged(<T>[]);
              },
              color: style.iconColor,
              tooltip: clearButtonTooltip,
            )
          else
            _ArrowIcon(color: enabled ? style.iconColor : style.disabledColor),
        ],
      ),
    );
  }
}

class _ArrowIcon extends StatelessWidget {
  const _ArrowIcon({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Icon(Icons.arrow_drop_down, size: 24, color: color),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.text, required this.style});

  final String? text;
  final FindDropdownFieldStyle style;

  @override
  Widget build(BuildContext context) {
    final text = this.text;
    if (text == null) return const SizedBox.shrink();
    return ExcludeSemantics(
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style.hintStyle,
      ),
    );
  }
}
