import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';

class AvoidMapEntryPattern extends ArchitectureRule {
  AvoidMapEntryPattern()
    : super(
        name: 'avoid_map_entry_pattern',
        description:
            'A map entry is never taken apart by a pattern '
            '(MapEntry(key: action, value: trigger)): the loop reads as '
            'a puzzle before it reads as what it goes through.',
        problem: 'This takes a map entry apart with a pattern.',
        correction:
            'Go through the entries with a variable named for what each one '
            'is and read .key and .value (for (final shortcut in '
            'actions.entries) shortcut.value: ActionSlotEntity(shortcut.key)), '
            'or use forEach((action, trigger) { … }).',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addObjectPattern(this, _Visitor(this, context));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AvoidMapEntryPattern rule;
  final RuleContext context;

  @override
  void visitObjectPattern(ObjectPattern node) {
    if (context.isInLibDir == false) {
      return;
    }

    final isMapEntry = node.type.name.lexeme == 'MapEntry';

    if (isMapEntry) {
      rule.reportAtNode(node);
    }
  }
}
