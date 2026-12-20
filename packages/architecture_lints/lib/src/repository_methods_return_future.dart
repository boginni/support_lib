import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';
import 'class_role.dart';
import 'result_type.dart';

class RepositoryMethodsReturnFuture extends ArchitectureRule {
  RepositoryMethodsReturnFuture()
    : super(
        name: 'repository_methods_return_future',
        description:
            'Every public method and getter of a repository returns a Future '
            'or a Stream, so that its callers never know whether the answer '
            'comes from memory, a file or a server.',
        problem:
            "'{0}' in '{1}' answers synchronously: it tells its callers how "
            'it is answered.',
        correction:
            'Return a Future (Future<Result<T>>) or a Stream, so that the '
            'repository can later answer from anywhere.',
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

  final RepositoryMethodsReturnFuture rule;
  final RuleContext context;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final className = node.namePart.typeName.lexeme;
    final isRepository = className.endsWith('Repository');

    if (context.isInLibDir == false || isRepository == false) {
      return;
    }

    for (final method in node.methodDeclarations) {
      final type = method.returnType?.type;
      final isPrivate = method.name.lexeme.startsWith('_');
      final isAsynchronous = type.isFuture || type.isStream;
      final answersSynchronously =
          method.isStatic == false &&
          isPrivate == false &&
          isAsynchronous == false;

      if (answersSynchronously) {
        rule.reportAtToken(
          method.name,
          arguments: [method.name.lexeme, className],
        );
      }
    }
  }
}
