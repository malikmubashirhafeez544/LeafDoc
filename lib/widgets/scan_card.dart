import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../models/scan_model.dart';
import '../theme/app_text_styles.dart';
import 'leaf_card.dart';
import 'photo_placeholder.dart';

class ScanCard extends StatelessWidget {
  final Scan scan;
  final VoidCallback onTap;

  const ScanCard({
    super.key,
    required this.scan,
    required this.onTap,
  });

  Widget _thumbnail() {
    final path = scan.imagePath;
    if (path != null && File(path).existsSync()) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.file(
          File(path),
          width: 56,
          height: 56,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const PhotoPlaceholder(size: 56),
        ),
      );
    }
    return const PhotoPlaceholder(size: 56);
  }

  @override
  Widget build(BuildContext context) {
    return LeafCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          _thumbnail(),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  scan.title,
                  style: AppTextStyles.section,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${scan.confidence}% sure - ${formatDate(scan.date)}',
                  style: AppTextStyles.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
