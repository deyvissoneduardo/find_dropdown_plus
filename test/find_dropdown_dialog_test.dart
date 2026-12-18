import 'dart:async';

import 'package:find_dropdown_plus/find_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) {
  return MaterialApp(
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}

class _User {
  _User(this.id, this.name);

  final int id;
  final String name;
}

Future<void> _open(WidgetTester tester) async {
  await tester.tap(find.byType(InkWell).first);
  await tester.pumpAndSettle();
}

void main() {
  group('Diálogo (single)', () {
    testWidgets('exibe o label como título do diálogo', (tester) async {
      await tester.pumpWidget(
        _app(
          FindDropdown<String>(
            label: 'País',
            items: const ['Brasil'],
            onChanged: (_) {},
          ),
        ),
      );
      await _open(tester);
      expect(
        find.descendant(of: find.byType(Dialog), matching: find.text('País')),
        findsOneWidget,
      );
    });

    testWidgets('selecionar item fecha, atualiza o campo e chama onChanged', (
      tester,
    ) async {
      String? received;
      await tester.pumpWidget(
        _app(
          FindDropdown<String>(
            items: const ['Brasil', 'EUA'],
            onChanged: (v) => received = v,
          ),
        ),
      );
      await _open(tester);
      await tester.tap(find.text('EUA'));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsNothing);
      expect(received, 'EUA');
      expect(find.text('EUA'), findsOneWidget);
    });

    testWidgets('fechar sem escolher não altera o valor', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        _app(
          FindDropdown<String>(
            items: const ['Brasil', 'EUA'],
            selectedItem: 'Brasil',
            onChanged: (_) => calls++,
          ),
        ),
      );
      await _open(tester);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();

      expect(calls, 0);
      expect(find.text('Brasil'), findsOneWidget);
    });

    testWidgets('busca local ignora maiúsculas e acentos', (tester) async {
      await tester.pumpWidget(
        _app(
          FindDropdown<String>(
            items: const ['Brasil', 'Canadá', 'Itália'],
            onChanged: (_) {},
          ),
        ),
      );
      await _open(tester);
      await tester.enterText(find.byType(TextField), 'CANADA');
      await tester.pump();

      expect(find.text('Canadá'), findsOneWidget);
      expect(find.text('Brasil'), findsNothing);
      expect(find.text('Itália'), findsNothing);
    });

    testWidgets('exibe estado vazio quando a busca não encontra nada', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          FindDropdown<String>(
            items: const ['Brasil'],
            onChanged: (_) {},
            labels: const FindDropdownLabels(empty: 'Nada aqui'),
          ),
        ),
      );
      await _open(tester);
      await tester.enterText(find.byType(TextField), 'xyz');
      await tester.pump();
      expect(find.text('Nada aqui'), findsOneWidget);
    });

    testWidgets('filterFn customiza a busca local', (tester) async {
      await tester.pumpWidget(
        _app(
          FindDropdown<String>(
            items: const ['Brasil', 'Bolívia', 'Argentina'],
            filterFn: (item, query) => item.startsWith(query),
            onChanged: (_) {},
          ),
        ),
      );
      await _open(tester);
      await tester.enterText(find.byType(TextField), 'B');
      await tester.pump();
      expect(find.text('Brasil'), findsOneWidget);
      expect(find.text('Bolívia'), findsOneWidget);
      expect(find.text('Argentina'), findsNothing);
    });

    testWidgets('itemAsString é usado no campo e na lista', (tester) async {
      await tester.pumpWidget(
        _app(
          FindDropdown<_User>(
            items: [_User(1, 'Ana'), _User(2, 'Bia')],
            selectedItem: _User(1, 'Ana'),
            itemAsString: (u) => u.name,
            onChanged: (_) {},
          ),
        ),
      );
      expect(find.text('Ana'), findsOneWidget);
      await _open(tester);
      expect(find.text('Bia'), findsOneWidget);
    });

    testWidgets('compareFn marca como selecionado objeto sem ==', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          FindDropdown<_User>(
            items: [_User(1, 'Ana'), _User(2, 'Bia')],
            // Instância diferente, mesmo id.
            selectedItem: _User(2, 'Bia'),
            itemAsString: (u) => u.name,
            compareFn: (a, b) => a.id == b.id,
            onChanged: (_) {},
          ),
        ),
      );
      await _open(tester);
      final tile = tester.widget<ListTile>(
        find.ancestor(
          of: find.text('Bia').last,
          matching: find.byType(ListTile),
        ),
      );
      expect(tile.selected, isTrue);
    });

    testWidgets('presentation.bottomSheet abre um bottom sheet', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          FindDropdown<String>(
            items: const ['Brasil'],
            presentation: FindDropdownPresentation.bottomSheet,
            onChanged: (_) {},
          ),
        ),
      );
      await _open(tester);
      expect(find.byType(BottomSheet), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
    });
  });

  group('Diálogo (multiSelect)', () {
    testWidgets('confirmar aplica a seleção e chama onChanged', (tester) async {
      List<String>? received;
      await tester.pumpWidget(
        _app(
          FindDropdown<String>.multiSelect(
            items: const ['Brasil', 'EUA', 'Canadá'],
            selectedItems: const ['Brasil'],
            onChanged: (v) => received = v,
          ),
        ),
      );
      await _open(tester);
      expect(find.text('1 selecionado'), findsOneWidget);

      await tester.tap(find.text('Canadá'));
      await tester.pump();
      expect(find.text('2 selecionados'), findsOneWidget);

      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();
      expect(received, ['Brasil', 'Canadá']);
      expect(find.text('Brasil, Canadá'), findsOneWidget);
    });

    testWidgets('cancelar descarta as alterações', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        _app(
          FindDropdown<String>.multiSelect(
            items: const ['Brasil', 'EUA'],
            selectedItems: const ['Brasil'],
            onChanged: (_) => calls++,
          ),
        ),
      );
      await _open(tester);
      await tester.tap(find.text('EUA'));
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(calls, 0);
      expect(find.text('Brasil'), findsOneWidget);
    });

    testWidgets('selecionar todos marca e desmarca os itens visíveis', (
      tester,
    ) async {
      List<String>? received;
      await tester.pumpWidget(
        _app(
          FindDropdown<String>.multiSelect(
            items: const ['Brasil', 'EUA', 'Canadá'],
            showSelectAll: true,
            onChanged: (v) => received = v,
          ),
        ),
      );
      await _open(tester);
      await tester.tap(find.text('Selecionar todos'));
      await tester.pump();
      expect(find.text('3 selecionados'), findsOneWidget);

      await tester.tap(find.text('Selecionar todos'));
      await tester.pump();
      expect(find.text('0 selecionados'), findsOneWidget);

      await tester.tap(find.text('Selecionar todos'));
      await tester.tap(find.text('Confirmar'));
      await tester.pumpAndSettle();
      expect(received, ['Brasil', 'EUA', 'Canadá']);
    });

    testWidgets('okButtonBuilder customiza o botão de confirmação', (
      tester,
    ) async {
      List<String>? received;
      await tester.pumpWidget(
        _app(
          FindDropdown<String>.multiSelect(
            items: const ['Brasil'],
            onChanged: (v) => received = v,
            okButtonBuilder: (context, onPressed) =>
                TextButton(onPressed: onPressed, child: const Text('Pronto')),
          ),
        ),
      );
      await _open(tester);
      await tester.tap(find.text('Brasil'));
      await tester.tap(find.text('Pronto'));
      await tester.pumpAndSettle();
      expect(received, ['Brasil']);
    });
  });

  group('Diálogo (onFind)', () {
    testWidgets('aplica debounce e busca só após parar de digitar', (
      tester,
    ) async {
      final queries = <String>[];
      await tester.pumpWidget(
        _app(
          FindDropdown<String>(
            onFind: (q) async {
              queries.add(q);
              return ['Resultado $q'];
            },
            searchDebounce: const Duration(milliseconds: 300),
            onChanged: (_) {},
          ),
        ),
      );
      await _open(tester);
      expect(queries, ['']);

      await tester.enterText(find.byType(TextField), 'a');
      await tester.pump(const Duration(milliseconds: 100));
      await tester.enterText(find.byType(TextField), 'ab');
      await tester.pump(const Duration(milliseconds: 100));
      expect(queries, ['']);

      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(queries, ['', 'ab']);
      expect(find.text('Resultado ab'), findsOneWidget);
    });

    testWidgets('descarta resposta antiga que chega depois da nova', (
      tester,
    ) async {
      final slow = Completer<List<String>>();
      await tester.pumpWidget(
        _app(
          FindDropdown<String>(
            onFind: (q) {
              if (q == 'lento') return slow.future;
              return Future.value(['Item $q']);
            },
            searchDebounce: Duration.zero,
            onChanged: (_) {},
          ),
        ),
      );
      await _open(tester);

      await tester.enterText(find.byType(TextField), 'lento');
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'rapido');
      await tester.pump();
      await tester.pump();
      expect(find.text('Item rapido'), findsOneWidget);

      slow.complete(['Antigo']);
      await tester.pump();
      expect(find.text('Antigo'), findsNothing);
      expect(find.text('Item rapido'), findsOneWidget);
    });

    testWidgets('exibe erro quando onFind falha', (tester) async {
      await tester.pumpWidget(
        _app(
          FindDropdown<String>(
            onFind: (_) => Future.error(Exception('falhou')),
            onChanged: (_) {},
          ),
        ),
      );
      await _open(tester);
      expect(find.text('Não foi possível carregar os itens'), findsOneWidget);
    });

    testWidgets('errorBuilder customiza o erro', (tester) async {
      await tester.pumpWidget(
        _app(
          FindDropdown<String>(
            onFind: (_) => Future.error(Exception('falhou')),
            errorBuilder: (context, e) => const Text('Erro custom'),
            onChanged: (_) {},
          ),
        ),
      );
      await _open(tester);
      expect(find.text('Erro custom'), findsOneWidget);
    });
  });

  group('FindDropdownChip', () {
    testWidgets('usa itemAsString no rótulo e compareFn ao remover', (
      tester,
    ) async {
      List<_User>? received;
      await tester.pumpWidget(
        _app(
          FindDropdownChip<_User>.multiSelect(
            items: [_User(1, 'Ana'), _User(2, 'Bia')],
            selectedItems: [_User(1, 'Ana'), _User(2, 'Bia')],
            itemAsString: (u) => u.name,
            compareFn: (a, b) => a.id == b.id,
            onChanged: (v) => received = v,
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Ana'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.widgetWithText(Chip, 'Ana'),
          matching: find.byIcon(Icons.cancel),
        ),
      );
      await tester.pump();
      expect(received!.map((u) => u.name), ['Bia']);
    });
  });
}
