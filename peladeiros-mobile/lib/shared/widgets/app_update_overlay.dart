import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/services/app_providers.dart';
import '../../core/theme/app_colors.dart';

class AppUpdateOverlay extends ConsumerStatefulWidget {
  const AppUpdateOverlay({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppUpdateOverlay> createState() => _AppUpdateOverlayState();
}

class _AppUpdateOverlayState extends ConsumerState<AppUpdateOverlay> {
  bool _dismissed = false;

  String? _resolveStoreUrl(AppDistributionConfig config) {
    if (!kIsWeb && Platform.isIOS) {
      return config.appStoreUrl ?? config.googlePlayUrl;
    }
    return config.googlePlayUrl ?? config.appStoreUrl;
  }

  Future<void> _openStore(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final configAsync = ref.watch(appDistributionConfigProvider);
    final config = configAsync.valueOrNull;
    final storeUrl = config != null ? _resolveStoreUrl(config) : null;
    final hasStoreUrl = storeUrl != null && storeUrl.isNotEmpty;
    final effectiveForce =
        config != null && config.updateForce && hasStoreUrl;

    final showBanner = config != null &&
        config.updateEnabled &&
        (!_dismissed || effectiveForce);

    if (!showBanner) {
      return widget.child;
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: ColoredBox(
            color: Colors.black.withValues(alpha: 0.58),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Material(
                  color: isDark ? const Color(0xFF17201A) : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  elevation: 16,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.system_update_rounded,
                            color: AppColors.primary,
                            size: 34,
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (config.latestVersion != null &&
                            config.latestVersion!.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Versão ${config.latestVersion}',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                        Text(
                          config.updateTitle,
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          config.updateMessage,
                          textAlign: TextAlign.center,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: isDark
                                        ? Colors.white70
                                        : AppColors.textSecondary,
                                    height: 1.45,
                                  ),
                        ),
                        const SizedBox(height: 22),
                        if (storeUrl != null && storeUrl.isNotEmpty)
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () => _openStore(storeUrl),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              icon: const Icon(Icons.download_rounded),
                              label: const Text(
                                'Atualizar Agora',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ),
                        if (!config.updateForce ||
                            storeUrl == null ||
                            storeUrl.isEmpty) ...[
                          if (storeUrl != null && storeUrl.isNotEmpty)
                            const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            child: storeUrl == null || storeUrl.isEmpty
                                ? FilledButton(
                                    onPressed: () =>
                                        setState(() => _dismissed = true),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: AppColors.primary,
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 14),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    child: const Text(
                                      'Entendi',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w700),
                                    ),
                                  )
                                : TextButton(
                                    onPressed: () =>
                                        setState(() => _dismissed = true),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.primary,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 12),
                                    ),
                                    child: const Text(
                                      'Mais tarde',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
