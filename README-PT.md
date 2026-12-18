[![Buy Me A Coffee](https://img.shields.io/badge/Donate-Buy%20Me%20A%20Coffee-yellow.svg)](https://www.buymeacoffee.com/deivao)

# FindDropdown package - [[view english](https://github.com/deyvissoneduardo/find_dropdown_plus/blob/master/README.md)]

Simples e robusto FindDropdown com recurso de busca entre os itens, possibilitando utilizar uma lista de itens offline ou uma URL para filtragem, com fácil customização.

![](https://github.com/davidsdearaujo/find_dropdown/blob/master/screenshots/Screenshot_4.png?raw=true)

<img src="https://github.com/davidsdearaujo/find_dropdown/blob/master/screenshots/GIF_Simple.gif?raw=true" width="49.5%" /> <img src="https://github.com/davidsdearaujo/find_dropdown/blob/master/screenshots/GIF_Custom_Layout.gif?raw=true" width="49.5%" />

## Versões
**Flutter 3.50+ / Dart 3.14+**: 2.0.0 ou superior

**Flutter 3.41.x / Dart 3.x**: 1.0.2

**Null Safety (Dart 2.x)**: 1.0.0 – 1.0.1

**Sem Null Safety**: 0.2.3 ou inferior

**RxDart 0.23.x ou inferior**: 0.1.7+1

## pubspec.yaml
```yaml
find_dropdown_plus: ^2.0.0
```

> Requer Dart `^3.14.0` e Flutter `>=3.50.0`.
>
> Vindo da 1.x? Veja [Migração para a 2.0](#migração-da-1x-para-a-20).

## Import
```dart
import 'package:find_dropdown_plus/find_dropdown.dart';
```

## Implementação simples
```dart
FindDropdown<String>(
  items: const ["Brasil", "Itália", "Estados Unidos", "Canadá"],
  label: "País",
  onChanged: (String? item) => log('$item'),
  selectedItem: "Brasil",
);
```

## Múltiplos itens selecionáveis
```dart
FindDropdown<String>.multiSelect(
  items: const ["Brasil", "Itália", "Estados Unidos", "Canadá"],
  label: "País",
  onChanged: (List<String> items) => log('$items'),
  selectedItems: const ["Brasil"],
);
```

## FindDropdownChip (exibição em Chip)

`FindDropdownChip` exibe o(s) item(ns) selecionado(s) como widgets [Chip](https://api.flutter.dev/flutter/material/Chip-class.html) do Material Design. No modo multiSelect, cada chip tem botão de remoção.

```dart
// Seleção única
FindDropdownChip<String>(
  items: const ["Brasil", "Itália", "Estados Unidos", "Canadá"],
  label: "País",
  selectedItem: "Brasil",
  onChanged: (String? item) => log('$item'),
);

// Múltipla seleção (cada chip tem onDeleted)
FindDropdownChip<String>.multiSelect(
  items: const ["Flutter", "Dart", "Widget", "Material"],
  label: "Tags",
  selectedItems: const ["Flutter", "Dart"],
  showClearButton: true,
  onChanged: (List<String> items) => log('$items'),
);
```

Use `chipBuilder` para customizar cada chip. Use `FindDropdownChipState` e `GlobalKey` para `clear()` e `setSelectedItem()`.

## Validação
```dart
FindDropdown<String>(
  items: const ["Brasil", "Itália", "Estados Unidos", "Canadá"],
  label: "País",
  onChanged: (String? item) => log('$item'),
  selectedItem: "Brasil",
  validate: (String? item) {
    if (item == null) return "Campo obrigatório";
    if (item == "Brasil") return "Item inválido";
    return null; // null significa sem erro
  },
);
```

### Uso dentro de um `Form`
O `FindDropdown` é um `FormField`: participa de `Form.validate()`, `Form.save()` e `Form.reset()`.

```dart
final formKey = GlobalKey<FormState>();

Form(
  key: formKey,
  child: FindDropdown<String>(
    items: const ["Brasil", "Itália"],
    label: "País",
    hintText: "Selecione um país",
    onChanged: (item) {},
    validate: (item) => item == null ? "Campo obrigatório" : null,
    onSaved: (item) => log('salvo: $item'),
    // Padrão: onUserInteraction. Use disabled para validar só ao enviar.
    autovalidateMode: AutovalidateMode.onUserInteraction,
  ),
);

if (formKey.currentState!.validate()) formKey.currentState!.save();
```

## Implementação com endpoint (utilizando o [package Dio](https://pub.dev/packages/dio))
```dart
FindDropdown<UserModel>(
  label: "Nome",
  onFind: (String filter) async {
    final response = await Dio().get<List<dynamic>>(
      "http://5d85ccfb1e61af001471bf60.mockapi.io/user",
      queryParameters: {"filter": filter},
    );
    return UserModel.fromJsonList(response.data ?? []);
  },
  onChanged: (UserModel? data) => log('$data'),
);
```

## Limpar os itens selecionados
```dart
final countriesKey = GlobalKey<FindDropdownState<String>>();

Column(
  children: [
    FindDropdown<String>(
      key: countriesKey,
      items: const ["Brasil", "Itália", "Estados Unidos", "Canadá"],
      label: "País",
      selectedItem: "Brasil",
      showSearchBox: false,
      onChanged: (selectedItem) => log("country: $selectedItem"),
    ),
    ElevatedButton(
      onPressed: () => countriesKey.currentState?.clear(),
      child: const Text('Limpar Países'),
    ),
  ],
)
``` 

## Alterar os itens selecionados
```dart
final countriesKey = GlobalKey<FindDropdownState<String>>();

Column(
  children: [
    FindDropdown<UserModel>(
      label: "Nome",
      onFind: (String filter) => getData(filter),
      searchBoxDecoration: const InputDecoration(
        hintText: "Search",
        border: OutlineInputBorder(),
      ),
      onChanged: (UserModel? data) {
        log('$data');
        countriesKey.currentState?.setSelectedItem("Brasil");
      },
    ),
    FindDropdown<String>(
      key: countriesKey,
      items: const ["Brasil", "Itália", "Estados Unidos", "Canadá"],
      label: "País",
      selectedItem: "Brasil",
      showSearchBox: false,
      onChanged: (selectedItem) => log("country: $selectedItem"),
    ),
  ],
)
``` 


### [MAIS EXEMPLOS](https://github.com/davidsdearaujo/find_dropdown/tree/master/example)

## Personalização de tema
É possível customizar cores e tipografia com `FindDropdownThemeData`:

```dart
FindDropdown<String>(
  items: const ["Brasil", "Itália", "Estados Unidos", "Canadá"],
  label: "País",
  onChanged: (item) => log('$item'),
  selectedItem: "Brasil",
  theme: FindDropdownThemeData(
    dropdownBackgroundColor: Colors.grey.shade100,
    dropdownBorderColor: Colors.blue,
    iconColor: Colors.blueGrey,
    validationErrorColor: Colors.orange,
    fontFamily: 'Roboto',
    selectedItemStyle: TextStyle(fontSize: 16, color: Colors.black87),
  ),
);
```

Propriedades: `dropdownBackgroundColor`, `dropdownBorderColor`, `iconColor`, `selectedItemStyle`, `validationErrorColor`, `validationMessageStyle`, `fontFamily`. Todas são opcionais; quando omitidas, os valores padrão são usados.

## Customização de layout
É possível customizar o layout do FindDropdown e de seus itens. [EXEMPLO](https://github.com/davidsdearaujo/find_dropdown/tree/master/example#custom-layout-endpoint-example)

Para **customizar o FindDropdown**, temos a propriedade `dropdownBuilder`, que recebe uma função com os parâmetros:
- `BuildContext context`: Contexto do item atual;
- `T item`: Item atual, onde **T** é o tipo passado no construtor do FindDropdown.

Para **customizar os itens**, temos a propriedade `dropdownItemBuilder`, que recebe uma função com os parâmetros:
- `BuildContext context`: Contexto do item atual;
- `T item`: Item atual, onde **T** é o tipo passado no construtor do FindDropdown.
- `bool isSelected`: Boolean que informa se o item atual está selecionado.

## Objetos como itens
Use `itemAsString` para escolher o texto exibido (campo, lista e busca) e `compareFn` para dizer quando dois objetos são o mesmo valor. Assim o seu modelo não precisa sobrescrever `toString`, `==` nem `hashCode`.

```dart
FindDropdown<UserModel>(
  label: "Nome",
  onFind: getData,
  itemAsString: (user) => user.name,
  compareFn: (a, b) => a.id == b.id,
  onChanged: (user) {},
);
```

## Busca, apresentação e textos
| Propriedade | Padrão | Descrição |
|---|---|---|
| `hintText` | – | Texto exibido no campo quando nada está selecionado |
| `enabled` | `true` | Desabilita o campo |
| `filterFn` | contém, ignorando maiúsculas e acentos | Filtro local customizado `(item, query) => bool` |
| `searchDebounce` | `300ms` | Espera após a última tecla antes de chamar `onFind` |
| `presentation` | `FindDropdownPresentation.dialog` | Ou `bottomSheet`, mais confortável no celular |
| `showSelectAll` | `false` | Opção "Selecionar todos" (somente multiSelect) |
| `labels` | textos em português | `FindDropdownLabels` com dica da busca, estados vazio/erro, botões e contador de selecionados |
| `clearButtonTooltip` / `semanticHint` | – | Textos de acessibilidade |

```dart
FindDropdown<String>.multiSelect(
  items: const ["Flutter", "Dart"],
  showSelectAll: true,
  presentation: FindDropdownPresentation.bottomSheet,
  labels: FindDropdownLabels(
    searchHint: 'Pesquisar',
    selectedCount: (n) => '$n escolhidos',
  ),
  onChanged: (items) {},
);
```

## Acessibilidade
- O campo é anunciado por leitores de tela como botão com rótulo e valor, recebe foco pelo teclado e abre com Enter/Espaço.
- Botão limpar com tooltip e área de toque de 48dp; altura mínima do campo de 48dp (sem cortes com fonte do sistema ampliada).
- Cores padrão vêm do `ColorScheme` do app (funciona no modo escuro).
- Erros de validação são anunciados assim que aparecem (live region).

## Migração da 1.x para a 2.0
- Requer Flutter 3.50+ / Dart 3.14+.
- A dependência `select_dialog` foi substituída por um diálogo próprio. `ErrorBuilderType` e `ButtonBuilderType` agora são exportados por este pacote.
- O `searchHint` (deprecated) foi removido: use `searchBoxDecoration: InputDecoration(hintText: ...)` ou `labels: FindDropdownLabels(searchHint: ...)`.
- `FindDropdownBloc`, `ValidationMessageWidget` e a pasta interna `rxdart` foram removidos.
- A validação segue o `autovalidateMode` (padrão `onUserInteraction`): um valor **inicial** inválido não mostra erro até o usuário interagir ou `validate()` ser chamado. Use `AutovalidateMode.always` para o comportamento antigo.
- No multiSelect, o diálogo agora tem botões Cancelar/Confirmar e contador de selecionados. O `okButtonBuilder` continua substituindo o botão de confirmar.
- Textos padrão em português; use `labels` para traduzir.
