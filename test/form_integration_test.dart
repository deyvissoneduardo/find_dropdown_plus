import 'package:find_dropdown_plus/find_dropdown.dart';
import 'package:flutter/material.dart';

import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) {
  return MaterialApp(
    home: Scaffold(
      body: Padding(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}

void main() {
  group('Integração com Form', () {
    testWidgets('Form.validate() exibe erro sem interação prévia', (
      tester,
    ) async {
      final formKey = GlobalKey<FormState>();
      await tester.pumpWidget(
        _app(
          Form(
            key: formKey,
            child: FindDropdown<String>(
              items: const ['Brasil'],
              onChanged: (_) {},
              validate: (v) => v == null ? 'Obrigatório' : null,
            ),
          ),
        ),
      );
      expect(find.text('Obrigatório'), findsNothing);

      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Obrigatório'), findsOneWidget);
    });

    testWidgets('Form.validate() retorna true com valor válido', (
      tester,
    ) async {
      final formKey = GlobalKey<FormState>();
      await tester.pumpWidget(
        _app(
          Form(
            key: formKey,
            child: FindDropdown<String>.multiSelect(
              items: const ['Brasil'],
              selectedItems: const ['Brasil'],
              onChanged: (_) {},
              validate: (v) => (v ?? []).isEmpty ? 'Obrigatório' : null,
            ),
          ),
        ),
      );
      expect(formKey.currentState!.validate(), isTrue);
    });

    testWidgets('Form.save() chama onSaved com o valor atual', (tester) async {
      final formKey = GlobalKey<FormState>();
      final key = GlobalKey<FindDropdownState<String>>();
      String? saved;
      List<String>? savedMulti;
      await tester.pumpWidget(
        _app(
          Form(
            key: formKey,
            child: Column(
              children: [
                FindDropdown<String>(
                  key: key,
                  items: const ['Brasil', 'EUA'],
                  onChanged: (_) {},
                  onSaved: (v) => saved = v,
                ),
                FindDropdown<String>.multiSelect(
                  items: const ['Brasil', 'EUA'],
                  selectedItems: const ['EUA'],
                  onChanged: (_) {},
                  onSaved: (v) => savedMulti = v,
                ),
              ],
            ),
          ),
        ),
      );
      key.currentState!.setSelectedItem('Brasil');
      await tester.pump();

      formKey.currentState!.save();
      expect(saved, 'Brasil');
      expect(savedMulti, ['EUA']);
    });

    testWidgets('Form.reset() volta ao valor inicial', (tester) async {
      final formKey = GlobalKey<FormState>();
      final key = GlobalKey<FindDropdownState<String>>();
      await tester.pumpWidget(
        _app(
          Form(
            key: formKey,
            child: FindDropdown<String>(
              key: key,
              items: const ['Brasil', 'EUA'],
              selectedItem: 'Brasil',
              onChanged: (_) {},
            ),
          ),
        ),
      );
      key.currentState!.setSelectedItem('EUA');
      await tester.pump();
      expect(find.text('EUA'), findsOneWidget);

      formKey.currentState!.reset();
      await tester.pump();
      expect(find.text('Brasil'), findsOneWidget);
    });

    testWidgets('autovalidateMode.disabled não valida ao alterar', (
      tester,
    ) async {
      final key = GlobalKey<FindDropdownState<String>>();
      await tester.pumpWidget(
        _app(
          FindDropdown<String>(
            key: key,
            items: const ['Brasil'],
            selectedItem: 'Brasil',
            autovalidateMode: AutovalidateMode.disabled,
            onChanged: (_) {},
            validate: (v) => v == null ? 'Obrigatório' : null,
          ),
        ),
      );
      key.currentState!.clear();
      await tester.pump();
      expect(find.text('Obrigatório'), findsNothing);

      expect(key.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Obrigatório'), findsOneWidget);
      expect(key.currentState!.errorText, 'Obrigatório');
    });
  });

  group('hintText', () {
    testWidgets('exibe hint quando vazio e some ao selecionar', (tester) async {
      final key = GlobalKey<FindDropdownState<String>>();
      await tester.pumpWidget(
        _app(
          FindDropdown<String>(
            key: key,
            items: const ['Brasil'],
            hintText: 'Selecione um país',
            onChanged: (_) {},
          ),
        ),
      );
      expect(find.text('Selecione um país'), findsOneWidget);

      key.currentState!.setSelectedItem('Brasil');
      await tester.pump();
      expect(find.text('Selecione um país'), findsNothing);
      expect(find.text('Brasil'), findsOneWidget);
    });

    testWidgets('FindDropdownChip exibe hint quando vazio', (tester) async {
      await tester.pumpWidget(
        _app(
          FindDropdownChip<String>.multiSelect(
            items: const ['Dart'],
            hintText: 'Escolha as tags',
            onChanged: (_) {},
          ),
        ),
      );
      expect(find.text('Escolha as tags'), findsOneWidget);
    });
  });

  group('enabled', () {
    testWidgets('desabilitado não abre o diálogo nem mostra limpar', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          FindDropdown<String>(
            label: 'País',
            items: const ['Brasil', 'EUA'],
            selectedItem: 'Brasil',
            showClearButton: true,
            enabled: false,
            onChanged: (_) {},
          ),
        ),
      );
      expect(find.byIcon(Icons.clear), findsNothing);

      await tester.tap(find.text('Brasil'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsNothing);

      final node = tester.getSemantics(find.bySemanticsLabel('País'));
      expect(node.flagsCollection.isEnabled, Tristate.isFalse);
      handle.dispose();
    });

    testWidgets('chips desabilitados não podem ser removidos', (tester) async {
      await tester.pumpWidget(
        _app(
          FindDropdownChip<String>.multiSelect(
            items: const ['Dart'],
            selectedItems: const ['Dart'],
            enabled: false,
            onChanged: (_) {},
          ),
        ),
      );
      final chip = tester.widget<Chip>(find.byType(Chip));
      expect(chip.onDeleted, isNull);
    });
  });
}
