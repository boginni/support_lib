import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/error/error.dart';

abstract class ArchitectureRule extends AnalysisRule {
  ArchitectureRule({
    required super.name,
    required super.description,
    required String problem,
    required String correction,
  }) : diagnosticCode = LintCode(
         name,
         namedProblem(name, problem),
         correctionMessage: correction,
       );

  /// Every message starts with the rule's name, so it is found in the
  /// README and turned off by it, whatever shows the message.
  static String namedProblem(String name, String problem) => '$name: $problem';

  @override
  final LintCode diagnosticCode;
}
