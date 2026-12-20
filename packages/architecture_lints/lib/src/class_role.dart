import 'package:analyzer/dart/ast/ast.dart';

extension ClassRole on ClassDeclaration {
  bool get isController => _nameEndsWith('Controller');

  bool get isDatasource => _nameEndsWith('Datasource');

  bool get isFactory =>
      _nameEndsWith('Factory') || _nameEndsWith('FactoryImpl');

  bool get isStore => _nameEndsWith('Store');

  /// Whether it is a UI store: one the widgets listen to.
  bool get isChangeNotifier {
    final parents = [
      extendsClause?.superclass.name.lexeme,
      ...?withClause?.mixinTypes.map((mixin) => mixin.name.lexeme),
    ];

    return parents.contains('ChangeNotifier');
  }

  bool get isRepository =>
      _nameEndsWith('Repository') || _nameEndsWith('RepositoryImpl');

  Iterable<FieldDeclaration> get fieldDeclarations =>
      body.members.whereType<FieldDeclaration>();

  Iterable<MethodDeclaration> get methodDeclarations =>
      body.members.whereType<MethodDeclaration>();

  bool _nameEndsWith(String suffix) =>
      namePart.typeName.lexeme.endsWith(suffix);
}
