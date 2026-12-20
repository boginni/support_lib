## Unreleased

- Every message starts with its rule's name.
- `class_says_what` accepts `Interceptor` for an immutable class and
  `Builder` for a widget.
- Added `avoid_nested_ternary` and `plain_collection_elements` (no `if` or
  `for` inside a collection `for`, no `case` in a collection `if`).
- `name_what_it_is` also reports nouns that fit anything (`value`, `key`,
  `data`, `item`, `entry`…, `emptyNouns`), fine as a setter's value or a
  one-line closure's parameter, and what a pattern takes from a field
  (`MapEntry(:key, :value)`).
- `avoid_one_letter_names` allows `i`, `x` and `y` only for numbers.
- Added `avoid_map_entry_pattern`, `blank_line_around_collection_for` and
  `doc_comment_shape` (a doc that points at nothing is asked first whether
  the code could say it; only one written as documentation is shown the
  shape).
- `blank_line_after_brace` no longer asks for a blank line after a closure
  handed to a call (`});`).
- Added `max_two_plain_checks` (ifs, ternaries and whiles: one check, or
  two plain ones), `avoid_negated_if` (a null check and `!mounted` are fine),
  `avoid_if_wrapping_if` and `assets_in_assets_package`.
- Moved here from `vaibe_piano`.
- Added `avoid_dart_io`: only `platform_io` imports `dart:io`.
- Added `class_says_what`, `records_in_records_folder` and
  `avoid_static_classes`.
- Added `blank_line_after_brace`, `blank_line_after_variables`,
  `blank_line_before_control_flow`,
  `blank_line_before_last_return`,
  `avoid_arrow_builders` and
  `private_method_says_what`.
- `avoid_records` has no exceptions: patterns and what a `switch` looks at too.
- Removed `space_out_methods`: a share of blank lines didn't say where they go.
  `blank_line_before_control_flow` takes its place.
- `max_lines` counts only the lines that end with `;` or `}`, except in
  a `build`, where every line but blank ones and comments counts.
- `avoid_comments` allows `BUG:`, `TODO:` and `REFACTOR:`, and `///` only right
  before a declaration.
- `avoid_widget_methods` no longer reports a method that returns a `GlobalKey`.

## 0.1.0

- `store_state_names`, `store_starts_initial`, `result_variable_suffix`,
  `repository_returns_result`, `handle_every_result`, `use_caught_error`,
  `respect_layers`, `avoid_implementation_types`,
  `locator_only_in_routes`, `const_controllers`,
  `avoid_controllers_in_components`, `one_class_per_ui_file`,
  `avoid_widget_variables`, `avoid_hardcoded_text`, `avoid_constructor_logic`,
  `enum_names`, `avoid_records`, `max_lines`,
  `space_out_methods`, `avoid_comments`, `avoid_widget_methods`,
  `name_what_it_is`, `avoid_one_letter_names`.

## 0.0.1

- `avoid_static_values`, `avoid_mutable_fields` and
  `avoid_private_repository_methods`.
