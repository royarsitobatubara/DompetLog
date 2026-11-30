import 'package:dompetlog/core/app_color.dart';
import 'package:flutter/material.dart';

class CalculatorKeypad extends StatelessWidget {
  final ValueChanged<String> onInput;
  final VoidCallback onClear;
  final VoidCallback onBackspace;
  final VoidCallback onEquals;

  const CalculatorKeypad({
    super.key,
    required this.onInput,
    required this.onClear,
    required this.onBackspace,
    required this.onEquals,
  });

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['C', '⌫', '%', '÷'],
      ['7', '8', '9', '×'],
      ['4', '5', '6', '-'],
      ['1', '2', '3', '+'],
      ['000', '0', '.', '='],
    ];

    return Column(
      children: List.generate(rows.length, (rowIndex) {
        final row = rows[rowIndex];
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: rowIndex == rows.length - 1 ? 0 : 10),
            child: Row(
              children: List.generate(row.length, (colIndex) {
                final label = row[colIndex];
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: colIndex == row.length - 1 ? 0 : 10,
                    ),
                    child: _KeypadButton(
                      label: label,
                      onTap: () => _handlePress(label),
                    ),
                  ),
                );
              }),
            ),
          ),
        );
      }),
    );
  }

  void _handlePress(String label) {
    if (label == 'C') {
      onClear();
    } else if (label == '⌫') {
      onBackspace();
    } else if (label == '=') {
      onEquals();
    } else {
      onInput(label);
    }
  }
}

class _KeypadButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _KeypadButton({
    required this.label,
    required this.onTap,
  });

  bool get _isOperator => const ['÷', '×', '-', '+'].contains(label);
  bool get _isUtility => const ['C', '⌫', '%'].contains(label);
  bool get _isEquals => label == '=';

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color textColor;

    if (_isEquals) {
      bgColor = const Color(0xFFEE6C00);
      textColor = AppColor.white;
    } else if (_isOperator) {
      bgColor = const Color(0xFF4346E3).withValues(alpha: 0.12);
      textColor = const Color(0xFF4346E3);
    } else if (_isUtility) {
      bgColor = const Color(0xFFF1F3F6);
      textColor = label == 'C'
          ? const Color(0xFFEF4444)
          : const Color(0xFF1A1D26);
    } else {
      bgColor = const Color(0xFFF8FAFC);
      textColor = const Color(0xFF1A1D26);
    }

    return SizedBox.expand(
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Center(
            child: label == '⌫'
                ? Icon(
                    Icons.backspace_outlined,
                    color: textColor,
                    size: 20,
                  )
                : Text(
                    label,
                    style: TextStyle(
                      color: textColor,
                      fontSize: _isOperator || _isEquals ? 21 : 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}