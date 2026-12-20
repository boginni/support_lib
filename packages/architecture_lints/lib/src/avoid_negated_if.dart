import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'condition_check.dart';
import 'if_condition_terms.dart';

class AvoidNegatedIf extends ArchitectureRule {
  AvoidNegatedIf()
    : super(
        name: 'avoid_negated_if',
        description:
            'An if asks for what is, never for what is not with a !: a name '
            'that says it, or == false. A null check (height != null) and '
            '!mounted are fine.',
        problem: "'{0}' asks for what is not.",
        correction:
            'Best, name it for what is (isAllowed, not !isBlocked); when it '
            "can't be renamed, write '{1} == false'. Only !mounted is left as "
            'it is (ConditionCheck.namesFineNegated).',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);

    registry.addIfStatement(this, visitor);
    registry.addIfElement(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AvoidNegatedIf rule;
  final RuleContext context;

  @override
  void visitIfStatement(IfStatement node) => _checkCondition(node.expression);

  @override
  void visitIfElement(IfElement node) => _checkCondition(node.expression);

  void _checkCondition(Expression condition) {
    if (context.isInLibDir == false) {
      return;
    }

    for (final term in IfConditionTerms(condition).terms) {
      if (ConditionCheck(term).isNegation) {
        final negated = term.unParenthesized as PrefixExpression;

        rule.reportAtNode(
          term,
          arguments: [
            negated.toSource(),
            negated.operand.unParenthesized.toSource(),
          ],
        );
      }
    }
  }
}
