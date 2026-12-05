import 'package:flutter/material.dart';
import 'package:enatsafe/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/security/concealment_controller.dart';
import '../../core/security/pin_service.dart';
import '../../core/theme/app_theme.dart';

/// Screen 0: Fully working decoy calculator.
/// Typing the real PIN + '=' unlocks the private space.
/// Typing the duress PIN + '=' stays in the decoy without revealing anything.
class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({super.key});

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> {
  String _currentInput = '0';
  String _expression = '';
  double? _firstOperand;
  String? _pendingOperator;
  bool _shouldResetInput = false;
  int _lastExitNonce = -1;

  void _resetAll() {
    _currentInput = '0';
    _expression = '';
    _firstOperand = null;
    _pendingOperator = null;
    _shouldResetInput = false;
  }

  void _onDigit(String digit) {
    setState(() {
      if (_shouldResetInput) {
        _currentInput = digit == '.' ? '0.' : digit;
        _shouldResetInput = false;
        return;
      }
      if (digit == '.') {
        if (!_currentInput.contains('.')) {
          _currentInput = '$_currentInput.';
        }
        return;
      }
      if (_currentInput == '0') {
        _currentInput = digit;
      } else if (_currentInput.length < 12) {
        _currentInput = '$_currentInput$digit';
      }
    });
  }

  void _onToggleSign() {
    setState(() {
      if (_currentInput == '0') return;
      if (_currentInput.startsWith('-')) {
        _currentInput = _currentInput.substring(1);
      } else {
        _currentInput = '-$_currentInput';
      }
    });
  }

  void _onPercent() {
    setState(() {
      final val = double.tryParse(_currentInput);
      if (val == null) return;
      _currentInput = _formatNumber(val / 100);
    });
  }

  void _onOperator(String op) {
    setState(() {
      final currentVal = double.tryParse(_currentInput) ?? 0;
      if (_firstOperand != null && _pendingOperator != null && !_shouldResetInput) {
        final computed = _compute(_firstOperand!, currentVal, _pendingOperator!);
        _firstOperand = computed;
        _currentInput = _formatNumber(computed);
      } else {
        _firstOperand = currentVal;
      }
      _pendingOperator = op;
      _expression = '${_formatDisplay(_formatNumber(_firstOperand!))} $op';
      _shouldResetInput = true;
    });
  }

  Future<void> _onEquals() async {
    final rawInput = _currentInput;

    // Check secret PIN only when user typed a clean number and pressed '='
    if (_pendingOperator == null && !rawInput.contains('.')) {
      if (rawInput == '911' || rawInput == '991' || rawInput == '112' || rawInput == '999') {
        setState(_resetAll);
        context.push('/sos');
        return;
      }
      if (rawInput == '777' || rawInput == '888') {
        setState(_resetAll);
        context.push('/staff');
        return;
      }
      final match = await ref
          .read(concealmentProvider.notifier)
          .submitCalculatorPin(rawInput);

      if (!mounted) return;
      if (match == PinMatch.real) {
        setState(_resetAll);
        context.go('/welcome');
        return;
      } else if (match == PinMatch.duress) {
        setState(_resetAll);
        return;
      }
    }

    if (_firstOperand != null && _pendingOperator != null) {
      final secondVal = double.tryParse(_currentInput) ?? 0;
      final result = _compute(_firstOperand!, secondVal, _pendingOperator!);
      setState(() {
        _expression =
            '${_formatDisplay(_formatNumber(_firstOperand!))} $_pendingOperator ${_formatDisplay(_currentInput)}';
        _currentInput = _formatNumber(result);
        _firstOperand = null;
        _pendingOperator = null;
        _shouldResetInput = true;
      });
    }
  }

  double _compute(double a, double b, String op) {
    switch (op) {
      case '+':
        return a + b;
      case '−':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        return b == 0 ? 0 : a / b;
      default:
        return b;
    }
  }

  String _formatNumber(double value) {
    if (value.isNaN || value.isInfinite) return 'Error';
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    var str = value.toStringAsFixed(6);
    str = str.replaceFirst(RegExp(r'0+$'), '');
    str = str.replaceFirst(RegExp(r'\.$'), '');
    return str;
  }

  String _formatDisplay(String raw) {
    if (raw == 'Error') return raw;
    final parts = raw.split('.');
    final intPart = parts[0];
    final neg = intPart.startsWith('-');
    final digits = neg ? intPart.substring(1) : intPart;
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final posFromEnd = digits.length - i;
      if (i > 0 && posFromEnd % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(digits[i]);
    }
    final formattedInt = neg ? '-${buffer.toString()}' : buffer.toString();
    return parts.length > 1 ? '$formattedInt.${parts[1]}' : formattedInt;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final exitNonce = ref.watch(concealmentProvider.select((s) => s.exitNonce));
    if (exitNonce != _lastExitNonce) {
      _lastExitNonce = exitNonce;
      if (_currentInput != '0' || _expression.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) setState(_resetAll);
        });
      }
    }

    return Scaffold(
      backgroundColor: EnatColors.calcBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            children: [
              // Top utility bar with readily available Emergency SOS trigger
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'DEG',
                      style: TextStyle(
                        color: EnatColors.calcMutedText.withOpacity(0.5),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    InkWell(
                      key: const Key('calc_sos_button'),
                      onTap: () => context.push('/sos'),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: EnatColors.calcButtonDark.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: EnatColors.calcMutedText.withOpacity(0.35),
                            width: 1.0,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.help_outline_rounded,
                              color: EnatColors.calcMutedText,
                              size: 14,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              l10n.helpWithMath,
                              style: const TextStyle(
                                color: EnatColors.calcMutedText,
                                fontWeight: FontWeight.w500,
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Display area
              Expanded(
                flex: 3,
                child: Container(
                  width: double.infinity,
                  alignment: Alignment.bottomRight,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (_expression.isNotEmpty)
                        Text(
                          _expression,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: EnatTheme.bodyStyle(
                            size: 20,
                            color: EnatColors.calcMutedText,
                          ),
                        ),
                      const SizedBox(height: 6),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          _formatDisplay(_currentInput),
                          key: const Key('calc_display'),
                          style: EnatTheme.bodyStyle(
                            size: 62,
                            weight: FontWeight.w400,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Keypad
              Expanded(
                flex: 5,
                child: Column(
                  children: [
                    _buildRow([
                      _CalcBtn('AC', () => setState(_resetAll)),
                      _CalcBtn('+/-', _onToggleSign),
                      _CalcBtn('%', _onPercent),
                      _CalcBtn('÷', () => _onOperator('÷'), isOperator: true),
                    ]),
                    _buildRow([
                      _CalcBtn('7', () => _onDigit('7')),
                      _CalcBtn('8', () => _onDigit('8')),
                      _CalcBtn('9', () => _onDigit('9')),
                      _CalcBtn('×', () => _onOperator('×'), isOperator: true),
                    ]),
                    _buildRow([
                      _CalcBtn('4', () => _onDigit('4')),
                      _CalcBtn('5', () => _onDigit('5')),
                      _CalcBtn('6', () => _onDigit('6')),
                      _CalcBtn('−', () => _onOperator('−'), isOperator: true),
                    ]),
                    _buildRow([
                      _CalcBtn('1', () => _onDigit('1')),
                      _CalcBtn('2', () => _onDigit('2')),
                      _CalcBtn('3', () => _onDigit('3')),
                      _CalcBtn('+', () => _onOperator('+'), isOperator: true),
                    ]),
                    _buildBottomRow(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(List<_CalcBtn> buttons) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: buttons
              .map(
                (b) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: _CalculatorButtonWidget(btn: b),
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  Widget _buildBottomRow() {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: _CalculatorButtonWidget(
                  btn: _CalcBtn('0', () => _onDigit('0'), isZero: true),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: _CalculatorButtonWidget(
                  btn: _CalcBtn('.', () => _onDigit('.')),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: _CalculatorButtonWidget(
                  btn: _CalcBtn('=', _onEquals, isOperator: true),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalcBtn {
  final String label;
  final VoidCallback onTap;
  final bool isOperator;
  final bool isZero;

  const _CalcBtn(
    this.label,
    this.onTap, {
    this.isOperator = false,
    this.isZero = false,
  });
}

class _CalculatorButtonWidget extends StatelessWidget {
  final _CalcBtn btn;

  const _CalculatorButtonWidget({required this.btn});

  @override
  Widget build(BuildContext context) {
    final bgColor =
        btn.isOperator ? EnatColors.calcOperatorPurple : EnatColors.calcButtonDark;

    return Semantics(
      button: true,
      label: btn.label,
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(40),
        child: InkWell(
          onTap: btn.onTap,
          borderRadius: BorderRadius.circular(40),
          child: Container(
            height: double.infinity,
            alignment: btn.isZero ? Alignment.centerLeft : Alignment.center,
            padding: btn.isZero
                ? const EdgeInsets.only(left: 28)
                : EdgeInsets.zero,
            child: Text(
              btn.label,
              style: EnatTheme.bodyStyle(
                size: btn.isOperator ? 28 : 24,
                weight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

