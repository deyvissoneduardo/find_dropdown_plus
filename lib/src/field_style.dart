import 'package:flutter/material.dart';

import '../find_dropdown_theme.dart';

/// Altura mínima do campo, alinhada à área de toque mínima recomendada
/// (48x48 dp) pelas diretrizes de acessibilidade do Material.
const double kFindDropdownMinHeight = 48;

/// Cores e estilos efetivos do campo, combinando [FindDropdownThemeData]
/// com o [ColorScheme] do app (compatível com modo claro e escuro).
@immutable
class FindDropdownFieldStyle {
  const FindDropdownFieldStyle._({
    required this.backgroundColor,
    required this.borderColor,
    required this.focusedBorderColor,
    required this.errorColor,
    required this.iconColor,
    required this.disabledColor,
    required this.selectedItemStyle,
    required this.hintStyle,
  });

  factory FindDropdownFieldStyle.of(
    BuildContext context,
    FindDropdownThemeData? theme,
  ) {
    final themeData = Theme.of(context);
    final scheme = themeData.colorScheme;
    final fontFamily = theme?.fontFamily;
    final baseText = themeData.textTheme.bodyLarge ?? const TextStyle();
    return FindDropdownFieldStyle._(
      backgroundColor: theme?.dropdownBackgroundColor ?? scheme.surface,
      borderColor: theme?.dropdownBorderColor ?? scheme.outline,
      focusedBorderColor: scheme.primary,
      errorColor: theme?.validationErrorColor ?? scheme.error,
      iconColor: theme?.iconColor ?? scheme.onSurfaceVariant,
      disabledColor: scheme.onSurface.withValues(alpha: 0.38),
      selectedItemStyle: baseText
          .copyWith(color: scheme.onSurface, fontFamily: fontFamily)
          .merge(theme?.selectedItemStyle),
      hintStyle: baseText.copyWith(
        color: scheme.onSurfaceVariant,
        fontFamily: fontFamily,
      ),
    );
  }

  final Color backgroundColor;
  final Color borderColor;
  final Color focusedBorderColor;
  final Color errorColor;
  final Color iconColor;
  final Color disabledColor;
  final TextStyle selectedItemStyle;
  final TextStyle hintStyle;

  BoxDecoration decoration({
    bool focused = false,
    bool hasError = false,
    bool enabled = true,
  }) {
    final color = !enabled
        ? disabledColor.withValues(alpha: 0.12)
        : hasError
        ? errorColor
        : focused
        ? focusedBorderColor
        : borderColor;
    return BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(4.0),
      border: Border.all(width: focused ? 2 : 1, color: color),
    );
  }
}

/// Botão de limpar acessível: área de toque de 48x48, tooltip e rótulo
/// semântico para leitores de tela.
class FindDropdownClearButton extends StatelessWidget {
  const FindDropdownClearButton({
    super.key,
    required this.onPressed,
    required this.color,
    this.tooltip,
  });

  final VoidCallback? onPressed;
  final Color color;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip ?? 'Limpar seleção',
      icon: const Icon(Icons.clear),
      iconSize: 22,
      color: color,
      constraints: const BoxConstraints(
        minWidth: kFindDropdownMinHeight,
        minHeight: kFindDropdownMinHeight,
      ),
      padding: EdgeInsets.zero,
    );
  }
}
