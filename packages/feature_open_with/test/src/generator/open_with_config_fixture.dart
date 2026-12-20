const openWithPubspec = '''
name: tracker
flutter:
  assets:
    - assets/open_with/
feature_open_with:
  app_id: dev.example.tracker
  app_name: Project Tracker
  executable: tracker
  description: Tracks projects
  app_icon: icons/app.png
  linux:
    categories: [Development]
    keywords: [projects]
  folders:
    label: Open in Project Tracker
  types:
    - id: board
      name: Tracker board
      extensions: [.board]
      icon: icons/board.png
      default: true
      mime_types:
        - type: application/x-tracker-board
          comment: Tracker board
          sub_class_of: application/json
          globs: ['*.board']
    - id: plain
      name: Plain text
      extensions: [txt]
      mime_types: [text/plain]
''';
