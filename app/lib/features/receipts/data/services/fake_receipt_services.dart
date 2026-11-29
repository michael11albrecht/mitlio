import 'package:mitlio/features/receipts/data/services/receipt_scan_service.dart';
import 'package:mitlio_domain/mitlio_domain.dart';

export 'package:mitlio/features/receipts/data/services/receipt_scan_service.dart'
    show UnavailableReceiptOcrService, UnavailableReceiptScanner;

/// Scripted scanner for tests and DebugDrive: returns a fixed image path.
class FakeReceiptScanner implements ReceiptScanner {
  FakeReceiptScanner({this.imagePath = 'fake_receipt.jpg'});

  final String imagePath;

  /// Makes [scan] return null (user closed the scanner).
  bool cancelled = false;

  /// Makes [scan] throw this error.
  ReceiptScanError? error;

  @override
  Future<String?> scan() async {
    final e = error;
    if (e != null) throw ReceiptScanException(e, 'fake');
    return cancelled ? null : imagePath;
  }
}

/// Scripted OCR for tests and DebugDrive: returns fixed lines.
class FakeReceiptOcrService implements ReceiptOcrService {
  FakeReceiptOcrService({this.lines = const []});

  List<ReceiptLine> lines;

  /// Makes [recognize] throw this error.
  ReceiptScanError? error;

  /// Every image path asked for, in order.
  final List<String> requestedPaths = [];

  @override
  Future<List<ReceiptLine>> recognize(String imagePath) async {
    requestedPaths.add(imagePath);
    final e = error;
    if (e != null) throw ReceiptScanException(e, 'fake');
    return lines;
  }
}
