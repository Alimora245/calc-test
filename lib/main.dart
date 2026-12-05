import 'package:flutter/material.dart';

import 'calculator.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orange,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

enum _Kind { digit, operator, function }

class _Key {
  const _Key(this.label, this.kind, {this.flex = 1});
  final String label;
  final _Kind kind;
  final int flex;
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _calc = Calculator();

  static const _rows = [
    [
      _Key('C', _Kind.function),
      _Key('±', _Kind.function),
      _Key('%', _Kind.function),
      _Key('÷', _Kind.operator),
    ],
    [
      _Key('7', _Kind.digit),
      _Key('8', _Kind.digit),
      _Key('9', _Kind.digit),
      _Key('×', _Kind.operator),
    ],
    [
      _Key('4', _Kind.digit),
      _Key('5', _Kind.digit),
      _Key('6', _Kind.digit),
      _Key('−', _Kind.operator),
    ],
    [
      _Key('1', _Kind.digit),
      _Key('2', _Kind.digit),
      _Key('3', _Kind.digit),
      _Key('+', _Kind.operator),
    ],
    [
      _Key('0', _Kind.digit, flex: 2),
      _Key('.', _Kind.digit),
      _Key('=', _Kind.operator),
    ],
  ];

  void _onPressed(String label) {
    setState(() {
      switch (label) {
        case 'C':
          _calc.clear();
        case '±':
          _calc.toggleSign();
        case '%':
          _calc.percent();
        case '.':
          _calc.inputDecimal();
        case '=':
          _calc.equals();
        case '+' || '−' || '×' || '÷':
          _calc.setOperator(label);
        default:
          _calc.inputDigit(label);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Expanded(
                child: GestureDetector(
                  // Swipe left/right on the display to delete the last digit.
                  onHorizontalDragEnd: (_) => setState(_calc.backspace),
                  child: Container(
                    alignment: Alignment.bottomRight,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _calc.expression,
                          style: TextStyle(
                            fontSize: 24,
                            color: Colors.white54,
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _calc.display,
                            key: const Key('display'),
                            maxLines: 1,
                            style: const TextStyle(
                              fontSize: 72,
                              fontWeight: FontWeight.w300,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              for (final row in _rows)
                Row(
                  children: [
                    for (final key in row)
                      Expanded(
                        flex: key.flex,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: _CalcButton(
                            label: key.label,
                            color: switch (key.kind) {
                              _Kind.digit => const Color(0xFF333333),
                              _Kind.operator => scheme.primary,
                              _Kind.function => const Color(0xFFA5A5A5),
                            },
                            textColor: switch (key.kind) {
                              _Kind.digit => Colors.white,
                              _Kind.operator => scheme.onPrimary,
                              _Kind.function => Colors.black,
                            },
                            onPressed: () => _onPressed(key.label),
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalcButton extends StatelessWidget {
  const _CalcButton({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 72,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(36)),
          padding: EdgeInsets.zero,
        ),
        child: Text(label, style: const TextStyle(fontSize: 30)),
      ),
    );
  }
}
