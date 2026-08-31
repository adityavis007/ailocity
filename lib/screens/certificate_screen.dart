import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/training_model.dart';
import 'package:flutter/services.dart';

class CertificateScreen extends StatelessWidget {
  final CertificateModel certificate;

  const CertificateScreen({super.key, required this.certificate});

  Future<Uint8List> _generatePdf(PdfPageFormat format) async {
    final pdf = pw.Document();

    // Load assets if possible, or use network images
    // For this example, we use network images for logos as placeholders
    final ailocityLogo = await networkImage('https://firebasestorage.googleapis.com/v0/b/ailocity-app.appspot.com/o/assets%2Flogo_flat.png?alt=media');
    final brandLogo = await networkImage(certificate.brandLogoUrl.isNotEmpty 
        ? certificate.brandLogoUrl 
        : 'https://cdn-icons-png.flaticon.com/512/3135/3135715.png');

    pdf.addPage(
      pw.Page(
        pageFormat: format.copyWith(
          width: PdfPageFormat.a4.height,
          height: PdfPageFormat.a4.width,
        ),
        build: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(40),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.orange, width: 5),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Image(ailocityLogo, width: 100),
                    pw.Image(brandLogo, width: 60),
                  ],
                ),
                pw.SizedBox(height: 50),
                pw.Text(
                  'CERTIFICATE OF COMPLETION',
                  style: pw.TextStyle(
                    fontSize: 32,
                    fontWeight: pw.FontWeight.bold,
                    color: PdfColors.orange,
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  'This is proudly awarded to',
                  style: const pw.TextStyle(fontSize: 18),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  certificate.userName.toUpperCase(),
                  style: pw.TextStyle(
                    fontSize: 28,
                    fontWeight: pw.FontWeight.bold,
                    decoration: pw.TextDecoration.underline,
                  ),
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  'for successfully completing the specialized module',
                  style: const pw.TextStyle(fontSize: 16),
                ),
                pw.SizedBox(height: 10),
                pw.Text(
                  certificate.moduleName,
                  style: pw.TextStyle(
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                    fontStyle: pw.FontStyle.italic,
                  ),
                ),
                pw.SizedBox(height: 5),
                pw.Text(
                  'under the ${certificate.brandName} Campaign.',
                  style: const pw.TextStyle(fontSize: 16),
                ),
                pw.Spacer(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      children: [
                        pw.Text(certificate.completedDate, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                        pw.Container(width: 120, height: 1, color: PdfColors.black),
                        pw.Text('Date'),
                      ],
                    ),
                    pw.Column(
                      children: [
                        pw.Text('Ailocity Admin', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontStyle: pw.FontStyle.italic)),
                        pw.Container(width: 120, height: 1, color: PdfColors.black),
                        pw.Text('Authorized Signature'),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    return pdf.save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Digital Certificate", style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: PdfPreview(
        build: (format) => _generatePdf(format),
        canChangePageFormat: false,
        canChangeOrientation: false,
        maxPageWidth: 700,
        actions: [
          PdfPreviewAction(
            icon: const Icon(Icons.share),
            onPressed: (context, build, format) async {
              final bytes = await build(format);
              await Printing.sharePdf(bytes: bytes, filename: 'Ailocity_Certificate_${certificate.certificateId}.pdf');
            },
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -4))],
        ),
        child: SafeArea(
          child: ElevatedButton.icon(
            onPressed: () async {
              final bytes = await _generatePdf(PdfPageFormat.a4);
              await Printing.layoutPdf(onLayout: (format) => bytes);
            },
            icon: const Icon(Icons.download_rounded),
            label: const Text("DOWNLOAD PDF"),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF97316),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
      ),
    );
  }
}
