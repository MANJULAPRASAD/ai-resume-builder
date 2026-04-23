import 'package:flutter/material.dart';
import '../../routes/app_routes.dart';
import '../../core/constants/app_colors.dart';
import '../../widgets/buttons/custom_button.dart';

class TemplateScreen extends StatefulWidget {
  const TemplateScreen({super.key});

  @override
  State<TemplateScreen> createState() => _TemplateScreenState();
}

class _TemplateScreenState extends State<TemplateScreen> {
  String _selectedId = 'modern';
  String _filter = 'ALL';

  final List<Map<String, dynamic>> templates = const [
    {
      'id': 'modern',
      'name': 'Modern',
      'category': 'MODERN',
      'color': Color(0xFF2563EB),
      'accent': Color(0xFF1E40AF),
    },
    {
      'id': 'professional',
      'name': 'Professional',
      'category': 'PROFESSIONAL',
      'color': Color(0xFF16A34A),
      'accent': Color(0xFF166534),
    },
    {
      'id': 'creative',
      'name': 'Creative',
      'category': 'MODERN',
      'color': Color(0xFF7C3AED),
      'accent': Color(0xFF5B21B6),
    },
    {
      'id': 'academic',
      'name': 'Academic',
      'category': 'PROFESSIONAL',
      'color': Color(0xFF0D9488),
      'accent': Color(0xFF0F766E),
    },
  ];

  List<Map<String, dynamic>> get filteredTemplates {
    if (_filter == 'ALL') return templates;
    return templates.where((t) => t['category'] == _filter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final resumeId = args?['resumeId'];

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: const Text('Choose Template'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Filter tabs
          Container(
            color: AppColors.primary,
            child: Row(
              children: ['ALL', 'PROFESSIONAL', 'MODERN'].map((f) {
                final isActive = _filter == f;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => _filter = f),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: isActive ? Colors.white : Colors.transparent,
                            width: 3,
                          ),
                        ),
                      ),
                      child: Text(
                        f,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isActive ? Colors.white : Colors.white60,
                          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.58,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: filteredTemplates.length,
              itemBuilder: (context, index) {
                final t = filteredTemplates[index];
                final isSelected = _selectedId == t['id'];

                return GestureDetector(
                  onTap: () => setState(() => _selectedId = t['id']),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? t['color'] as Color : Colors.grey.shade200,
                        width: isSelected ? 3 : 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: isSelected
                              ? (t['color'] as Color).withValues(alpha: 0.3)
                              : Colors.black.withValues(alpha: 0.06),
                          blurRadius: isSelected ? 16 : 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // CV Thumbnail
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(10),
                            ),
                            child: OverflowBox(
                              maxWidth: double.infinity,
                              maxHeight: double.infinity,
                              child: Transform.scale(
                                scale: 0.38,
                                alignment: Alignment.topCenter,
                                child: SizedBox(
                                  width: 400,
                                  child: _buildFullCVPreview(t),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Template name
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: t['color'] as Color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                t['name'],
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: t['color'] as Color,
                                ),
                              ),
                              const Spacer(),
                              if (isSelected)
                                Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: t['color'] as Color,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.check, color: Colors.white, size: 10),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Bottom buttons
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Back',
                    onPressed: () => Navigator.pop(context),
                    isOutlined: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomButton(
                    text: 'Use Template',
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.preview,
                        arguments: {
                          'templateId': _selectedId,
                          'resumeId': resumeId,
                        },
                      );
                    },
                    icon: Icons.arrow_forward,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFullCVPreview(Map<String, dynamic> t) {
    switch (t['id']) {
      case 'modern': return _ModernCVPreview(color: t['color'], accent: t['accent']);
      case 'professional': return _ProfessionalCVPreview(color: t['color'], accent: t['accent']);
      case 'creative': return _CreativeCVPreview(color: t['color'], accent: t['accent']);
      case 'academic': return _AcademicCVPreview(color: t['color'], accent: t['accent']);
      default: return _ModernCVPreview(color: t['color'], accent: t['accent']);
    }
  }
}

// ── MODERN CV PREVIEW ──────────────────────────────────────────────────────────
class _ModernCVPreview extends StatelessWidget {
  final Color color;
  final Color accent;
  const _ModernCVPreview({required this.color, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            width: double.infinity,
            color: color,
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white.withValues(alpha: 0.3),
                  child: const Icon(Icons.person, size: 35, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('JOHN MATHEW', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                      const SizedBox(height: 2),
                      Text('Software Engineer', style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.8))),
                      const SizedBox(height: 4),
                      Row(children: [
                        const Icon(Icons.email, size: 10, color: Colors.white70),
                        const SizedBox(width: 3),
                        Text('john@email.com', style: TextStyle(fontSize: 9, color: Colors.white.withValues(alpha: 0.7))),
                      ]),
                      Row(children: [
                        const Icon(Icons.phone, size: 10, color: Colors.white70),
                        const SizedBox(width: 3),
                        Text('+1 234 567 890', style: TextStyle(fontSize: 9, color: Colors.white.withValues(alpha: 0.7))),
                      ]),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionHeader('PROFESSIONAL SUMMARY', color),
                const SizedBox(height: 4),
                const Text('Senior developer with 8+ years experience leading teams and architecting scalable mobile solutions. Expert in Flutter with 15+ successful app launches.', style: TextStyle(fontSize: 9, color: Colors.black87), maxLines: 3),
                const SizedBox(height: 10),

                _sectionHeader('WORK EXPERIENCE', color),
                const SizedBox(height: 6),
                _expItem('Engineer at syco labs', 'Jan 2020 - Present', 'Architected scalable Flutter applications using BLoC pattern', color),
                const SizedBox(height: 6),
                _expItem('Junior Developer', 'Jan 2018 - Dec 2019', 'Developed mobile apps for clients across various industries', color),
                const SizedBox(height: 10),

                _sectionHeader('EDUCATION', color),
                const SizedBox(height: 6),
                _eduItem('SE - NSBM', 'BSc Software Engineering', '2014 - 2018', color),
                const SizedBox(height: 10),

                _sectionHeader('SKILLS', color),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: ['Flutter', 'Python', 'JS', 'JAVA', 'React'].map((s) =>
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: color.withValues(alpha: 0.3)),
                      ),
                      child: Text(s, style: TextStyle(fontSize: 8, color: color)),
                    )
                  ).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── PROFESSIONAL CV PREVIEW ────────────────────────────────────────────────────
class _ProfessionalCVPreview extends StatelessWidget {
  final Color color;
  final Color accent;
  const _ProfessionalCVPreview({required this.color, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left sidebar
          Container(
            width: 130,
            color: accent,
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.white.withValues(alpha: 0.3),
                    child: const Icon(Icons.person, size: 40, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 8),
                const Center(child: Text('JOHN MATHEW', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white))),
                Center(child: Text('Software Engineer', style: TextStyle(fontSize: 8, color: Colors.white.withValues(alpha: 0.8)))),
                const SizedBox(height: 12),
                _sidebarSection('CONTACT', Colors.white),
                const SizedBox(height: 4),
                _sidebarItem(Icons.email, 'john@email.com'),
                _sidebarItem(Icons.phone, '+1 234 567'),
                _sidebarItem(Icons.location_on, 'New York, USA'),
                const SizedBox(height: 10),
                _sidebarSection('SKILLS', Colors.white),
                const SizedBox(height: 4),
                ...['Flutter', 'Python', 'JS', 'JAVA'].map((s) =>
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s, style: const TextStyle(fontSize: 8, color: Colors.white)),
                        const SizedBox(height: 2),
                        const LinearProgressIndicator(
                          value: 0.75,
                          backgroundColor: Colors.white30,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                          minHeight: 3,
                        ),
                      ],
                    ),
                  )
                ),
              ],
            ),
          ),

          // Right content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionHeader('ABOUT ME', color),
                  const SizedBox(height: 4),
                  const Text('Senior developer with 8+ years experience in mobile development. Expert in Flutter and cross-platform solutions.', style: TextStyle(fontSize: 8, color: Colors.black87), maxLines: 3),
                  const SizedBox(height: 10),
                  _sectionHeader('EDUCATION', color),
                  const SizedBox(height: 4),
                  _eduItem('NSBM Green University', 'BSc Software Eng', '2014-2018', color),
                  _eduItem('Oxford University', 'MSc Computer Science', '2018-2020', color),
                  const SizedBox(height: 10),
                  _sectionHeader('WORK EXPERIENCE', color),
                  const SizedBox(height: 4),
                  _expItem('Engineer at syco labs', 'Jan 2020 - Present', 'Architected scalable Flutter apps using BLoC', color),
                  _expItem('Junior Developer', 'Jan 2018 - Dec 2019', 'Developed mobile apps for clients', color),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── CREATIVE CV PREVIEW ────────────────────────────────────────────────────────
class _CreativeCVPreview extends StatelessWidget {
  final Color color;
  final Color accent;
  const _CreativeCVPreview({required this.color, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF5F3FF),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Gradient header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color, accent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 35,
                  backgroundColor: Colors.white.withValues(alpha: 0.3),
                  child: const Icon(Icons.person, size: 40, color: Colors.white),
                ),
                const SizedBox(height: 8),
                const Text('JOHN MATHEW', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                Text('Software Engineer', style: TextStyle(fontSize: 11, color: Colors.white.withValues(alpha: 0.8))),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _contactChip(Icons.email, 'john@email.com'),
                    const SizedBox(width: 8),
                    _contactChip(Icons.phone, '+1 234 567'),
                  ],
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionHeader('ABOUT ME', color),
                const SizedBox(height: 4),
                const Text('Creative developer with passion for building beautiful and functional mobile applications.', style: TextStyle(fontSize: 9), maxLines: 2),
                const SizedBox(height: 10),

                _sectionHeader('SKILLS', color),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: ['Flutter', 'Python', 'JS', 'JAVA', 'React', 'Firebase'].map((s) =>
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: color.withValues(alpha: 0.3)),
                      ),
                      child: Text(s, style: TextStyle(fontSize: 8, color: color)),
                    )
                  ).toList(),
                ),
                const SizedBox(height: 10),

                _sectionHeader('EXPERIENCE', color),
                const SizedBox(height: 6),
                _expItem('Engineer at syco labs', 'Jan 2020 - Present', 'Architected scalable Flutter apps', color),
                const SizedBox(height: 10),

                _sectionHeader('EDUCATION', color),
                const SizedBox(height: 6),
                _eduItem('SE - NSBM', 'BSc Software Engineering', '2014 - 2018', color),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _contactChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 8, color: Colors.white),
          const SizedBox(width: 3),
          Text(text, style: const TextStyle(fontSize: 7, color: Colors.white)),
        ],
      ),
    );
  }
}

// ── ACADEMIC CV PREVIEW ────────────────────────────────────────────────────────
class _AcademicCVPreview extends StatelessWidget {
  final Color color;
  final Color accent;
  const _AcademicCVPreview({required this.color, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top bar
          Container(height: 8, color: color),

          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.grey.shade50,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 35,
                  backgroundColor: color.withValues(alpha: 0.15),
                  child: Icon(Icons.person, size: 40, color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('JOHN MATHEW', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Text('Software Engineer', style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 4),
                      const Row(children: [
                        Icon(Icons.email, size: 10, color: Colors.grey),
                        SizedBox(width: 3),
                        Text('john@email.com', style: TextStyle(fontSize: 8, color: Colors.grey)),
                      ]),
                      const Row(children: [
                        Icon(Icons.phone, size: 10, color: Colors.grey),
                        SizedBox(width: 3),
                        Text('+1 234 567 890', style: TextStyle(fontSize: 8, color: Colors.grey)),
                      ]),
                      const Row(children: [
                        Icon(Icons.location_on, size: 10, color: Colors.grey),
                        SizedBox(width: 3),
                        Text('New York, USA', style: TextStyle(fontSize: 8, color: Colors.grey)),
                      ]),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Container(height: 2, color: color.withValues(alpha: 0.3)),

          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionHeader('RESEARCH INTEREST', color),
                const SizedBox(height: 4),
                const Text('Senior developer with 8+ years experience in mobile development and academic research.', style: TextStyle(fontSize: 9), maxLines: 2),
                const SizedBox(height: 10),

                _sectionHeader('EDUCATION', color),
                const SizedBox(height: 6),
                _eduItem('NSBM Green University', 'BSc Software Eng', '2014-2018', color),
                _eduItem('Oxford University', 'MSc Computer Science', '2018-2020', color),
                const SizedBox(height: 10),

                _sectionHeader('EXPERIENCE', color),
                const SizedBox(height: 6),
                _expItem('Engineer at syco labs', 'Jan 2020 - Present', 'Architected scalable Flutter apps', color),
                const SizedBox(height: 10),

                _sectionHeader('SKILLS', color),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: ['Flutter', 'Python', 'JS', 'JAVA', 'React'].map((s) =>
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: color.withValues(alpha: 0.3)),
                      ),
                      child: Text(s, style: TextStyle(fontSize: 8, color: color)),
                    )
                  ).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── SHARED HELPERS ─────────────────────────────────────────────────────────────
Widget _sectionHeader(String title, Color color) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color)),
      Container(height: 1, color: color.withValues(alpha: 0.3), margin: const EdgeInsets.only(top: 2)),
    ],
  );
}

Widget _expItem(String title, String date, String desc, Color color) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
        Text(date, style: TextStyle(fontSize: 8, color: color)),
        Text(desc, style: const TextStyle(fontSize: 8, color: Colors.black54), maxLines: 2),
      ],
    ),
  );
}

Widget _eduItem(String school, String degree, String years, Color color) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(school, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
        Text(degree, style: TextStyle(fontSize: 8, color: color)),
        Text(years, style: const TextStyle(fontSize: 8, color: Colors.grey)),
      ],
    ),
  );
}

Widget _sidebarSection(String title, Color color) {
  return Text(title, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: color));
}

Widget _sidebarItem(IconData icon, String text) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 3),
    child: Row(
      children: [
        Icon(icon, size: 9, color: Colors.white70),
        const SizedBox(width: 3),
        Flexible(child: Text(text, style: const TextStyle(fontSize: 7, color: Colors.white70), overflow: TextOverflow.ellipsis)),
      ],
    ),
  );
}
