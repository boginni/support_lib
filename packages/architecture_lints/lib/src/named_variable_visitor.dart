import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/type.dart';

/// Visits every variable whose name was chosen where it is written: not a
/// field, nor what an override or a `copyWith` takes from elsewhere. What a
/// `:final name` pattern takes from a field goes to [checkFieldName].
abstract class NamedVariableVisitor extends SimpleAstVisitor<void> {
  void checkVariable(Token name, DartType? type);

  void checkParameter(
    Token name,
    DartType? type, {
    required bool isNamed,
    required bool isOfOneLineClosure,
    required bool isOfSetter,
  });

  /// Named after the field it is taken from (`MapEntry(:key, :value)`).
  void checkFieldName(Token name, DartType? type) {}

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    final owner = node.parent?.parent;

    if (owner is! FieldDeclaration) {
      checkVariable(node.name, node.declaredFragment?.element.type);
    }
  }

  @override
  void visitDeclaredIdentifier(DeclaredIdentifier node) =>
      checkVariable(node.name, node.declaredFragment?.element.type);

  @override
  void visitDeclaredVariablePattern(DeclaredVariablePattern node) {
    final field = node.thisOrAncestorOfType<PatternField>();
    final isNamedByField = field?.name != null && field?.name?.name == null;

    final type = node.declaredFragment?.element.type;

    if (isNamedByField) {
      checkFieldName(node.name, type);
    } else {
      checkVariable(node.name, type);
    }
  }

  @override
  void visitRegularFormalParameter(RegularFormalParameter node) {
    final name = node.name;
    final owner = node.parent?.parent;

    if (name == null ||
        owner == null ||
        _isGivenByOverride(owner) ||
        _isNamedAfterField(name, owner)) {
      return;
    }

    final isOfFunctionType = owner is GenericFunctionType;
    final isOfOneLineClosure =
        owner is FunctionExpression &&
        owner.parent is! FunctionDeclaration &&
        owner.body is ExpressionFunctionBody;
    final ownerFunction = owner.parent;
    final isOfSetter =
        owner is MethodDeclaration && owner.isSetter ||
        ownerFunction is FunctionDeclaration && ownerFunction.isSetter;

    if (!isOfFunctionType) {
      checkParameter(
        name,
        node.declaredFragment?.element.type,
        isNamed: node.isNamed,
        isOfOneLineClosure: isOfOneLineClosure,
        isOfSetter: isOfSetter,
      );
    }
  }

  bool _isGivenByOverride(AstNode owner) =>
      owner is MethodDeclaration &&
      owner.metadata.any((a) => a.name.name == 'override');

  /// A constructor or `copyWith` takes its fields by their own names.
  bool _isNamedAfterField(Token name, AstNode owner) {
    final takesFields =
        owner is ConstructorDeclaration ||
        owner is MethodDeclaration && owner.name.lexeme == 'copyWith';
    final members = owner
        .thisOrAncestorOfType<ClassDeclaration>()
        ?.body
        .members;

    return takesFields &&
        (members ?? const <ClassMember>[]).whereType<FieldDeclaration>().any(
          (field) => field.fields.variables.any(
            (variable) => variable.name.lexeme == name.lexeme,
          ),
        );
  }
}
