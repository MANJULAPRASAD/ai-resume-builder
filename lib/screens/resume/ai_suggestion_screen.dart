import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../widgets/buttons/custom_button.dart';
import '../../services/ai/ai_service.dart';
import '../../services/ai/prompt_service.dart';

class AISuggestionScreen extends StatefulWidget {
  final String fieldType;
  final String? jobTitle;
  final String? company;
  final String? currentContent;

  const AISuggestionScreen({
    super.key,
    required this.fieldType,
    this.jobTitle,
    this.company,
    this.currentContent,
  });

  @override
  State<AISuggestionScreen> createState() => _AISuggestionScreenState();
}

class _AISuggestionScreenState extends State<AISuggestionScreen> {
  final AIService _aiService = AIService();
  final TextEditingController _promptController = TextEditingController();
  bool _isLoading = false;
  List<String> _suggestions = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _setupInitialPrompt();
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  void _setupInitialPrompt() {
    switch (widget.fieldType) {
      case 'summary':
        _promptController.text =
            'Write a professional summary for a ${widget.jobTitle ?? 'professional'}';
        break;
      case 'experience':
        _promptController.text =
            'Write experience bullet points for ${widget.jobTitle ?? 'a position'} at ${widget.company ?? 'a company'}';
        break;
      case 'education':
        _promptController.text =
            'Write education section with relevant coursework';
        break;
      case 'skills':
        _promptController.text =
            'Suggest skills for a ${widget.jobTitle ?? 'professional'}';
        break;
    }
  }

  Future<void> _generateWithAI() async {
    if (_promptController.text.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _suggestions = [];
      _errorMessage = null;
    });

    String? response;
    try {
      response = await _aiService.generateContent(
        prompt: _promptController.text,
        fieldType: widget.fieldType,
        currentContent: widget.currentContent,
      );
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceAll('Exception: ', '');
      });
      return;
    }

    setState(() {
      _isLoading = false;

      if (response == null) {
        _errorMessage =
            'Failed to get AI response. Check your internet connection.';
        return;
      }

      if (widget.fieldType == 'experience') {
        _suggestions = response
            .split('\n')
            .where((line) => line.trim().isNotEmpty)
            .map((line) => line.replaceAll('•', '').trim())
            .toList();
      } else {
        _suggestions = [response];
      }
    });
  }

  String _getFieldTitle() {
    switch (widget.fieldType) {
      case 'summary':
        return 'Summary';
      case 'experience':
        return 'Experience';
      case 'education':
        return 'Education';
      case 'skills':
        return 'Skills';
      default:
        return 'Content';
    }
  }

  Color _getFieldColor() {
    switch (widget.fieldType) {
      case 'summary':
        return AppColors.primary;
      case 'experience':
        return const Color(0xFF16A34A);
      case 'education':
        return const Color(0xFF7C3AED);
      case 'skills':
        return const Color(0xFF0D9488);
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final fieldColor = _getFieldColor();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text('AI Assistant — ${_getFieldTitle()}'),
        backgroundColor: fieldColor,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: AppSizes.screenPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── AI Badge ────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [fieldColor, fieldColor.withValues(alpha: 0.7)],
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.auto_awesome,
                        color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Gemini AI Assistant',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white)),
                        Text('Powered by Google Gemini',
                            style:
                                TextStyle(fontSize: 11, color: Colors.white70)),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text('FREE',
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ── Quick Prompts ────────────────────────────────────
            const Text('Quick Prompts:',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: PromptService.getQuickPrompts(widget.fieldType)
                    .map((prompt) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () {
                        setState(() => _promptController.text = prompt);
                        _generateWithAI();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: fieldColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border:
                              Border.all(color: fieldColor.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          prompt.length > 25
                              ? '${prompt.substring(0, 25)}...'
                              : prompt,
                          style: TextStyle(fontSize: 11, color: fieldColor),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 20),

            // ── Custom Prompt ────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Your Prompt:',
                      style:
                          TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _promptController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Describe what you want AI to write...',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: fieldColor, width: 2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: 'Generate with AI',
                          onPressed: _generateWithAI,
                          isLoading: _isLoading,
                          icon: Icons.auto_awesome,
                          color: fieldColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: fieldColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.refresh, color: Colors.white),
                          onPressed: _isLoading ? null : _generateWithAI,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ── Loading ──────────────────────────────────────────
            if (_isLoading)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    CircularProgressIndicator(color: fieldColor),
                    const SizedBox(height: 12),
                    const Text('Gemini AI is writing...',
                        style: TextStyle(color: AppColors.textSecondary)),
                  ],
                ),
              ),

            // ── Error ────────────────────────────────────────────
            if (_errorMessage != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: AppColors.error),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(_errorMessage!,
                            style: const TextStyle(color: AppColors.error))),
                  ],
                ),
              ),

            // ── AI Suggestions ───────────────────────────────────
            if (_suggestions.isNotEmpty) ...[
              const Text('AI Suggestions:',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              ..._suggestions.asMap().entries.map((entry) {
                final index = entry.key;
                final suggestion = entry.value;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: fieldColor.withValues(alpha: 0.2)),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04), blurRadius: 8)
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: fieldColor.withValues(alpha: 0.05),
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(14)),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 12,
                              backgroundColor: fieldColor,
                              child: Text('${index + 1}',
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 10)),
                            ),
                            const SizedBox(width: 8),
                            Text('Suggestion ${index + 1}',
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: fieldColor)),
                            const Spacer(),
                            // Copy button
                            GestureDetector(
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('Copied to clipboard!'),
                                      duration: Duration(seconds: 1)),
                                );
                              },
                              child:
                                  Icon(Icons.copy, size: 16, color: fieldColor),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Text(suggestion,
                            style: const TextStyle(fontSize: 13, height: 1.5)),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.pop(context, suggestion),
                            icon: const Icon(Icons.check_circle, size: 18),
                            label: const Text('Use This'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: fieldColor,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
