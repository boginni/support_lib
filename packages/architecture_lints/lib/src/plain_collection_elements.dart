import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

/// A collection literal reads as what it holds: a loop inside it that also
/// filters, loops again or matches a pattern is logic dressed up as data.
class PlainCollectionElements extends MultiAnalysisRule {
  PlainCollectionElements()
    : super(
        name: 'plain_collection_elements',
        description:
            'In a list, set or map, a for gives one thing per item, with no '
            'if or for inside it, and an if checks a condition, not a '
            'pattern (case).',
      );

  static const insideFor = LintCode(
    'plain_collection_elements',
    'plain_collection_elements: This {0} is inside a collection for, so the '
        'list filters or loops again while it is built.',
    correctionMessage:
        'Give the for what it goes through already filtered or flattened, '
        'in a local whose name says what it holds (final yourParts = '
        'parts.where(isYours); then for (final part in yourParts) …), or '
        'build the collection in a loop of statements.',
    uniqueName: 'plain_collection_elements_inside_for',
  );

  static const caseInIf = LintCode(
    'plain_collection_elements',
    'plain_collection_elements: This collection if matches a pattern (case).',
    correctionMessage:
        'Work the value out before the collection, in a local whose name '
        'says what it is (final slotAction = slot is ActionSlotEntity ? '
        'slot.action : null;), and check that.',
    uniqueName: 'plain_collection_elements_case_in_if',
  );

  @override
  List<LintCode> get diagnosticCodes => const [insideFor, caseInIf];

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);

    registry.addForElement(this, visitor);
    registry.addIfElement(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final PlainCollectionElements rule;
  final RuleContext context;

  @override
  void visitForElement(ForElement node) {
    if (context.isInLibDir == false) {
      return;
    }

    final body = node.body;

    if (body is IfElement) {
      rule.reportAtToken(
        body.ifKeyword,
        diagnosticCode: PlainCollectionElements.insideFor,
        arguments: ['if'],
      );
    }

    if (body is ForElement) {
      rule.reportAtToken(
        body.forKeyword,
        diagnosticCode: PlainCollectionElements.insideFor,
        arguments: ['for'],
      );
    }
  }

  @override
  void visitIfElement(IfElement node) {
    if (context.isInLibDir == false) {
      return;
    }

    final caseClause = node.caseClause;

    if (caseClause != null) {
      rule.reportAtNode(
        caseClause,
        diagnosticCode: PlainCollectionElements.caseInIf,
      );
    }
  }
}
