import 'package:dompetlog/core/app_color.dart';
import 'package:dompetlog/data/app_preferences.dart';
import 'package:dompetlog/data/repository/transaction_repository.dart';
import 'package:dompetlog/presentation/calculate_screen/widget/calculator_display_card.dart';
import 'package:dompetlog/presentation/calculate_screen/widget/calculator_keypad.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CalculateScreen extends StatefulWidget {
  const CalculateScreen({super.key});

  @override
  State<CalculateScreen> createState() => _CalculateScreenState();
}

class _CalculateScreenState extends State<CalculateScreen> {
  String _expression = '';
  double _lastValue = 0.0;
  String _resultText = 'Rp 0';
  double _currentBalance = 0.0;

  @override
  void initState() {
    super.initState();
    _loadCurrentBalance();
  }

  Future<void> _loadCurrentBalance() async {
    final summary = await TransactionRepository.instance.getSummary();
    if (!mounted) return;
    setState(() {
      _currentBalance =
          AppPreferences.initialBalance + (summary['balance'] ?? 0.0);
    });
  }

  String _formatRupiah(double value) {
    if (value.isNaN || value.isInfinite) return 'Rp 0';
    final bool isNeg = value < 0;
    final bool hasDecimal = (value % 1).abs() > 0.0001;

    if (hasDecimal) {
      final fixed = value.abs().toStringAsFixed(2);
      final parts = fixed.split('.');
      final intPart = parts[0].replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]}.',
      );
      return '${isNeg ? '-' : ''}Rp $intPart,${parts[1]}';
    }

    final intPart = value.abs().round().toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
    return '${isNeg ? '-' : ''}Rp $intPart';
  }

  void _onInput(String token) {
    const operators = ['+', '-', '×', '÷'];
    setState(() {
      if (operators.contains(token)) {
        if (_expression.isEmpty) {
          if (token == '-') {
            _expression = '-';
          }
          return;
        }
        final lastChar = _expression[_expression.length - 1];
        if (operators.contains(lastChar)) {
          _expression =
              _expression.substring(0, _expression.length - 1) + token;
          return;
        }
      }

      if (token == '000' &&
          (_expression.isEmpty ||
              operators.contains(_expression[_expression.length - 1]))) {
        return;
      }

      _expression += token;
      _previewCalculation();
    });
  }

  void _onClear() {
    setState(() {
      _expression = '';
      _lastValue = 0.0;
      _resultText = 'Rp 0';
    });
  }

  void _onBackspace() {
    if (_expression.isEmpty) return;
    setState(() {
      _expression = _expression.substring(0, _expression.length - 1);
      if (_expression.isEmpty) {
        _lastValue = 0.0;
        _resultText = 'Rp 0';
      } else {
        _previewCalculation();
      }
    });
  }

  void _previewCalculation() {
    final evaluated = _evaluateExpression(_expression);
    if (evaluated != null) {
      _lastValue = evaluated;
      _resultText = _formatRupiah(evaluated);
    }
  }

  void _onEquals() {
    if (_expression.isEmpty) return;
    final evaluated = _evaluateExpression(_expression);
    if (evaluated == null) return;

    setState(() {
      _lastValue = evaluated;
      _resultText = _formatRupiah(evaluated);
      _expression = evaluated == evaluated.roundToDouble()
          ? evaluated.toInt().toString()
          : evaluated.toString();
    });
  }

  double? _evaluateExpression(String raw) {
    String clean = raw.trim();
    if (clean.isEmpty) return 0.0;

    // Hilangkan operator trailing saat user masih mengetik
    while (clean.isNotEmpty &&
        const ['+', '-', '×', '÷'].contains(clean[clean.length - 1])) {
      clean = clean.substring(0, clean.length - 1);
    }
    if (clean.isEmpty || clean == '-') return null;

    // Tangani persentase sederhana (contoh: 50000+10% -> 50000+5000, atau 25% -> 0.25)
    clean = clean.replaceAllMapped(
      RegExp(r'(\d+(?:\.\d+)?)%'),
      (m) => ((double.tryParse(m[1]!) ?? 0) / 100.0).toString(),
    );

    final tokens = <String>[];
    final buffer = StringBuffer();

    for (int i = 0; i < clean.length; i++) {
      final ch = clean[i];
      final isUnaryMinus =
          ch == '-' && (i == 0 || const ['+', '-', '×', '÷'].contains(clean[i - 1]));

      if (const ['+', '×', '÷'].contains(ch) ||
          (ch == '-' && !isUnaryMinus)) {
        if (buffer.isNotEmpty) {
          tokens.add(buffer.toString());
          buffer.clear();
        }
        tokens.add(ch);
      } else {
        buffer.write(ch);
      }
    }
    if (buffer.isNotEmpty) {
      tokens.add(buffer.toString());
    }
    if (tokens.isEmpty) return null;

    // Tahap 1: perkalian dan pembagian
    final mulDivTokens = <String>[];
    int i = 0;
    while (i < tokens.length) {
      final t = tokens[i];
      if (t == '×' || t == '÷') {
        if (mulDivTokens.isEmpty || i + 1 >= tokens.length) return null;
        final left = double.tryParse(mulDivTokens.removeLast());
        final right = double.tryParse(tokens[i + 1]);
        if (left == null || right == null) return null;
        if (t == '÷' && right == 0) return null;

        final res = t == '×' ? left * right : left / right;
        mulDivTokens.add(res.toString());
        i += 2;
      } else {
        mulDivTokens.add(t);
        i++;
      }
    }

    // Tahap 2: penjumlahan dan pengurangan
    double? total = double.tryParse(mulDivTokens[0]);
    if (total == null) return null;

    int j = 1;
    while (j < mulDivTokens.length) {
      final op = mulDivTokens[j];
      if (j + 1 >= mulDivTokens.length) break;
      final nextVal = double.tryParse(mulDivTokens[j + 1]);
      if (nextVal == null) return null;

      if (op == '+') {
        total = total! + nextVal;
      } else if (op == '-') {
        total = total! - nextVal;
      }
      j += 2;
    }

    return total;
  }

  @override
  Widget build(BuildContext context) {
    final double remainingIfSpent = _currentBalance - _lastValue.abs();
    final String helperInfo = _lastValue > 0
        ? 'Jika dipakai belanja: sisa saldo ${_formatRupiah(remainingIfSpent)}'
        : 'Saldo saat ini: ${_formatRupiah(_currentBalance)}';

    return Scaffold(
      backgroundColor: AppColor.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
          child: Column(
            children: [
              // Header
              Row(
                children: [
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    child: InkWell(
                      onTap: () => context.pop(),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.black.withValues(alpha: 0.06),
                          ),
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Color(0xFF1A1D26),
                          size: 18,
                        ),
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Kalkulator',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF1A1D26),
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 44),
                ],
              ),

              const SizedBox(height: 18),

              // Display Hasil & Simulasi Saldo
              CalculatorDisplayCard(
                expression: _expression,
                resultText: _resultText,
                helperInfo: helperInfo,
                onUseResultAsTransaction: _lastValue > 0
                    ? () async {
                        await context.push(
                          '/transaction/add',
                          extra: _lastValue.round(),
                        );
                        await _loadCurrentBalance();
                      }
                    : null,
              ),

              const SizedBox(height: 18),

              // Keypad
              Expanded(
                child: CalculatorKeypad(
                  onInput: _onInput,
                  onClear: _onClear,
                  onBackspace: _onBackspace,
                  onEquals: _onEquals,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}