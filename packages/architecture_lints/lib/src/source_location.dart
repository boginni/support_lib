import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';

extension SourceLocation on RuleContext {
  String get path => currentUnit!.file.path.replaceAll(r'\', '/');

  String get fileName => path.split('/').last;

  bool isInFolder(String folder) => isInLibDir && path.contains('/$folder/');

  bool isInLayer(String layer) => isInFolder('lib/src/$layer');

  bool get isEntityOrModel =>
      isInFolder('dto/entities') || isInFolder('dto/models');

  /// A comment above the next statement belongs to it: the blank line comes
  /// before the comment.
  bool hasBlankLineBetween(Statement previous, Statement next) {
    final lineInfo = currentUnit!.unit.lineInfo;

    int lineOf(int offset) => lineInfo.getLocation(offset).lineNumber;

    final lastLine = lineOf(previous.end);

    Token? comment = next.beginToken.precedingComments;

    while (comment != null && lineOf(comment.offset) == lastLine) {
      comment = comment.next;
    }

    return lineOf((comment ?? next.beginToken).offset) > lastLine + 1;
  }

  bool isOwnLibrary(Uri? uri) =>
      uri != null &&
      uri.isScheme('package') &&
      uri.pathSegments.first == libraryElement?.uri.pathSegments.firstOrNull;
}
