import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/type.dart';

import 'architecture_rule.dart';
import 'class_role.dart';

class RepositoryTakesNoFunctions extends ArchitectureRule {
  RepositoryTakesNoFunctions()
    : super(
        name: 'repository_takes_no_functions',
        description:
            'A repository takes no function as a parameter: what it hands '
            'back over time is a Stream its caller listens to.',
        problem: "'{0}' hands a function to '{1}'.",
        correction:
            'Return a Stream instead, and keep the subscription in the '
            "caller's store.",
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

  final RepositoryTakesNoFunctions rule;
  final RuleContext context;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    if (context.isInLibDir == false || node.isRepository == false) {
      return;
    }

    final className = node.namePart.typeName.lexeme;

    for (final method in node.methodDeclarations) {
      final parameters = method.parameters?.parameters ?? const [];

      for (final parameter in parameters) {
        final type = parameter.declaredFragment?.element.type;
        final name = parameter.name;

        if (type is FunctionType && name != null) {
          rule.reportAtToken(name, arguments: [name.lexeme, className]);
        }
      }
    }
  }
}
