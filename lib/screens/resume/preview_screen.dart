import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../core/constants/app_colors.dart';
import '../../models/resume_model.dart';
import '../../viewmodels/resume_viewmodel.dart';
import '../../services/pdf/pdf_template_service.dart';

class PreviewScreen extends StatefulWidget {
  const PreviewScreen({super.key});

  @override
  State<PreviewScreen> createState() => _PreviewScreenState();
}

class _PreviewScreenState extends State<PreviewScreen> {
  ResumeModel? _resume;
  String _templateId = 'modern';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  void _loadData() {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    _templateId = args?['templateId'] ?? 'modern';
    final resumeVM = context.read<ResumeViewModel>();

    if (resumeVM.currentResume != null) {
      setState(() {
        _resume = resumeVM.currentResume;
        _isLoading = false;
      });
      return;
    }

    final resumeId = args?['resumeId'];
    if (resumeId != null) {
      resumeVM.loadResume(resumeId).then((_) {
        if (mounted) {
          setState(() {
            _resume = resumeVM.currentResume;
            _isLoading = false;
          });
        }
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Color _getTemplateColor() {
    switch (_templateId) {
      case 'modern':
        return const Color(0xFF2563EB);
      case 'professional':
        return const Color(0xFF16A34A);
      case 'creative':
        return const Color(0xFF7C3AED);
      case 'academic':
        return const Color(0xFF0D9488);
      default:
        return const Color(0xFF2563EB);
    }
  }

  Future<void> _downloadPDF() async {
    try {
      final pdfBytes = await _generatePDF();
      await Printing.layoutPdf(
        onLayout: (_) async => pdfBytes,
        name: '${_resume?.fullName ?? 'Resume'}_CV.pdf',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('PDF error: $e'), backgroundColor: AppColors.error),
      );
    }
  }

  Future<Uint8List> _generatePDF() async {
    if (_resume == null) return Uint8List(0);
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.zero,
        build: (context) => PDFTemplateService.getTemplate(_templateId, _resume!),
      ),
    );
    return pdf.save();
  }

  Future<void> _saveResume() async {
    if (_resume == null) return;
    final resumeVM = context.read<ResumeViewModel>();
    final saved = await resumeVM.saveResume(_resume!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(saved != null ? '✅ Resume saved!' : '❌ Save failed'),
        backgroundColor: saved != null ? AppColors.success : AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resume Preview'),
        backgroundColor: _getTemplateColor(),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Resume',
            onPressed: () {
              Navigator.pushNamed(context, '/resume-form')
                  .then((_) => _loadData());
            },
          ),
          IconButton(
              icon: const Icon(Icons.picture_as_pdf),
              tooltip: 'Download PDF',
              onPressed: _downloadPDF),
          IconButton(
              icon: const Icon(Icons.save),
              tooltip: 'Save',
              onPressed: _saveResume),
        ],
      ),
      body: SingleChildScrollView(child: _buildTemplate()),
    );
  }

  Widget _buildTemplate() {
    switch (_templateId) {
      case 'professional':
        return _buildProfessionalTemplate();
      case 'creative':
        return _buildCreativeTemplate();
      case 'academic':
        return _buildAcademicTemplate();
      default:
        return _buildModernTemplate();
    }
  }

  // ── MODERN — matches template screen ──────────────────────────
  Widget _buildModernTemplate() {
    const color = Color(0xFF2563EB);
    final photoBase64 = _resume?.photoBase64;
    return Column(
      children: [
        Container(
          width: double.infinity,
          color: color,
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: Colors.white.withValues(alpha: 0.3),
                backgroundImage:
                    photoBase64 != null ? MemoryImage(base64Decode(photoBase64)) : null,
                child: photoBase64 == null
                    ? Text(_initials(_resume?.fullName ?? 'JD'),
                        style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white))
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text((_resume?.fullName ?? 'JOHN MATHEW').toUpperCase(),
                        style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                    Text(_resume?.title ?? 'Software Engineer',
                        style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withValues(alpha: 0.85))),
                    const SizedBox(height: 8),
                    if (_resume?.email != null)
                      _contactRow(Icons.email, _resume!.email!),
                    if (_resume?.phone != null)
                      _contactRow(Icons.phone, _resume!.phone!),
                    if (_resume?.address != null)
                      _contactRow(Icons.location_on, _resume!.address!),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_resume?.summary != null && _resume!.summary!.isNotEmpty) ...[
                _sectionTitle('PROFESSIONAL SUMMARY', color),
                Text(_resume!.summary!,
                    style: const TextStyle(fontSize: 13, height: 1.5)),
                const SizedBox(height: 20),
              ],
              if (_resume?.experience != null &&
                  _resume!.experience.isNotEmpty) ...[
                _sectionTitle('WORK EXPERIENCE', color),
                ..._resume!.experience.map((e) => _expCard(e.company,
                    e.position, e.duration, e.description ?? '', color)),
                const SizedBox(height: 20),
              ],
              if (_resume?.education != null &&
                  _resume!.education.isNotEmpty) ...[
                _sectionTitle('EDUCATION', color),
                ..._resume!.education.map((e) =>
                    _eduCard(e.school, e.degree, e.fieldOfStudy ?? '', color)),
                const SizedBox(height: 20),
              ],
              if (_resume?.skills != null && _resume!.skills.isNotEmpty) ...[
                _sectionTitle('SKILLS', color),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _resume!.skills
                      .map((s) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                                border:
                                    Border.all(color: color.withValues(alpha: 0.3))),
                            child: Text(s.name,
                                style: TextStyle(
                                    fontSize: 12,
                                    color: color,
                                    fontWeight: FontWeight.w500)),
                          ))
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ── PROFESSIONAL — matches template screen ─────────────────────
  Widget _buildProfessionalTemplate() {
    const color = Color(0xFF16A34A);
    const sideColor = Color(0xFF166534);
    final photoBase64 = _resume?.photoBase64;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 140,
            color: sideColor,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 45,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    backgroundImage:
                        photoBase64 != null ? MemoryImage(base64Decode(photoBase64)) : null,
                    child: photoBase64 == null
                        ? Text(_initials(_resume?.fullName ?? 'JD'),
                            style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white))
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                    child: Text(_resume?.fullName ?? 'JOHN MATHEW',
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                        textAlign: TextAlign.center)),
                Center(
                    child: Text(_resume?.title ?? 'Software Engineer',
                        style: TextStyle(
                            fontSize: 10, color: Colors.white.withValues(alpha: 0.8)),
                        textAlign: TextAlign.center)),
                const SizedBox(height: 16),
                _sideSection('CONTACT'),
                if (_resume?.email != null)
                  _sideItem(Icons.email, _resume!.email!),
                if (_resume?.phone != null)
                  _sideItem(Icons.phone, _resume!.phone!),
                if (_resume?.address != null)
                  _sideItem(Icons.location_on, _resume!.address!),
                const SizedBox(height: 16),
                if (_resume?.skills != null && _resume!.skills.isNotEmpty) ...[
                  _sideSection('SKILLS'),
                  const SizedBox(height: 6),
                  ..._resume!.skills.map((s) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.name,
                                style: const TextStyle(
                                    fontSize: 9, color: Colors.white)),
                            const SizedBox(height: 2),
                            const LinearProgressIndicator(
                                value: 0.75,
                                backgroundColor: Colors.white30,
                                valueColor:
                                    AlwaysStoppedAnimation(Colors.white),
                                minHeight: 4),
                          ],
                        ),
                      )),
                ],
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_resume?.summary != null &&
                      _resume!.summary!.isNotEmpty) ...[
                    _sectionTitle('ABOUT ME', color),
                    Text(_resume!.summary!,
                        style: const TextStyle(fontSize: 12, height: 1.5)),
                    const SizedBox(height: 20),
                  ],
                  if (_resume?.education != null &&
                      _resume!.education.isNotEmpty) ...[
                    _sectionTitle('EDUCATION', color),
                    ..._resume!.education.map((e) => _eduCard(
                        e.school, e.degree, e.fieldOfStudy ?? '', color)),
                    const SizedBox(height: 20),
                  ],
                  if (_resume?.experience != null &&
                      _resume!.experience.isNotEmpty) ...[
                    _sectionTitle('WORK EXPERIENCE', color),
                    ..._resume!.experience.map((e) => _expCard(e.company,
                        e.position, e.duration, e.description ?? '', color)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── CREATIVE — matches template screen ────────────────────────
  Widget _buildCreativeTemplate() {
    const color = Color(0xFF7C3AED);
    const accent = Color(0xFF5B21B6);
    final photoBase64 = _resume?.photoBase64;
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
              gradient: LinearGradient(
                  colors: [color, accent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight)),
          child: Column(
            children: [
              CircleAvatar(
                radius: 45,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                backgroundImage:
                    photoBase64 != null ? MemoryImage(base64Decode(photoBase64)) : null,
                child: photoBase64 == null
                    ? Text(_initials(_resume?.fullName ?? 'JD'),
                        style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Colors.white))
                    : null,
              ),
              const SizedBox(height: 12),
              Text((_resume?.fullName ?? 'JOHN MATHEW').toUpperCase(),
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white)),
              Text(_resume?.title ?? 'Software Engineer',
                  style: TextStyle(
                      fontSize: 14, color: Colors.white.withValues(alpha: 0.85))),
              const SizedBox(height: 8),
              Wrap(
                spacing: 16,
                children: [
                  if (_resume?.email != null)
                    _creativeChip(Icons.email, _resume!.email!),
                  if (_resume?.phone != null)
                    _creativeChip(Icons.phone, _resume!.phone!),
                  if (_resume?.address != null)
                    _creativeChip(Icons.location_on, _resume!.address!),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_resume?.summary != null && _resume!.summary!.isNotEmpty) ...[
                _sectionTitle('ABOUT ME', color),
                Text(_resume!.summary!,
                    style: const TextStyle(fontSize: 13, height: 1.5)),
                const SizedBox(height: 20),
              ],
              if (_resume?.skills != null && _resume!.skills.isNotEmpty) ...[
                _sectionTitle('SKILLS', color),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _resume!.skills
                      .map((s) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                    colors: [color, accent]),
                                borderRadius: BorderRadius.circular(20)),
                            child: Text(s.name,
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500)),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 20),
              ],
              if (_resume?.experience != null &&
                  _resume!.experience.isNotEmpty) ...[
                _sectionTitle('EXPERIENCE', color),
                ..._resume!.experience.map((e) => _expCard(e.company,
                    e.position, e.duration, e.description ?? '', color)),
                const SizedBox(height: 20),
              ],
              if (_resume?.education != null &&
                  _resume!.education.isNotEmpty) ...[
                _sectionTitle('EDUCATION', color),
                ..._resume!.education.map((e) =>
                    _eduCard(e.school, e.degree, e.fieldOfStudy ?? '', color)),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ── ACADEMIC — matches template screen ────────────────────────
  Widget _buildAcademicTemplate() {
    const color = Color(0xFF0D9488);
    final photoBase64 = _resume?.photoBase64;
    return Column(
      children: [
        Container(height: 10, color: color),
        Container(
          width: double.infinity,
          color: Colors.grey.shade50,
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              CircleAvatar(
                radius: 45,
                backgroundColor: color.withValues(alpha: 0.15),
                backgroundImage:
                    photoBase64 != null ? MemoryImage(base64Decode(photoBase64)) : null,
                child: photoBase64 == null
                    ? Text(_initials(_resume?.fullName ?? 'JD'),
                        style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: color))
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text((_resume?.fullName ?? 'JOHN MATHEW').toUpperCase(),
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.bold)),
                    Text(_resume?.title ?? 'Software Engineer',
                        style: TextStyle(
                            fontSize: 14,
                            color: color,
                            fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    if (_resume?.email != null)
                      _academicRow(Icons.email, _resume!.email!),
                    if (_resume?.phone != null)
                      _academicRow(Icons.phone, _resume!.phone!),
                    if (_resume?.address != null)
                      _academicRow(Icons.location_on, _resume!.address!),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(height: 2, color: color.withValues(alpha: 0.3)),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_resume?.summary != null && _resume!.summary!.isNotEmpty) ...[
                _sectionTitle('RESEARCH INTEREST', color),
                Text(_resume!.summary!,
                    style: const TextStyle(fontSize: 13, height: 1.5)),
                const SizedBox(height: 20),
              ],
              if (_resume?.education != null &&
                  _resume!.education.isNotEmpty) ...[
                _sectionTitle('EDUCATION', color),
                ..._resume!.education.map((e) =>
                    _eduCard(e.school, e.degree, e.fieldOfStudy ?? '', color)),
                const SizedBox(height: 20),
              ],
              if (_resume?.experience != null &&
                  _resume!.experience.isNotEmpty) ...[
                _sectionTitle('EXPERIENCE', color),
                ..._resume!.experience.map((e) => _expCard(e.company,
                    e.position, e.duration, e.description ?? '', color)),
                const SizedBox(height: 20),
              ],
              if (_resume?.skills != null && _resume!.skills.isNotEmpty) ...[
                _sectionTitle('SKILLS', color),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _resume!.skills
                      .map((s) => Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                                border:
                                    Border.all(color: color.withValues(alpha: 0.3))),
                            child: Text(s.name,
                                style: TextStyle(fontSize: 12, color: color)),
                          ))
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  // ── Shared Helpers ────────────────────────────────────────────
  Widget _contactRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(children: [
        Icon(icon, size: 12, color: Colors.white70),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 11, color: Colors.white70)),
      ]),
    );
  }

  Widget _creativeChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(12)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 10, color: Colors.white),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 10, color: Colors.white)),
      ]),
    );
  }

  Widget _academicRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(children: [
        Icon(icon, size: 12, color: Colors.grey),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ]),
    );
  }

  Widget _sideSection(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Colors.white)),
        Container(
            height: 1,
            color: Colors.white30,
            margin: const EdgeInsets.only(top: 2, bottom: 4)),
      ]),
    );
  }

  Widget _sideItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(children: [
        Icon(icon, size: 10, color: Colors.white70),
        const SizedBox(width: 4),
        Flexible(
            child: Text(text,
                style: const TextStyle(fontSize: 9, color: Colors.white70),
                overflow: TextOverflow.ellipsis)),
      ]),
    );
  }

  Widget _sectionTitle(String title, Color color) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title,
          style: TextStyle(
              fontSize: 14, fontWeight: FontWeight.bold, color: color)),
      Container(
          height: 1.5,
          color: color.withOpacity(0.3),
          margin: const EdgeInsets.symmetric(vertical: 6)),
    ]);
  }

  Widget _expCard(String company, String position, String duration, String desc,
      Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 4,
                offset: const Offset(0, 2))
          ]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(position,
              style:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
          Text(duration, style: TextStyle(fontSize: 10, color: color)),
        ]),
        Text(company,
            style: TextStyle(
                fontSize: 12, color: color, fontWeight: FontWeight.w500)),
        if (desc.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(desc,
              style: const TextStyle(
                  fontSize: 11, color: Colors.black54, height: 1.4)),
        ],
      ]),
    );
  }

  Widget _eduCard(String school, String degree, String field, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade200)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(degree,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        Text(school,
            style: TextStyle(
                fontSize: 12, color: color, fontWeight: FontWeight.w500)),
        if (field.isNotEmpty)
          Text(field, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ]),
    );
  }

  String _initials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}
