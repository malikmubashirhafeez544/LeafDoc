import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// One horizontal bar of the Statistics chart: label, bar, count.
class StatBar extends StatelessWidget {
  final String label;
  final int count;
  final int maxCount;
  final Color color;

  const StatBar({
    super.key,
    required this.label,
    required this.count,
    required this.maxCount,
    this.color = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    final fraction = maxCount == 0 ? 0.0 : count / maxCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.body),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: fraction,
                  minHeight: 14,
                  color: color,
                  backgroundColor: AppColors.outline,
                ),
              ),
            ),
            SizedBox(
              width: 40,
              child: Text(
                '$count',
                textAlign: TextAlign.end,
                style: AppTextStyles.section,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
