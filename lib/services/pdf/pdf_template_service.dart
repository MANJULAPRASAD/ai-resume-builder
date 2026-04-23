import 'dart:convert';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import '../../models/resume_model.dart';
import 'package:printing/printing.dart';

class PDFTemplateService {
  static String _initials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  static pw.Widget _sectionTitle(String title, PdfColor color) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(title, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: color)),
        pw.Container(
          height: 1.5,
          color: PdfColors.grey300,
          margin: const pw.EdgeInsets.symmetric(vertical: 6),
        ),
      ],
    );
  }

  static pw.Widget _expCard(String company, String position, String duration, String desc, PdfColor color) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 12),
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
        border: pw.Border.all(color: PdfColors.grey200),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(position, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
              pw.Text(duration, style: pw.TextStyle(fontSize: 10, color: color)),
            ]
          ),
          pw.Text(company, style: pw.TextStyle(fontSize: 12, color: color)),
          if (desc.isNotEmpty) ...[
            pw.SizedBox(height: 4),
            pw.Text(desc, style: const pw.TextStyle(fontSize: 11, color: PdfColor.fromInt(0xff555555), lineSpacing: 1.4)),
          ],
        ],
      ),
    );
  }

  static pw.Widget _eduCard(String school, String degree, String field, PdfColor color) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 10),
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
        border: pw.Border.all(color: PdfColors.grey200),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(degree, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
          pw.Text(school, style: pw.TextStyle(fontSize: 12, color: color)),
          if (field.isNotEmpty) pw.Text(field, style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey)),
        ],
      ),
    );
  }

  static pw.Widget buildModernTemplate(ResumeModel resume) {
    final color = PdfColor.fromHex('#2563EB');
    final photo = resume.photoBase64 != null ? pw.MemoryImage(base64Decode(resume.photoBase64!)) : null;

    return pw.Column(
      children: [
        pw.Container(
          width: double.infinity,
          color: color,
          padding: const pw.EdgeInsets.all(24),
          child: pw.Row(
            children: [
              pw.Container(
                width: 80, height: 80,
                decoration: pw.BoxDecoration(
                  shape: pw.BoxShape.circle,
                  color: PdfColors.white,
                  image: photo != null ? pw.DecorationImage(image: photo, fit: pw.BoxFit.cover) : null,
                ),
                child: photo == null
                    ? pw.Center(child: pw.Text(_initials(resume.fullName ?? 'JD'), style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold, color: color)))
                    : null,
              ),
              pw.SizedBox(width: 16),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text((resume.fullName ?? 'JOHN MATHEW').toUpperCase(), style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                    pw.Text(resume.title.isNotEmpty ? resume.title : 'Software Engineer', style: const pw.TextStyle(fontSize: 14, color: PdfColors.white)),
                    pw.SizedBox(height: 8),
                    if (resume.email?.isNotEmpty == true) pw.Text(resume.email!, style: const pw.TextStyle(fontSize: 11, color: PdfColors.white)),
                    if (resume.phone?.isNotEmpty == true) pw.Text(resume.phone!, style: const pw.TextStyle(fontSize: 11, color: PdfColors.white)),
                    if (resume.address?.isNotEmpty == true) pw.Text(resume.address!, style: const pw.TextStyle(fontSize: 11, color: PdfColors.white)),
                  ],
                ),
              ),
            ],
          ),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(20),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              if (resume.summary?.isNotEmpty == true) ...[
                _sectionTitle('PROFESSIONAL SUMMARY', color),
                pw.Text(resume.summary!, style: const pw.TextStyle(fontSize: 11, lineSpacing: 1.5)),
                pw.SizedBox(height: 20),
              ],
              if (resume.experience.isNotEmpty) ...[
                _sectionTitle('WORK EXPERIENCE', color),
                ...resume.experience.map((e) => _expCard(e.company, e.position, e.duration, e.description ?? '', color)),
                pw.SizedBox(height: 20),
              ],
              if (resume.education.isNotEmpty) ...[
                _sectionTitle('EDUCATION', color),
                ...resume.education.map((e) => _eduCard(e.school, e.degree, e.fieldOfStudy ?? '', color)),
                pw.SizedBox(height: 20),
              ],
              if (resume.skills.isNotEmpty) ...[
                _sectionTitle('SKILLS', color),
                pw.Wrap(
                  spacing: 8, runSpacing: 8,
                  children: resume.skills.map((s) => pw.Container(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.grey100,
                      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(20)),
                      border: pw.Border.all(color: PdfColors.grey300),
                    ),
                    child: pw.Text(s.name, style: pw.TextStyle(fontSize: 10, color: color)),
                  )).toList(),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget buildProfessionalTemplate(ResumeModel resume) {
    final color = PdfColor.fromHex('#16A34A');
    final sideColor = PdfColor.fromHex('#166534');
    final photo = resume.photoBase64 != null ? pw.MemoryImage(base64Decode(resume.photoBase64!)) : null;

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          flex: 3,
          child: pw.Container(
            color: sideColor,
            padding: const pw.EdgeInsets.all(16),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(
                  child: pw.Container(
                    width: 90, height: 90,
                    decoration: pw.BoxDecoration(
                      shape: pw.BoxShape.circle,
                      color: PdfColors.white,
                      image: photo != null ? pw.DecorationImage(image: photo, fit: pw.BoxFit.cover) : null,
                    ),
                    child: photo == null ? pw.Center(child: pw.Text(_initials(resume.fullName ?? 'JD'), style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold, color: sideColor))) : null,
                  ),
                ),
                pw.SizedBox(height: 12),
                pw.Center(child: pw.Text(resume.fullName ?? 'JOHN MATHEW', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColors.white))),
                pw.Center(child: pw.Text(resume.title.isNotEmpty ? resume.title : 'Software Engineer', style: const pw.TextStyle(fontSize: 10, color: PdfColors.white))),
                pw.SizedBox(height: 20),
                
                pw.Text('CONTACT', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                pw.Container(height: 1, color: PdfColors.grey500, margin: const pw.EdgeInsets.only(top: 4, bottom: 8)),
                if (resume.email?.isNotEmpty == true) pw.Padding(padding: const pw.EdgeInsets.only(bottom: 4), child: pw.Text(resume.email!, style: const pw.TextStyle(fontSize: 9, color: PdfColors.white))),
                if (resume.phone?.isNotEmpty == true) pw.Padding(padding: const pw.EdgeInsets.only(bottom: 4), child: pw.Text(resume.phone!, style: const pw.TextStyle(fontSize: 9, color: PdfColors.white))),
                if (resume.address?.isNotEmpty == true) pw.Padding(padding: const pw.EdgeInsets.only(bottom: 4), child: pw.Text(resume.address!, style: const pw.TextStyle(fontSize: 9, color: PdfColors.white))),
                
                pw.SizedBox(height: 20),
                if (resume.skills.isNotEmpty) ...[
                  pw.Text('SKILLS', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                  pw.Container(height: 1, color: PdfColors.grey500, margin: const pw.EdgeInsets.only(top: 4, bottom: 8)),
                  ...resume.skills.map((s) => pw.Padding(
                    padding: const pw.EdgeInsets.only(bottom: 6),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(s.name, style: const pw.TextStyle(fontSize: 9, color: PdfColors.white)),
                        pw.SizedBox(height: 2),
                        pw.Container(
                          height: 4, width: double.infinity, color: PdfColors.grey500,
                          child: pw.Row(children: [
                            pw.Expanded(flex: 3, child: pw.Container(color: PdfColors.white)),
                            pw.Expanded(flex: 1, child: pw.SizedBox()),
                          ]),
                        ),
                      ]
                    )
                  ))
                ]
              ]
            ),
          )
        ),
        pw.Expanded(
          flex: 7,
          child: pw.Container(
            padding: const pw.EdgeInsets.all(20),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (resume.summary?.isNotEmpty == true) ...[
                  _sectionTitle('ABOUT ME', color),
                  pw.Text(resume.summary!, style: const pw.TextStyle(fontSize: 11, lineSpacing: 1.5)),
                  pw.SizedBox(height: 20),
                ],
                if (resume.education.isNotEmpty) ...[
                  _sectionTitle('EDUCATION', color),
                  ...resume.education.map((e) => _eduCard(e.school, e.degree, e.fieldOfStudy ?? '', color)),
                  pw.SizedBox(height: 20),
                ],
                if (resume.experience.isNotEmpty) ...[
                  _sectionTitle('WORK EXPERIENCE', color),
                  ...resume.experience.map((e) => _expCard(e.company, e.position, e.duration, e.description ?? '', color)),
                ],
              ],
            ),
          )
        ),
      ]
    );
  }

  static pw.Widget buildCreativeTemplate(ResumeModel resume) {
    final color = PdfColor.fromHex('#7C3AED');
    final accent = PdfColor.fromHex('#5B21B6');
    final photo = resume.photoBase64 != null ? pw.MemoryImage(base64Decode(resume.photoBase64!)) : null;

    return pw.Column(
      children: [
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(24),
          decoration: pw.BoxDecoration(
            gradient: pw.LinearGradient(
              colors: [color, accent],
              begin: pw.Alignment.topLeft,
              end: pw.Alignment.bottomRight
            )
          ),
          child: pw.Column(
            children: [
              pw.Container(
                width: 90, height: 90,
                decoration: pw.BoxDecoration(
                  shape: pw.BoxShape.circle,
                  color: PdfColors.white,
                  image: photo != null ? pw.DecorationImage(image: photo, fit: pw.BoxFit.cover) : null,
                ),
                child: photo == null ? pw.Center(child: pw.Text(_initials(resume.fullName ?? 'JD'), style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold, color: color))) : null,
              ),
              pw.SizedBox(height: 12),
              pw.Text((resume.fullName ?? 'JOHN MATHEW').toUpperCase(), style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
              pw.Text(resume.title.isNotEmpty ? resume.title : 'Software Engineer', style: const pw.TextStyle(fontSize: 14, color: PdfColors.white)),
              pw.SizedBox(height: 8),
              pw.Wrap(
                spacing: 16,
                children: [
                  if (resume.email?.isNotEmpty == true) pw.Text(resume.email!, style: const pw.TextStyle(color: PdfColors.white, fontSize: 10)),
                  if (resume.phone?.isNotEmpty == true) pw.Text(resume.phone!, style: const pw.TextStyle(color: PdfColors.white, fontSize: 10)),
                  if (resume.address?.isNotEmpty == true) pw.Text(resume.address!, style: const pw.TextStyle(color: PdfColors.white, fontSize: 10)),
                ]
              )
            ]
          )
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(20),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              if (resume.summary?.isNotEmpty == true) ...[
                _sectionTitle('ABOUT ME', color),
                pw.Text(resume.summary!, style: const pw.TextStyle(fontSize: 11, lineSpacing: 1.5)),
                pw.SizedBox(height: 20),
              ],
              if (resume.skills.isNotEmpty) ...[
                _sectionTitle('SKILLS', color),
                pw.Wrap(
                  spacing: 8, runSpacing: 8,
                  children: resume.skills.map((s) => pw.Container(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: pw.BoxDecoration(color: color, borderRadius: const pw.BorderRadius.all(pw.Radius.circular(20))),
                    child: pw.Text(s.name, style: const pw.TextStyle(fontSize: 10, color: PdfColors.white)),
                  )).toList(),
                ),
                pw.SizedBox(height: 20),
              ],
              if (resume.experience.isNotEmpty) ...[
                _sectionTitle('EXPERIENCE', color),
                ...resume.experience.map((e) => _expCard(e.company, e.position, e.duration, e.description ?? '', color)),
                pw.SizedBox(height: 20),
              ],
              if (resume.education.isNotEmpty) ...[
                _sectionTitle('EDUCATION', color),
                ...resume.education.map((e) => _eduCard(e.school, e.degree, e.fieldOfStudy ?? '', color)),
              ],
            ]
          )
        )
      ]
    );
  }

  static pw.Widget buildAcademicTemplate(ResumeModel resume) {
    final color = PdfColor.fromHex('#0D9488');
    final photo = resume.photoBase64 != null ? pw.MemoryImage(base64Decode(resume.photoBase64!)) : null;

    return pw.Column(
      children: [
        pw.Container(height: 10, color: color),
        pw.Container(
          width: double.infinity,
          color: PdfColors.grey50,
          padding: const pw.EdgeInsets.all(24),
          child: pw.Row(
            children: [
              pw.Container(
                width: 90, height: 90,
                decoration: pw.BoxDecoration(
                  shape: pw.BoxShape.circle,
                  color: PdfColors.white,
                  border: pw.Border.all(color: color, width: 2),
                  image: photo != null ? pw.DecorationImage(image: photo, fit: pw.BoxFit.cover) : null,
                ),
                child: photo == null ? pw.Center(child: pw.Text(_initials(resume.fullName ?? 'JD'), style: pw.TextStyle(fontSize: 28, fontWeight: pw.FontWeight.bold, color: color))) : null,
              ),
              pw.SizedBox(width: 16),
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text((resume.fullName ?? 'JOHN MATHEW').toUpperCase(), style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: PdfColors.black)),
                    pw.Text(resume.title.isNotEmpty ? resume.title : 'Software Engineer', style: pw.TextStyle(fontSize: 14, color: color)),
                    pw.SizedBox(height: 8),
                    if (resume.email?.isNotEmpty == true) pw.Text(resume.email!, style: const pw.TextStyle(color: PdfColors.grey700, fontSize: 10)),
                    if (resume.phone?.isNotEmpty == true) pw.Text(resume.phone!, style: const pw.TextStyle(color: PdfColors.grey700, fontSize: 10)),
                    if (resume.address?.isNotEmpty == true) pw.Text(resume.address!, style: const pw.TextStyle(color: PdfColors.grey700, fontSize: 10)),
                  ]
                )
              )
            ]
          )
        ),
        pw.Container(height: 2, color: PdfColors.grey300),
        pw.Padding(
          padding: const pw.EdgeInsets.all(20),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
               if (resume.summary?.isNotEmpty == true) ...[
                _sectionTitle('RESEARCH INTEREST', color),
                pw.Text(resume.summary!, style: const pw.TextStyle(fontSize: 11, lineSpacing: 1.5)),
                pw.SizedBox(height: 20),
              ],
              if (resume.education.isNotEmpty) ...[
                _sectionTitle('EDUCATION', color),
                ...resume.education.map((e) => _eduCard(e.school, e.degree, e.fieldOfStudy ?? '', color)),
                pw.SizedBox(height: 20),
              ],
              if (resume.experience.isNotEmpty) ...[
                _sectionTitle('EXPERIENCE', color),
                ...resume.experience.map((e) => _expCard(e.company, e.position, e.duration, e.description ?? '', color)),
                pw.SizedBox(height: 20),
              ],
              if (resume.skills.isNotEmpty) ...[
                _sectionTitle('SKILLS', color),
                pw.Wrap(
                  spacing: 8, runSpacing: 8,
                  children: resume.skills.map((s) => pw.Container(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.white,
                      border: pw.Border.all(color: PdfColors.grey300),
                      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
                    ),
                    child: pw.Text(s.name, style: pw.TextStyle(fontSize: 10, color: color)),
                  )).toList(),
                ),
              ],
            ]
          )
        )
      ]
    );
  }

  static pw.Widget getTemplate(String templateId, ResumeModel resume) {
    switch (templateId) {
      case 'professional': return buildProfessionalTemplate(resume);
      case 'creative': return buildCreativeTemplate(resume);
      case 'academic': return buildAcademicTemplate(resume);
      case 'modern':
      default:
        return buildModernTemplate(resume);
    }
  }
}