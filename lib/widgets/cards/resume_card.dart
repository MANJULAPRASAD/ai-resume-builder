import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/utils/helpers.dart';  // ✅ ADD THIS IMPORT
import '../../models/resume_model.dart';

class ResumeCard extends StatelessWidget {
  final ResumeModel resume;
  final VoidCallback onTap;

  const ResumeCard({
    super.key,
    required this.resume,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusL),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.paddingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: const Icon(
                  Icons.description,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(height: AppSizes.paddingM),
              Text(
                resume.title,
                style: const TextStyle(
                  fontSize: AppSizes.fontM,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSizes.paddingXS),
              // ✅ USE HELPERS.timeAgo
              Text(
                'Last Edited: ${resume.updatedAt != null ? Helpers.timeAgo(resume.updatedAt!) : 'Just now'}',
                style: const TextStyle(
                  fontSize: AppSizes.fontXS,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}