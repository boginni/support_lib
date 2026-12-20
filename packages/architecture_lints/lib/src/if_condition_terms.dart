import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';

/// The checks an `if` condition is made of: what `&&` and `||` join, through
/// parentheses.
class IfConditionTerms {
  const IfConditionTerms(this.condition);

  final Expression condition;

  List<Expression> get terms {
    final expression = condition.unParenthesized;

    if (expression is BinaryExpression &&
        _isLogical(expression.operator.type)) {
      return [
        ...IfConditionTerms(expression.leftOperand).terms,
        ...IfConditionTerms(expression.rightOperand).terms,
      ];
    }

    return [expression];
  }

  static bool _isLogical(TokenType type) =>
      type == TokenType.AMPERSAND_AMPERSAND || type == TokenType.BAR_BAR;
}
