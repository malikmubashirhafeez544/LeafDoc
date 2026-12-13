import 'package:material_ui/material_ui.dart';

import '../data/scan_store.dart';
import '../theme/app_text_styles.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/leaf_card.dart';

class EditScreen extends StatefulWidget {
  final String scanId;

  const EditScreen({super.key, required this.scanId});

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  static const int noteLimit = 200;
  late final TextEditingController _crop;
  late final TextEditingController _note;
  bool _submitted = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final scan = ScanStore.instance.byId(widget.scanId);
    _crop = TextEditingController(text: scan?.crop ?? '');
    _note = TextEditingController(text: scan?.note ?? '');
  }

  @override
  void dispose() {
    _crop.dispose();
    _note.dispose();
    super.dispose();
  }

  String? get _cropError {
    if (!_submitted) return null;
    return _crop.text.trim().isEmpty ? 'Crop name is required.' : null;
  }

  String? get _noteError => _note.text.length > noteLimit
      ? 'Note must be $noteLimit characters or fewer.'
      : null;

  Future<void> _save() async {
    setState(() => _submitted = true);
    if (_cropError != null || _noteError != null || _saving) return;

    final scan = ScanStore.instance.byId(widget.scanId);
    if (scan == null) return;

    setState(() => _saving = true);
    try {
      await ScanStore.instance.update(
        scan.copyWith(
          crop: _crop.text.trim(),
          note: _note.text.trim(),
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update scan: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scan = ScanStore.instance.byId(widget.scanId);

    return Scaffold(
      appBar: const CustomAppBar(title: 'Edit Scan', showBack: true),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextField(
                label: 'Crop name',
                hint: 'Enter crop name',
                controller: _crop,
                errorText: _cropError,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 24),
              CustomTextField(
                label: 'Note',
                controller: _note,
                errorText: _noteError,
                minLines: 4,
                maxLines: 6,
                counterMax: noteLimit,
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: LeafCard(
                  child: Text(
                    scan == null
                        ? 'Disease and confidence are read-only'
                        : '${scan.disease} - ${scan.confidence}%\n'
                            'Disease and confidence are read-only',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      title: 'Cancel',
                      kind: CustomButtonKind.secondary,
                      onPressed:
                          _saving ? null : () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomButton(
                      title: _saving ? 'Saving...' : 'Save',
                      onPressed: _saving ? null : _save,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
