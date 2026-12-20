import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';

class AvoidComments extends ArchitectureRule {
  AvoidComments()
    : super(
        name: 'avoid_comments',
        description:
            'Code that needs a comment is not readable. Only documentation '
            '(///), BUG:, TODO: and REFACTOR: are allowed.',
        problem: 'The code here needs a comment to be understood.',
        correction:
            'Do not just delete it: say it in code. '
            'A limit (0 to 127): an assert in the constructor. '
            'A unit (in seconds): the name (gateSeconds) or the type '
            '(Duration). '
            'Something worked out from other fields: a getter. '
            'What it is: a better name. '
            'When null has a meaning: a method or a class for that case. '
            'Why it is odd, which no name can say: the /// of the method or '
            'field it is in. '
            'What is to be discussed: BUG: (it is wrong), TODO: (it is '
            'missing) or REFACTOR: (it works, but should be written another '
            'way).',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);

    registry.addCompilationUnit(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AvoidComments rule;
  final RuleContext context;

  static final _allowed = RegExp(
    r'^//\s*(BUG|TODO|REFACTOR|ignore|ignore_for_file):',
  );

  @override
  void visitCompilationUnit(CompilationUnit node) {
    if (!context.isInLibDir) {
      return;
    }

    int lineOf(int offset) => node.lineInfo.getLocation(offset).lineNumber;
    final documentation = _Documentation();

    node.accept(documentation);
    Token? token = node.beginToken;

    while (token != null) {
      final previous = token.previous;
      final codeLine = previous == null || previous.isEof
          ? 0
          : lineOf(previous.end);

      _checkCommentsBefore(
        token,
        lineOf: lineOf,
        codeLine: codeLine,
        documentation: documentation.tokens,
      );
      token = token.isEof ? null : token.next;
    }
  }

  // Lines of comment one after another are one comment, allowed or not as a
  // whole. One at the end of a line of code stands alone.
  void _checkCommentsBefore(
    Token token, {
    required int Function(int offset) lineOf,
    required int codeLine,
    required Set<Token> documentation,
  }) {
    var lineItGoesOnAt = -1;
    Token? comment = token.precedingComments;

    while (comment != null) {
      final line = lineOf(comment.offset);
      final isAfterCode = line == codeLine;

      final isAllowed =
          documentation.contains(comment) || _allowed.hasMatch(comment.lexeme);

      if (line != lineItGoesOnAt && !isAllowed) {
        rule.reportAtToken(comment);
      }

      lineItGoesOnAt = isAfterCode ? -1 : lineOf(comment.end) + 1;
      comment = comment.next;
    }
  }
}

/// The comments that document a class or a member. A `///` anywhere else is a
/// comment like any other.
class _Documentation extends RecursiveAstVisitor<void> {
  final Set<Token> tokens = {};

  @override
  void visitComment(Comment node) {
    if (node.parent is AnnotatedNode) {
      tokens.addAll(node.tokens);
    }

    super.visitComment(node);
  }
}
