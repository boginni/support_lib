import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/element/type.dart';

import 'architecture_rule.dart';
import 'named_variable_visitor.dart';
import 'words_without_noun.dart';

class NameWhatItIs extends ArchitectureRule {
  NameWhatItIs()
    : super(
        name: 'name_what_it_is',
        description:
            'A name has a noun that says what the variable holds, and not '
            'one that fits anything (value, key, data, item); a bool asks '
            'a question (isOn, hasNotes). Also what a pattern takes from a '
            'field: MapEntry(:key, :value).',
        problem: "'{0}' does not say what it holds: {0} what?",
        correction:
            "Add the noun: 'savedSettings' for 'saved', 'leftHand' for 'left'. Say "
            'what is in it, not Data, Value or Info. A bool starts with is, '
            "has, can, should, was, does, will or needs: 'isOn' for 'on'.",
      );

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);

    registry.addVariableDeclaration(this, visitor);
    registry.addDeclaredIdentifier(this, visitor);
    registry.addDeclaredVariablePattern(this, visitor);
    registry.addRegularFormalParameter(this, visitor);
  }
}

class _Visitor extends NamedVariableVisitor {
  _Visitor(this.rule, this.context);

  final NameWhatItIs rule;
  final RuleContext context;

  @override
  void checkVariable(Token name, DartType? type) {
    final word = name.lexeme.replaceFirst(RegExp('^_+'), '');

    if (word.isEmpty) {
      return;
    }

    final isBool = type?.isDartCoreBool ?? false;
    final firstWord = RegExp('^[a-z]+').stringMatch(word) ?? '';
    final asksQuestion = questionWords.contains(firstWord) && word != firstWord;

    final isBannedWord =
        wordsWithoutNoun.contains(word) || emptyNouns.contains(word);
    final saysNothing = isBannedWord && !wordsFineAlone.contains(word);
    final failsItsType = isBool ? asksQuestion == false : saysNothing;

    if (context.isInLibDir && failsItsType) {
      rule.reportAtToken(name, arguments: [name.lexeme]);
    }
  }

  @override
  void checkParameter(
    Token name,
    DartType? type, {
    required bool isNamed,
    required bool isOfOneLineClosure,
    required bool isOfSetter,
  }) {
    final isBool = type?.isDartCoreBool ?? false;
    final isEmptyNounInClosure =
        isOfOneLineClosure && emptyNouns.contains(name.lexeme);

    if (isEmptyNounInClosure && isBool == false) {
      return;
    }

    checkVariable(name, type);
  }

  @override
  void checkFieldName(Token name, DartType? type) => checkVariable(name, type);
}
