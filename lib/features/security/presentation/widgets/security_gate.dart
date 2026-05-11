import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/security_provider.dart';

class SecurityGate extends ConsumerWidget {
  final Widget child;

  const SecurityGate({required this.child, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final securityState = ref.watch(securityProvider);

    return securityState.when(
      loading: () => const _SecurityLoadingScreen(),
      error: (error, stackTrace) => _SecurityErrorScreen(error: error),
      data: (state) {
        if (state.isUnlocked) {
          return child;
        }

        return _PinLockScreen(securityState: state);
      },
    );
  }
}

class _SecurityLoadingScreen extends StatelessWidget {
  const _SecurityLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class _SecurityErrorScreen extends StatelessWidget {
  final Object error;

  const _SecurityErrorScreen({required this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'Security failed to initialize.\n$error',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

class _PinLockScreen extends ConsumerStatefulWidget {
  final SecurityState securityState;

  const _PinLockScreen({required this.securityState});

  @override
  ConsumerState<_PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends ConsumerState<_PinLockScreen> {
  String _input = '';
  String? _pendingPin;
  String? _message;
  bool _isSubmitting = false;

  bool get _isSetup => !widget.securityState.isConfigured;

  String get _title {
    if (!_isSetup) return 'Enter PIN';
    return _pendingPin == null ? 'Create PIN' : 'Confirm PIN';
  }

  String get _subtitle {
    if (!_isSetup) return 'Unlock your finance tracker';
    return _pendingPin == null
        ? 'Secure the app with a 4-digit PIN'
        : 'Re-enter the PIN to finish setup';
  }

  @override
  void didUpdateWidget(covariant _PinLockScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.securityState.isConfigured !=
        widget.securityState.isConfigured) {
      _input = '';
      _pendingPin = null;
      _message = null;
      _isSubmitting = false;
    }
  }

  Future<void> _appendDigit(String digit) async {
    if (_isSubmitting || _input.length >= 4) return;

    setState(() => _input += digit);
    if (_input.length == 4) {
      await _submitPin(_input);
    }
  }

  void _deleteDigit() {
    if (_isSubmitting || _input.isEmpty) return;
    setState(() {
      _input = _input.substring(0, _input.length - 1);
      _message = null;
    });
  }

  Future<void> _submitPin(String pin) async {
    setState(() {
      _isSubmitting = true;
      _message = null;
    });

    if (_isSetup) {
      await _handleSetup(pin);
      return;
    }

    final isUnlocked = await ref.read(securityProvider.notifier).unlock(pin);
    if (!mounted || isUnlocked) return;

    setState(() {
      _input = '';
      _message = widget.securityState.failedAttempts >= 2
          ? 'PIN is incorrect. Check the code and try again.'
          : 'PIN is incorrect.';
      _isSubmitting = false;
    });
  }

  Future<void> _handleSetup(String pin) async {
    if (_pendingPin == null) {
      setState(() {
        _pendingPin = pin;
        _input = '';
        _isSubmitting = false;
      });
      return;
    }

    if (_pendingPin != pin) {
      setState(() {
        _pendingPin = null;
        _input = '';
        _message = 'PIN does not match. Create a new PIN.';
        _isSubmitting = false;
      });
      return;
    }

    await ref.read(securityProvider.notifier).createPin(pin);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Icon(
                      Icons.lock_rounded,
                      color: colors.onPrimaryContainer,
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    _title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _subtitle,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 36),
                  _buildPinDots(colors),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 24,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: _message == null
                          ? const SizedBox.shrink()
                          : Text(
                              _message!,
                              key: ValueKey(_message),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colors.error,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildKeypad(theme, colors),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPinDots(ColorScheme colors) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        final isFilled = index < _input.length;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          margin: const EdgeInsets.symmetric(horizontal: 8),
          width: isFilled ? 18 : 14,
          height: isFilled ? 18 : 14,
          decoration: BoxDecoration(
            color: isFilled ? colors.primary : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(
              color: isFilled ? colors.primary : colors.outlineVariant,
              width: 2,
            ),
          ),
        );
      }),
    );
  }

  Widget _buildKeypad(ThemeData theme, ColorScheme colors) {
    const keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', 'del'];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: keys.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 1.45,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemBuilder: (context, index) {
        final key = keys[index];
        if (key.isEmpty) return const SizedBox.shrink();
        if (key == 'del') {
          return _KeypadButton(
            enabled: !_isSubmitting && _input.isNotEmpty,
            colorScheme: colors,
            onTap: _deleteDigit,
            child: Icon(
              Icons.backspace_outlined,
              color: colors.onSurface,
              size: 24,
            ),
          );
        }

        return _KeypadButton(
          enabled: !_isSubmitting,
          colorScheme: colors,
          onTap: () => _appendDigit(key),
          child: Text(
            key,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        );
      },
    );
  }
}

class _KeypadButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final ColorScheme colorScheme;
  final bool enabled;

  const _KeypadButton({
    required this.child,
    required this.onTap,
    required this.colorScheme,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: enabled
          ? colorScheme.surfaceContainerHighest
          : colorScheme.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(20),
        child: Center(child: child),
      ),
    );
  }
}
