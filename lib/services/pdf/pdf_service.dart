import 'dart:typed_data';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import '../../models/resume_model.dart';

class PDFService {
  // ✅ Generate PDF from resume data
  static Future<Uint8List> generateResumePDF(ResumeModel resume) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (pw.Context context) {
          return [
            // ── Header ────────────────────────────────────────────
            pw.Container(
              padding: const pw.EdgeInsets.all(20),
              decoration: const pw.BoxDecoration(
                color: PdfColors.blue700,
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    (resume.fullName ?? 'Your Name').toUpperCase(),
                    style: pw.TextStyle(
                      fontSize: 28,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    resume.title,
                    style: const pw.TextStyle(
                      color: PdfColors.white,
                      fontSize: 14,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Text(
                    [resume.email, resume.phone, resume.address]
                        .where((e) => e != null && e.isNotEmpty)
                        .join(' | '),
                    style: const pw.TextStyle(
                      color: PdfColors.grey300,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 20),

            // ── Summary ───────────────────────────────────────────
            if (resume.summary != null && resume.summary!.isNotEmpty) ...[
              _sectionTitle('Professional Summary'),
              pw.Text(
                resume.summary!,
                style: const pw.TextStyle(fontSize: 11),
              ),
              pw.SizedBox(height: 16),
            ],

            // ── Experience ────────────────────────────────────────
            if (resume.experience.isNotEmpty) ...[
              _sectionTitle('Work Experience'),
              ...resume.experience.map((exp) => pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        '${exp.position} at ${exp.company}',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      pw.Text(
                        exp.duration,
                        style: const pw.TextStyle(
                          fontSize: 10,
                          color: PdfColors.grey600,
                        ),
                      ),
                      if (exp.description != null)
                        pw.Text(
                          exp.description!,
                          style: const pw.TextStyle(fontSize: 11),
                        ),
                      pw.SizedBox(height: 10),
                    ],
                  )),
            ],

            // ── Education ─────────────────────────────────────────
            if (resume.education.isNotEmpty) ...[
              _sectionTitle('Education'),
              ...resume.education.map((edu) => pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        '${edu.degree} - ${edu.school}',
                        style: pw.TextStyle(
                          fontWeight: pw.FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                      if (edu.fieldOfStudy != null)
                        pw.Text(
                          edu.fieldOfStudy!,
                          style: const pw.TextStyle(fontSize: 11),
                        ),
                      pw.Text(
                        edu.duration,
                        style: const pw.TextStyle(
                          fontSize: 10,
                          color: PdfColors.grey600,
                        ),
                      ),
                      pw.SizedBox(height: 10),
                    ],
                  )),
            ],

            // ── Skills ────────────────────────────────────────────
            if (resume.skills.isNotEmpty) ...[
              _sectionTitle('Skills'),
              pw.Wrap(
                spacing: 8,
                runSpacing: 4,
                children: resume.skills
                    .map((skill) => pw.Container(
                          padding: const pw.EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: const pw.BoxDecoration(
                            color: PdfColors.blue100,
                            borderRadius: pw.BorderRadius.all(
                              pw.Radius.circular(4),
                            ),
                          ),
                          child: pw.Text(
                            skill.name,
                            style: const pw.TextStyle(fontSize: 10),
                          ),
                        ))
                    .toList(),
              ),
            ],
          ];
        },
      ),
    );

    return pdf.save();
  }

  // ✅ Download/Print PDF - works on both Android and Web
  static Future<void> downloadPDF(ResumeModel resume) async {
    final pdfData = await generateResumePDF(resume);
    await Printing.layoutPdf(
      onLayout: (_) async => pdfData,
      name: '${resume.fullName ?? 'Resume'}_CV.pdf',
    );
  }

  // ✅ Section title helper
  static pw.Widget _sectionTitle(String title) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 14,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.blue700,
          ),
        ),
        pw.Divider(color: PdfColors.blue200),
        pw.SizedBox(height: 6),
      ],
    );
  }
}
