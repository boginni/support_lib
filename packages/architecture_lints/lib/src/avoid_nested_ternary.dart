import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';

class AvoidNestedTernary extends ArchitectureRule {
  AvoidNestedTernary()
    : super(
        name: 'avoid_nested_ternary',
        description:
            'A ternary never holds another one, in its condition or in '
            'either branch.',
        problem: 'This ternary is inside another one.',
        correction:
            'Write the choices as an if/else or a switch, or give the inner '
            'one a name in a local or a getter (final oppositeTheme = '
            'isLight ? dark : light;).',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addConditionalExpression(this, _Visitor(this, context));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AvoidNestedTernary rule;
  final RuleContext context;

  @override
  void visitConditionalExpression(ConditionalExpression node) {
    if (context.isInLibDir == false) {
      return;
    }

    final parts = [node.condition, node.thenExpression, node.elseExpression];

    for (final part in parts) {
      final inner = part.unParenthesized;

      if (inner is ConditionalExpression) {
        rule.reportAtNode(inner);
      }
    }
  }
}
