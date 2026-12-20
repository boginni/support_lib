import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'class_role.dart';

/// What a factory may not be given: it only turns data into other data.
const _sourcesOfData = ['Datasource', 'Repository', 'RepositoryImpl', 'Store'];

class FactoryWithoutIo extends ArchitectureRule {
  FactoryWithoutIo()
    : super(
        name: 'factory_without_io',
        description:
            'A factory only turns data into other data (the notes of a '
            'song, a score from notes): it is given no datasource, '
            'repository or store, and may answer synchronously.',
        problem: "'{0}' gives the factory '{1}' a source of data.",
        correction: 'Pass the data to its methods, or do this in a repository.',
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

  final FactoryWithoutIo rule;
  final RuleContext context;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    if (context.isInLibDir == false || node.isFactory == false) {
      return;
    }

    final className = node.namePart.typeName.lexeme;

    for (final field in node.fieldDeclarations) {
      final typeName = field.fields.type?.toSource() ?? '';
      final isSourceOfData = _sourcesOfData.any(typeName.endsWith);

      if (isSourceOfData) {
        for (final variable in field.fields.variables) {
          rule.reportAtToken(variable.name, arguments: [typeName, className]);
        }
      }
    }
  }
}
