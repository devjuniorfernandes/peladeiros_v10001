import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class TeamShield extends StatelessWidget {
  const TeamShield({
    super.key,
    this.emblemUrl,
    this.size = 48,
    this.accentColor = AppColors.brandGreen,
  });

  final String? emblemUrl;
  final double size;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.lightOnSurface,
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(color: accentColor, width: 2.5),
      ),
      child: Icon(Icons.shield, color: accentColor, size: size * 0.56),
    );

    if (emblemUrl != null && emblemUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppRadii.regular),
        child: CachedNetworkImage(
          imageUrl: emblemUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          placeholder: (_, __) => fallback,
          errorWidget: (_, __, ___) => fallback,
        ),
      );
    }

    return fallback;
  }
}

class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar({
    super.key,
    this.photoUrl,
    required this.name,
    this.size = 48,
  });

  final String? photoUrl;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final radius = size >= 80 ? AppRadii.xl : AppRadii.md;
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'P';

    final initialWidget = Text(
      initial,
      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: AppColors.brandGreen,
            fontSize: size * 0.4,
          ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: size,
        height: size,
        color: AppColors.statusConfirmedContainer,
        alignment: Alignment.center,
        child: photoUrl != null && photoUrl!.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: photoUrl!,
                width: size,
                height: size,
                fit: BoxFit.cover,
                placeholder: (_, __) => initialWidget,
                errorWidget: (_, __, ___) => initialWidget,
              )
            : initialWidget,
      ),
    );
  }
}

class TeamOriginBadge extends StatelessWidget {
  const TeamOriginBadge({
    super.key,
    required this.isOfficial,
    this.compact = false,
  });

  final bool isOfficial;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (compact) {
      if (!isOfficial) return const SizedBox.shrink();
      return const Tooltip(
        message: 'Equipa Oficial',
        child: Icon(
          Icons.verified,
          size: 17,
          color: AppColors.brandGreen,
        ),
      );
    }

    final bgColor = isOfficial
        ? AppColors.statusConfirmedContainer
        : AppColors.lightSurfaceContainer;
    final fgColor = isOfficial
        ? AppColors.onStatusConfirmedContainer
        : AppColors.lightOnSurfaceVariant;
    final icon = isOfficial ? Icons.verified : Icons.groups_outlined;
    final label = isOfficial ? 'Equipa Oficial' : 'Criada por Jogador';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadii.pill,
        border: isOfficial
            ? Border.all(color: AppColors.brandGreen.withValues(alpha: 0.35))
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fgColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: fgColor,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class TeamRatingInline extends StatelessWidget {
  const TeamRatingInline({
    super.key,
    required this.ratingAverage,
    required this.ratingsCount,
  });

  final double? ratingAverage;
  final int ratingsCount;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final hasRatings = ratingsCount > 0 && ratingAverage != null;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          hasRatings ? Icons.star_rounded : Icons.star_outline_rounded,
          size: 14,
          color: hasRatings
              ? AppColors.statusDraw
              : AppColors.lightOnSurfaceVariant,
        ),
        const SizedBox(width: 4),
        Text(
          hasRatings
              ? '${ratingAverage!.toStringAsFixed(1)} ($ratingsCount ${ratingsCount == 1 ? 'avaliação' : 'avaliações'})'
              : 'Sem avaliações',
          style: textTheme.labelSmall?.copyWith(
            color: hasRatings
                ? Theme.of(context).colorScheme.onSurface
                : AppColors.lightOnSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
