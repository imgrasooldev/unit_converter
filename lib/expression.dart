/// Evaluates a calculator expression such as `2+3×4`, `(10-2)÷4` or `50%`.
///
/// Accepts `+ - × ÷ * / ( ) %`, decimals and unary minus. Trailing operators
/// and unclosed brackets are forgiven, so a half-typed expression still shows
/// a live result. Returns null when the text cannot be evaluated.
double? evaluateExpression(String input) {
  var text = input
      .replaceAll(' ', '')
      .replaceAll(',', '')
      .replaceAll('×', '*')
      .replaceAll('÷', '/')
      .replaceAll('−', '-');
  while (text.isNotEmpty && '+-*/('.contains(text[text.length - 1])) {
    text = text.substring(0, text.length - 1);
  }
  if (text.isEmpty) {
    return null;
  }
  final open = '('.allMatches(text).length - ')'.allMatches(text).length;
  if (open > 0) {
    text += ')' * open;
  }
  try {
    final parser = _Parser(text);
    final value = parser.parseExpression();
    if (!parser.isDone) {
      return null;
    }
    return value.isFinite ? value : null;
  } on FormatException {
    return null;
  }
}

/// Whether [input] is more than a plain number, so it is worth showing the
/// expression above its result.
bool isCalculation(String input) =>
    RegExp(r'[+×÷*/()%]|.[-−]').hasMatch(input.replaceAll(' ', ''));

class _Parser {
  _Parser(this.text);

  final String text;
  int _position = 0;

  bool get isDone => _position == text.length;

  String? get _peek => isDone ? null : text[_position];

  double parseExpression() {
    var value = _parseTerm();
    while (_peek == '+' || _peek == '-') {
      final operator = text[_position++];
      final right = _parseTerm();
      value = operator == '+' ? value + right : value - right;
    }
    return value;
  }

  double _parseTerm() {
    var value = _parseFactor();
    while (_peek == '*' || _peek == '/') {
      final operator = text[_position++];
      final right = _parseFactor();
      value = operator == '*' ? value * right : value / right;
    }
    return value;
  }

  double _parseFactor() {
    if (_peek == '-') {
      _position++;
      return -_parseFactor();
    }
    if (_peek == '+') {
      _position++;
      return _parseFactor();
    }
    var value = _parsePrimary();
    while (_peek == '%') {
      _position++;
      value /= 100;
    }
    return value;
  }

  double _parsePrimary() {
    if (_peek == '(') {
      _position++;
      final value = parseExpression();
      if (_peek != ')') {
        throw const FormatException('Missing )');
      }
      _position++;
      return value;
    }
    final start = _position;
    while (!isDone && RegExp(r'[0-9.]').hasMatch(text[_position])) {
      _position++;
    }
    final number = double.tryParse(text.substring(start, _position));
    if (number == null) {
      throw const FormatException('Expected a number');
    }
    return number;
  }
}
