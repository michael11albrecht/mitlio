import 'package:mitlio_domain/mitlio_domain.dart';

/// Why a scan or recognition did not produce text. The UI maps each case to a
/// plain message (what happened + what to do); none is ever swallowed.
enum ReceiptScanError {
  /// The camera permission was refused: ask the user to allow it in settings.
  permissionDenied,

  /// No scanner or OCR on this device or build: type the expense by hand.
  unavailable,

  /// The photo contained no readable text: retry with better light.
  noTextFound,

  /// Anything else the platform reported.
  failed,
}

/// Platform document scanner (edge detection, perspective fix). Returns the
/// path of the scanned image, or null when the user cancelled.
// ignore: one_member_abstracts, platform plugin boundary, faked in tests
abstract interface class ReceiptScanner {
  /// Throws [ReceiptScanException] for a failure; null means cancelled.
  Future<String?> scan();
}

/// On-device, fully offline OCR (ADR-26). Never sends the image or any usage
/// data anywhere.
// ignore: one_member_abstracts, platform plugin boundary, faked in tests
abstract interface class ReceiptOcrService {
  /// Text lines of the image at [imagePath], top to bottom, with boxes
  /// normalised to 0..1 when the platform provides them. Throws
  /// [ReceiptScanException] for a failure; an empty list means no text.
  Future<List<ReceiptLine>> recognize(String imagePath);
}

/// Failure of a [ReceiptScanner] or [ReceiptOcrService].
class ReceiptScanException implements Exception {
  const ReceiptScanException(this.error, [this.detail]);

  final ReceiptScanError error;

  /// Technical detail for the log, never shown to the user.
  final String? detail;

  @override
  String toString() => 'ReceiptScanException($error, $detail)';
}

/// Result of [ReceiptScanService.scanAndParse].
sealed class ReceiptScanOutcome {
  const ReceiptScanOutcome();
}

final class ReceiptScanSuccess extends ReceiptScanOutcome {
  const ReceiptScanSuccess({required this.draft, required this.imagePath});

  final ReceiptDraft draft;

  /// The scanned image, for the crop next to the total. Stays local.
  final String imagePath;
}

/// The user closed the scanner: nothing to show, not an error.
final class ReceiptScanCancelled extends ReceiptScanOutcome {
  const ReceiptScanCancelled();
}

final class ReceiptScanFailure extends ReceiptScanOutcome {
  const ReceiptScanFailure(this.error);

  final ReceiptScanError error;
}

/// Scanner, then OCR, then domain `parseReceipt`. OCR text is not kept beyond
/// the returned draft (ADR-26 §4).
class ReceiptScanService {
  const ReceiptScanService({required this.scanner, required this.ocr});

  final ReceiptScanner scanner;
  final ReceiptOcrService ocr;

  Future<ReceiptScanOutcome> scanAndParse() async {
    try {
      final path = await scanner.scan();
      if (path == null) return const ReceiptScanCancelled();
      final lines = await ocr.recognize(path);
      if (lines.every((l) => l.text.trim().isEmpty)) {
        return const ReceiptScanFailure(ReceiptScanError.noTextFound);
      }
      return ReceiptScanSuccess(draft: parseReceipt(lines), imagePath: path);
    } on ReceiptScanException catch (e) {
      return ReceiptScanFailure(e.error);
    }
  }
}

/// No platform implementation in this build: every scan reports unavailable
/// so the UI can hide or explain the "Foto" entry.
class UnavailableReceiptScanner implements ReceiptScanner {
  const UnavailableReceiptScanner();

  @override
  Future<String?> scan() async =>
      throw const ReceiptScanException(ReceiptScanError.unavailable);
}

class UnavailableReceiptOcrService implements ReceiptOcrService {
  const UnavailableReceiptOcrService();

  @override
  Future<List<ReceiptLine>> recognize(String imagePath) async =>
      throw const ReceiptScanException(ReceiptScanError.unavailable);
}
