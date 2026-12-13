import 'package:material_ui/material_ui.dart';
import '../theme/app_colors.dart';

/// Row of single-select pill chips (crop filter on Home, period on Statistics).
class ChoiceChipRow extends StatelessWidget {
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  const ChoiceChipRow({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final option in options)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(option),
                selected: option == selected,
                showCheckmark: false,
                shape: const StadiumBorder(),
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.background,
                side: const BorderSide(color: AppColors.primary),
                labelStyle: TextStyle(
                  fontSize: 16,
                  color: option == selected ? Colors.white : AppColors.primary,
                ),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (_) => onSelected(option),
              ),
            ),
        ],
      ),
    );
  }
}
