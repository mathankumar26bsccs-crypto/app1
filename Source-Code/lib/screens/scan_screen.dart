import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/sample_catalog.dart';
import '../models/enums.dart';
import '../services/label_parser.dart';
import '../services/ocr_service.dart';
import '../state/app_state.dart';
import 'scan_review_screen.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> with WidgetsBindingObserver {
  final OcrService _ocr = OcrService();
  final ImagePicker _picker = ImagePicker();

  CameraController? _cameraController;
  bool _cameraInitializing = false;
  bool _isProcessing = false;
  bool _torchOn = false;
  String? _cameraError;

  bool get _supportsCamera =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_supportsCamera) {
      _initCamera();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      controller.dispose();
      _cameraController = null;
    } else if (state == AppLifecycleState.resumed && _supportsCamera) {
      _initCamera();
    }
  }

  Future<void> _initCamera() async {
    if (_cameraInitializing) return;
    setState(() {
      _cameraInitializing = true;
      _cameraError = null;
    });
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _cameraError = 'No camera detected on this device.');
        return;
      }
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        back,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _cameraController = controller);
    } on CameraException catch (e) {
      setState(() {
        _cameraError = e.code.contains('Denied') || e.code.contains('Access')
            ? 'Camera permission denied. Enable camera access in Android Settings, or use gallery / manual entry below.'
            : 'Camera unavailable (${e.description ?? e.code}). You can still upload a photo or enter text manually.';
      });
    } catch (e) {
      setState(() {
        _cameraError =
            'Could not start camera. Use gallery upload or manual entry below.';
      });
    } finally {
      if (mounted) setState(() => _cameraInitializing = false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    _ocr.dispose();
    super.dispose();
  }

  Future<void> _captureFromCamera() async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized || _isProcessing) {
      return;
    }
    setState(() => _isProcessing = true);
    try {
      final file = await controller.takePicture();
      await _processImagePath(file.path, ScanSource.camera);
    } catch (e) {
      _showMessage('Capture failed. Please hold steady and try again.');
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _pickFromGallery() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );
      if (file == null) return;
      await _processImagePath(file.path, ScanSource.gallery);
    } catch (e) {
      _showMessage(
        'Could not open gallery image. Check photo permission or enter label text manually.',
      );
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  Future<void> _processImagePath(String path, ScanSource source) async {
    final ocrResult = await _ocr.extractTextFromPath(path);
    if (!mounted) return;
    if (ocrResult.errorMessage != null && ocrResult.text.isEmpty) {
      _showMessage(ocrResult.errorMessage!);
    }
    final currency = context.read<AppState>().currencySymbol;
    final parsed = LabelParser.parse(
      ocrResult.text,
      defaultCurrency: currency,
    );
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ScanReviewScreen(
          parsed: parsed,
          rawLabelText: ocrResult.text,
          source: source,
          ocrAvailable: ocrResult.available,
          imagePath: path,
          notice: ocrResult.errorMessage,
        ),
      ),
    );
  }

  Future<void> _toggleTorch() async {
    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) return;
    try {
      final next = !_torchOn;
      await controller.setFlashMode(next ? FlashMode.torch : FlashMode.off);
      setState(() => _torchOn = next);
    } catch (_) {
      _showMessage('Flashlight is not available on this device.');
    }
  }

  Future<void> _openManualEntry({
    String initialText = '',
    ScanSource source = ScanSource.manual,
  }) async {
    final textController = TextEditingController(text: initialText);
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          4,
          16,
          MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Enter or paste label text',
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              'Paste the product title, ingredients, guaranteed analysis, net weight, and price if available.',
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: textController,
              maxLines: 8,
              decoration: const InputDecoration(
                hintText:
                    'Brand Product Name\nIngredients: Chicken, brown rice, ...\nCrude Protein (min) 26%\nMoisture (max) 10%\nNet Weight: 3 kg\nPrice: ₹1850',
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => Navigator.pop(ctx, textController.text.trim()),
              icon: const Icon(Icons.auto_fix_high),
              label: const Text('Parse & Review'),
            ),
          ],
        ),
      ),
    );
    textController.dispose();
    if (result == null || !mounted) return;
    final currency = context.read<AppState>().currencySymbol;
    final parsed = LabelParser.parse(result, defaultCurrency: currency);
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ScanReviewScreen(
          parsed: parsed,
          rawLabelText: result,
          source: source,
          ocrAvailable: false,
        ),
      ),
    );
  }

  void _showMessage(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final activePet = context.watch<AppState>().activePet;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Food Label'),
        actions: [
          if (activePet != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Chip(
                avatar: const Icon(Icons.pets, size: 16),
                label: Text(activePet.name),
                visualDensity: VisualDensity.compact,
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Camera preview card with framing guide
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (_cameraController != null &&
                      _cameraController!.value.isInitialized)
                    CameraPreview(_cameraController!)
                  else
                    Container(
                      color: scheme.surfaceContainerHighest,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _cameraInitializing
                                ? Icons.hourglass_top
                                : Icons.camera_alt_outlined,
                            size: 42,
                            color: scheme.primary,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _cameraInitializing
                                ? 'Starting camera...'
                                : _cameraError ??
                                      'Camera preview is available on Android/iOS. Use gallery upload or manual entry below.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          if (_cameraError != null && _supportsCamera) ...[
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: _initCamera,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Retry camera'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  // Framing guide overlay
                  IgnorePointer(
                    child: Container(
                      margin: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.8),
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        margin: const EdgeInsets.all(8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Frame ingredients + guaranteed analysis',
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                    ),
                  ),
                  if (_cameraController != null &&
                      _cameraController!.value.isInitialized)
                    Positioned(
                      top: 10,
                      right: 10,
                      child: IconButton.filledTonal(
                        tooltip: _torchOn ? 'Turn off light' : 'Turn on light',
                        onPressed: _toggleTorch,
                        icon: Icon(
                          _torchOn ? Icons.flash_on : Icons.flash_off,
                        ),
                      ),
                    ),
                  if (_isProcessing)
                    Container(
                      color: Colors.black45,
                      alignment: Alignment.center,
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: Colors.white),
                          SizedBox(height: 10),
                          Text(
                            'Running on-device OCR...',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Framing & lighting instructions
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(Icons.lightbulb_outline, color: scheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Lighting tips: use bright, even light; flatten curved bags; avoid glare on shiny foil; hold steady for sharp text.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Action buttons
          FilledButton.icon(
            onPressed: (_cameraController?.value.isInitialized ?? false) &&
                    !_isProcessing
                ? _captureFromCamera
                : null,
            icon: const Icon(Icons.camera),
            label: const Text('Capture Label'),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isProcessing ? null : _pickFromGallery,
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Upload Photo'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isProcessing ? null : () => _openManualEntry(),
                  icon: const Icon(Icons.edit_note),
                  label: const Text('Manual Entry'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // Sample demo labels
          Text(
            'Try a sample demo label',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Clearly labeled sample text for testing parsing and assessment offline.',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          for (final sample in SampleCatalog.sampleLabels)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.science_outlined),
                title: Text(sample.title),
                subtitle: Text(sample.subtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  final currency = context.read<AppState>().currencySymbol;
                  final parsed = LabelParser.parse(
                    sample.rawText,
                    defaultCurrency: currency,
                  );
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ScanReviewScreen(
                        parsed: parsed,
                        rawLabelText: sample.rawText,
                        source: ScanSource.sample,
                        ocrAvailable: false,
                        notice:
                            'Sample demo label loaded — not a real camera scan.',
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
