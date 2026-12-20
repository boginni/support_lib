import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';

class AvoidRecords extends ArchitectureRule {
  AvoidRecords()
    : super(
        name: 'avoid_records',
        description: 'Values that go together are a class with a name.',
        problem: 'This is a record.',
        correction:
            'Make it a class ending with Record, whose fields say what it '
            'holds (NoteStartRecord). Instead of .indexed, count with a '
            'for (var i = 0; …). Instead of a switch on several values, use '
            'ifs.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);

    registry.addRecordTypeAnnotation(this, visitor);
    registry.addRecordLiteral(this, visitor);
    registry.addRecordPattern(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AvoidRecords rule;
  final RuleContext context;

  @override
  void visitRecordTypeAnnotation(RecordTypeAnnotation node) =>
      _reportRecord(node);

  @override
  void visitRecordLiteral(RecordLiteral node) => _reportRecord(node);

  @override
  void visitRecordPattern(RecordPattern node) => _reportRecord(node);

  void _reportRecord(AstNode node) {
    if (context.isInLibDir) {
      rule.reportAtNode(node);
    }
  }
}
