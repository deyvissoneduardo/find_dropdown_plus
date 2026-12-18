import 'package:flutter/material.dart';

import 'find_dropdown_bloc.dart';
import 'find_dropdown_theme.dart';

@Deprecated(
  'Não é mais usado pelo FindDropdown, que agora exibe o erro do FormField. '
  'Será removido na próxima versão major.',
)
class ValidationMessageWidget extends StatelessWidget {
  const ValidationMessageWidget({super.key, required this.bloc, this.theme});

  // ignore: deprecated_member_use_from_same_package
  final FindDropdownBloc<dynamic> bloc;
  final FindDropdownThemeData? theme;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<String?>(
      stream: bloc.validateMessageOut,
      builder: (context, snapshot) {
        final message = snapshot.data;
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
      },
    );
  }
}
