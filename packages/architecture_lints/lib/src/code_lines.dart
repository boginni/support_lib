import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/source/line_info.dart';

// The lines of a piece of code, told apart by what is on them.
class CodeLines {
  CodeLines._({required this.code, required this.steps});

  factory CodeLines.between(Token first, Token last, LineInfo lineInfo) {
    int lineOf(int offset) => lineInfo.getLocation(offset).lineNumber;
    final codeLines = <int>{};
    final stepLines = <int>{};

    for (Token? token = first; token != null; token = token.next) {
      _addLines(codeLines, token, lineOf);

      final next = token.next;
      final isLastOnLine =
          token == last ||
          next == null ||
          lineOf(next.offset) != lineOf(token.offset);

      if (isLastOnLine && _endsStep(token)) {
        stepLines.add(lineOf(token.offset));
      }

      if (token == last) {
        break;
      }
    }

    return CodeLines._(code: codeLines.length, steps: stepLines.length);
  }

  factory CodeLines.of(AnnotatedNode node, LineInfo lineInfo) =>
      CodeLines.between(
        node.firstTokenAfterCommentAndMetadata,
        node.endToken,
        lineInfo,
      );

  static bool _endsStep(Token token) =>
      token.type == TokenType.SEMICOLON ||
      token.type == TokenType.CLOSE_CURLY_BRACKET;

  static void _addLines(
    Set<int> lines,
    Token token,
    int Function(int offset) lineOf,
  ) {
    for (var line = lineOf(token.offset); line <= lineOf(token.end); line++) {
      lines.add(line);
    }
  }

  /// Every line but the blank ones and the comments.
  final int code;

  /// The lines that end with `;` or `}`.
  final int steps;
}
