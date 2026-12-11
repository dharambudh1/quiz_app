import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_theme.dart';

/// Interactive multiple-choice option tile with animated feedback styling.
///
/// Disables [onTap] as soon as [isLocked] is true as the UI-layer counterpart
/// to [QuizSessionController]'s rapid-tap lock.
class QuizOptionTile extends StatelessWidget {
  const QuizOptionTile({
    super.key,
    required this.index,
    required this.label,
    required this.isLocked,
    required this.isSelected,
    required this.isCorrectOption,
    required this.onTap,
  });

  final int index;
  final String label;
  final bool isLocked;
  final bool isSelected;
  final bool isCorrectOption;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final letter = String.fromCharCode(65 + index);

    Color? backgroundColor = scheme.surfaceContainerLow;
    Color borderColor = scheme.outlineVariant;
    Color badgeColor = scheme.secondaryContainer;
    Color badgeForeground = scheme.onSecondaryContainer;
    IconData? trailingIcon;
    Color? iconColor;

    if (isLocked) {
      if (isCorrectOption) {
        backgroundColor = AppTheme.successColor.withValues(alpha: 0.14);
        borderColor = AppTheme.successColor;
        badgeColor = AppTheme.successColor;
        badgeForeground = Colors.white;
        trailingIcon = Icons.check_circle;
        iconColor = AppTheme.successColor;
      } else if (isSelected) {
        backgroundColor = scheme.errorContainer;
        borderColor = scheme.error;
        badgeColor = scheme.error;
        badgeForeground = scheme.onError;
        trailingIcon = Icons.cancel;
        iconColor = scheme.error;
      }
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: borderColor,
          width: isLocked && (isCorrectOption || isSelected) ? 1.8 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: badgeColor,
                  foregroundColor: badgeForeground,
                  child: Text(
                    letter,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: badgeForeground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(label, style: theme.textTheme.bodyLarge),
                ),
                if (trailingIcon != null) ...[
                  const SizedBox(width: 8),
                  Icon(trailingIcon, color: iconColor),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
