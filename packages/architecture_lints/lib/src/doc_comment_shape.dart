import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import 'doc_comment_text.dart';

/// QUIRK: the two messages come in turn on purpose. The first one does not
/// show the shape: a doc that points at nothing is first asked whether the
/// code could say it, and only one rewritten as documentation is shown how.
class DocCommentShape extends MultiAnalysisRule {
  DocCommentShape()
    : super(
        name: 'doc_comment_shape',
        description:
            'A doc comment (///) is documentation, as Flutter writes it, not a '
            'comment: a one-sentence summary that links to what it is about, '
            'then paragraphs that each link to something, show an example, or '
            'say what no code can (QUIRK:, MEASURED:).',
      );

  static const maxSummaryWords = 12;

  static const readsLikeComment = LintCode(
    'doc_comment_shape',
    'doc_comment_shape: This doc reads like a comment explaining the code. '
        'Would it be needed if the code read well? Try that first: a name '
        'that says it, a named local, smaller steps. Then delete it.',
    correctionMessage:
        "If it's still needed, rewrite it as documentation, as Flutter "
        'documents its code; it will be checked again.',
    uniqueName: 'doc_comment_shape_reads_like_comment',
  );

  static const badShape = LintCode(
    'doc_comment_shape',
    "doc_comment_shape: This doc isn't shaped like one: {0}.",
    correctionMessage:
        'A one-sentence summary of at most $maxSummaryWords words, starting '
        'with a verb for a method or constructor (Returns, Moves), Whether for '
        'a bool, or A, An or The for anything else, with a [reference] to '
        'what it is about (or a QUIRK: or MEASURED: tag). Then a blank line, '
        'and every other paragraph carries a [reference], an example (```, '
        '{@tool snippet}), a {@template} or {@macro}, a URL, or a QUIRK: or '
        'MEASURED: tag.',
    uniqueName: 'doc_comment_shape_bad_shape',
  );

  @override
  List<LintCode> get diagnosticCodes => const [readsLikeComment, badShape];

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addComment(this, _Visitor(this, context));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final DocCommentShape rule;
  final RuleContext context;

  @override
  void visitComment(Comment node) {
    final declaration = node.parent;
    final isSlashDoc = node.tokens.first.lexeme.startsWith('///');
    final isDocumentation = isSlashDoc && declaration is AnnotatedNode;

    if (context.isInLibDir == false || isDocumentation == false) {
      return;
    }

    final text = DocCommentText(node.tokens.map((token) => token.lexeme));

    if (text.isAnchored == false) {
      rule.reportAtNode(node, diagnosticCode: DocCommentShape.readsLikeComment);

      return;
    }

    final failure = text.shapeFailure(
      kind: DocCommentKind.of(declaration! as AnnotatedNode),
      maxSummaryWords: DocCommentShape.maxSummaryWords,
    );

    if (failure != null) {
      rule.reportAtNode(
        node,
        diagnosticCode: DocCommentShape.badShape,
        arguments: [failure],
      );
    }
  }
}
