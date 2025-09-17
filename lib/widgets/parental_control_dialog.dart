import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class ParentalControlDialog extends StatefulWidget {
  final bool Function(String pin) onPinEntered;

  const ParentalControlDialog({
    super.key,
    required this.onPinEntered,
  });

  @override
  State<ParentalControlDialog> createState() => _ParentalControlDialogState();
}

class _ParentalControlDialogState extends State<ParentalControlDialog>
    with SingleTickerProviderStateMixin {
  final List<TextEditingController> _controllers = List.generate(
    4,
    (index) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(
    4,
    (index) => FocusNode(),
  );
  
  late AnimationController _animationController;
  late Animation<double> _shakeAnimation;
  
  bool _isVerifying = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _shakeAnimation = Tween<double>(
      begin: 0,
      end: 10,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticIn,
    ));
    
    // Auto-focus first field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNodes[0].requestFocus();
    });
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final focusNode in _focusNodes) {
      focusNode.dispose();
    }
    _animationController.dispose();
    super.dispose();
  }

  String get _pin => _controllers.map((c) => c.text).join();

  Future<void> _verifyPin() async {
    if (_pin.length != 4) return;
    
    setState(() {
      _isVerifying = true;
      _hasError = false;
    });

    // Simulate verification delay
    await Future.delayed(const Duration(milliseconds: 300));

    final isValid = widget.onPinEntered(_pin);
    
    if (isValid) {
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } else {
      setState(() {
        _hasError = true;
        _isVerifying = false;
      });
      
      _animationController.forward().then((_) {
        _animationController.reverse();
      });
      
      // Clear PIN after error
      for (final controller in _controllers) {
        controller.clear();
      }
      _focusNodes[0].requestFocus();
      
      // Haptic feedback
      HapticFeedback.vibrate();
    }
  }

  void _onDigitChanged(int index, String value) {
    if (value.length == 1) {
      // Move to next field
      if (index < 3) {
        _focusNodes[index + 1].requestFocus();
      }
      
      // Auto-verify when PIN is complete
      if (index == 3 && _pin.length == 4) {
        _verifyPin();
      }
    } else if (value.isEmpty && index > 0) {
      // Move to previous field when deleting
      _focusNodes[index - 1].requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_shakeAnimation.value, 0),
          child: AlertDialog(
            backgroundColor: AppTheme.surfaceColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Column(
              children: [
                Icon(
                  Icons.lock_outline,
                  size: 48,
                  color: _hasError ? AppTheme.errorColor : AppTheme.primaryColor,
                ),
                const SizedBox(height: 16),
                Text(
                  'Contrôle parental',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Entrez le code PIN pour accéder à cette chaîne',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 24),
                
                // PIN Input Fields
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(4, (index) {
                    return Container(
                      width: 50,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppTheme.backgroundColor,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _hasError 
                              ? AppTheme.errorColor
                              : _controllers[index].text.isNotEmpty
                                  ? AppTheme.primaryColor
                                  : AppTheme.textSecondary.withOpacity(0.3),
                          width: 2,
                        ),
                      ),
                      child: TextField(
                        controller: _controllers[index],
                        focusNode: _focusNodes[index],
                        enabled: !_isVerifying,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(1),
                        ],
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: (value) => _onDigitChanged(index, value),
                        obscureText: true,
                        obscuringCharacter: '●',
                      ),
                    );
                  }),
                ),
                
                if (_hasError) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: AppTheme.errorColor,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Code PIN incorrect',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.errorColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                
                if (_isVerifying) ...[
                  const SizedBox(height: 16),
                  const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                  ),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: _isVerifying 
                    ? null 
                    : () => Navigator.of(context).pop(false),
                child: const Text('Annuler'),
              ),
              ElevatedButton(
                onPressed: _isVerifying || _pin.length != 4 
                    ? null 
                    : _verifyPin,
                child: _isVerifying 
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                        ),
                      )
                    : const Text('Valider'),
              ),
            ],
          ),
        );
      },
    );
  }
}