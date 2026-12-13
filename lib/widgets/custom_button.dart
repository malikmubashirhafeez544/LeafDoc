import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

enum CustomButtonKind { primary, secondary, accent, danger }

/// Pill button, 48 dp high. Filled for the main action, outlined for secondary.
class CustomButton extends StatelessWidget {
  final String title;
  final VoidCallback? onPressed;
  final CustomButtonKind kind;
  final IconData? icon;
  final bool expand;

  const CustomButton({
    super.key,
    required this.title,
    required this.onPressed,
    this.kind = CustomButtonKind.primary,
    this.icon,
    this.expand = true,
  });

  @override
  Widget build(BuildContext context) {
    final Widget label =
        Text(title, maxLines: 1, overflow: TextOverflow.ellipsis);
    final Widget button;

    if (kind == CustomButtonKind.secondary) {
      button = icon == null
          ? OutlinedButton(onPressed: onPressed, child: label)
          : OutlinedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon),
              label: label,
            );
    } else {
      final style = FilledButton.styleFrom(
        backgroundColor: switch (kind) {
          CustomButtonKind.accent => AppColors.accent,
          CustomButtonKind.danger => AppColors.error,
          _ => AppColors.primary,
        },
        foregroundColor:
            kind == CustomButtonKind.accent ? AppColors.text : Colors.white,
      );
      button = icon == null
          ? FilledButton(onPressed: onPressed, style: style, child: label)
          : FilledButton.icon(
              onPressed: onPressed,
              style: style,
              icon: Icon(icon),
              label: label,
            );
    }

    return SizedBox(
      height: 48,
      width: expand ? double.infinity : null,
      child: button,
    );
  }
}
