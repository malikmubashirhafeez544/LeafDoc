import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../data/scan_store.dart';
import '../models/scan_model.dart';
import '../theme/app_text_styles.dart';
import '../widgets/advice_card.dart';
import '../widgets/confidence_bar.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_button.dart';
import '../widgets/leaf_card.dart';
import '../widgets/photo_placeholder.dart';
import 'edit_screen.dart';

class DetailScreen extends StatelessWidget {
  final String scanId;

  const DetailScreen({super.key, required this.scanId});

  Future<void> _delete(BuildContext context) async {
    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Delete Scan?',
      message: 'Are you sure you want to delete this scan?',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !context.mounted) return;

    try {
      await ScanStore.instance.remove(scanId);
      if (!context.mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Scan deleted')));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete scan: $error')),
      );
    }
  }

  Widget _photo(String? path) {
    if (path != null && File(path).existsSync()) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: Image.file(
            File(path),
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) =>
                const PhotoPlaceholder(label: '(saved photo)'),
          ),
        ),
      );
    }
    return const PhotoPlaceholder(label: '(saved photo)');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ScanStore.instance,
      builder: (context, _) {
        final scan = ScanStore.instance.byId(scanId);
        if (scan == null) {
          return const Scaffold(
            appBar: CustomAppBar(title: 'Scan Detail', showBack: true),
          );
        }

        return Scaffold(
          appBar: CustomAppBar(
            title: 'Scan Detail',
            showBack: true,
            actions: [
              TextButton(
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                onPressed: () => _delete(context),
                child: const Text('Delete'),
              ),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _photo(scan.imagePath),
                  const SizedBox(height: 24),
                  Text(scan.title, style: AppTextStyles.heading),
                  const SizedBox(height: 8),
                  Text(
                    '${scan.confidence}% sure - ${formatDate(scan.date)}',
                    style: AppTextStyles.caption,
                  ),
                  const SizedBox(height: 8),
                  ConfidenceBar(
                    value: scan.confidence,
                    threshold: ScanStore.instance.threshold,
                  ),
                  const SizedBox(height: 16),
                  _NoteCard(scan: scan),
                  const SizedBox(height: 16),
                  AdviceCard(advice: scan.advice),
                  const SizedBox(height: 24),
                  CustomButton(
                    title: 'Edit note / crop',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => EditScreen(scanId: scan.id),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NoteCard extends StatelessWidget {
  final Scan scan;
  const _NoteCard({required this.scan});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: LeafCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Your note', style: AppTextStyles.section),
            const SizedBox(height: 8),
            Text(
              scan.note.isEmpty ? 'No note added.' : scan.note,
              style: AppTextStyles.body,
            ),
            const SizedBox(height: 8),
            Text('Crop: ${scan.crop}', style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }
}
