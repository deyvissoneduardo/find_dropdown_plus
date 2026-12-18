import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:select_dialog/select_dialog.dart';

import 'find_dropdown_bloc.dart';
import 'find_dropdown_theme.dart';
import 'src/field_style.dart';
import 'validation_message_widget.dart';

export 'find_dropdown_chip.dart';
export 'find_dropdown_theme.dart';

typedef FindDropdownFindType<T> = Future<List<T>> Function(String text);
typedef FindDropdownChangedType<T> = void Function(T? selectedItem);
typedef FindDropdownMultipleItemsChangedType<T> = void Function(
  List<T> selectedItem,
);
typedef FindDropdownValidationType<T> = String? Function(T? selectedText);
typedef FindDropdownBuilderType<T> = Widget Function(
  BuildContext context,
  T? selectedItem,
);
typedef FindDropdownMultipleItemsBuilderType<T> = Widget Function(
  BuildContext context,
  List<T> selectedItem,
);
typedef FindDropdownItemBuilderType<T> = Widget Function(
  BuildContext context,
  T item,
  bool isSelected,
);

class FindDropdown<T> extends StatefulWidget {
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
  final FindDropdownBuilderType<T>? dropdownBuilder;
  final FindDropdownMultipleItemsBuilderType<T>? dropdownMultipleItemsBuilder;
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

  @Deprecated("Use 'hintText' property from searchBoxDecoration")
  final String? searchHint;

  ///![image](https://user-images.githubusercontent.com/16373553/80187339-db365f00-85e5-11ea-81ad-df17d7e7034e.png)
  final bool showSearchBox;

  ///![image](https://user-images.githubusercontent.com/16373553/80187339-db365f00-85e5-11ea-81ad-df17d7e7034e.png)
  final InputDecoration? searchBoxDecoration;

  ///![image](https://user-images.githubusercontent.com/16373553/80187103-72e77d80-85e5-11ea-9349-e4dc8ec323bc.png)
  final TextStyle? titleStyle;

  ///|**Max width**: 90% of screen width|**Max height**: 70% of screen height|
  ///|---|---|
  ///|![image](https://user-images.githubusercontent.com/16373553/80189438-0a020480-85e9-11ea-8e63-3fabfa42c1c7.png)|![image](https://user-images.githubusercontent.com/16373553/80190562-e2ac3700-85ea-11ea-82ef-3383ae32ab02.png)|
  final BoxConstraints? constraints;

  /// Tema para customização de cores e estilos. Quando não informado, usa os
  /// valores padrão.
  final FindDropdownThemeData? theme;

  /// Tooltip e rótulo de acessibilidade do botão limpar.
  /// Padrão: `'Limpar seleção'`.
  final String? clearButtonTooltip;

  /// Dica anunciada por leitores de tela ao focar o campo
  /// (ex.: `'Toque duas vezes para escolher'`).
  final String? semanticHint;

  const FindDropdown.multiSelect({
    super.key,
    required FindDropdownMultipleItemsChangedType<T> onChanged,
    this.label,
    this.labelStyle,
    this.items,
    List<T>? selectedItems,
    this.onFind,
    FindDropdownMultipleItemsBuilderType<T>? dropdownBuilder,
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
    this.clearButtonTooltip,
    this.semanticHint,
    @Deprecated("Use 'hintText' property from searchBoxDecoration")
    this.searchHint,
  }) : dropdownMultipleItemsBuilder = dropdownBuilder,
       multipleSelectedItems = selectedItems,
       onMultipleItemsChanged = onChanged,
       validateMultipleItems = validate,
       validate = null,
       dropdownBuilder = null,
       selectedItem = null,
       onChanged = null;

  const FindDropdown({
    super.key,
    required FindDropdownChangedType<T?> onChanged,
    this.label,
    this.labelStyle,
    this.items,
    this.selectedItem,
    this.onFind,
    this.dropdownBuilder,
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
    this.clearButtonTooltip,
    this.semanticHint,
    @Deprecated("Use 'hintText' property from searchBoxDecoration")
    this.searchHint,
    // ignore: prefer_initializing_formals
  }) : onChanged = onChanged,
       validateMultipleItems = null,
       dropdownMultipleItemsBuilder = null,
       multipleSelectedItems = null,
       onMultipleItemsChanged = null;

  @override
  FindDropdownState<T> createState() => FindDropdownState<T>();
}

class FindDropdownState<T> extends State<FindDropdown<T>> {
  // ignore: strict_raw_type
  late FindDropdownBloc<dynamic> _bloc;

  bool get isMultipleItems => widget.onMultipleItemsChanged != null;

  void setSelectedItem(dynamic item) {
    if (isMultipleItems) assert(item is List<T>);
    if (!isMultipleItems) assert(item == null || item is T);
    _bloc.selected$.add(item);
  }

  void clear() {
    final newValue = isMultipleItems ? <T>[] : null;
    setSelectedItem(newValue);
  }

  /// Limpa a seleção a partir da interação do usuário (botão limpar) e
  /// notifica o callback correspondente ao modo (single ou multiSelect).
  void _clearByUser() {
    clear();
    if (isMultipleItems) {
      widget.onMultipleItemsChanged?.call(<T>[]);
    } else {
      widget.onChanged?.call(null);
    }
  }

  @override
  void initState() {
    super.initState();
    if (isMultipleItems) {
      _bloc = FindDropdownBloc<List<T>>(
        seedValue: widget.multipleSelectedItems ?? [],
        validate: widget.validateMultipleItems,
      );
    } else {
      _bloc = FindDropdownBloc<T>(
        seedValue: widget.selectedItem,
        validate: widget.validate,
      );
    }
  }

  @override
  void didUpdateWidget(covariant FindDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (isMultipleItems) {
      if (!listEquals(
        oldWidget.multipleSelectedItems,
        widget.multipleSelectedItems,
      )) {
        _bloc.selected$.add(List<T>.of(widget.multipleSelectedItems ?? <T>[]));
      }
    } else if (oldWidget.selectedItem != widget.selectedItem) {
      _bloc.selected$.add(widget.selectedItem);
    }
  }

  @override
  void dispose() {
    _bloc.dispose().ignore();
    super.dispose();
  }

  InputDecoration? get _effectiveSearchBoxDecoration {
    if (widget.searchBoxDecoration != null) return widget.searchBoxDecoration;
    if (widget.searchHint != null) {
      return InputDecoration(hintText: widget.searchHint);
    }
    return null;
  }

  TextStyle? _effectiveLabelStyle(BuildContext context) {
    final base = widget.labelStyle ?? Theme.of(context).textTheme.titleMedium;
    final fontFamily = widget.theme?.fontFamily;
    if (fontFamily != null && base != null) {
      return base.copyWith(fontFamily: fontFamily);
    }
    return base;
  }

  TextStyle? _effectiveTitleStyle(BuildContext context) {
    final base = widget.titleStyle;
    final fontFamily = widget.theme?.fontFamily;
    if (fontFamily != null) {
      return (base ?? Theme.of(context).textTheme.titleMedium)?.copyWith(
        fontFamily: fontFamily,
      );
    }
    return base;
  }

  bool _focused = false;

  void _openDialog({
    required T? selectedValue,
    required List<T>? multipleSelectedValues,
  }) {
    SelectDialog.showModal<T>(
      context,
      items: widget.items,
      label: widget.label,
      onFind: widget.onFind,
      multipleSelectedValues: multipleSelectedValues,
      okButtonBuilder: widget.okButtonBuilder,
      showSearchBox: widget.showSearchBox,
      itemBuilder: widget.dropdownItemBuilder,
      selectedValue: selectedValue,
      searchBoxDecoration: _effectiveSearchBoxDecoration,
      backgroundColor: widget.backgroundColor,
      // ignore: deprecated_member_use
      titleStyle: _effectiveTitleStyle(context),
      autofocus: widget.autofocus ?? false,
      constraints: widget.constraints,
      emptyBuilder: widget.emptyBuilder,
      errorBuilder: widget.errorBuilder,
      loadingBuilder: widget.loadingBuilder,
      searchBoxMaxLines: widget.searchBoxMaxLines ?? 1,
      searchBoxMinLines: widget.searchBoxMinLines ?? 1,
      onMultipleItemsChange: isMultipleItems
          ? (items) {
              final copy = List<T>.of(items);
              _bloc.selected$.add(copy);
              widget.onMultipleItemsChanged?.call(copy);
            }
          : null,
      onChange: isMultipleItems
          ? null
          : (item) {
              _bloc.selected$.add(item);
              widget.onChanged?.call(item);
            },
    );
  }

  Widget _buildDefaultField(
    BuildContext context, {
    required String? title,
    required bool hasValue,
  }) {
    final style = FindDropdownFieldStyle.of(context, widget.theme);
    final showClearButton = hasValue && widget.showClearButton;
    return Container(
      padding: const EdgeInsets.only(left: 15),
      constraints: const BoxConstraints(minHeight: kFindDropdownMinHeight),
      decoration: style.decoration(focused: _focused),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              // O valor já é anunciado via Semantics.value do campo.
              child: ExcludeSemantics(
                child: Text(
                  title ?? '',
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: style.selectedItemStyle,
                ),
              ),
            ),
          ),
          if (showClearButton)
            FindDropdownClearButton(
              onPressed: _clearByUser,
              color: style.iconColor,
              tooltip: widget.clearButtonTooltip,
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Icon(
                Icons.arrow_drop_down,
                size: 24,
                color: style.iconColor,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // O rótulo é anunciado junto com o campo (Semantics abaixo), por
        // isso o texto visível é excluído da árvore semântica.
        if (widget.label != null && widget.labelVisible)
          ExcludeSemantics(
            child: Text(widget.label!, style: _effectiveLabelStyle(context)),
          ),
        if (widget.label != null) const SizedBox(height: 5),
        StreamBuilder<dynamic>(
          stream: _bloc.selected$,
          builder: (context, snapshot) {
            List<T>? multipleSelectedValues;
            T? selectedValue;
            if (isMultipleItems) {
              multipleSelectedValues = (snapshot.data ?? <T>[]) as List<T>;
            } else {
              selectedValue = snapshot.data as T?;
            }
            final title = isMultipleItems
                ? multipleSelectedValues!.join(', ')
                : selectedValue?.toString();
            final hasValue = isMultipleItems
                ? multipleSelectedValues!.isNotEmpty
                : selectedValue != null;

            final child =
                widget.dropdownBuilder?.call(context, selectedValue) ??
                widget.dropdownMultipleItemsBuilder?.call(
                  context,
                  multipleSelectedValues ?? <T>[],
                ) ??
                _buildDefaultField(context, title: title, hasValue: hasValue);

            return Semantics(
              button: true,
              label: widget.label,
              value: title,
              hint: widget.semanticHint,
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  borderRadius: BorderRadius.circular(4.0),
                  onFocusChange: (focused) =>
                      setState(() => _focused = focused),
                  onTap: () => _openDialog(
                    selectedValue: selectedValue,
                    multipleSelectedValues: multipleSelectedValues,
                  ),
                  child: child,
                ),
              ),
            );
          },
        ),
        if (widget.validate != null || widget.validateMultipleItems != null)
          ValidationMessageWidget(bloc: _bloc, theme: widget.theme),
      ],
    );
  }
}
