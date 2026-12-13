import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// "Confidence 96%" with a progress bar. The bar turns amber below [threshold].
class ConfidenceBar extends StatelessWidget {
  final int value; // 0-100
  final int threshold;

  const ConfidenceBar({super.key, required this.value, this.threshold = 70});

  @override
  Widget build(BuildContext context) {
    final low = value < threshold;
    return Row(
      children: [
        Text('Confidence $value%', style: AppTextStyles.body),
        const SizedBox(width: 16),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: value.clamp(0, 100) / 100,
              minHeight: 10,
              backgroundColor: AppColors.outline,
              color: low ? AppColors.accent : AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}
