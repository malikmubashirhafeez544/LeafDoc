import 'package:material_ui/material_ui.dart';
import '../theme/app_text_styles.dart';

/// Labelled text field with an optional error message and character counter.
class CustomTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? errorText;
  final String? hint;
  final int minLines;
  final int maxLines;
  final int? counterMax; // shows "n/max" but does not block typing
  final ValueChanged<String>? onChanged;

  const CustomTextField({
    super.key,
    required this.label,
    required this.controller,
    this.errorText,
    this.hint,
    this.minLines = 1,
    this.maxLines = 1,
    this.counterMax,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.section),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          onChanged: onChanged,
          minLines: minLines,
          maxLines: maxLines,
          style: AppTextStyles.body,
          decoration: InputDecoration(
            hintText: hint,
            errorText: errorText,
            errorMaxLines: 2,
            counterText: counterMax == null
                ? null
                : '${controller.text.length}/$counterMax',
          ),
        ),
      ],
    );
  }
}
