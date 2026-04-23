import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../routes/app_routes.dart';
import '../../core/constants/app_colors.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/resume_viewmodel.dart';
import '../../models/resume_model.dart';
import '../../models/experience_model.dart';
import '../../models/education_model.dart';
import '../../models/skill_model.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {

  // ── 4 Ready-Made CV Templates ──────────────────────────────────
  final List<Map<String, dynamic>> _quickTemplates = [
    {
      'title': 'Software Engineer',
      'icon': Icons.code,
      'color': const Color(0xFF2563EB),
      'bgColor': const Color(0xFFEFF6FF),
      'description': 'For developers & tech',
      'templateId': 'modern',
      'fullName': 'Your Name',
      'jobTitle': 'Software Engineer',
      'summary': 'Experienced software engineer with 5+ years in mobile and web development. Proficient in Flutter, React, and Node.js.',
      'company': 'Tech Company',
      'position': 'Senior Software Engineer',
      'description_exp': 'Led development of mobile applications using Flutter. Architected scalable backend solutions.',
      'school': 'University of Technology',
      'degree': 'BSc Computer Science',
      'skills': ['Flutter', 'Dart', 'React', 'Node.js', 'Firebase', 'Git'],
    },
    {
      'title': 'HR Professional',
      'icon': Icons.people,
      'color': const Color(0xFF16A34A),
      'bgColor': const Color(0xFFF0FDF4),
      'description': 'For HR & recruitment',
      'templateId': 'professional',
      'fullName': 'Your Name',
      'jobTitle': 'HR Manager',
      'summary': 'Strategic HR professional with 6+ years experience in talent acquisition, employee relations, and organizational development.',
      'company': 'Corporate Solutions Ltd',
      'position': 'HR Manager',
      'description_exp': 'Managed full-cycle recruitment, onboarding, and employee development programs for 200+ employees.',
      'school': 'Business University',
      'degree': 'BSc Human Resource Management',
      'skills': ['Recruitment', 'Employee Relations', 'Training', 'Payroll', 'HRIS', 'Leadership'],
    },
    {
      'title': 'Business CV',
      'icon': Icons.business_center,
      'color': const Color(0xFF7C3AED),
      'bgColor': const Color(0xFFF5F3FF),
      'description': 'For business professionals',
      'templateId': 'creative',
      'fullName': 'Your Name',
      'jobTitle': 'Business Analyst',
      'summary': 'Results-driven business analyst with expertise in data analysis, process improvement, and strategic planning.',
      'company': 'Global Business Corp',
      'position': 'Senior Business Analyst',
      'description_exp': 'Analyzed business processes and implemented solutions that increased efficiency by 30%.',
      'school': 'Commerce University',
      'degree': 'MBA Business Administration',
      'skills': ['Business Analysis', 'Excel', 'PowerBI', 'Project Management', 'Strategy', 'Finance'],
    },
    {
      'title': 'Biomedical Student',
      'icon': Icons.medical_services,
      'color': const Color(0xFF0D9488),
      'bgColor': const Color(0xFFF0FDFA),
      'description': 'For medical students',
      'templateId': 'academic',
      'fullName': 'Your Name',
      'jobTitle': 'Biomedical Engineering Student',
      'summary': 'Dedicated biomedical engineering student with research experience in medical devices and healthcare technology.',
      'company': 'City Hospital',
      'position': 'Research Intern',
      'description_exp': 'Assisted in medical device research and conducted laboratory experiments for biomedical applications.',
      'school': 'Medical University',
      'degree': 'BSc Biomedical Engineering',
      'skills': ['Medical Devices', 'Lab Research', 'Python', 'MATLAB', 'Biology', 'Chemistry'],
    },
  ];

  // ── Build ResumeModel from quick template ──────────────────────
  ResumeModel _buildQuickResume(Map<String, dynamic> t, String userId) {
    return ResumeModel(
      id: '',
      userId: userId,
      title: '${t['title']} CV',
      fullName: t['fullName'],
      email: 'your@email.com',
      phone: '+1 234 567 890',
      address: 'Your City, Country',
      summary: t['summary'],
      experience: [
        ExperienceModel(
          id: '1',
          company: t['company'],
          position: t['position'],
          current: true,
          description: t['description_exp'],
        ),
      ],
      education: [
        EducationModel(
          id: '1',
          school: t['school'],
          degree: t['degree'],
          fieldOfStudy: t['degree'],
        ),
      ],
      skills: (t['skills'] as List<String>)
          .map((s) => SkillModel(id: s, name: s))
          .toList(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      templateId: t['templateId'],
    );
  }

  // ── Delete resume confirmation ─────────────────────────────────
  void _showDeleteDialog(BuildContext context, ResumeModel resume) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Resume'),
        content: Text('Delete "${resume.title}"?'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final resumeVM = context.read<ResumeViewModel>();
              await resumeVM.deleteResume(resume.id);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('✅ Resume deleted!'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () => Navigator.pushNamed(context, AppRoutes.notifications),
              ),
              Positioned(
                right: 8, top: 8,
                child: Container(
                  width: 8, height: 8,
                  decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                ),
              ),
            ],
          ),
          Consumer<AuthViewModel>(
            builder: (context, authVM, child) {
              return GestureDetector(
                onTap: () => Navigator.pushNamed(context, AppRoutes.profile),
                child: Container(
                  margin: const EdgeInsets.only(right: 12),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    backgroundImage: authVM.user?.photoUrl != null
                        ? NetworkImage(authVM.user!.photoUrl!)
                        : null,
                    child: authVM.user?.photoUrl == null
                        ? const Icon(Icons.person, size: 20, color: AppColors.primary)
                        : null,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer2<AuthViewModel, ResumeViewModel>(
        builder: (context, authVM, resumeVM, child) {
          final resumes = resumeVM.resumes;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ── Welcome Header ──────────────────────────────
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        backgroundImage: authVM.user?.photoUrl != null
                            ? NetworkImage(authVM.user!.photoUrl!)
                            : null,
                        child: authVM.user?.photoUrl == null
                            ? const Icon(Icons.person, size: 28, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Welcome back,',
                              style: TextStyle(fontSize: 13, color: Colors.white70)),
                            Text(
                              authVM.user?.name ?? 'User',
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          Text(
                            '${resumes.length}',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          const Text('Resumes', style: TextStyle(fontSize: 11, color: Colors.white70)),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // ── Create New Button ───────────────────────────
                GestureDetector(
                  onTap: () => Navigator.pushNamed(context, AppRoutes.resumeForm),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_circle_outline, color: Colors.white, size: 22),
                        SizedBox(width: 8),
                        Text('Create New Resume',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // ── Quick Start Templates ───────────────────────
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Quick Start Templates',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('4 templates',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
                const SizedBox(height: 6),
                const Text('Tap any template to start with pre-filled content',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 14),

                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1.1,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: _quickTemplates.length,
                  itemBuilder: (context, index) {
                    final t = _quickTemplates[index];
                    return GestureDetector(
                      onTap: () {
                        // Build pre-filled resume and go to preview
                        final resumeVM = context.read<ResumeViewModel>();
                        final authVM = context.read<AuthViewModel>();
                        final resume = _buildQuickResume(t, authVM.user?.id ?? '');
                        resumeVM.setCurrentResume(resume);
                        Navigator.pushNamed(
                          context,
                          AppRoutes.preview,
                          arguments: {'templateId': t['templateId']},
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: t['bgColor'] as Color,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: (t['color'] as Color).withValues(alpha: 0.2),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: (t['color'] as Color).withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(t['icon'] as IconData,
                                color: t['color'] as Color, size: 26),
                            ),
                            const Spacer(),
                            Text(t['title'],
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: t['color'] as Color,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(t['description'],
                              style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: (t['color'] as Color).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.touch_app, size: 10, color: t['color'] as Color),
                                  const SizedBox(width: 3),
                                  Text('Use Template',
                                    style: TextStyle(fontSize: 9, color: t['color'] as Color, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 28),

                // ── My Resumes ──────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('My Resumes',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    if (resumes.isNotEmpty)
                      Text('${resumes.length} saved',
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
                const SizedBox(height: 14),

                // Empty state
                if (resumes.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.description_outlined,
                          size: 56, color: Colors.grey.shade300),
                        const SizedBox(height: 12),
                        const Text('No resumes yet',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
                        const SizedBox(height: 6),
                        const Text('Create your first resume or use\na quick start template above!',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                        const SizedBox(height: 16),
                        GestureDetector(
                          onTap: () => Navigator.pushNamed(context, AppRoutes.resumeForm),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text('Create Now',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  // Real resumes from Firestore
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: resumes.length,
                    itemBuilder: (context, index) {
                      final resume = resumes[index];
                      final colors = [
                        const Color(0xFF2563EB),
                        const Color(0xFF16A34A),
                        const Color(0xFF7C3AED),
                        const Color(0xFF0D9488),
                      ];
                      final color = colors[index % colors.length];

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: Container(
                            width: 48, height: 48,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.description, color: color, size: 26),
                          ),
                          title: Text(
                            resume.title,
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (resume.fullName != null)
                                Text(resume.fullName!,
                                  style: TextStyle(fontSize: 12, color: color)),
                              Text(
                                resume.updatedAt != null
                                    ? _timeAgo(resume.updatedAt!)
                                    : 'Just now',
                                style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                              ),
                            ],
                          ),
                          trailing: PopupMenuButton<String>(
                            icon: const Icon(Icons.more_vert, color: AppColors.textSecondary),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            onSelected: (value) {
                              if (value == 'preview') {
                                resumeVM.setCurrentResume(resume);
                                Navigator.pushNamed(context, AppRoutes.preview,
                                  arguments: {'templateId': resume.templateId ?? 'modern'});
                              } else if (value == 'edit') {
                                resumeVM.setCurrentResume(resume);
                                Navigator.pushNamed(context, AppRoutes.resumeForm);
                              } else if (value == 'delete') {
                                _showDeleteDialog(context, resume);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(value: 'preview',
                                child: Row(children: [
                                  Icon(Icons.visibility, size: 18, color: AppColors.primary),
                                  SizedBox(width: 8),
                                  Text('Preview'),
                                ])),
                              const PopupMenuItem(value: 'edit',
                                child: Row(children: [
                                  Icon(Icons.edit, size: 18, color: Colors.orange),
                                  SizedBox(width: 8),
                                  Text('Edit'),
                                ])),
                              const PopupMenuItem(value: 'delete',
                                child: Row(children: [
                                  Icon(Icons.delete, size: 18, color: AppColors.error),
                                  SizedBox(width: 8),
                                  Text('Delete', style: TextStyle(color: AppColors.error)),
                                ])),
                            ],
                          ),
                          onTap: () {
                            resumeVM.setCurrentResume(resume);
                            Navigator.pushNamed(context, AppRoutes.preview,
                              arguments: {'templateId': resume.templateId ?? 'modern'});
                          },
                        ),
                      );
                    },
                  ),

                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 7) return '${(diff.inDays / 7).floor()} weeks ago';
    if (diff.inDays > 0) return '${diff.inDays} days ago';
    if (diff.inHours > 0) return '${diff.inHours} hours ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes} minutes ago';
    return 'Just now';
  }
}