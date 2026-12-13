import 'dart:io';

import 'package:path_provider/path_provider.dart';

class LeafImageStorage {
  Future<String> savePermanently(File source) async {
    final appDirectory = await getApplicationDocumentsDirectory();
    final imageDirectory = Directory(
      '${appDirectory.path}/leafdoc_images',
    );
    await imageDirectory.create(recursive: true);

    final extension = source.path.contains('.')
        ? source.path.substring(source.path.lastIndexOf('.'))
        : '.jpg';

    final destination = File(
      '${imageDirectory.path}/leaf_${DateTime.now().microsecondsSinceEpoch}$extension',
    );

    return (await source.copy(destination.path)).path;
  }
}
