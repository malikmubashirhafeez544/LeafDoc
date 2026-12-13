import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import '../ml/disease_classifier.dart';
import '../ml/leaf_image_storage.dart';
import '../models/scan_model.dart';
import 'result_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final ImagePicker _picker = ImagePicker();
  final DiseaseClassifier _classifier = DiseaseClassifier();
  final LeafImageStorage _imageStorage = LeafImageStorage();

  File? _selectedImage;
  bool _isPicking = false;
  bool _isAnalyzing = false;

  static const Color primaryGreen = Color(0xFF4F966B);
  static const Color backgroundColor = Color(0xFFFAF9F4);

  Future<void> _pickImage(ImageSource source) async {
    if (_isPicking || _isAnalyzing) return;
    setState(() => _isPicking = true);

    try {
      final image = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1600,
        maxHeight: 1600,
      );
      if (!mounted || image == null) return;
      setState(() => _selectedImage = File(image.path));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open camera or gallery: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  void _removeImage() {
    if (_isAnalyzing) return;
    setState(() => _selectedImage = null);
  }

  Future<void> _analyzeImage() async {
    final image = _selectedImage;
    if (image == null || _isAnalyzing) return;
    setState(() => _isAnalyzing = true);

    try {
      final permanentPath = await _imageStorage.savePermanently(image);
      final prediction = await _classifier.predict(File(permanentPath));
      if (!mounted) return;

      final diseaseName = _formatDiseaseName(prediction.disease);
      final result = DetectionResult(
        crop: 'Bean',
        disease: diseaseName,
        confidence: prediction.confidence.round().clamp(0, 100).toInt(),
        advice: _getAdvice(diseaseName),
        imagePath: permanentPath,
      );

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ResultScreen(result: result),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Prediction failed: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  String _formatDiseaseName(String label) {
    switch (label.trim().toLowerCase()) {
      case 'angular_leaf_spot':
        return 'Angular Leaf Spot';
      case 'bean_rust':
        return 'Bean Rust';
      case 'healthy':
        return 'Healthy';
      default:
        return label.replaceAll('_', ' ');
    }
  }

  String _getAdvice(String disease) {
    switch (disease) {
      case 'Angular Leaf Spot':
        return 'The model identified patterns similar to Angular Leaf Spot. '
            'Inspect the leaf and seek local agricultural guidance.';
      case 'Bean Rust':
        return 'The model identified patterns similar to Bean Rust. '
            'Inspect affected leaves and seek local agricultural guidance.';
      case 'Healthy':
        return 'The model classified this bean leaf as Healthy. '
            'Continue monitoring the plant regularly.';
      default:
        return 'Please inspect the leaf and seek expert advice.';
    }
  }

  @override
  void dispose() {
    _classifier.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        title: const Text(
          'Scan Leaf',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              const Text(
                'Plant Disease Detection',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Take a clear photograph of your plant leaf.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 22),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEEEEA),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: primaryGreen.withValues(alpha: 0.4),
                      width: 2,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: _selectedImage != null
                        ? Image.file(
                            _selectedImage!,
                            width: double.infinity,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Center(
                              child: Text('Unable to display image.'),
                            ),
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.eco, size: 85, color: primaryGreen),
                              SizedBox(height: 18),
                              Text(
                                'No image selected',
                                style: TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 25),
                                child: Text(
                                  'Capture a leaf photograph using your camera or select one from your gallery.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              if (_selectedImage != null)
                const Text(
                  'Photograph selected successfully!',
                  style: TextStyle(
                    color: primaryGreen,
                    fontWeight: FontWeight.w600,
                  ),
                )
              else
                const Text(
                  'For best results, use good lighting.',
                  style: TextStyle(color: Colors.grey),
                ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: (_isPicking || _isAnalyzing)
                          ? null
                          : () => _pickImage(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library),
                      label: const Text('Gallery'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: primaryGreen,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(color: primaryGreen),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: (_isPicking || _isAnalyzing)
                          ? null
                          : () => _pickImage(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt),
                      label: const Text('Camera'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (_selectedImage != null) ...[
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed:
                        (_isPicking || _isAnalyzing) ? null : _analyzeImage,
                    icon: _isAnalyzing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.analytics),
                    label: Text(
                      _isAnalyzing ? 'Analyzing...' : 'Analyze Leaf',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE8A33D),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: (_isPicking || _isAnalyzing) ? null : _removeImage,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Choose Another Photo'),
                ),
              ],
              if (_isPicking)
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: CircularProgressIndicator(color: primaryGreen),
                ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
