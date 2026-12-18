import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'find_dropdown_theme.dart';
import 'src/field_style.dart';
import 'src/find_dropdown_dialog.dart';

export 'find_dropdown_chip.dart';
export 'find_dropdown_theme.dart';
export 'src/find_dropdown_dialog.dart'
    show
        ButtonBuilderType,
        ErrorBuilderType,
        FindDropdownCompareFn,
        FindDropdownFilterFn,
        FindDropdownItemAsString,
        FindDropdownLabels,
        FindDropdownPresentation;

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

/// Campo de seleção com busca, para um item ([FindDropdown.new]) ou vários
/// ([FindDropdown.multiSelect]).
///
/// Integra-se a um [Form]: participa de `Form.validate()`, `Form.save()` e
/// `Form.reset()`.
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
  /// Padrão: [FindDropdownLabels.clearSelection].
  final String? clearButtonTooltip;

  /// Dica anunciada por leitores de tela ao focar o campo
  /// (ex.: `'Toque duas vezes para escolher'`).
  final String? semanticHint;

  /// Texto exibido no campo quando nada está selecionado
  /// (ex.: `'Selecione um país'`).
  final String? hintText;

  /// Quando `false`, o campo não abre o diálogo, oculta o botão limpar e é
  /// exibido com aparência desabilitada.
  final bool enabled;

  /// Quando validar automaticamente. Padrão:
  /// [AutovalidateMode.onUserInteraction] (valida após o usuário alterar o
  /// valor). Use [AutovalidateMode.disabled] para validar só via
  /// `Form.validate()`.
  final AutovalidateMode autovalidateMode;

  /// Chamado por `Form.save()` com o valor atual (modo single).
  final FindDropdownChangedType<T>? onSaved;

  /// Chamado por `Form.save()` com os itens atuais (modo multiSelect).
  final FindDropdownMultipleItemsChangedType<T>? onMultipleItemsSaved;

  /// Converte o item em texto para exibição no campo, na lista e na busca.
  /// Padrão: `item.toString()`.
  final FindDropdownItemAsString<T>? itemAsString;

  /// Define quando dois itens são o mesmo valor. Use quando os objetos não
  /// sobrescrevem `==` (ex.: `(a, b) => a.id == b.id`). Padrão: `==`.
  final FindDropdownCompareFn<T>? compareFn;

  /// Filtro customizado da busca local. Padrão: contém o texto digitado,
  /// ignorando maiúsculas e acentos.
  final FindDropdownFilterFn<T>? filterFn;

  /// Espera após a última tecla antes de chamar [onFind].
  /// Padrão: 300ms.
  final Duration searchDebounce;

  /// Exibe a lista como diálogo (padrão) ou bottom sheet.
  final FindDropdownPresentation presentation;

  /// Exibe a opção "Selecionar todos" no modo multiSelect.
  final bool showSelectAll;

  /// Textos do componente (busca, vazio, erro, botões...).
  final FindDropdownLabels labels;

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
  }) : dropdownMultipleItemsBuilder = dropdownBuilder,
       multipleSelectedItems = selectedItems,
       onMultipleItemsChanged = onChanged,
       validateMultipleItems = validate,
       onMultipleItemsSaved = onSaved,
       onSaved = null,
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
       validateMultipleItems = null,
       dropdownMultipleItemsBuilder = null,
       multipleSelectedItems = null,
       onMultipleItemsChanged = null,
       onMultipleItemsSaved = null;

  @override
  FindDropdownState<T> createState() => FindDropdownState<T>();
}

class FindDropdownState<T> extends State<FindDropdown<T>> {
  final _fieldKey = GlobalKey<FormFieldState<Object?>>();
  bool _focused = false;

  bool get isMultipleItems => widget.onMultipleItemsChanged != null;

  Object? get _initialValue => isMultipleItems
      ? List<T>.of(widget.multipleSelectedItems ?? <T>[])
      : widget.selectedItem;

  /// Mensagem de erro de validação atual, ou `null` se válido.
  String? get errorText => _fieldKey.currentState?.errorText;

  /// Valida o campo e retorna `true` se estiver válido.
  bool validate() => _fieldKey.currentState?.validate() ?? true;

  void setSelectedItem(dynamic item) {
    if (isMultipleItems) assert(item is List<T>);
    if (!isMultipleItems) assert(item == null || item is T);
    _fieldKey.currentState?.didChange(
      isMultipleItems ? List<T>.of(item as List<T>) : item,
    );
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
  void didUpdateWidget(covariant FindDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    final changed = isMultipleItems
        ? !listEquals(
            oldWidget.multipleSelectedItems,
            widget.multipleSelectedItems,
          )
        : oldWidget.selectedItem != widget.selectedItem;
    if (changed) {
      // Atualiza após o frame atual: didChange agenda um rebuild do FormField.
      final value = _initialValue;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fieldKey.currentState?.didChange(value);
      });
    }
  }

  String? _validator(Object? value) {
    if (isMultipleItems) {
      return widget.validateMultipleItems?.call(value as List<T>?);
    }
    return widget.validate?.call(value as T?);
  }

  void _onSaved(Object? value) {
    if (isMultipleItems) {
      widget.onMultipleItemsSaved?.call((value as List<T>?) ?? <T>[]);
    } else {
      widget.onSaved?.call(value as T?);
    }
  }

  String _asString(T item) =>
      widget.itemAsString?.call(item) ?? item.toString();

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
      return (base ?? Theme.of(context).textTheme.titleLarge)?.copyWith(
        fontFamily: fontFamily,
      );
    }
    return base;
  }

  Future<void> _openDialog(FormFieldState<Object?> field) async {
    final value = field.value;
    final result = await showFindDropdownDialog<T>(
      context,
      presentation: widget.presentation,
      config: FindDropdownDialogConfig<T>(
        isMultiple: isMultipleItems,
        items: widget.items,
        onFind: widget.onFind,
        selectedValue: isMultipleItems ? null : value as T?,
        selectedValues: isMultipleItems ? value as List<T>? ?? <T>[] : <T>[],
        itemAsString: _asString,
        compareFn: widget.compareFn,
        filterFn: widget.filterFn,
        title: widget.label,
        titleStyle: _effectiveTitleStyle(context),
        itemBuilder: widget.dropdownItemBuilder,
        showSearchBox: widget.showSearchBox,
        searchBoxDecoration: widget.searchBoxDecoration,
        searchBoxMinLines: widget.searchBoxMinLines ?? 1,
        searchBoxMaxLines: widget.searchBoxMaxLines ?? 1,
        autofocus: widget.autofocus ?? false,
        backgroundColor: widget.backgroundColor,
        constraints: widget.constraints,
        emptyBuilder: widget.emptyBuilder,
        loadingBuilder: widget.loadingBuilder,
        errorBuilder: widget.errorBuilder,
        okButtonBuilder: widget.okButtonBuilder,
        showSelectAll: widget.showSelectAll,
        searchDebounce: widget.searchDebounce,
        labels: widget.labels,
      ),
    );
    if (result == null || !mounted) return;
    if (isMultipleItems) {
      field.didChange(result.values);
      widget.onMultipleItemsChanged?.call(result.values);
    } else {
      field.didChange(result.value);
      widget.onChanged?.call(result.value);
    }
  }

  Widget _buildDefaultField(
    BuildContext context, {
    required String? title,
    required bool hasValue,
    required bool hasError,
  }) {
    final style = FindDropdownFieldStyle.of(context, widget.theme);
    final enabled = widget.enabled;
    final showClearButton = enabled && hasValue && widget.showClearButton;
    final iconColor = enabled ? style.iconColor : style.disabledColor;
    final showHint = !hasValue && widget.hintText != null;
    final textStyle = !enabled
        ? style.selectedItemStyle.copyWith(color: style.disabledColor)
        : showHint
        ? style.hintStyle
        : style.selectedItemStyle;
    return Container(
      padding: const EdgeInsets.only(left: 15),
      constraints: const BoxConstraints(minHeight: kFindDropdownMinHeight),
      decoration: style.decoration(
        focused: _focused && enabled,
        hasError: hasError,
        enabled: enabled,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              // O valor já é anunciado via Semantics.value do campo.
              child: ExcludeSemantics(
                child: Text(
                  showHint ? widget.hintText! : (title ?? ''),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: textStyle,
                ),
              ),
            ),
          ),
          if (showClearButton)
            FindDropdownClearButton(
              onPressed: _clearByUser,
              color: iconColor,
              tooltip:
                  widget.clearButtonTooltip ?? widget.labels.clearSelection,
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Icon(Icons.arrow_drop_down, size: 24, color: iconColor),
            ),
        ],
      ),
    );
  }

  Widget _buildField(FormFieldState<Object?> field) {
    final context = field.context;
    List<T>? multipleSelectedValues;
    T? selectedValue;
    if (isMultipleItems) {
      multipleSelectedValues = (field.value as List<T>?) ?? <T>[];
    } else {
      selectedValue = field.value as T?;
    }
    final title = isMultipleItems
        ? multipleSelectedValues!.map(_asString).join(', ')
        : (selectedValue == null ? null : _asString(selectedValue));
    final hasValue = isMultipleItems
        ? multipleSelectedValues!.isNotEmpty
        : selectedValue != null;

    final child =
        widget.dropdownBuilder?.call(context, selectedValue) ??
        widget.dropdownMultipleItemsBuilder?.call(
          context,
          multipleSelectedValues ?? <T>[],
        ) ??
        _buildDefaultField(
          context,
          title: title,
          hasValue: hasValue,
          hasError: field.hasError,
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          button: true,
          enabled: widget.enabled,
          label: widget.label,
          value: hasValue ? title : null,
          hint: widget.semanticHint ?? (hasValue ? null : widget.hintText),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(4.0),
              onFocusChange: (focused) => setState(() => _focused = focused),
              onTap: widget.enabled ? () => _openDialog(field) : null,
              child: child,
            ),
          ),
        ),
        if (widget.validate != null || widget.validateMultipleItems != null)
          _ErrorMessage(message: field.errorText, theme: widget.theme),
      ],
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
        FormField<Object?>(
          key: _fieldKey,
          initialValue: _initialValue,
          enabled: widget.enabled,
          autovalidateMode: widget.autovalidateMode,
          validator: _validator,
          onSaved: _onSaved,
          builder: _buildField,
        ),
      ],
    );
  }
}

class _ErrorMessage extends StatelessWidget {
  const _ErrorMessage({required this.message, this.theme});

  final String? message;
  final FindDropdownThemeData? theme;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    final hasError = message != null && message.isNotEmpty;
    final themeData = Theme.of(context);
    final errorColor =
        theme?.validationErrorColor ?? themeData.colorScheme.error;
    final textStyle =
        theme?.validationMessageStyle ??
        (themeData.textTheme.bodySmall ?? const TextStyle()).copyWith(
          color: errorColor,
          fontFamily: theme?.fontFamily,
        );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 15),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        // liveRegion faz o leitor de tela anunciar o erro assim que ele
        // aparece, sem que o usuário precise navegar até a mensagem.
        child: hasError
            ? Semantics(
                liveRegion: true,
                container: true,
                child: Text(message, style: textStyle),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}
