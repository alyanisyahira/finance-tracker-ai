import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/ocr_service.dart';
import '../models/receipt_model.dart';

class ReceiptProvider extends ChangeNotifier {
  final OcrService _ocrService = OcrService();
  RecognizedReceipt? _currentReceipt;
  bool _isProcessing = false;
  String? _error;
  File? _lastImage;

  RecognizedReceipt? get currentReceipt => _currentReceipt;
  bool get isProcessing => _isProcessing;
  String? get error => _error;
  File? get lastImage => _lastImage;

  /// Scan receipt from image
  Future<RecognizedReceipt?> scanReceipt(File imageFile) async {
    _isProcessing = true;
    _error = null;
    _lastImage = imageFile;
    notifyListeners();

    try {
      // Extract menggunakan Google ML Kit [citation:1]
      final result = await _ocrService.extractReceiptData(imageFile);

      if (!result['success']) {
        _error = result['message'];
        _isProcessing = false;
        notifyListeners();
        return null;
      }

      _currentReceipt = RecognizedReceipt(
        storeName: result['storeName'] ?? 'Toko Tidak Diketahui',
        total: result['total'] ?? 0.0,
        purchaseDate: result['date'],
        items: result['items'] ?? [],
        rawText: result['rawText'] ?? '',
      );

      _isProcessing = false;
      notifyListeners();
      return _currentReceipt;
    } catch (e) {
      _error = 'Error saat scan struk: $e';
      _isProcessing = false;
      notifyListeners();
      return null;
    }
  }

  /// Pick image from gallery and scan
  Future<RecognizedReceipt?> pickAndScanReceipt() async {
    final image = await _ocrService.pickImage(source: ImageSource.gallery);
    if (image == null) {
      _error = 'Tidak ada gambar yang dipilih';
      notifyListeners();
      return null;
    }
    return scanReceipt(image);
  }

  /// Capture from camera and scan
  Future<RecognizedReceipt?> captureAndScanReceipt() async {
    final image = await _ocrService.pickImage(source: ImageSource.camera);
    if (image == null) {
      _error = 'Tidak ada gambar yang diambil';
      notifyListeners();
      return null;
    }
    return scanReceipt(image);
  }

  void clearReceipt() {
    _currentReceipt = null;
    _error = null;
    _lastImage = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _ocrService.dispose();
    super.dispose();
  }
}