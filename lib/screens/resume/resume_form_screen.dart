import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import '../../routes/app_routes.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../widgets/buttons/custom_button.dart';
import '../../widgets/inputs/custom_textfield.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/resume_viewmodel.dart';
import '../../models/resume_model.dart';
import '../../models/experience_model.dart';
import '../../models/education_model.dart';
import '../../models/skill_model.dart';
import 'ai_suggestion_screen.dart';

class ResumeFormScreen extends StatefulWidget {
  const ResumeFormScreen({super.key});

  @override
  State<ResumeFormScreen> createState() => _ResumeFormScreenState();
}

class _ResumeFormScreenState extends State<ResumeFormScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool currentWork = false;
  bool _isSaving = false;
  bool _isUploadingPhoto = false;
  String? _photoBase64;

  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _summaryController = TextEditingController();
  final _companyController = TextEditingController();
  final _jobTitleController = TextEditingController();
  final _locationController = TextEditingController();
  final _startDateController = TextEditingController();
  final _endDateController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _schoolController = TextEditingController();
  final _degreeController = TextEditingController();
  final _fieldController = TextEditingController();
  final _eduStartController = TextEditingController();
  final _eduEndController = TextEditingController();
  final _gpaController = TextEditingController();
  final _skillController = TextEditingController();
  final List<String> _skills = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadExistingData());
  }

  void _loadExistingData() {
    final resumeVM = context.read<ResumeViewModel>();
    final resume = resumeVM.currentResume;
    if (resume == null) return;
    setState(() {
      _fullNameController.text = resume.fullName ?? '';
      _emailController.text = resume.email ?? '';
      _phoneController.text = resume.phone ?? '';
      _addressController.text = resume.address ?? '';
      _summaryController.text = resume.summary ?? '';
      _photoBase64 = resume.photoBase64; 
      if (resume.experience.isNotEmpty) {
        final exp = resume.experience.first;
        _companyController.text = exp.company;
        _jobTitleController.text = exp.position;
        _locationController.text = exp.location ?? '';
        _descriptionController.text = exp.description ?? '';
        currentWork = exp.current;
      }
      if (resume.education.isNotEmpty) {
        final edu = resume.education.first;
        _schoolController.text = edu.school;
        _degreeController.text = edu.degree;
        _fieldController.text = edu.fieldOfStudy ?? '';
        _gpaController.text = edu.gpa?.toString() ?? '';
      }
      if (resume.skills.isNotEmpty) {
        _skills.clear();
        _skills.addAll(resume.skills.map((s) => s.name));
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _summaryController.dispose();
    _companyController.dispose();
    _jobTitleController.dispose();
    _locationController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _descriptionController.dispose();
    _schoolController.dispose();
    _degreeController.dispose();
    _fieldController.dispose();
    _eduStartController.dispose();
    _eduEndController.dispose();
    _gpaController.dispose();
    _skillController.dispose();
    super.dispose();
  }

  // ✅ Pick profile photo for CV
  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 4,
              decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            const Text('Add Photo to CV', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.camera_alt, color: AppColors.primary),
              ),
              title: const Text('Take Photo'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.photo_library, color: AppColors.primary),
              ),
              title: const Text('Choose from Gallery'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            if (_photoBase64 != null)
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.delete, color: Colors.red),
                ),
                title: const Text('Remove Photo', style: TextStyle(color: Colors.red)),
                onTap: () {
                  setState(() => _photoBase64 = null);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );

    if (source == null) return;

    final XFile? image = await picker.pickImage(
      source: source, maxWidth: 512, maxHeight: 512, imageQuality: 80);

    if (image == null) return;
    if (!mounted) return;

    setState(() => _isUploadingPhoto = true);

    try {
      final file = File(image.path);
      final bytes = await file.readAsBytes();
      final base64String = base64Encode(bytes);

      setState(() {
        _photoBase64 = base64String;
        _isUploadingPhoto = false;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Photo added to CV!'), backgroundColor: AppColors.success),
      );
    } catch (e) {
      setState(() => _isUploadingPhoto = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Upload failed: $e'), backgroundColor: AppColors.error),
      );
    }
  }

  ResumeModel _buildResumeModel() {
    final authVM = context.read<AuthViewModel>();
    final userId = authVM.user?.id ?? 'anonymous';

    final List<ExperienceModel> experiences = [];
    if (_companyController.text.isNotEmpty || _jobTitleController.text.isNotEmpty) {
      experiences.add(ExperienceModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        company: _companyController.text,
        position: _jobTitleController.text,
        location: _locationController.text,
        current: currentWork,
        description: _descriptionController.text,
      ));
    }

    final List<EducationModel> educations = [];
    if (_schoolController.text.isNotEmpty) {
      educations.add(EducationModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        school: _schoolController.text,
        degree: _degreeController.text,
        fieldOfStudy: _fieldController.text,
        gpa: double.tryParse(_gpaController.text),
      ));
    }

    final List<SkillModel> skillModels = _skills
        .map((s) => SkillModel(id: DateTime.now().millisecondsSinceEpoch.toString(), name: s))
        .toList();

    return ResumeModel(
      id: '',
      userId: userId,
      title: _jobTitleController.text.isNotEmpty
          ? '${_fullNameController.text} - ${_jobTitleController.text}'
          : "${_fullNameController.text}'s Resume",
      fullName: _fullNameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      address: _addressController.text,
      summary: _summaryController.text,
      experience: experiences,
      education: educations,
      skills: skillModels,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      templateId: null, 
      photoBase64: _photoBase64,
    );
  }

  Future<void> _saveAndNavigate() async {
    if (_tabController.index < 3) {
      _tabController.animateTo(_tabController.index + 1);
      return;
    }
    setState(() => _isSaving = true);
    final resumeVM = context.read<ResumeViewModel>();
    final resume = _buildResumeModel();
    resumeVM.setCurrentResume(resume);
    final draftResume = resume.copyWith(id: 'draft_${DateTime.now().millisecondsSinceEpoch}');
    await resumeVM.saveDraft(draftResume);
    setState(() => _isSaving = false);
    if (!mounted) return;
    Navigator.pushNamed(context, AppRoutes.templates);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Resume'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'Personal'),
            Tab(text: 'Education'),
            Tab(text: 'Experience'),
            Tab(text: 'Skills'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPersonalTab(),
          _buildEducationTab(),
          _buildExperienceTab(),
          _buildSkillsTab(),
        ],
      ),
      bottomNavigationBar: _buildBottomButtons(),
    );
  }

  Widget _buildPersonalTab() {
    return SingleChildScrollView(
      padding: AppSizes.screenPadding,
      child: Column(
        children: [
          // ✅ Photo upload section
          Center(
            child: Column(
              children: [
                Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primary, width: 2),
                      ),
                      child: CircleAvatar(
                        radius: 50,
                        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                        backgroundImage: _photoBase64 != null ? MemoryImage(base64Decode(_photoBase64!)) : null,
                        child: _isUploadingPhoto
                            ? const CircularProgressIndicator()
                            : _photoBase64 == null
                                ? const Icon(Icons.person, size: 50, color: AppColors.primary)
                                : null,
                      ),
                    ),
                    Positioned(
                      bottom: 0, right: 0,
                      child: GestureDetector(
                        onTap: _pickPhoto,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: const BoxDecoration(
                            color: AppColors.primary, shape: BoxShape.circle),
                          child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _photoBase64 != null ? '✅ Photo added to CV' : 'Tap to add photo to CV',
                  style: TextStyle(
                    fontSize: 12,
                    color: _photoBase64 != null ? AppColors.success : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSizes.paddingL),
          CustomTextField(label: 'Full Name', hint: 'Enter your full name', controller: _fullNameController),
          const SizedBox(height: AppSizes.paddingL),
          CustomTextField(label: 'Email', hint: 'Enter your email', keyboardType: TextInputType.emailAddress, controller: _emailController),
          const SizedBox(height: AppSizes.paddingL),
          CustomTextField(label: 'Phone', hint: 'Enter your phone number', keyboardType: TextInputType.phone, controller: _phoneController),
          const SizedBox(height: AppSizes.paddingL),
          CustomTextField(label: 'Address', hint: 'Enter your address', maxLines: 2, controller: _addressController),
          const SizedBox(height: AppSizes.paddingL),
          CustomTextField(
            label: 'Professional Summary',
            hint: 'Write a brief summary about yourself',
            maxLines: 5,
            controller: _summaryController,
            suffix: IconButton(
              icon: const Icon(Icons.auto_awesome, color: AppColors.primary),
              onPressed: () => _openAISuggestion('summary'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEducationTab() {
    return SingleChildScrollView(
      padding: AppSizes.screenPadding,
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.paddingL),
              child: Column(
                children: [
                  CustomTextField(label: 'School/University', hint: 'Enter institution name', controller: _schoolController),
                  const SizedBox(height: AppSizes.paddingL),
                  CustomTextField(label: 'Degree', hint: 'e.g. Bachelor of Science', controller: _degreeController),
                  const SizedBox(height: AppSizes.paddingL),
                  CustomTextField(label: 'Field of Study', hint: 'e.g. Computer Science', controller: _fieldController),
                  const SizedBox(height: AppSizes.paddingL),
                  Row(
                    children: [
                      Expanded(child: CustomTextField(label: 'Start Date', hint: 'MM/YYYY', controller: _eduStartController)),
                      const SizedBox(width: AppSizes.paddingM),
                      Expanded(child: CustomTextField(label: 'End Date', hint: 'MM/YYYY', controller: _eduEndController)),
                    ],
                  ),
                  const SizedBox(height: AppSizes.paddingL),
                  CustomTextField(label: 'GPA (Optional)', hint: 'e.g. 3.8', keyboardType: TextInputType.number, controller: _gpaController),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExperienceTab() {
    return SingleChildScrollView(
      padding: AppSizes.screenPadding,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingL),
          child: Column(
            children: [
              CustomTextField(label: AppStrings.companyName, hint: 'Enter company name', controller: _companyController),
              const SizedBox(height: AppSizes.paddingL),
              CustomTextField(label: AppStrings.jobTitle, hint: 'Enter job title', controller: _jobTitleController),
              const SizedBox(height: AppSizes.paddingL),
              CustomTextField(label: AppStrings.location, hint: 'Enter location', controller: _locationController),
              const SizedBox(height: AppSizes.paddingL),
              Row(
                children: [
                  Expanded(child: CustomTextField(label: AppStrings.startDate, hint: 'MM/YYYY', controller: _startDateController)),
                  const SizedBox(width: AppSizes.paddingM),
                  Expanded(child: CustomTextField(label: AppStrings.endDate, hint: 'MM/YYYY', enabled: !currentWork, controller: _endDateController)),
                ],
              ),
              Row(
                children: [
                  Checkbox(value: currentWork, onChanged: (v) => setState(() => currentWork = v ?? false)),
                  const Text(AppStrings.currentlyWorking),
                ],
              ),
              const SizedBox(height: AppSizes.paddingL),
              CustomTextField(
                label: AppStrings.jobDescription,
                hint: 'Describe your responsibilities',
                maxLines: 4,
                controller: _descriptionController,
                suffix: IconButton(
                  icon: const Icon(Icons.auto_awesome, color: AppColors.primary),
                  onPressed: () => _openAISuggestion('experience'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSkillsTab() {
    return SingleChildScrollView(
      padding: AppSizes.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  label: 'Add Skill',
                  hint: 'e.g. Flutter, Python, SQL',
                  controller: _skillController,
                ),
              ),
              const SizedBox(width: AppSizes.paddingM),
              ElevatedButton(
                onPressed: () {
                  if (_skillController.text.trim().isNotEmpty) {
                    setState(() {
                      _skills.add(_skillController.text.trim());
                      _skillController.clear();
                    });
                  }
                },
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, padding: const EdgeInsets.all(14)),
                child: const Icon(Icons.add, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingL),
          if (_skills.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text('No skills added yet.\nAdd your skills above.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary)),
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _skills.map((skill) => Chip(
                label: Text(skill),
                deleteIcon: const Icon(Icons.close, size: 16),
                onDeleted: () => setState(() => _skills.remove(skill)),
                backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              )).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildBottomButtons() {
    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingL),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: Row(
        children: [
          Expanded(
            child: CustomButton(
              text: _tabController.index == 0 ? 'Back' : 'Previous',
              onPressed: () {
                if (_tabController.index == 0) {
                  Navigator.pop(context);
                } else {
                  _tabController.animateTo(_tabController.index - 1);
                }
              },
              isOutlined: true,
            ),
          ),
          const SizedBox(width: AppSizes.paddingM),
          Expanded(
            child: CustomButton(
              text: _tabController.index < 3 ? 'Next' : 'Choose Template',
              isLoading: _isSaving,
              onPressed: _saveAndNavigate,
            ),
          ),
        ],
      ),
    );
  }

  void _openAISuggestion(String fieldType) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AISuggestionScreen(
          fieldType: fieldType,
          jobTitle: _jobTitleController.text,
          company: _companyController.text,
          currentContent: fieldType == 'summary' ? _summaryController.text : _descriptionController.text,
        ),
      ),
    ).then((result) {
      if (result != null && result is String) {
        setState(() {
          if (fieldType == 'summary') {
            _summaryController.text = result;
          } else {
            _descriptionController.text = result;
          }
        });
      }
    });
  }
}