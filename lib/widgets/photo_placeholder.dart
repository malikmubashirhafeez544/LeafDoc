import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Stand-in for a leaf photo (real images come from image_picker in A3).
class PhotoPlaceholder extends StatelessWidget {
  final String label;
  final double? size; // square thumbnail when set, otherwise fills the width
  final double aspectRatio;

  const PhotoPlaceholder({
    super.key,
    this.label = '',
    this.size,
    this.aspectRatio = 16 / 9,
  });

  @override
  Widget build(BuildContext context) {
    final box = DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.photoBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.eco_rounded,
                color: AppColors.primary, size: size != null ? 28 : 48),
            if (label.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(label, style: AppTextStyles.caption),
            ],
          ],
        ),
      ),
    );
    if (size != null) return SizedBox(width: size, height: size, child: box);
    return AspectRatio(aspectRatio: aspectRatio, child: box);
  }
}
