import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/peladeiros_button.dart';

class AccountTypeScreen extends StatefulWidget {
  const AccountTypeScreen({super.key});

  @override
  State<AccountTypeScreen> createState() => _AccountTypeScreenState();
}

class _AccountTypeScreenState extends State<AccountTypeScreen> {
  String _selected = 'player';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Passo 1 de 2',
          style: textTheme.labelMedium?.copyWith(color: AppColors.brandGreen),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pageMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Como queres usar o Peladeiros?', style: textTheme.displayMedium),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Escolhe o teu perfil inicial. Podes participar em equipas ou gerir a tua própria equipa.',
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xl),
              _OptionCard(
                title: 'Sou Jogador',
                subtitle: 'Quero jogar, conhecer equipas e participar em peladas.',
                icon: Icons.person,
                selected: _selected == 'player',
                onTap: () => setState(() => _selected = 'player'),
              ),
              const SizedBox(height: AppSpacing.md),
              _OptionCard(
                title: 'Registar uma Equipa',
                subtitle: 'Quero criar e gerir uma equipa de futebol.',
                icon: Icons.shield,
                selected: _selected == 'team',
                onTap: () => setState(() => _selected = 'team'),
              ),
              const Spacer(),
              PeladeirosButton(
                label: 'Continuar',
                onPressed: () {
                  if (_selected == 'player') {
                    context.push('/onboarding/register-player');
                  } else {
                    context.push('/onboarding/register-team');
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadii.modal,
      child: AnimatedContainer(
        duration: AppMotion.stateChange,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: selected ? AppColors.statusConfirmedContainer : AppColors.lightSurface,
          borderRadius: AppRadii.modal,
          border: Border.all(
            color: selected ? AppColors.brandGreen : AppColors.lightOutlineVariant,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: selected ? AppColors.lightSurface : AppColors.lightSurfaceContainer,
                borderRadius: AppRadii.card,
              ),
              child: Icon(icon, color: AppColors.brandGreen, size: 28),
            ),
            const SizedBox(width: AppSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(title, style: textTheme.headlineSmall),
                      Icon(
                        selected ? Icons.check_circle : Icons.radio_button_unchecked,
                        color: selected ? AppColors.brandGreen : AppColors.lightOutlineVariant,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(subtitle, style: textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
