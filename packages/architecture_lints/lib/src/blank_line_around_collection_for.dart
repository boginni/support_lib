import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';

class BlankLineAroundCollectionFor extends ArchitectureRule {
  BlankLineAroundCollectionFor()
    : super(
        name: 'blank_line_around_collection_for',
        description:
            'In a list, set or map, a for that takes more than one line is '
            'kept apart from the elements beside it by a blank line, so '
            'each source of the collection reads as a block of its own.',
        problem:
            'There is no blank line between this and the element above it, '
            'and one of them is a for that takes more than one line.',
        correction: 'Add one.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);

    registry.addListLiteral(this, visitor);
    registry.addSetOrMapLiteral(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final BlankLineAroundCollectionFor rule;
  final RuleContext context;

  @override
  void visitListLiteral(ListLiteral node) => _checkElements(node.elements);

  @override
  void visitSetOrMapLiteral(SetOrMapLiteral node) =>
      _checkElements(node.elements);

  void _checkElements(List<CollectionElement> elements) {
    if (context.isInLibDir == false) {
      return;
    }

    final lineInfo = context.currentUnit!.unit.lineInfo;

    int lineOf(int offset) => lineInfo.getLocation(offset).lineNumber;
    bool isLongFor(CollectionElement element) =>
        element is ForElement && lineOf(element.offset) < lineOf(element.end);

    for (var i = 1; i < elements.length; i++) {
      final above = elements[i - 1];
      final element = elements[i];
      final touchesLongFor = isLongFor(above) || isLongFor(element);

      if (touchesLongFor == false) {
        continue;
      }

      final lastLineAbove = lineOf(above.end);
      Token? comment = element.beginToken.precedingComments;

      while (comment != null && lineOf(comment.offset) == lastLineAbove) {
        comment = comment.next;
      }

      final firstLine = lineOf((comment ?? element.beginToken).offset);

      if (firstLine <= lastLineAbove + 1) {
        rule.reportAtToken(element.beginToken);
      }
    }
  }
}
