import 'package:find_dropdown_plus/find_dropdown.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FindDropdown (single)', () {
    testWidgets('renderiza label corretamente', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FindDropdown<String>(
              label: 'País',
              items: const ['Brasil', 'EUA'],
              onChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('País'), findsOneWidget);
    });

    testWidgets('exibe item selecionado inicial', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FindDropdown<String>(
              label: 'País',
              items: const ['Brasil', 'EUA'],
              selectedItem: 'Brasil',
              onChanged: (_) {},
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump();
      expect(find.text('Brasil'), findsOneWidget);
    });

    testWidgets('não exibe label quando labelVisible é false', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FindDropdown<String>(
              label: 'País',
              labelVisible: false,
              items: const ['Brasil', 'EUA'],
              onChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('País'), findsNothing);
    });

    testWidgets('exibe mensagem de validação quando valor é nulo', (
      tester,
    ) async {
      final key = GlobalKey<FindDropdownState<String>>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FindDropdown<String>(
              key: key,
              label: 'País',
              items: const ['Brasil', 'EUA'],
              onChanged: (_) {},
              validate: (v) => v == null ? 'Obrigatório' : null,
            ),
          ),
        ),
      );

      // Dispara a validação emitindo null manualmente
      key.currentState?.setSelectedItem(null);
      await tester.pump();
      await tester.pump();

      expect(find.text('Obrigatório'), findsOneWidget);
    });

    testWidgets('setSelectedItem atualiza valor via GlobalKey', (tester) async {
      final key = GlobalKey<FindDropdownState<String>>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FindDropdown<String>(
              key: key,
              label: 'País',
              items: const ['Brasil', 'EUA'],
              onChanged: (_) {},
            ),
          ),
        ),
      );

      key.currentState?.setSelectedItem('EUA');
      await tester.pump();
      await tester.pump();

      expect(find.text('EUA'), findsOneWidget);
    });

    testWidgets('clear() limpa o valor selecionado', (tester) async {
      final key = GlobalKey<FindDropdownState<String>>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FindDropdown<String>(
              key: key,
              label: 'País',
              items: const ['Brasil', 'EUA'],
              selectedItem: 'Brasil',
              onChanged: (_) {},
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump();

      key.currentState?.clear();
      await tester.pump();
      await tester.pump();

      // Após limpar, o campo exibe texto vazio
      final texts = tester.widgetList<Text>(
        find.descendant(
          of: find.byType(FindDropdown<String>),
          matching: find.byType(Text),
        ),
      );
      expect(
        texts
            .where(
              (t) => t.data == 'Brasil' && t.overflow == TextOverflow.ellipsis,
            )
            .isEmpty,
        isTrue,
      );
    });
  });

  group('FindDropdown (sincronização e botão limpar)', () {
    testWidgets('atualiza quando selectedItem muda no pai', (tester) async {
      final hostKey = GlobalKey<_HostState>();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: _Host(
              key: hostKey,
              builder: (context, value, _) => FindDropdown<String>(
                items: const ['Brasil', 'EUA'],
                selectedItem: value,
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.text('Brasil'), findsOneWidget);

      hostKey.currentState!.update('EUA', const []);
      await tester.pump();
      await tester.pump();
      expect(find.text('EUA'), findsOneWidget);
      expect(find.text('Brasil'), findsNothing);
    });

    testWidgets('atualiza quando selectedItems muda no pai (multi)', (
      tester,
    ) async {
      final hostKey = GlobalKey<_HostState>();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: _Host(
              key: hostKey,
              builder: (context, _, values) => FindDropdown<String>.multiSelect(
                items: const ['Brasil', 'EUA'],
                selectedItems: values,
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      hostKey.currentState!.update(null, const ['Brasil', 'EUA']);
      await tester.pump();
      await tester.pump();
      expect(find.text('Brasil, EUA'), findsOneWidget);
    });

    testWidgets('multi: botão limpar some com lista vazia', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FindDropdown<String>.multiSelect(
              items: const ['Brasil', 'EUA'],
              showClearButton: true,
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byIcon(Icons.clear), findsNothing);
      expect(find.byIcon(Icons.arrow_drop_down), findsOneWidget);
    });

    testWidgets('multi: botão limpar notifica onChanged com lista vazia', (
      tester,
    ) async {
      List<String>? received;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FindDropdown<String>.multiSelect(
              items: const ['Brasil', 'EUA'],
              selectedItems: const ['Brasil'],
              showClearButton: true,
              onChanged: (v) => received = v,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.byIcon(Icons.clear));
      await tester.pump();
      await tester.pump();
      expect(received, isEmpty);
      expect(find.text('Brasil'), findsNothing);
    });

    testWidgets('single: botão limpar notifica onChanged com null', (
      tester,
    ) async {
      var called = false;
      String? received = 'x';
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FindDropdown<String>(
              items: const ['Brasil', 'EUA'],
              selectedItem: 'Brasil',
              showClearButton: true,
              onChanged: (v) {
                called = true;
                received = v;
              },
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.byIcon(Icons.clear));
      await tester.pump();
      expect(called, isTrue);
      expect(received, isNull);
    });
  });

  group('FindDropdown (multiSelect)', () {
    testWidgets('renderiza label corretamente', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FindDropdown<String>.multiSelect(
              label: 'Países',
              items: const ['Brasil', 'EUA', 'Canadá'],
              onChanged: (_) {},
            ),
          ),
        ),
      );

      expect(find.text('Países'), findsOneWidget);
    });

    testWidgets('exibe itens selecionados iniciais separados por vírgula', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FindDropdown<String>.multiSelect(
              label: 'Países',
              items: const ['Brasil', 'EUA', 'Canadá'],
              selectedItems: const ['Brasil', 'Canadá'],
              onChanged: (_) {},
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump();
      expect(find.text('Brasil, Canadá'), findsOneWidget);
    });

    testWidgets('clear() exibe campo vazio', (tester) async {
      final key = GlobalKey<FindDropdownState<String>>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: FindDropdown<String>.multiSelect(
              key: key,
              label: 'Países',
              items: const ['Brasil', 'EUA'],
              selectedItems: const ['Brasil'],
              onChanged: (_) {},
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump();

      key.currentState?.clear();
      await tester.pump();
      await tester.pump();

      // Após limpar, o campo não exibe "Brasil" como item selecionado
      expect(find.text('Brasil, '), findsNothing);
      expect(find.text('Brasil'), findsNothing);
    });
  });
}

class _Host extends StatefulWidget {
  const _Host({super.key, required this.builder});

  final Widget Function(
    BuildContext context,
    String? value,
    List<String> values,
  )
  builder;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  String? value = 'Brasil';
  List<String> values = const ['Brasil'];

  void update(String? v, List<String> vs) => setState(() {
    value = v;
    values = vs;
  });

  @override
  Widget build(BuildContext context) => widget.builder(context, value, values);
}
