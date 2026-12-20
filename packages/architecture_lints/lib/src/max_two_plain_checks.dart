import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import 'condition_check.dart';
import 'if_condition_terms.dart';

class MaxTwoPlainChecks extends MultiAnalysisRule {
  MaxTwoPlainChecks()
    : super(
        name: 'max_two_plain_checks',
        description:
            'An if, a ternary or a while checks one thing, or two plain '
            'ones joined by && or ||. More go in a local whose name says '
            'what is being checked.',
      );

  static const maxChecks = 2;

  static const tooMany = LintCode(
    'max_two_plain_checks',
    'max_two_plain_checks: This {0} checks {1} things at once.',
    correctionMessage:
        'Put them in a local whose name says what is being checked, and '
        'check that: final hasMissingPart = icon == null || menu == null || '
        'quit == null; then if (hasMissingPart) {…}.',
    uniqueName: 'max_two_plain_checks_too_many',
  );

  static const notPlain = LintCode(
    'max_two_plain_checks',
    "max_two_plain_checks: Beside another check, '{0}' isn't plain: it "
        'calls, computes or negates with !.',
    correctionMessage:
        'Check it alone, or put both in a local whose name says what is '
        'being checked: final isStillSounding = handle != null && '
        'isValid(handle); then if (isStillSounding) {…}. Plain is a name, '
        'a property, a comparison of names and literals, or a type test; a '
        'name may mean something negative (limitReached && blockLoans).',
    uniqueName: 'max_two_plain_checks_not_plain',
  );

  @override
  List<LintCode> get diagnosticCodes => const [tooMany, notPlain];

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);

    registry.addIfStatement(this, visitor);
    registry.addIfElement(this, visitor);
    registry.addConditionalExpression(this, visitor);
    registry.addWhileStatement(this, visitor);
    registry.addDoStatement(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final MaxTwoPlainChecks rule;
  final RuleContext context;

  @override
  void visitIfStatement(IfStatement node) =>
      _checkCondition(node.expression, 'if');

  @override
  void visitIfElement(IfElement node) => _checkCondition(node.expression, 'if');

  @override
  void visitConditionalExpression(ConditionalExpression node) =>
      _checkCondition(node.condition, 'ternary');

  @override
  void visitWhileStatement(WhileStatement node) =>
      _checkCondition(node.condition, 'while');

  @override
  void visitDoStatement(DoStatement node) =>
      _checkCondition(node.condition, 'while');

  void _checkCondition(Expression condition, String statement) {
    if (context.isInLibDir == false) {
      return;
    }

    final checks = IfConditionTerms(condition).terms;

    if (checks.length > MaxTwoPlainChecks.maxChecks) {
      rule.reportAtNode(
        condition,
        diagnosticCode: MaxTwoPlainChecks.tooMany,
        arguments: [statement, checks.length],
      );

      return;
    }

    if (checks.length < MaxTwoPlainChecks.maxChecks) {
      return;
    }

    for (final check in checks) {
      if (ConditionCheck(check).isPlain == false) {
        rule.reportAtNode(
          check,
          diagnosticCode: MaxTwoPlainChecks.notPlain,
          arguments: [check.toSource()],
        );
      }
    }
  }
}
