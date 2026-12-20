import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/type.dart';

import 'architecture_rule.dart';
import 'class_role.dart';
import 'source_location.dart';

/// Calls that change what they are called on while returning something, so
/// a `void` check alone would miss them.
const _changingCalls = {
  'add',
  'addAll',
  'cancel',
  'clear',
  'close',
  'insert',
  'insertAll',
  'putIfAbsent',
  'remove',
  'removeAt',
  'removeLast',
  'removeRange',
  'removeWhere',
  'retainWhere',
  'shuffle',
  'sort',
  'update',
  'updateAll',
};

class DataStoreHoldsState extends ArchitectureRule {
  DataStoreHoldsState()
    : super(
        name: 'data_store_holds_state',
        description:
            'A store outside the UI is what a repository or datasource keeps '
            'in memory, and nothing else: it takes no constructor '
            'parameters, and its methods neither change it nor are async.',
        problem: "'{0}' in the store '{1}' {2}.",
        correction:
            'Do the work in the repository or datasource given the store; '
            'a store only holds values (a pending Future or a Completer '
            'too) and may answer questions about them.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);

    registry.addClassDeclaration(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final DataStoreHoldsState rule;
  final RuleContext context;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final isDataStore =
        context.isInLibDir &&
        node.isStore &&
        context.isInLayer('ui') == false &&
        node.isChangeNotifier == false;

    if (isDataStore == false) {
      return;
    }

    final className = node.namePart.typeName.lexeme;
    final fieldNames = {
      for (final field in node.fieldDeclarations)
        ...field.fields.variables.map((variable) => variable.name.lexeme),
    };

    for (final member in node.body.members) {
      switch (member) {
        case ConstructorDeclaration(:final parameters)
            when parameters.parameters.isNotEmpty:
          rule.reportAtNode(
            parameters,
            arguments: [
              member.name?.lexeme ?? className,
              className,
              'takes constructor parameters',
            ],
          );
        case MethodDeclaration(:final body) when body.isAsynchronous:
          _reportMethod(member, className, 'is async');
        case MethodDeclaration(:final body) when body.isGenerator:
          _reportMethod(member, className, 'is a generator');
        case MethodDeclaration(isSetter: true):
          _reportMethod(member, className, 'is a setter: its field is public');
        case MethodDeclaration():
          final changes = _FieldChangeFinder(fieldNames);

          member.body.accept(changes);

          final change = changes.change;

          if (change != null) {
            _reportMethod(member, className, change);
          }

        default:
          break;
      }
    }
  }

  void _reportMethod(MethodDeclaration method, String className, String why) {
    rule.reportAtToken(
      method.name,
      arguments: [method.name.lexeme, className, why],
    );
  }
}

class _FieldChangeFinder extends RecursiveAstVisitor<void> {
  _FieldChangeFinder(this.fieldNames);

  final Set<String> fieldNames;
  final Set<String> localNames = {};
  String? change;

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    localNames.add(node.name.lexeme);
    super.visitVariableDeclaration(node);
  }

  @override
  void visitRegularFormalParameter(RegularFormalParameter node) {
    final parameterName = node.name?.lexeme;

    if (parameterName != null) {
      localNames.add(parameterName);
    }

    super.visitRegularFormalParameter(node);
  }

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    _noteIfField(node.leftHandSide);
    super.visitAssignmentExpression(node);
  }

  @override
  void visitPrefixExpression(PrefixExpression node) {
    final isStep =
        node.operator.type == TokenType.PLUS_PLUS ||
        node.operator.type == TokenType.MINUS_MINUS;

    if (isStep) {
      _noteIfField(node.operand);
    }

    super.visitPrefixExpression(node);
  }

  @override
  void visitPostfixExpression(PostfixExpression node) {
    final isStep =
        node.operator.type == TokenType.PLUS_PLUS ||
        node.operator.type == TokenType.MINUS_MINUS;

    if (isStep) {
      _noteIfField(node.operand);
    }

    super.visitPostfixExpression(node);
  }

  @override
  void visitCascadeExpression(CascadeExpression node) {
    _noteIfField(node.target);
    super.visitCascadeExpression(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final target = node.realTarget;
    final returnsNothing = node.staticType is VoidType;
    final isChangingCall =
        returnsNothing || _changingCalls.contains(node.methodName.name);

    if (target != null && isChangingCall) {
      _noteIfField(target);
    }

    final callsOwnChange = target == null && returnsNothing;

    if (callsOwnChange) {
      change ??= "changes it through '${node.methodName.name}'";
    }

    super.visitMethodInvocation(node);
  }

  void _noteIfField(Expression expression) {
    final fieldName = _rootFieldOf(expression);

    if (fieldName != null) {
      change ??= "changes '$fieldName'";
    }
  }

  String? _rootFieldOf(Expression expression) {
    switch (expression) {
      case SimpleIdentifier(:final name):
        final isOwnField =
            fieldNames.contains(name) && localNames.contains(name) == false;

        return isOwnField ? name : null;
      case PropertyAccess(target: ThisExpression(), :final propertyName):
        return propertyName.name;
      case PropertyAccess(:final target?):
        return _rootFieldOf(target);
      case PrefixedIdentifier(:final prefix):
        return _rootFieldOf(prefix);
      case IndexExpression(:final target?):
        return _rootFieldOf(target);
      case ParenthesizedExpression(:final expression):
        return _rootFieldOf(expression);
      case PostfixExpression(:final operand):
        return _rootFieldOf(operand);
      default:
        return null;
    }
  }
}
