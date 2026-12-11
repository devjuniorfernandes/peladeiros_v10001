import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/services/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/peladeiros_button.dart';

class EmailAuthScreen extends ConsumerStatefulWidget {
  const EmailAuthScreen({super.key, this.isRegisterIntent = false});

  final bool isRegisterIntent;

  @override
  ConsumerState<EmailAuthScreen> createState() => _EmailAuthScreenState();
}

class _EmailAuthScreenState extends ConsumerState<EmailAuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  late bool _isRegister;
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _isRegister = widget.isRegisterIntent;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _openForgotPasswordDialog() async {
    final emailCtrl = TextEditingController(text: _emailController.text.trim());
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Recuperar Palavra-passe'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Introduz o email da tua conta para receberes instruções de recuperação.',
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'exemplo@peladeiros.ao',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style:
                FilledButton.styleFrom(backgroundColor: AppColors.brandGreen),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Enviar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final email = emailCtrl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Introduz um endereço de email válido.')),
      );
      return;
    }

    try {
      final msg = await ref.read(repositoryProvider).forgotPassword(email);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (!email.contains('@') || !email.contains('.')) {
      setState(() => _errorText = 'Introduz um endereço de email válido.');
      return;
    }

    if (password.length < 8) {
      setState(() => _errorText = 'A palavra-passe deve ter pelo menos 8 caracteres.');
      return;
    }

    if (_isRegister && password != _confirmController.text) {
      setState(() => _errorText = 'As palavras-passe não coincidem.');
      return;
    }

    setState(() {
      _errorText = null;
      _isSubmitting = true;
    });

    try {
      final notifier = ref.read(authSessionProvider.notifier);
      final nextStatus = _isRegister
          ? await notifier.registerWithEmail(email: email, password: password)
          : await notifier.loginWithEmail(email: email, password: password);

      if (!mounted) return;
      if (nextStatus == AuthStatus.authenticated) {
        context.go('/home');
      } else {
        context.go('/onboarding/account-type');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _errorText = e.toString().replaceFirst('Exception: ', ''));
      }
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
          _isRegister ? 'Criar Conta' : 'Entrar',
          style: textTheme.labelMedium?.copyWith(color: AppColors.brandGreen),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          children: [
            Text(
              _isRegister ? 'Cria a tua conta' : 'Bem-vindo de volta!',
              style: textTheme.displayMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              _isRegister
                  ? 'Regista o teu email e define uma palavra-passe para entrares em campo.'
                  : 'Introduz o teu email e palavra-passe para continuar.',
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.xl),
            Text('Email', style: textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: const InputDecoration(
                hintText: 'nome@exemplo.ao',
                prefixIcon: Icon(Icons.email_outlined),
              ),
              onChanged: (_) {
                if (_errorText != null) setState(() => _errorText = null);
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Palavra-passe', style: textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              decoration: InputDecoration(
                hintText: 'Mínimo 8 caracteres',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                  icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                ),
              ),
              onChanged: (_) {
                if (_errorText != null) setState(() => _errorText = null);
              },
            ),
            if (_isRegister) ...[
              const SizedBox(height: AppSpacing.lg),
              Text('Confirmar palavra-passe', style: textTheme.labelMedium),
              const SizedBox(height: AppSpacing.xs),
              TextField(
                controller: _confirmController,
                obscureText: _obscurePassword,
                decoration: const InputDecoration(
                  hintText: 'Repete a palavra-passe',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                onChanged: (_) {
                  if (_errorText != null) setState(() => _errorText = null);
                },
              ),
            ],
            if (!_isRegister) ...[
              const SizedBox(height: AppSpacing.xs),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _openForgotPasswordDialog,
                  child: Text(
                    'Esqueci a palavra-passe',
                    style: textTheme.labelMedium
                        ?.copyWith(color: AppColors.brandGreen),
                  ),
                ),
              ),
            ],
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
                  style: textTheme.bodySmall?.copyWith(color: AppColors.onStatusCancelledContainer),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            PeladeirosButton(
              label: _isRegister ? 'Criar Conta' : 'Entrar',
              isLoading: _isSubmitting,
              onPressed: _submit,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _isRegister ? 'Já tens conta?' : 'Ainda não tens conta?',
                  style: textTheme.bodyMedium,
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _isRegister = !_isRegister;
                    _errorText = null;
                  }),
                  child: Text(
                    _isRegister ? 'Entrar' : 'Criar Conta',
                    style: textTheme.labelMedium?.copyWith(color: AppColors.brandGreen),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const Divider(),
            const SizedBox(height: AppSpacing.md),
            // Phone Auth option kept visibly inactive until reactivated
            Opacity(
              opacity: AppConfig.phoneAuthEnabled ? 1.0 : 0.55,
              child: OutlinedButton.icon(
                onPressed: AppConfig.phoneAuthEnabled
                    ? () => context.push('/auth/phone')
                    : null,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, AppSpacing.primaryButtonHeight),
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  shape: RoundedRectangleBorder(borderRadius: AppRadii.card),
                  side: const BorderSide(color: AppColors.lightOutlineVariant),
                ),
                icon: const Icon(Icons.sms_outlined, size: 20),
                label: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Telefone (SMS)',
                        maxLines: 1,
                        softWrap: false,
                      ),
                      if (!AppConfig.phoneAuthEnabled) ...[
                        const SizedBox(width: AppSpacing.sm),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.lightSurfaceContainerHigh,
                            borderRadius: AppRadii.pill,
                          ),
                          child: Text('Em breve', style: textTheme.labelSmall),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
