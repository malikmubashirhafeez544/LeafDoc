import 'package:material_ui/material_ui.dart';

import '../data/scan_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/leaf_card.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _clearHistory(BuildContext context) async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Clear all history?',
      message: 'This removes every saved scan. This cannot be undone.',
      confirmLabel: 'Clear all',
    );
    if (!confirmed || !context.mounted) return;

    try {
      await ScanStore.instance.clear();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('History cleared')));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not clear history: $error')),
      );
    }
  }

  void _about(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.background,
        title: const Text('About LeafDoc'),
        content: const Text(
          'LeafDoc v1.0\n'
          'An educational plant-leaf classification project. '
          'Predictions can be inaccurate and should be checked by an expert.\n\n'
          'Team LeafDoc - Mobile Application Development.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'Settings'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListenableBuilder(
            listenable: ScanStore.instance,
            builder: (context, _) {
              final value = ScanStore.instance.threshold;
              return LeafCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Confidence threshold',
                            style: AppTextStyles.section,
                          ),
                        ),
                        Text(
                          '$value%',
                          style: AppTextStyles.section.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: value.toDouble(),
                      min: 50,
                      max: 95,
                      divisions: 9,
                      label: '$value%',
                      onChanged: (v) =>
                          ScanStore.instance.setThreshold(v.round()),
                    ),
                    const Text(
                      'Results below this value ask you to retake the photo.',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          LeafCard(
            onTap: () => _clearHistory(context),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Clear all history',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: AppColors.error,
                  ),
                ),
                SizedBox(height: 4),
                Text('Deletes every saved scan', style: AppTextStyles.caption),
              ],
            ),
          ),
          const SizedBox(height: 16),
          LeafCard(
            onTap: () => _about(context),
            child: const Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('About LeafDoc', style: AppTextStyles.section),
                      SizedBox(height: 4),
                      Text('v1.0 - works offline',
                          style: AppTextStyles.caption),
                    ],
                  ),
                ),
                Icon(Icons.info_outline_rounded),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const LeafCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Disclaimer', style: AppTextStyles.section),
                SizedBox(height: 4),
                Text(
                  'Not a replacement for an expert. Results can be wrong, '
                  'especially for unclear photos or crops LeafDoc does not '
                  'know yet.',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
