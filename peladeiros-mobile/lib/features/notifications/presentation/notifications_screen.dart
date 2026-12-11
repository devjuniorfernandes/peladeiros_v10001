import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/models/domain_models.dart';
import '../../../shared/widgets/async_state_view.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _isLoading = true;
  String? _error;
  List<AppNotificationModel> _items = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final list = await ref.read(repositoryProvider).getNotifications();
      if (mounted) setState(() => _items = list);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _markAllRead() async {
    try {
      await ref.read(repositoryProvider).markAllNotificationsRead();
      await ref.read(authSessionProvider.notifier).refreshMe();
      if (!mounted) return;
      final nowIso = DateTime.now().toIso8601String();
      setState(() {
        _items = _items
            .map((n) => AppNotificationModel(
                  id: n.id,
                  type: n.type,
                  title: n.title,
                  body: n.body,
                  route: n.route,
                  readAt: n.readAt ?? nowIso,
                  createdAt: n.createdAt,
                ))
            .toList();
      });
    } catch (_) {}
  }

  Future<void> _openNotification(AppNotificationModel n) async {
    if (n.isUnread) {
      final nowIso = DateTime.now().toIso8601String();
      setState(() {
        _items = _items
            .map((item) => item.id == n.id
                ? AppNotificationModel(
                    id: item.id,
                    type: item.type,
                    title: item.title,
                    body: item.body,
                    route: item.route,
                    readAt: nowIso,
                    createdAt: item.createdAt,
                  )
                : item)
            .toList();
      });
      try {
        await ref.read(repositoryProvider).markNotificationRead(n.id);
        await ref.read(authSessionProvider.notifier).refreshMe();
      } catch (_) {}
    }

    if (mounted && n.route != null && n.route!.startsWith('/')) {
      context.push(n.route!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasUnread = _items.any((n) => n.isUnread);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificações'),
        actions: [
          if (hasUnread)
            TextButton(
              onPressed: _markAllRead,
              child: const Text('Ler todas'),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.brandGreen))
          : _error != null
              ? ErrorStateView(message: _error!, onRetry: _load)
              : _items.isEmpty
                  ? const EmptyStateView(
                      icon: Icons.notifications_none,
                      title: 'Sem notificações',
                      subtitle:
                          'Vais receber alertas sobre convites, partidas e resultados aqui.',
                    )
                  : RefreshIndicator(
                      color: AppColors.brandGreen,
                      onRefresh: _load,
                      child: ListView.separated(
                        padding: const EdgeInsets.all(AppSpacing.pageMargin),
                        itemCount: _items.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (_, idx) {
                          final n = _items[idx];
                          final unread = n.isUnread;
                          return InkWell(
                            onTap: () => _openNotification(n),
                            borderRadius: AppRadii.card,
                            child: Container(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                color: unread
                                    ? AppColors.statusConfirmedContainer
                                    : AppColors.lightSurface,
                                borderRadius: AppRadii.card,
                                border: Border.all(
                                  color: unread
                                      ? AppColors.brandGreen
                                      : AppColors.lightOutlineVariant,
                                  width: unread ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: unread
                                          ? AppColors.brandGreen
                                          : AppColors.lightSurfaceContainer,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      unread
                                          ? Icons.notifications_active
                                          : Icons.notifications_none,
                                      size: 20,
                                      color: unread
                                          ? Colors.white
                                          : AppColors.lightOnSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                n.title,
                                                style: textTheme.titleMedium
                                                    ?.copyWith(
                                                  fontWeight: unread
                                                      ? FontWeight.w700
                                                      : FontWeight.w500,
                                                  color: unread
                                                      ? AppColors.lightOnSurface
                                                      : AppColors
                                                          .lightOnSurfaceVariant,
                                                ),
                                              ),
                                            ),
                                            if (unread)
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 8,
                                                        vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: AppColors.brandGreen,
                                                  borderRadius: AppRadii.pill,
                                                ),
                                                child: Text(
                                                  'Nova',
                                                  style: textTheme.labelSmall
                                                      ?.copyWith(
                                                          color: Colors.white),
                                                ),
                                              )
                                            else
                                              Text(
                                                'Lida',
                                                style: textTheme.labelSmall
                                                    ?.copyWith(
                                                  color: AppColors
                                                      .lightOnSurfaceVariant,
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          n.body,
                                          style: textTheme.bodyMedium?.copyWith(
                                            color: unread
                                                ? AppColors.lightOnSurface
                                                : AppColors
                                                    .lightOnSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
