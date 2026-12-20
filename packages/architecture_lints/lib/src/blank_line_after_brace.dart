import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import 'architecture_rule.dart';

class BlankLineAfterBrace extends ArchitectureRule {
  BlankLineAfterBrace()
    : super(
        name: 'blank_line_after_brace',
        description:
            'A blank line follows every closing brace, unless what comes next '
            'closes too or goes on from it (else, catch, finally), or the '
            'brace ends a closure handed to a call: });',
        problem: 'There is no blank line after this brace.',
        correction: 'Add one.',
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) => registry.addCompilationUnit(this, _Visitor(this, context));
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final BlankLineAfterBrace rule;
  final RuleContext context;

  static const _goesOn = {
    '}', ')', ']', ',', ';', '.', '..', '?.', '?..', ':', '?', '??', //
    '&&', '||', '+', '-', '*', '/', '==', '!=', '=', '=>',
    'else', 'catch', 'on', 'finally', 'while',
  };

  @override
  void visitCompilationUnit(CompilationUnit node) {
    if (!context.isInLibDir) {
      return;
    }

    int lineOf(int offset) => node.lineInfo.getLocation(offset).lineNumber;

    for (
      Token token = node.beginToken;
      !token.isEof && !token.next!.isEof;
      token = token.next!
    ) {
      final startsItsLine =
          token.previous == null ||
          lineOf(token.previous!.end) < lineOf(token.offset);

      if (token.lexeme == '}' && startsItsLine) {
        _checkLineOf(token, lineOf);
      }
    }
  }

  void _checkLineOf(Token brace, int Function(int offset) lineOf) {
    final endsClosureInCall = brace.next!.lexeme == ')';

    if (endsClosureInCall) {
      return;
    }

    final braceLine = lineOf(brace.offset);
    Token lastOfLine = brace;

    while (lineOf(lastOfLine.next!.offset) == braceLine) {
      lastOfLine = lastOfLine.next!;
    }

    final endsHere = lastOfLine.lexeme == '}' || lastOfLine.lexeme == ';';
    final next = lastOfLine.next!;

    if (!endsHere || next.isEof || _goesOn.contains(next.lexeme)) {
      return;
    }

    Token? comment = next.precedingComments;

    while (comment != null && lineOf(comment.offset) == braceLine) {
      comment = comment.next;
    }

    if (lineOf((comment ?? next).offset) == braceLine + 1) {
      rule.reportAtToken(brace);
    }
  }
}
