import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;

class ScannedReceipt {
  final double amount;
  final String notes;

  ScannedReceipt({required this.amount, required this.notes});
}

class ReceiptScannerScreen extends StatefulWidget {
  const ReceiptScannerScreen({super.key});

  @override
  State<ReceiptScannerScreen> createState() => _ReceiptScannerScreenState();
}

class _ReceiptScannerScreenState extends State<ReceiptScannerScreen> with SingleTickerProviderStateMixin {
  final ImagePicker _picker = ImagePicker();
  XFile? _imageFile;
  bool _isScanning = false;
  late AnimationController _scanAnimationController;
  final _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

  @override
  void initState() {
    super.initState();
    _scanAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scanAnimationController.dispose();
    _textRecognizer.close();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 2000, // Increase resolution for better sharpness
        imageQuality: 100, // Max quality
      );
      if (pickedFile != null) {
        setState(() {
          _imageFile = pickedFile;
        });
        _processImage(pickedFile);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick image: $e')),
        );
      }
    }
  }

  Future<File?> _enhanceImageForOcr(String path) async {
    try {
      final bytes = await File(path).readAsBytes();
      img.Image? image = img.decodeImage(bytes);
      if (image == null) return null;

      // 1. Grayscale
      image = img.grayscale(image);

      // 2. Adjust Contrast (Increase by 20%)
      image = img.contrast(image, contrast: 1.2);

      // 3. Sharpen (Using a simple kernel)
      // Note: Image package sharpening might be slow for large images, so we use contrast primarily
      
      final processedBytes = img.encodeJpg(image, quality: 95);
      final processedFile = File('${path}_processed.jpg');
      await processedFile.writeAsBytes(processedBytes);
      return processedFile;
    } catch (e) {
      debugPrint('Enhancement error: $e');
      return null;
    }
  }

  Future<void> _processImage(XFile imageFile) async {
    setState(() => _isScanning = true);

    try {
      String recognizedTextStr;
      
      if (kIsWeb) {
        // Fallback for Web as Google ML Kit doesn't support Chrome
        await Future.delayed(const Duration(seconds: 2));
        recognizedTextStr = 'Web Mock: ML Kit not supported on Chrome (Mobile Only)\nTOTAL: 0';
      } else {
        File? inputToOcr;
        final enhancedFile = await _enhanceImageForOcr(imageFile.path);
        inputToOcr = enhancedFile ?? File(imageFile.path);

        final inputImage = InputImage.fromFile(inputToOcr);
        final RecognizedText recognizedText = await _textRecognizer.processImage(inputImage);
        recognizedTextStr = recognizedText.text;
      }
      
      double? detectedTotal;
      String? merchantName;
      
      final lines = recognizedTextStr.split('\n');
      List<double> otherPossibleAmounts = [];
      
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i];
        final upperLine = line.toUpperCase().replaceAll(' ', '');
        
        // 1. Merchant Detection (Usually first 2 lines)
        if (i < 2 && merchantName == null && line.trim().length > 3) {
          if (!RegExp(r'\d{5,}').hasMatch(line)) { // Avoid picking up phone numbers/long IDs
            merchantName = line.trim();
          }
        }

        // 2. Amount Extraction Logic
        // Regex for Indonesian currency format: 75.400 or 75,400 or 75400
        final amountRegex = RegExp(r'(\d{1,3}([\.,]\d{3})+)');
        final match = amountRegex.firstMatch(line);
        
        if (match != null) {
          final rawValue = match.group(0)!;
          final cleanAmount = double.tryParse(rawValue.replaceAll('.', '').replaceAll(',', '')) ?? 0;

          // SKIP common noise like years, dates, or very small amounts
          if (cleanAmount < 100 || (cleanAmount > 2000 && cleanAmount < 2030)) continue;

          // LOGIC: Specific Keywords for TOTAL
          if (upperLine.contains('TOTAL') || upperLine.contains('JUMLAH') || upperLine.contains('GRANDTOTAL')) {
            // Avoid picking up "ANDA HEMAT" or "KEMBALI"
            if (!upperLine.contains('HEMAT') && !upperLine.contains('KEMBALI')) {
              detectedTotal = cleanAmount;
              break; // High confidence match
            }
          }

          // IGNORE lines that are definitely NOT the total (Cash paid or Change)
          if (upperLine.contains('TUNAI') || 
              upperLine.contains('CASH') || 
              upperLine.contains('KEMBALI') || 
              upperLine.contains('CHANGE') ||
              upperLine.contains('BAYAR')) {
            continue;
          }

          otherPossibleAmounts.add(cleanAmount);
        }
      }

      // If no explicit "TOTAL" keyword found, pick the second to last or largest suitable amount
      // (On these receipts, TOTAL is often above TUNAI/KEMBALI)
      if (detectedTotal == null && otherPossibleAmounts.isNotEmpty) {
        otherPossibleAmounts.sort();
        detectedTotal = otherPossibleAmounts.last;
      }

      if (mounted) {
        setState(() => _isScanning = false);
        _showResultDialog(ScannedReceipt(
          amount: detectedTotal ?? 0,
          notes: merchantName != null ? merchantName : 'Receipt Scan',
        ));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isScanning = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error processing receipt: $e')),
        );
      }
    }
  }

  void _showResultDialog(ScannedReceipt result) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: context.appSurfaceColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 28),
            const SizedBox(width: 8),
            const Text('Scan Complete', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Detected Amount:', style: TextStyle(fontSize: 12, color: Colors.grey)),
            Text(
              CurrencyFormatter.formatRupiah(result.amount),
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: context.appPrimaryTextColor),
            ),
            const SizedBox(height: 12),
            const Text('Detected Notes:', style: TextStyle(fontSize: 12, color: Colors.grey)),
            Text(
              result.notes,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: context.appPrimaryTextColor),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              setState(() => _imageFile = null); // Reset
            },
            child: const Text('Retake', style: TextStyle(color: Colors.redAccent)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context, result); // Return to Add Transaction
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: context.appActionColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Use Data', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.appBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Receipt Scanner AI',
          style: TextStyle(color: context.appPrimaryTextColor, fontWeight: FontWeight.w800),
        ),
        leading: IconButton(
          icon: Icon(Icons.close, color: context.appPrimaryTextColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: context.appControlColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: context.appBorderColor, width: 2),
                ),
                child: _imageFile == null
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.document_scanner_outlined, size: 80, color: context.appBorderColor),
                          const SizedBox(height: 16),
                          Text(
                            'No Receipt Selected',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: context.appHintTextColor),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Take a photo or upload from gallery',
                            style: TextStyle(fontSize: 14, color: context.appMutedTextColor),
                          ),
                        ],
                      )
                    : Stack(
                        alignment: Alignment.center,
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(22),
                            child: kIsWeb
                                ? Image.network(_imageFile!.path, fit: BoxFit.cover)
                                : Image.file(File(_imageFile!.path), fit: BoxFit.cover),
                          ),
                          if (_isScanning)
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(22),
                              ),
                            ),
                          if (_isScanning)
                            AnimatedBuilder(
                              animation: _scanAnimationController,
                              builder: (context, child) {
                                return Positioned(
                                  top: _scanAnimationController.value * MediaQuery.of(context).size.height * 0.5,
                                  left: 0,
                                  right: 0,
                                  child: Container(
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: context.appActionColor,
                                      boxShadow: [
                                        BoxShadow(
                                          color: context.appActionColor,
                                          blurRadius: 10,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          if (_isScanning)
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const CircularProgressIndicator(color: Colors.white),
                                const SizedBox(height: 16),
                                const Text(
                                  'AI is analyzing receipt...',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                        ],
                      ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isScanning ? null : () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Gallery'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isScanning ? null : () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Camera'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.appActionColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
