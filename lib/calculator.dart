/// Pure calculator logic, independent of the UI so it can be unit tested.
class Calculator {
  String _display = '0';
  double? _accumulator;
  String? _pendingOp;
  bool _startNewNumber = true;

  String get display => _display;

  /// The pending expression shown above the main display, e.g. "12 +".
  String get expression =>
      _accumulator == null || _pendingOp == null
          ? ''
          : '${_format(_accumulator!)} $_pendingOp';

  void inputDigit(String digit) {
    if (_display == 'Error') clear();
    if (_startNewNumber || _display == '0') {
      _display = digit;
      _startNewNumber = false;
    } else if (_display.replaceAll(RegExp(r'[-.]'), '').length < 15) {
      _display += digit;
    }
  }

  void inputDecimal() {
    if (_display == 'Error') clear();
    if (_startNewNumber) {
      _display = '0.';
      _startNewNumber = false;
    } else if (!_display.contains('.')) {
      _display += '.';
    }
  }

  void setOperator(String op) {
    if (_display == 'Error') return;
    if (_pendingOp != null && !_startNewNumber) {
      _evaluate();
      if (_display == 'Error') return;
    } else {
      _accumulator = double.parse(_display);
    }
    _pendingOp = op;
    _startNewNumber = true;
  }

  void equals() {
    if (_pendingOp == null || _display == 'Error') return;
    _evaluate();
    _pendingOp = null;
    _accumulator = null;
    _startNewNumber = true;
  }

  void clear() {
    _display = '0';
    _accumulator = null;
    _pendingOp = null;
    _startNewNumber = true;
  }

  void backspace() {
    if (_startNewNumber || _display == 'Error') return;
    _display = _display.length > 1 && _display != '-0'
        ? _display.substring(0, _display.length - 1)
        : '0';
    if (_display == '-') _display = '0';
  }

  void toggleSign() {
    if (_display == '0' || _display == 'Error') return;
    _display =
        _display.startsWith('-') ? _display.substring(1) : '-$_display';
  }

  void percent() {
    if (_display == 'Error') return;
    _display = _format(double.parse(_display) / 100);
    _startNewNumber = true;
  }

  void _evaluate() {
    final a = _accumulator ?? 0;
    final b = double.parse(_display);
    double result;
    switch (_pendingOp) {
      case '+':
        result = a + b;
      case '−':
        result = a - b;
      case '×':
        result = a * b;
      case '÷':
        if (b == 0) {
          _display = 'Error';
          _accumulator = null;
          _pendingOp = null;
          _startNewNumber = true;
          return;
        }
        result = a / b;
      default:
        result = b;
    }
    _accumulator = result;
    _display = _format(result);
    _startNewNumber = true;
  }

  static String _format(double value) {
    if (value.isNaN || value.isInfinite) return 'Error';
    if (value == value.truncateToDouble() && value.abs() < 1e15) {
      return value.toInt().toString();
    }
    var s = value.toStringAsPrecision(12);
    if (s.contains('.') && !s.contains('e')) {
      s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
    }
    return s;
  }
}
