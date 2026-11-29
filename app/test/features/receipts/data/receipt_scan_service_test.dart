import 'package:flutter_test/flutter_test.dart';
import 'package:mitlio/features/receipts/data/services/fake_receipt_services.dart';
import 'package:mitlio/features/receipts/data/services/receipt_scan_service.dart';
import 'package:mitlio_domain/mitlio_domain.dart';

void main() {
  late FakeReceiptScanner scanner;
  late FakeReceiptOcrService ocr;
  late ReceiptScanService service;

  setUp(() {
    scanner = FakeReceiptScanner(imagePath: '/tmp/r.jpg');
    ocr = FakeReceiptOcrService(
      lines: const [
        ReceiptLine('REWE Markt'),
        ReceiptLine('12.03.2026'),
        ReceiptLine('SUMME EUR 23,50'),
      ],
    );
    service = ReceiptScanService(scanner: scanner, ocr: ocr);
  });

  test('success: scans, recognises, parses into a draft', () async {
    final outcome = await service.scanAndParse();
    expect(outcome, isA<ReceiptScanSuccess>());
    final ok = outcome as ReceiptScanSuccess;
    expect(ok.imagePath, '/tmp/r.jpg');
    expect(ok.draft.totalCents.value, 2350);
    expect(ocr.requestedPaths, ['/tmp/r.jpg']);
  });

  test('user cancels the scanner: cancelled, OCR never runs', () async {
    scanner.cancelled = true;
    expect(await service.scanAndParse(), isA<ReceiptScanCancelled>());
    expect(ocr.requestedPaths, isEmpty);
  });

  for (final error in ReceiptScanError.values) {
    test('scanner failure $error is surfaced, not swallowed', () async {
      scanner.error = error;
      final outcome = await service.scanAndParse();
      expect(outcome, isA<ReceiptScanFailure>());
      expect((outcome as ReceiptScanFailure).error, error);
      expect(ocr.requestedPaths, isEmpty);
    });

    test('ocr failure $error is surfaced, not swallowed', () async {
      ocr.error = error;
      final outcome = await service.scanAndParse();
      expect((outcome as ReceiptScanFailure).error, error);
    });
  }

  test('no text recognised: noTextFound failure', () async {
    ocr.lines = const [];
    final outcome = await service.scanAndParse();
    expect((outcome as ReceiptScanFailure).error, ReceiptScanError.noTextFound);
  });

  test('text but nothing parseable: success with an empty draft', () async {
    ocr.lines = const [ReceiptLine('lorem ipsum')];
    final outcome = await service.scanAndParse();
    final ok = outcome as ReceiptScanSuccess;
    expect(ok.draft.totalCents.isEmpty, isTrue);
  });

  test('unavailable services report unavailable', () async {
    const unavailable = ReceiptScanService(
      scanner: UnavailableReceiptScanner(),
      ocr: UnavailableReceiptOcrService(),
    );
    final outcome = await unavailable.scanAndParse();
    expect(
      (outcome as ReceiptScanFailure).error,
      ReceiptScanError.unavailable,
    );
  });
}
