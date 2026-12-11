import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/async_state_view.dart';
import '../../../shared/widgets/peladeiros_button.dart';

class PhoneLoginScreen extends ConsumerStatefulWidget {
  const PhoneLoginScreen({super.key, this.isRegisterIntent = false});

  final bool isRegisterIntent;

  @override
  ConsumerState<PhoneLoginScreen> createState() => _PhoneLoginScreenState();
}

class _PhoneLoginScreenState extends ConsumerState<PhoneLoginScreen> {
  final _phoneController = TextEditingController();
  String _countryCode = '+244';
  String _countryPrefix = 'AO +244';
  String? _errorText;
  bool _isSubmitting = false;

  static const _countries = [
    ('Angola', 'AO +244', '+244'),
    ('Portugal', 'PT +351', '+351'),
    ('Moçambique', 'MZ +258', '+258'),
    ('Cabo Verde', 'CV +238', '+238'),
  ];

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _selectCountry() async {
    final chosen =
        await showPeladeirosBottomSheetPicker<(String, String, String)>(
      context: context,
      title: 'Indicativo do País',
      items: _countries,
      labelBuilder: (item) => '${item.$1} (${item.$3})',
    );
    if (chosen != null) {
      setState(() {
        _countryPrefix = chosen.$2;
        _countryCode = chosen.$3;
      });
    }
  }

  Future<void> _submit() async {
    final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 9) {
      setState(() {
        _errorText =
            'Introduz um número de telefone válido com pelo menos 9 dígitos.';
      });
      return;
    }

    setState(() {
      _errorText = null;
      _isSubmitting = true;
    });

    final fullPhone = '$_countryCode$digits';
    try {
      final challenge = await ref
          .read(firebaseAuthServiceProvider)
          .requestSmsCode(phoneNumberE164: fullPhone);
      if (!mounted) return;
      context.push(
        '/auth/sms',
        extra: {
          'phone': '$_countryCode ${_phoneController.text.trim()}',
          'phoneE164': fullPhone,
          'verificationId': challenge.verificationId,
          'resendToken': challenge.resendToken,
        },
      );
    } catch (e) {
      setState(() => _errorText = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Autenticação SMS',
          style: textTheme.labelMedium?.copyWith(color: AppColors.brandGreen),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.isRegisterIntent
                    ? 'Cria a tua conta'
                    : 'Bem-vindo de volta!',
                style: textTheme.displayMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Introduz o teu número de telefone para continuar.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Número de telefone', style: textTheme.labelMedium),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  InkWell(
                    onTap: _selectCountry,
                    borderRadius: AppRadii.input,
                    child: Container(
                      height: 52,
                      padding:
                          const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.lightSurfaceContainer,
                        borderRadius: AppRadii.input,
                        border:
                            Border.all(color: AppColors.lightOutlineVariant),
                      ),
                      child: Row(
                        children: [
                          Text(_countryPrefix, style: textTheme.labelMedium),
                          const Icon(Icons.expand_more, size: 18),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration:
                          const InputDecoration(hintText: '923 456 789'),
                      onChanged: (_) {
                        if (_errorText != null) {
                          setState(() => _errorText = null);
                        }
                      },
                    ),
                  ),
                ],
              ),
              if (_errorText != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _errorText!,
                  style: textTheme.bodySmall
                      ?.copyWith(color: AppColors.statusCancelled),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Vais receber um código de 6 dígitos por SMS via Firebase. Sem palavra-passe.',
                style: textTheme.bodySmall,
              ),
              const Spacer(),
              PeladeirosButton(
                label: 'Continuar',
                isLoading: _isSubmitting,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
