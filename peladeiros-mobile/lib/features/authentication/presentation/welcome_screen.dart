import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/peladeiros_brand_mark.dart';
import '../../../shared/widgets/peladeiros_button.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pageMargin,
            vertical: AppSpacing.xl,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const PeladeirosBrandMark(size: 40),
                  const SizedBox(width: AppSpacing.sm),
                  Text('Peladeiros', style: textTheme.headlineLarge),
                ],
              ),
              Column(
                children: [
                  Container(
                    width: double.infinity,
                    height: 230,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(0, 235, 247, 237),
                      borderRadius: AppRadii.modal,
                    ),
                    child: const Center(
                      child: PeladeirosBrandMark(size: 185, useAppIcon: false),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Bem-vindo ao Peladeiros',
                    textAlign: TextAlign.center,
                    style: textTheme.displayMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Liga-te a jogadores, gere a tua equipa e marca peladas em qualquer sitio.',
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
              Column(
                children: [
                  PeladeirosButton(
                    label: 'Entrar',
                    onPressed: () => context.push('/auth/login'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PeladeirosButton(
                    label: 'Criar Conta',
                    variant: PeladeirosButtonVariant.secondary,
                    onPressed: () =>
                        context.push('/auth/login?intent=register'),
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
