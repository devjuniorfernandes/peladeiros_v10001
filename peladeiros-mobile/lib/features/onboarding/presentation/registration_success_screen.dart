import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/peladeiros_brand_mark.dart';
import '../../../shared/widgets/peladeiros_button.dart';

class RegistrationSuccessScreen extends StatelessWidget {
  const RegistrationSuccessScreen({
    super.key,
    this.type = 'player',
    this.teamId,
  });

  final String type;
  final int? teamId;

  @override
  Widget build(BuildContext context) {
    final isTeam = type == 'team';
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const PeladeirosBrandMark(size: 28),
                  const SizedBox(width: AppSpacing.sm),
                  Text('Peladeiros', style: textTheme.labelMedium?.copyWith(color: AppColors.brandGreen)),
                ],
              ),
              Column(
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: const BoxDecoration(
                      color: AppColors.statusConfirmedContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check_circle, size: 52, color: AppColors.brandGreen),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    isTeam ? 'Equipa criada com sucesso!' : 'Perfil criado com sucesso!',
                    style: textTheme.displayMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    isTeam
                        ? 'A tua equipa já está activa no Peladeiros. Convida adversários e gere os teus confrontos.'
                        : 'Tudo pronto para entrares em campo. Descobre equipas, acompanha os teus confrontos e marca a próxima pelada.',
                    style: textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PeladeirosButton(
                    label: isTeam ? 'Ver Perfil da Equipa' : 'Ir para o Início',
                    onPressed: () {
                      if (isTeam && teamId != null) {
                        context.go('/teams');
                        context.push('/teams/$teamId');
                      } else {
                        context.go('/home');
                      }
                    },
                  ),
                  if (isTeam) ...[
                    const SizedBox(height: AppSpacing.sm),
                    PeladeirosButton(
                      label: 'Ir para o Início',
                      variant: PeladeirosButtonVariant.secondary,
                      onPressed: () => context.go('/home'),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
