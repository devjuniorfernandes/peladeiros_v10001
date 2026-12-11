import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/peladeiros_button.dart';

class SmsVerificationScreen extends ConsumerStatefulWidget {
  const SmsVerificationScreen({
    super.key,
    required this.phoneDisplay,
    required this.phoneE164,
    required this.verificationId,
    this.resendToken,
  });

  final String phoneDisplay;
  final String phoneE164;
  final String verificationId;
  final int? resendToken;

  @override
  ConsumerState<SmsVerificationScreen> createState() => _SmsVerificationScreenState();
}

class _SmsVerificationScreenState extends ConsumerState<SmsVerificationScreen> {
  final _controllers = List.generate(6, (_) => TextEditingController());
  final _focusNodes = List.generate(6, (_) => FocusNode());
  late String _verificationId;
  int? _resendToken;
  int _secondsLeft = 45;
  Timer? _timer;
  bool _isVerifying = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _verificationId = widget.verificationId;
    _resendToken = widget.resendToken;
    _startCountdown();
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _secondsLeft = 45);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        if (mounted) setState(() => _secondsLeft = 0);
      } else {
        if (mounted) setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  Future<void> _resend() async {
    try {
      final challenge = await ref.read(firebaseAuthServiceProvider).requestSmsCode(
            phoneNumberE164: widget.phoneE164,
            forceResendingToken: _resendToken,
          );
      _verificationId = challenge.verificationId;
      _resendToken = challenge.resendToken;
      _startCountdown();
    } catch (e) {
      setState(() => _errorText = e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _verify() async {
    final code = _controllers.map((c) => c.text.trim()).join();
    if (code.length < 6) {
      setState(() => _errorText = 'Código inválido. Verifica os 6 dígitos e tenta novamente.');
      return;
    }

    setState(() {
      _isVerifying = true;
      _errorText = null;
    });

    try {
      final idToken = await ref.read(firebaseAuthServiceProvider).verifySmsCodeAndGetIdToken(
            verificationId: _verificationId,
            smsCode: code,
          );
      final nextStatus = await ref.read(authSessionProvider.notifier).exchangeFirebaseToken(idToken);
      if (!mounted) return;
      if (nextStatus == AuthStatus.authenticated) {
        context.go('/home');
      } else {
        context.go('/onboarding/account-type');
      }
    } catch (e) {
      setState(() => _errorText = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Código SMS',
          style: textTheme.labelMedium?.copyWith(color: AppColors.brandGreen),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Verifica o teu número', style: textTheme.displayMedium),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Enviámos um código de verificação de 6 dígitos por SMS para ${widget.phoneDisplay}.',
                style: textTheme.bodyMedium,
              ),
              TextButton.icon(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.edit, size: 18, color: AppColors.brandGreen),
                label: Text(
                  'Alterar número de telefone',
                  style: textTheme.labelMedium?.copyWith(color: AppColors.brandGreen),
                ),
                style: TextButton.styleFrom(alignment: Alignment.centerLeft),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: List.generate(6, (idx) {
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: idx < 5 ? AppSpacing.sm : 0),
                      child: TextField(
                        controller: _controllers[idx],
                        focusNode: _focusNodes[idx],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        style: textTheme.headlineMedium,
                        decoration: const InputDecoration(counterText: ''),
                        onChanged: (value) {
                          if (value.isNotEmpty && idx < 5) {
                            _focusNodes[idx + 1].requestFocus();
                          } else if (value.isEmpty && idx > 0) {
                            _focusNodes[idx - 1].requestFocus();
                          }
                        },
                      ),
                    ),
                  );
                }),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.statusCancelledContainer,
                    borderRadius: AppRadii.card,
                  ),
                  child: Text(
                    _errorText!,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.onStatusCancelledContainer,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.lightSurfaceContainerLow,
                  borderRadius: AppRadii.card,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _secondsLeft > 0
                          ? 'Reenviar código em 00:${_secondsLeft.toString().padLeft(2, '0')}'
                          : 'Não recebeste o SMS?',
                      style: textTheme.bodySmall,
                    ),
                    TextButton(
                      onPressed: _secondsLeft == 0 ? _resend : null,
                      child: const Text('Reenviar código'),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              PeladeirosButton(
                label: 'Verificar',
                isLoading: _isVerifying,
                onPressed: _verify,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
