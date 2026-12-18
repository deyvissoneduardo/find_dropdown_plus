import 'package:find_dropdown_plus/find_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {ThemeData? theme, double textScale = 1}) {
  return MaterialApp(
    theme: theme,
    home: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: Scaffold(
        body: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}

void main() {
  group('Acessibilidade', () {
    testWidgets('campo é anunciado como botão com rótulo e valor', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          FindDropdown<String>(
            label: 'País',
            items: const ['Brasil', 'EUA'],
            selectedItem: 'Brasil',
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pump();

      expect(
        find.bySemanticsLabel('País'),
        findsOneWidget,
        reason: 'o rótulo visível não deve ser duplicado na semântica',
      );
      final node = tester.getSemantics(find.bySemanticsLabel('País'));
      expect(node.flagsCollection.isButton, isTrue);
      expect(node.value, 'Brasil');
      handle.dispose();
    });

    testWidgets('campo tem altura mínima de 48dp', (tester) async {
      await tester.pumpWidget(
        _app(FindDropdown<String>(items: const ['Brasil'], onChanged: (_) {})),
      );
      await tester.pump();
      final size = tester.getSize(find.byType(InkWell).first);
      expect(size.height, greaterThanOrEqualTo(48));
    });

    testWidgets('botão limpar tem tooltip e área de toque de 48dp', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          FindDropdown<String>(
            items: const ['Brasil'],
            selectedItem: 'Brasil',
            showClearButton: true,
            clearButtonTooltip: 'Remover país',
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pump();
      expect(find.byTooltip('Remover país'), findsOneWidget);
      final size = tester.getSize(find.byType(IconButton));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    });

    testWidgets('abre o diálogo pelo teclado (Tab + Enter)', (tester) async {
      await tester.pumpWidget(
        _app(
          FindDropdown<String>(
            label: 'País',
            items: const ['Brasil', 'EUA'],
            showSearchBox: false,
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsOneWidget);
      expect(find.text('EUA'), findsOneWidget);
    });

    testWidgets('mensagem de erro é uma live region', (tester) async {
      final handle = tester.ensureSemantics();
      final key = GlobalKey<FindDropdownState<String>>();
      await tester.pumpWidget(
        _app(
          FindDropdown<String>(
            key: key,
            items: const ['Brasil'],
            onChanged: (_) {},
            validate: (v) => v == null ? 'Obrigatório' : null,
          ),
        ),
      );
      key.currentState!.setSelectedItem(null);
      await tester.pump();
      await tester.pump();

      final node = tester.getSemantics(find.text('Obrigatório'));
      expect(node.flagsCollection.isLiveRegion, isTrue);
      handle.dispose();
    });

    testWidgets('usa cores do ColorScheme no modo escuro', (tester) async {
      final theme = ThemeData(brightness: Brightness.dark);
      await tester.pumpWidget(
        _app(
          FindDropdown<String>(items: const ['Brasil'], onChanged: (_) {}),
          theme: theme,
        ),
      );
      await tester.pump();
      final container = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(InkWell),
              matching: find.byType(Container),
            )
            .first,
      );
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, theme.colorScheme.surface);
    });

    testWidgets('não estoura layout com fonte do sistema ampliada', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          FindDropdown<String>(
            label: 'País',
            items: const ['Brasil'],
            selectedItem: 'Brasil',
            showClearButton: true,
            onChanged: (_) {},
          ),
          textScale: 2.5,
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}
