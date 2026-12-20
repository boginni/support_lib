import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';

/// Without it, `max_two_plain_checks` is dodged by splitting a condition
/// into one `if` inside another.
class AvoidIfWrappingIf extends ArchitectureRule {
  AvoidIfWrappingIf()
    : super(
        name: 'avoid_if_wrapping_if',
        description:
            'An if is never all another if does: that is one condition split '
            'in two.',
        problem: 'This if is all the if around it does.',
        correction:
            'Join the two conditions in one if, in a local whose name says '
            'what is being checked when they are more than two plain checks '
            '(final canSave = isValid && isChanged;), or turn the outer one '
            'into an early return.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addIfStatement(this, _Visitor(this, context));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AvoidIfWrappingIf rule;
  final RuleContext context;

  @override
  void visitIfStatement(IfStatement node) {
    final hasOtherBranch =
        node.elseStatement != null || node.caseClause != null;

    if (context.isInLibDir == false || hasOtherBranch) {
      return;
    }

    final body = node.thenStatement;
    final statements = body is Block ? body.statements : [body];

    if (statements.length != 1) {
      return;
    }

    final inner = statements.single;
    final isPlainInnerIf =
        inner is IfStatement &&
        inner.elseStatement == null &&
        inner.caseClause == null;

    if (isPlainInnerIf) {
      rule.reportAtToken(inner.ifKeyword);
    }
  }
}
