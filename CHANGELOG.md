# [2.0.0] - 2026.12.18
## Quebras de compatibilidade
- Requer Flutter 3.50+ e Dart 3.14+
- Dependência `select_dialog` removida e substituída por diálogo próprio; `ErrorBuilderType` e `ButtonBuilderType` agora são exportados por este pacote
- `searchHint` (deprecated) removido
- `FindDropdownBloc`, `ValidationMessageWidget` e a pasta interna `rxdart` removidos
- Validação segue `autovalidateMode` (padrão `onUserInteraction`): valor inicial inválido não exibe erro até interação ou `validate()`
- Diálogo do multiSelect agora tem Cancelar/Confirmar e contador de selecionados

## Novidades
- Integração com `Form` (`FormField`): `Form.validate()`, `Form.save()`, `Form.reset()`, `onSaved` e `autovalidateMode`
- `hintText`, `enabled`, `itemAsString`, `compareFn`, `filterFn`, `searchDebounce`, `presentation` (diálogo ou bottom sheet), `showSelectAll` e `labels`
- Busca local ignora maiúsculas e acentos
- Respostas antigas do `onFind` são descartadas quando uma busca mais nova termina antes
- O `label` passa a aparecer como título do diálogo (antes era ignorado)
- `FindDropdownState` expõe `validate()` e `errorText`

## Acessibilidade
- Campo anunciado como botão com rótulo e valor, focável e acionável por teclado
- Botão limpar com tooltip e área de toque de 48dp; altura mínima de 48dp
- Cores padrão do `ColorScheme` (modo escuro) e erro anunciado como live region
- Novos parâmetros `clearButtonTooltip` e `semanticHint`

## Correções
- Mudanças em `selectedItem`/`selectedItems` vindas do pai agora são refletidas
- Botão limpar no multiSelect: só aparece com itens e notifica o callback correto

# [1.0.2] - 2026.02.19
## FindDropdownChip — exibição em Chip
- Novo widget `FindDropdownChip` que exibe item(ns) selecionado(s) como Chip do Material
- Suporte a single e multiSelect; no multiSelect cada chip tem botão de remoção
- Parâmetro `chipBuilder` para customizar o Chip
- `FindDropdownChipState` com `clear()` e `setSelectedItem()`
- Integração com `FindDropdownThemeData`

## FindDropdownThemeData para personalização de tema
- Nova classe `FindDropdownThemeData` para customizar cores e estilos
- Propriedades: `dropdownBackgroundColor`, `dropdownBorderColor`, `iconColor`, `selectedItemStyle`, `validationErrorColor`, `validationMessageStyle`, `fontFamily`
- Parâmetro `theme` opcional em `FindDropdown` e `FindDropdown.multiSelect`
- Retrocompatível: todas as propriedades são opcionais
## Migração para Flutter 3.41.x e Dart 3.x
- `pubspec.yaml`: constraint de SDK atualizado de `>=2.12.0 <3.0.0` para `>=3.0.0 <4.0.0`
- `select_dialog` atualizado de `^2.0.1` para `^2.0.2`
- Adicionado `flutter_lints` e `analysis_options.yaml` com strict-casts, strict-inference, strict-raw-types
- Typedefs migrados para a sintaxe moderna (`typedef Foo = ...`)
- `ArgumentError.checkNotNull` (depreciado) removido de `forwarding_stream.dart`
- `void dispose() async` corrigido para `Future<void> dispose()` no `FindDropdownBloc`
- `RaisedButton` substituído por `ElevatedButton` no exemplo
- `FloatingActionButton(mini: true)` substituído por `FloatingActionButton.small()` no exemplo
- `print()` substituído por `log()` de `dart:developer` no exemplo
- Criados testes unitários e de widget em `test/`

# [1.0.1] - 2021.06.26
## Added clear selected items function
## Closed issues
#38

# [1.0.0] - 2021.03.09
## Migrated to NullSafety [[more]](https://events.flutter.dev/?gclid=Cj0KCQiAs5eCBhCBARIsAEhk4r75svPADe_vO0swK7h6UH92TloC8E_SZQJu_bLO78VqPo1nsS-RrngaAnhoEALw_wcB&gclsrc=aw.ds)
Following the Flutter 2.0, this package has been migrated to Null Safety
## Removed rxdart dependency.
Now, the content from rxdart is migrated to local, on the folder rxdart. 
This prevents incompatibilities between the version of rxdart in the project and the package.
## Deprecated searchHint field.
Use 'hintText' property from searchBoxDecoration

# [0.2.3] - 2021.02.12
## Added searchHint property to change the hintText 


# [0.2.2] - 2020.09.27
## Updated select_dialog to 1.2.1
## Added multiple select items support
## Clear or update selection programmatically feature released

# [0.2.1] - 2020.09.06
## rxdart 0.24.x version bump
## Updated select_dialog to 1.2.0
## License updated (MIT)
## Added properties
 - labelVisible - _To show the label in field_
 - searchBoxMaxLines
 - searchBoxMinLines

# [0.2.0] - 2020.04.20
## Added `autofocus` property
## Added web size adaptation
![image](https://user-images.githubusercontent.com/16373553/80187452-0b7dfd80-85e6-11ea-9a8a-f9ff4c1092d9.png)

## Added callbacks
 - emptyBuilder
 - loadingBuilder
 - errorBuilder

## Added `constraints` property
![image](https://user-images.githubusercontent.com/16373553/80188549-b9d67280-85e7-11ea-8eb5-7de2b2e3dec5.png)

![image](https://user-images.githubusercontent.com/16373553/80188871-2cdfe900-85e8-11ea-9b7f-92cbada4af5b.png)

## Added in-code documentation
![image](https://user-images.githubusercontent.com/16373553/80191733-834f2680-85ec-11ea-8fef-b540c88d8d6c.png)

# [0.1.7+1] - 2019.10.02
 * Updated bottom distance


# [0.1.7] - 2019.10.02
 * Updated clear button


# [0.1.6] - 2019.09.27

* Added show or hide searchbox capability
* Added clear feature
* Added searchBoxDecoration property

# [0.1.5+1] - 2019.09.26

* Updated README.md

# [0.1.5] - 2019.09.25

* Added parameter "validate"

# [0.1.4+1] - 2019.09.25

* Formatted file find_dropdown.dart

# [0.1.4] - 2019.09.25

* Updated README.md

# [0.1.3] - 2019.09.25

* Updated README.md

# [0.1.2] - 2019.09.25

* Updated git repository reference

# [0.1.1] - 2019.09.25

* Updated min. sdk version

# [0.1.0] - 2019.09.25

* First publication
