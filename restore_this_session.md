# Restore this session

Session id: `cf87c4d0-0624-4e7d-b1c6-322f310ba462`

`claude --resume cf87c4d0-0624-4e7d-b1c6-322f310ba462`

This session turned architecture_lints on in feature_support_lib and fixed
what it safely could. Open questions are in `lint_implementation.md`: every
finding reported twice, contract names against `class_says_what`, whether to
exclude the plugin's own source, and the dev-only generator using `dart:io`.
