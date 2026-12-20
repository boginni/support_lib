import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';

/// One of the checks a condition is made of (`IfConditionTerms`).
class ConditionCheck {
  const ConditionCheck(this.expression);

  final Expression expression;

  /// Names whose `!` reads at once and can't be renamed: Flutter's
  /// `mounted`, alone or as `context.mounted`.
  static const namesFineNegated = {'mounted'};

  static const comparisons = {
    TokenType.EQ_EQ,
    TokenType.BANG_EQ,
    TokenType.LT,
    TokenType.GT,
    TokenType.LT_EQ,
    TokenType.GT_EQ,
  };

  /// A `!` before it, unless before one of [namesFineNegated].
  bool get isNegation {
    final check = expression.unParenthesized;

    if (_isBang(check) == false) {
      return false;
    }

    final operand = (check as PrefixExpression).operand;

    return _isFineNegated(operand) == false;
  }

  /// A name or a property, a comparison of names and literals, or a type
  /// test: nothing called, computed or negated with `!` (but `!mounted`).
  /// A name may mean something negative (`limitReached`): only the operator
  /// is left out.
  bool get isPlain {
    final check = expression.unParenthesized;

    if (_isBang(check)) {
      return _isFineNegated((check as PrefixExpression).operand);
    }

    if (check is IsExpression) {
      return _isName(check.expression);
    }

    if (check is BinaryExpression) {
      final isComparison = comparisons.contains(check.operator.type);
      final comparesValues =
          _isValue(check.leftOperand) && _isValue(check.rightOperand);

      return isComparison && comparesValues;
    }

    return _isName(check) || check is BooleanLiteral;
  }

  static bool _isBang(Expression check) =>
      check is PrefixExpression && check.operator.type == TokenType.BANG;

  static bool _isFineNegated(Expression operand) {
    final name = operand.unParenthesized;
    final lastName = switch (name) {
      SimpleIdentifier() => name.name,
      PrefixedIdentifier() => name.identifier.name,
      PropertyAccess() => name.propertyName.name,
      _ => null,
    };

    return _isName(name) && namesFineNegated.contains(lastName);
  }

  /// `a`, `a.b`, `this.a`, `a?.b`, `a!.b`: a chain of names, nothing called.
  static bool _isName(Expression expression) {
    final name = expression.unParenthesized;

    if (name is SimpleIdentifier || name is PrefixedIdentifier) {
      return true;
    }

    if (name is ThisExpression) {
      return true;
    }

    if (name is PropertyAccess) {
      final target = name.target;

      return target != null && _isName(target);
    }

    if (name is PostfixExpression) {
      final isNullAssertion = name.operator.type == TokenType.BANG;

      return isNullAssertion && _isName(name.operand);
    }

    return false;
  }

  static bool _isValue(Expression expression) {
    final value = expression.unParenthesized;

    if (_isName(value)) {
      return true;
    }

    if (value is PrefixExpression) {
      final isMinus = value.operator.type == TokenType.MINUS;

      return isMinus && _isNumber(value.operand);
    }

    return value is NullLiteral ||
        value is BooleanLiteral ||
        _isNumber(value) ||
        value is SimpleStringLiteral;
  }

  static bool _isNumber(Expression value) =>
      value is IntegerLiteral || value is DoubleLiteral;
}
