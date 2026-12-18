[![Buy Me A Coffee](https://img.shields.io/badge/Donate-Buy%20Me%20A%20Coffee-yellow.svg)](https://www.buymeacoffee.com/deivao)

# FindDropdown package - [[ver em português](https://github.com/deyvissoneduardo/find_dropdown_plus/blob/master/README-PT.md)]

Simple and robust FindDropdown with item search feature, making it possible to use an offline item list or filtering URL for easy customization.

![](https://github.com/davidsdearaujo/find_dropdown/blob/master/screenshots/Screenshot_4.png?raw=true)

<img src="https://github.com/davidsdearaujo/find_dropdown/blob/master/screenshots/GIF_Simple.gif?raw=true" width="49.5%" /> <img src="https://github.com/davidsdearaujo/find_dropdown/blob/master/screenshots/GIF_Custom_Layout.gif?raw=true" width="49.5%" />
<img src="https://user-images.githubusercontent.com/16373553/94360038-f0c22000-0080-11eb-8687-d5e8af02ed7b.png" width="49.5%" />



## Versions
**Flutter 3.50+ / Dart 3.14+**: 2.0.0 or more

**Flutter 3.41.x / Dart 3.x**: 1.0.2

**Null Safety (Dart 2.x)**: 1.0.0 – 1.0.1

**Non Null Safety**: 0.2.3 or less

**RxDart 0.23.x or less**: 0.1.7+1

## pubspec.yaml
```yaml
find_dropdown_plus: ^2.0.0
```

> Requires Dart `^3.14.0` and Flutter `>=3.50.0`.
>
> Upgrading from 1.x? See [Migrating to 2.0](#migrating-from-1x-to-20).

## Import
```dart
import 'package:find_dropdown_plus/find_dropdown.dart';
```

## Simple implementation

```dart
FindDropdown<String>(
  items: const ["Brasil", "Itália", "Estados Unidos", "Canadá"],
  label: "País",
  onChanged: (String? item) => log('$item'),
  selectedItem: "Brasil",
);
```

## Multiple selectable items
```dart
FindDropdown<String>.multiSelect(
  items: const ["Brasil", "Itália", "Estados Unidos", "Canadá"],
  label: "País",
  onChanged: (List<String> items) => log('$items'),
  selectedItems: const ["Brasil"],
);
```

## FindDropdownChip (display as Chip)

`FindDropdownChip` shows selected item(s) as Material Design [Chip](https://api.flutter.dev/flutter/material/Chip-class.html) widgets. In multiSelect mode, each chip has a delete button.

```dart
// Single selection
FindDropdownChip<String>(
  items: const ["Brasil", "Itália", "Estados Unidos", "Canadá"],
  label: "País",
  selectedItem: "Brasil",
  onChanged: (String? item) => log('$item'),
);

// Multiple selection (each chip has onDeleted)
FindDropdownChip<String>.multiSelect(
  items: const ["Flutter", "Dart", "Widget", "Material"],
  label: "Tags",
  selectedItems: const ["Flutter", "Dart"],
  showClearButton: true,
  onChanged: (List<String> items) => log('$items'),
);
```

Use `chipBuilder` to customize each chip. Use `FindDropdownChipState` and `GlobalKey` for `clear()` and `setSelectedItem()`.

## Validation
```dart
FindDropdown<String>(
  items: const ["Brasil", "Itália", "Estados Unidos", "Canadá"],
  label: "País",
  onChanged: (String? item) => log('$item'),
  selectedItem: "Brasil",
  validate: (String? item) {
    if (item == null) return "Required field";
    if (item == "Brasil") return "Invalid item";
    return null; // null means no error
  },
);
```

### Using inside a `Form`
`FindDropdown` is a `FormField`: it takes part in `Form.validate()`, `Form.save()` and `Form.reset()`.

```dart
final formKey = GlobalKey<FormState>();

Form(
  key: formKey,
  child: FindDropdown<String>(
    items: const ["Brasil", "Itália"],
    label: "País",
    hintText: "Select a country",
    onChanged: (item) {},
    validate: (item) => item == null ? "Required field" : null,
    onSaved: (item) => log('saved: $item'),
    // Default: onUserInteraction. Use disabled to validate only on submit.
    autovalidateMode: AutovalidateMode.onUserInteraction,
  ),
);

if (formKey.currentState!.validate()) formKey.currentState!.save();
```


## Endpoint implementation (using [Dio package](https://pub.dev/packages/dio))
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

## Clear selected items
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

## Change selected items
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

### [MORE EXAMPLES](https://github.com/davidsdearaujo/find_dropdown/tree/master/example)

## Theme customization
You can customize colors and typography using `FindDropdownThemeData`:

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

Properties: `dropdownBackgroundColor`, `dropdownBorderColor`, `iconColor`, `selectedItemStyle`, `validationErrorColor`, `validationMessageStyle`, `fontFamily`. All are optional; when omitted, default values are used.

## Layout customization
You can customize the layout of the FindDropdown and its items. [EXAMPLE](https://github.com/davidsdearaujo/find_dropdown/tree/master/example#custom-layout-endpoint-example)

To **customize the FindDropdown**, we have the `dropdownBuilder` property, which takes a function with the parameters:
- `BuildContext context`: current context;
- `T item`: Current item, where **T** is the type passed in the FindDropdown constructor.

To **customize the items**, we have the `dropdownItemBuilder` property, which takes a function with the parameters:
- `BuildContext context`: current context;
- `T item`: Current item, where **T** is the type passed in the FindDropdown constructor.
- `bool isSelected`: Boolean that tells you if the current item is selected.

## Objects as items
Use `itemAsString` to choose the text shown (field, list and search) and `compareFn` to tell when two objects are the same value. That way your model doesn't need to override `toString`, `==` or `hashCode`.

```dart
FindDropdown<UserModel>(
  label: "Nome",
  onFind: getData,
  itemAsString: (user) => user.name,
  compareFn: (a, b) => a.id == b.id,
  onChanged: (user) {},
);
```

## Search, presentation and texts
| Property | Default | Description |
|---|---|---|
| `hintText` | – | Text shown in the field when nothing is selected |
| `enabled` | `true` | Disables the field |
| `filterFn` | contains, ignoring case and accents | Custom local filter `(item, query) => bool` |
| `searchDebounce` | `300ms` | Wait after the last keystroke before calling `onFind` |
| `presentation` | `FindDropdownPresentation.dialog` | Or `bottomSheet`, more comfortable on phones |
| `showSelectAll` | `false` | "Select all" option (multiSelect only) |
| `labels` | Portuguese texts | `FindDropdownLabels` for search hint, empty/error states, buttons and the selected counter |
| `clearButtonTooltip` / `semanticHint` | – | Accessibility texts |

```dart
FindDropdown<String>.multiSelect(
  items: const ["Flutter", "Dart"],
  showSelectAll: true,
  presentation: FindDropdownPresentation.bottomSheet,
  labels: FindDropdownLabels(
    searchHint: 'Search',
    empty: 'No results',
    error: 'Could not load items',
    confirm: 'OK',
    cancel: 'Cancel',
    selectAll: 'Select all',
    clearSelection: 'Clear selection',
    selectedCount: (n) => '$n selected',
  ),
  onChanged: (items) {},
);
```

## Accessibility
- The field is announced by screen readers as a button with its label and value, can be focused with the keyboard and opens with Enter/Space.
- Clear button with a tooltip and a 48dp touch target; minimum field height of 48dp (no clipping with large system fonts).
- Default colors come from the app's `ColorScheme` (works in dark mode).
- Validation errors are announced as soon as they appear (live region).

## Migrating from 1.x to 2.0
- Requires Flutter 3.50+ / Dart 3.14+.
- The `select_dialog` dependency was replaced by a built-in dialog. `ErrorBuilderType` and `ButtonBuilderType` are now exported by this package.
- The deprecated `searchHint` was removed: use `searchBoxDecoration: InputDecoration(hintText: ...)` or `labels: FindDropdownLabels(searchHint: ...)`.
- `FindDropdownBloc`, `ValidationMessageWidget` and the internal `rxdart` folder were removed.
- Validation now follows `autovalidateMode` (default `onUserInteraction`): an invalid **initial** value no longer shows an error until the user interacts or `validate()` is called. Use `AutovalidateMode.always` for the old behavior.
- In multiSelect, the dialog now has Cancel/Confirm buttons and a selected counter. `okButtonBuilder` still replaces the confirm button.
- Default texts are in Portuguese; use `labels` to translate.
