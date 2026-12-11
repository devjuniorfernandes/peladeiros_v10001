import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionProvider);
    final themeMode = ref.watch(themeModeProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Definições')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pageMargin),
        children: [
          Text('Conta', style: textTheme.labelMedium),
          const SizedBox(height: AppSpacing.xs),
          Container(
            decoration: BoxDecoration(
              borderRadius: AppRadii.card,
              border: Border.all(color: AppColors.lightOutlineVariant),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.email_outlined,
                      color: AppColors.brandGreen),
                  title: const Text('Email da conta'),
                  subtitle: Text(session.email ?? '—'),
                ),
                if (session.phoneE164 != null && session.phoneE164!.isNotEmpty) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.phone_outlined,
                        color: AppColors.brandGreen),
                    title: const Text('Telefone verificado'),
                    subtitle: Text(session.phoneE164!),
                  ),
                ],
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.lock_reset_outlined,
                      color: AppColors.brandGreen),
                  title: const Text('Alterar Palavra-passe'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openChangePasswordDialog(context, ref),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.edit_outlined,
                      color: AppColors.brandGreen),
                  title: const Text('Editar Perfil de Jogador'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/profile/edit'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.mail_outline,
                      color: AppColors.brandGreen),
                  title: const Text('Convites e Solicitações'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/invitations'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.notifications_none,
                      color: AppColors.brandGreen),
                  title: const Text('Notificações'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/notifications'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Aparência', style: textTheme.labelMedium),
          const SizedBox(height: AppSpacing.xs),
          Container(
            decoration: BoxDecoration(
              borderRadius: AppRadii.card,
              border: Border.all(color: AppColors.lightOutlineVariant),
            ),
            child: SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined,
                  color: AppColors.brandGreen),
              activeThumbColor: AppColors.brandGreen,
              title: const Text('Modo Escuro'),
              subtitle: const Text('Alterna entre tema claro e escuro'),
              value: themeMode == ThemeMode.dark,
              onChanged: (isDark) {
                ref.read(themeModeProvider.notifier).setDarkMode(isDark);
              },
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Informação Legal', style: textTheme.labelMedium),
          const SizedBox(height: AppSpacing.xs),
          Container(
            decoration: BoxDecoration(
              borderRadius: AppRadii.card,
              border: Border.all(color: AppColors.lightOutlineVariant),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: const Text('Termos de Utilização'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showLegalDialog(
                    context,
                    'Termos de Utilização',
                    'O Peladeiros é uma comunidade digital de futebol amador em Angola. '
                        'Os utilizadores comprometem-se a manter respeito desportivo, '
                        'registar resultados verdadeiros e utilizar a plataforma de boa fé.',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Política de Privacidade'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showLegalDialog(
                    context,
                    'Política de Privacidade',
                    'O teu número de telefone é utilizado exclusivamente para autenticação via SMS '
                        'e nunca é partilhado publicamente. Podes eliminar a tua conta a qualquer momento.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: AppRadii.card,
              side: const BorderSide(color: AppColors.lightOutlineVariant),
            ),
            leading: const Icon(Icons.logout),
            title: const Text('Terminar Sessão'),
            onTap: () async {
              await ref.read(authSessionProvider.notifier).signOut();
              if (context.mounted) context.go('/welcome');
            },
          ),
          const SizedBox(height: AppSpacing.md),
          ListTile(
            shape: RoundedRectangleBorder(
              borderRadius: AppRadii.card,
              side: const BorderSide(color: AppColors.lightOutlineVariant),
            ),
            leading: const Icon(Icons.delete_outline,
                color: AppColors.statusCancelled),
            title: const Text('Solicitar Eliminação de Conta'),
            subtitle: const Text(
                'Pedido analisado pelo Backoffice dentro de 48 horas.'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openAccountDeletionRequestDialog(context, ref),
          ),
        ],
      ),
    );
  }

  void _showLegalDialog(BuildContext context, String title, String content) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Fechar')),
        ],
      ),
    );
  }

  Future<void> _openAccountDeletionRequestDialog(
      BuildContext context, WidgetRef ref) async {
    final reasonCtrl = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Solicitar Eliminação de Conta'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'O teu pedido será enviado para a administração Peladeiros e respondido dentro de 48 horas. '
              'Quando aprovado, a tua conta será removida de todas as equipas.',
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: reasonCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Motivo (opcional)',
                hintText: 'Explica brevemente porque pretendes eliminar a conta...',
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
            style: FilledButton.styleFrom(
                backgroundColor: AppColors.statusCancelled),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Enviar Pedido'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    try {
      final msg = await ref.read(repositoryProvider).requestDeletion(
            targetType: 'account',
            reason: reasonCtrl.text,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg)));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _openChangePasswordDialog(
      BuildContext context, WidgetRef ref) async {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Alterar Palavra-passe'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: currentCtrl,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: 'Palavra-passe actual'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: newCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                    labelText: 'Nova palavra-passe (mín. 6 caracteres)'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: confirmCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                    labelText: 'Confirmar nova palavra-passe'),
              ),
            ],
          ),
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
            child: const Text('Guardar'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    if (newCtrl.text.length < 6 || newCtrl.text != confirmCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'A nova palavra-passe deve ter pelo menos 6 caracteres e coincidir com a confirmação.'),
        ),
      );
      return;
    }

    try {
      await ref.read(repositoryProvider).updatePassword(
            currentPassword: currentCtrl.text,
            newPassword: newCtrl.text,
            confirmPassword: confirmCtrl.text,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Palavra-passe actualizada com sucesso!')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }
}
