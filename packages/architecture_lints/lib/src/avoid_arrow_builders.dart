import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';

class AvoidArrowBuilders extends ArchitectureRule {
  AvoidArrowBuilders()
    : super(
        name: 'avoid_arrow_builders',
        description: 'A build method or a builder has braces and a return.',
        problem: 'This builder is an arrow function.',
        correction: 'Write it as { return …; }.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);

    registry.addFunctionExpression(this, visitor);
    registry.addMethodDeclaration(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AvoidArrowBuilders rule;
  final RuleContext context;

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    final body = node.body;

    if (context.isInLibDir &&
        node.name.lexeme == 'build' &&
        body is ExpressionFunctionBody) {
      rule.reportAtToken(body.functionDefinition);
    }
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {
    final body = node.body;

    if (context.isInLibDir &&
        body is ExpressionFunctionBody &&
        (_isGivenAsBuilder(node) || _takesBuildContext(node))) {
      rule.reportAtToken(body.functionDefinition);
    }
  }

  bool _isGivenAsBuilder(FunctionExpression node) {
    final argument = node.parent;

    return argument is NamedArgument &&
        argument.name.lexeme.toLowerCase().endsWith('builder');
  }

  bool _takesBuildContext(FunctionExpression node) {
    final firstParameter = node.parameters?.parameters.firstOrNull;
    final type = firstParameter?.declaredFragment?.element.type;

    return node.parent is! FunctionDeclaration &&
        type?.element?.name == 'BuildContext';
  }
}
