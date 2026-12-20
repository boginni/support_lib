import 'package:analyzer/dart/ast/ast.dart';

enum DocCommentKind {
  action,
  bool,
  thing;

  static DocCommentKind of(AnnotatedNode declaration) {
    final isAction =
        declaration is ConstructorDeclaration ||
        declaration is MethodDeclaration && declaration.isGetter == false ||
        declaration is FunctionDeclaration && declaration.isGetter == false;

    if (isAction) {
      return action;
    }

    final type = switch (declaration) {
      MethodDeclaration(:final returnType) => returnType,
      FunctionDeclaration(:final returnType) => returnType,
      FieldDeclaration(:final fields) => fields.type,
      TopLevelVariableDeclaration(:final variables) => variables.type,
      _ => null,
    };

    final isBool = type?.toSource() == 'bool';

    if (isBool) {
      return DocCommentKind.bool;
    }

    return thing;
  }
}

/// The text of a doc comment, by paragraph, as the shape rule reads it.
class DocCommentText {
  DocCommentText(Iterable<String> lines)
    : paragraphs = _paragraphsOf([
        for (final line in lines) line.replaceFirst(RegExp(r'^///\s?'), ''),
      ]);

  final List<String> paragraphs;

  static final _reference = RegExp(r'\[[A-Za-z_$][\w$.]*\]');
  static final _anchor = RegExp(
    r'\[[A-Za-z_$][\w$.]*\]|```|\{@(tool|template|macro|example)|'
    'https?://|^(QUIRK|MEASURED):',
  );
  static final _tag = RegExp('^(QUIRK|MEASURED):');
  static final _sentenceEnd = RegExp(r'[.!?]\s+[A-Z\[`]');
  static const _articles = {'A', 'An', 'The'};
  static const _notVerbs = {'This', 'Its', 'Is', 'Was', 'As', 'Us', 'Has'};

  bool get isAnchored => paragraphs.any(_anchor.hasMatch);

  String? shapeFailure({
    required DocCommentKind kind,
    required int maxSummaryWords,
  }) {
    final summary = paragraphs.first;
    final words = summary.split(RegExp(r'\s+'));
    final firstWord = words.first;
    final isTagged = _tag.hasMatch(summary);

    if (_sentenceEnd.hasMatch(summary)) {
      return 'the summary is more than one sentence; end it and leave a '
          'blank line before the rest';
    }

    if (words.length > maxSummaryWords) {
      return 'the summary has ${words.length} words, the most is '
          '$maxSummaryWords';
    }

    final hasLink = _reference.hasMatch(summary) || isTagged;

    if (hasLink == false) {
      return 'the summary has no [reference] to what it is about';
    }

    final startsRight = isTagged || _startsRight(firstWord, kind);

    if (startsRight == false) {
      return 'the summary starts with "$firstWord", not '
          '${_expectedStart(kind)}';
    }

    final unanchored = paragraphs
        .skip(1)
        .where((paragraph) => _anchor.hasMatch(paragraph) == false);

    if (unanchored.isNotEmpty) {
      return 'the paragraph "${_shortened(unanchored.first)}" carries no '
          '[reference], example, URL or tag';
    }

    return null;
  }

  static bool _startsRight(String firstWord, DocCommentKind kind) {
    switch (kind) {
      case DocCommentKind.bool:
        return firstWord == 'Whether';
      case DocCommentKind.thing:
        return _articles.contains(firstWord) || firstWord.startsWith('[');
      case DocCommentKind.action:
        final looksLikeVerb =
            firstWord.endsWith('s') && _notVerbs.contains(firstWord) == false;

        return looksLikeVerb;
    }
  }

  static String _expectedStart(DocCommentKind kind) => switch (kind) {
    DocCommentKind.bool => 'Whether',
    DocCommentKind.thing => 'A, An or The',
    DocCommentKind.action => 'a verb (Returns, Moves, Creates)',
  };

  static String _shortened(String paragraph) {
    final isShort = paragraph.length <= 40;

    if (isShort) {
      return paragraph;
    }

    return '${paragraph.substring(0, 40)}…';
  }

  static List<String> _paragraphsOf(List<String> lines) {
    final paragraphs = <String>[];
    final current = <String>[];
    var isInCode = false;

    for (final line in lines) {
      final isFence = line.trim().startsWith('```');

      if (isFence) {
        isInCode = isInCode == false;
      }

      final endsParagraph = line.trim().isEmpty && isInCode == false;

      if (endsParagraph) {
        _addJoined(paragraphs, current);

        continue;
      }

      current.add(line.trim());
    }

    _addJoined(paragraphs, current);

    return paragraphs;
  }

  static void _addJoined(List<String> paragraphs, List<String> current) {
    if (current.isEmpty) {
      return;
    }

    paragraphs.add(current.join(' '));
    current.clear();
  }
}
