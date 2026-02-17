import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import '../models/receipt_item_model.dart';

class ParsedReceipt {
  final String? shopName;
  final String? address;
  final DateTime? date;
  final double totalAmount;
  final List<ReceiptItemModel> items;

  ParsedReceipt({
    this.shopName,
    this.address,
    this.date,
    required this.totalAmount,
    this.items = const [],
  });
}

class ExtractionService {
  final TextRecognizer _textRecognizer =
      TextRecognizer(script: TextRecognitionScript.latin);

  Future<ParsedReceipt?> extractFromImage(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    final RecognizedText recognizedText =
        await _textRecognizer.processImage(inputImage);
    return _parseRawText(recognizedText.text);
  }

  Future<ParsedReceipt?> extractFromPdf(String pdfPath) async {
    final File file = File(pdfPath);
    final List<int> bytes = await file.readAsBytes();
    final PdfDocument document = PdfDocument(inputBytes: bytes);
    final String text = PdfTextExtractor(document).extractText();
    document.dispose();
    return _parseRawText(text);
  }

  ParsedReceipt _parseRawText(String text) {
    final lines = text.split('\n');
    String? shopName;
    String? address;
    DateTime? date = DateTime.now();
    double totalAmount = 0.0;
    List<ReceiptItemModel> items = [];

    // Basic heuristic: First non-empty line is often shop name
    for (var line in lines) {
      if (line.trim().isNotEmpty) {
        shopName = line.trim();
        break;
      }
    }

    // Try to find total amount (look for "TOTAL", "AMOUNT", etc.)
    final totalRegExp = RegExp(
        r'(TOTAL|AMOUNT|AMT|SUM)[:\s]+\$?\s?(\d+[\.,]\d{2})',
        caseSensitive: false);
    for (var i = lines.length - 1; i >= 0; i--) {
      final match = totalRegExp.firstMatch(lines[i]);
      if (match != null) {
        totalAmount =
            double.tryParse(match.group(2)!.replaceAll(',', '.')) ?? 0.0;
        break;
      }
    }

    // Try to find date
    final dateRegExp = RegExp(r'(\d{1,2})[/\-](\d{1,2})[/\-](\d{2,4})');
    for (var line in lines) {
      final match = dateRegExp.firstMatch(line);
      if (match != null) {
        int day = int.parse(match.group(1)!);
        int month = int.parse(match.group(2)!);
        int year = int.parse(match.group(3)!);
        if (year < 100) year += 2000;
        try {
          date = DateTime(year, month, day);
        } catch (_) {}
        break;
      }
    }

    // Attempt to parse line items
    final itemRegExp =
        RegExp(r'(.+?)\s+(\d+)?\s*[x*]?\s*(\d+[\.,]\d{2})\s+(\d+[\.,]\d{2})');
    for (var line in lines) {
      final match = itemRegExp.firstMatch(line);
      if (match != null) {
        final name = match.group(1)!.trim();
        final qty = double.tryParse(match.group(2) ?? '1') ?? 1.0;
        final price =
            double.tryParse(match.group(3)!.replaceAll(',', '.')) ?? 0.0;
        final total = double.tryParse(match.group(4)!.replaceAll(',', '.')) ??
            price * qty;

        if (!name.toUpperCase().contains('TOTAL')) {
          items.add(ReceiptItemModel(
            name: name,
            quantity: qty,
            pricePerUnit: price,
            total: total,
          ));
        }
      } else {
        final simpleMatch =
            RegExp(r'(.+?)\s+(\d+[\.,]\d{2})$').firstMatch(line);
        if (simpleMatch != null) {
          final name = simpleMatch.group(1)!.trim();
          final total =
              double.tryParse(simpleMatch.group(2)!.replaceAll(',', '.')) ??
                  0.0;
          if (!name.toUpperCase().contains('TOTAL') &&
              !name.toUpperCase().contains('TAX')) {
            items.add(ReceiptItemModel(
              name: name,
              quantity: 1.0,
              pricePerUnit: total,
              total: total,
            ));
          }
        }
      }
    }

    // Heuristic for address: sometimes second or third line
    if (lines.length > 2) {
      address =
          lines.skip(1).take(2).where((l) => l.isNotEmpty).join(', ').trim();
    }

    return ParsedReceipt(
      shopName: shopName,
      address: address,
      date: date,
      totalAmount: totalAmount > 0
          ? totalAmount
          : items.fold<double>(0.0, (sum, item) => sum + item.total),
      items: items,
    );
  }

  void dispose() {
    _textRecognizer.close();
  }
}
