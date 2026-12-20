# architecture_lints

The architecture rules that can be checked without judgement, shown by
`dart analyze` and the IDE. Every message starts with its rule's name
(`name_what_it_is: 'open' does not say what it holds…`), the name this table
and `analysis_options.yaml` know it by. `flutter analyze` doesn't show them. Only `lib/`
folders are checked.

To use it, add this to a project's `analysis_options.yaml`, with a line for each
rule wanted (`false`, or no line, leaves it out). It isn't a dependency in
`pubspec.yaml`, nor a member of this repository's workspace:

```yaml
plugins:
  architecture_lints:
    path: ../feature_support_lib/packages/architecture_lints
    diagnostics:
      avoid_records: true
```

| Rule | What must be true |
| --- | --- |
| **Stores** | |
| `store_state_names` | a class that extends a `StoreState` is its Initial, Loading, Empty, Success or Failure |
| `store_starts_initial` | a store's `StoreState` field begins with `.initial()` |
| **Results and errors** | |
| `result_variable_suffix` | a variable holding a `Result` is named `result`, or ends with `Result` (`soundResult`) |
| `repository_returns_result` | a repository's method that returns a `Future` returns a `Future<Result>` |
| `repository_takes_no_functions` | a repository's method takes no function as a parameter: what it hands back over time is a `Stream`, its subscription kept in the caller's store |
| `data_store_holds_state` | a class named `…Store` outside `lib/src/ui` that isn't a `ChangeNotifier` (what a repository or datasource keeps in memory) takes no constructor parameters, has no setter (its fields are public), and none of its methods is `async` or a generator or changes one of its fields: no assignment, `++`, cascade, call returning `void` or call such as `add`, `remove` or `cancel` on one. It may hold a pending `Future` or a `Completer` and answer questions about what it holds |
| `factory_without_io` | a class named `…Factory` (or `…FactoryImpl`) only turns data into other data: no field is a `Datasource`, `Repository` or `Store`. Its methods may be synchronous. It is injected like a repository |
| `repository_methods_return_future` | every public method, getter and setter of a repository returns a `Future` or a `Stream`, so its callers never know whether the answer comes from memory, a file or a server (`bool get canOpenFolder` → `Future<Result<bool>> canOpenFolders()`). Checks the interface, the class named `…Repository`; its implementation follows it |
| `handle_every_result` | a `Result` is never thrown away, nor passed to `unawaited` |
| `use_caught_error` | a `catch` uses the error it caught, or rethrows it |
| **Layers** | |
| `respect_layers` | `ui` doesn't import `external`, `external` doesn't import `ui`, `domain` imports neither, nor Flutter |
| `avoid_implementation_types` | a field or parameter is never typed as an `Impl` |
| `avoid_dart_io` | nothing imports or exports `dart:io`, a conditional import's choices included, but the `platform_io` package: use its datasources |
| `locator_only_in_routes` | only a `*_route.dart` file and `main.dart` use `AppDependencies` |
| **Controllers, datasources, repositories** | |
| `const_controllers` | a controller's constructor is `const` |
| `avoid_static_values` | none of them has a static value |
| `avoid_mutable_fields` | none of them has a field that can change |
| `avoid_private_repository_methods` | a repository has no private method |
| **Widgets** | |
| `avoid_controllers_in_components` | a component or widget holds none of the app's controllers or repositories (Flutter's and packages' are fine, and `app_widget.dart`, the app's root, may) |
| `one_class_per_ui_file` | a file in `components/` or `pages/` has one class, and its `State` |
| `avoid_widget_variables` | a `State` has no field that can change |
| `avoid_widget_methods` | only `build`, and what a framework asks to override, returns widgets |
| `avoid_hardcoded_text` | a `Text` has no words written in the code |
| **Everywhere** | |
| `avoid_constructor_logic` | a constructor has no body, except the factories of entities and models |
| `avoid_records` | there are no records, with no exception: not as a type, a value, a pattern, nor what a `switch` looks at. Use a class with the same fields, its name ending in `Record` |
| `max_lines` | a class has at most 200 lines, a method 50, a `build` 100; only a line that ends with `;` or `}` counts, so a call counts once however many lines it takes, except in a `build`, where every line but blank ones and comments does; entities, models and `app_dependencies.dart` can be longer |
| `blank_line_after_brace` | a blank line follows every closing `}`, unless what comes next goes on with it: another closing bracket, `else`, `catch`, `on`, `finally`, `while` or an operator. A `}` that ends a closure handed to a call (`});`, `}));`) needs none |
| `blank_line_after_variables` | a blank line follows a local variable, unless another variable comes next |
| `blank_line_before_control_flow` | a blank line comes before every `if`, `for`, `while`, `do`, `switch` and `try`, unless it is the first in its block |
| `blank_line_before_last_return` | a blank line comes before the `return` that ends a method, a function or a closure, unless it is all there is. An early return doesn't count |
| `avoid_arrow_builders` | a `build` method or a builder has a body, `{ return …; }`, never `=>` |
| `private_method_says_what` | a private method's name has at least two words: `_saveSettings`, not `_save`. The words that are fine alone are `wordsFineAlone` in its file |
| `name_what_it_is` | a variable or parameter is never just a word that leaves out the noun (`saved`, `left`, `at`), nor a noun that fits anything (`value`, `key`, `data`, `item`, `entry`); the words are `wordsWithoutNoun` and `emptyNouns` in `words_without_noun.dart`. Also checks what a pattern takes from a field (`MapEntry(:key, :value)` → `MapEntry(key: note, value: start)`). A `bool` asks a question instead: its name starts with `is`, `has`, `can`, `should`, `was`, `were`, `does`, `did`, `will` or `needs` (`questionWords`). Fine for what a constructor or `copyWith` takes for a field, and an empty noun as a one-line closure's parameter (not a bool's). Fields aren't checked |
| `avoid_one_letter_names` | no one-letter names, except `i`, `x` and `y` holding a number (an index, a coordinate: `for (final i in instruments)` is reported), and in one-line closures. Names always allowed, as `controller` and `now`, are `wordsFineAlone` in `words_without_noun.dart` |
| `avoid_comments` | the only comments are `// BUG:`, `// TODO:` and `// REFACTOR:`, for what is to be discussed, `// ignore:`, and `///` right before a declaration |
| `class_says_what` | a class name ends with a suffix that says what it is: a widget's, an immutable class's, or, when a field can change, `Store` or a worker's (`Player`, `Channel`). The lists are in `class_suffixes.dart`. An `abstract` class is a `Datasource`, a `Repository`, a `Factory`, a `Usecase` or a `Format`; a `sealed` one follows the others. A `State` is left out |
| `avoid_static_classes` | a class can be created: it is never `abstract final`, nor made of static members alone, so that it can be injected. Static methods in a class that can be created are fine; `app_dependencies.dart` is left out |
| `records_in_records_folder` | a class ending in `Record` is in a `records/` folder, and nothing else is |
| `max_two_plain_checks` | an `if`, a ternary or a `while` checks one thing, or two plain ones joined by `&&` or `\|\|` (through parentheses; null checks count too). Plain is a name or a property, a comparison of names and literals, or a type test: nothing called, computed or negated with `!` (but `!mounted`). A name may mean something negative (`limitReached && blockLoans`). Anything else goes in a local whose name says what is being checked: `final isStillSounding = handle != null && isValid(handle);`, then `if (isStillSounding)`. Dart still knows `handle` isn't null after it |
| `avoid_negated_if` | an `if` never asks for what isn't with `!`: a name that says what is (`isAllowed`, not `!isBlocked`), or, when it can't be renamed, `x == false`. A null check (`height != null`) is fine, and so is `!mounted` (`context.mounted` too), the one name on `ConditionCheck.namesFineNegated`. Only the checks the condition is made of count, not a `!` inside a call's arguments |
| `avoid_nested_ternary` | a ternary never holds another one, in its condition or either branch. Write an `if`/`else` or a `switch`, or name the inner one in a local |
| `plain_collection_elements` | in a list, set or map, a `for` gives one thing per item, with no `if` or `for` inside it, and an `if` checks a condition, not a pattern (`case`). Filter or flatten first, in a local whose name says what it holds (`final yourParts = parts.where(isYours);`), or build it in a loop of statements |
| `avoid_map_entry_pattern` | a map entry is never taken apart by a pattern (`MapEntry(key: action, value: trigger)`). Go through `.entries` with a variable named for each pair and read `.key` and `.value`, or use `forEach((action, trigger) { … })` |
| `blank_line_around_collection_for` | in a list, set or map, a `for` that takes more than one line has a blank line between it and the elements beside it, so each source of the collection reads as a block |
| `doc_comment_shape` | a `///` is documentation as Flutter writes it, not a comment. One that points at nothing (no `[reference]`, example, URL or tag) is first asked whether the code could say it instead, without being shown the shape. One that does is checked for it: a one-sentence summary of at most 12 words, starting with a verb (a method or constructor), `Whether` (a `bool`) or `A`/`An`/`The`, with a `[reference]` or a `QUIRK:`/`MEASURED:` tag; then every paragraph carries a `[reference]`, an example (` ``` `, `{@tool snippet}`), `{@template}`/`{@macro}`, a URL or a tag. It can't tell whether a tag is true, nor whether a well-shaped doc is needed |
| `avoid_if_wrapping_if` | an `if` with no `else` is never just another `if` with no `else`: that is one condition split in two, which would dodge `max_two_plain_checks`. Join them, or return early |
| **Packages** | |
| `assets_in_assets_package` | only an assets package, its name ending in `_assets` (`app_assets`), lists `flutter: assets:` in its `pubspec.yaml`. The analyzer's plugins see only Dart files, so it is reported on the package's `lib/main.dart` or barrel (`lib/<name>.dart`); fonts and shaders aren't checked |
| `enum_names` | an enum ends with `Enum`, in a file named after it |

## What to do with a comment

`avoid_comments` never means deleting what the comment knows:

| The comment says | It should be |
| --- | --- |
| A limit: `// 0 to 127.` | an `assert` in the constructor: our own mistake. Data from outside is checked once, where it comes in |
| A unit: `// in seconds` | the name or the type: `gateSeconds`, `Duration` |
| Something worked out from other fields | a getter, so that it can't disagree with them |
| What it is: `// The program that last picked a hot key` | the name: `lastHotKeyProgram` |
| What null means: `// With null, for everything` | a method or a class for that case |
| Why it is odd: `// install.sh deletes this folder` | `///` on the method or class, as no name can say it |
| Something wrong, or that could be better | `// BUG:`, `// TODO:` or `// REFACTOR:`, to be discussed |

`analysis_server_plugin` and `analyzer` are pinned to the versions that match
the Dart SDK. With others the plugin can compile and report nothing: after
upgrading, write a bad class and check that it is still warned about.
