import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../data/scan_store.dart';
import '../models/scan_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/advice_card.dart';
import '../widgets/confidence_bar.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_button.dart';
import '../widgets/photo_placeholder.dart';

class ResultScreen extends StatelessWidget {
  final DetectionResult result;

  const ResultScreen({super.key, required this.result});

  Widget _photo() {
    final path = result.imagePath;
    if (path != null && File(path).existsSync()) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Image.file(
            File(path),
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) =>
                const PhotoPlaceholder(label: '(leaf photo)'),
          ),
        ),
      );
    }
    return const PhotoPlaceholder(label: '(leaf photo)');
  }

  Future<void> _save(BuildContext context) async {
    final scan = Scan(
      id: 'scan_${DateTime.now().microsecondsSinceEpoch}',
      crop: result.crop,
      disease: result.disease,
      confidence: result.confidence,
      date: DateTime.now(),
      note: '',
      advice: result.advice,
      imagePath: result.imagePath,
    );

    try {
      await ScanStore.instance.add(scan);
      if (!context.mounted) return;

      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).popUntil((route) => route.isFirst);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Scan saved')));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save scan: $error'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final threshold = ScanStore.instance.threshold;
    final low = result.confidence < threshold;

    return Scaffold(
      appBar: const CustomAppBar(title: 'Result', showBack: true),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _photo(),
                    const SizedBox(height: 24),
                    Text(
                      '${result.crop} - ${result.disease}',
                      style: AppTextStyles.heading,
                    ),
                    const SizedBox(height: 8),
                    ConfidenceBar(
                      value: result.confidence,
                      threshold: threshold,
                    ),
                    const SizedBox(height: 16),
                    if (low) ...[
                      const Text(
                        'Uncertain result',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: AppColors.error,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Not sure - please retake the photo.',
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ] else
                      AdviceCard(advice: result.advice),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      title: 'Retake',
                      kind: CustomButtonKind.secondary,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomButton(
                      title: 'Save',
                      onPressed: low ? null : () => _save(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
