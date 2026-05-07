import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/resume_provider.dart';
import '../../models/resume.dart';
import '../../core/utils/validators.dart';
import '../common/widgets/glass_card.dart';
import '../common/widgets/gradient_button.dart';

class ResumeBuilderScreen extends ConsumerStatefulWidget {
  final String? resumeId;
  const ResumeBuilderScreen({super.key, this.resumeId});

  @override
  ConsumerState<ResumeBuilderScreen> createState() => _ResumeBuilderScreenState();
}

class _ResumeBuilderScreenState extends ConsumerState<ResumeBuilderScreen> {
  int _currentStep = 0;
  final _formKey = GlobalKey<FormState>();
  
  // Personal Details
  final _fullNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _linkedinCtrl = TextEditingController();
  final _portfolioCtrl = TextEditingController();

  // Skills
  final _techSkillsCtrl = TextEditingController();
  final _softSkillsCtrl = TextEditingController();

  Resume? _existingResume;

  @override
  void initState() {
    super.initState();
    if (widget.resumeId != null) {
      _loadExistingResume();
    }
  }

  void _loadExistingResume() {
    final resumes = ref.read(resumeNotifierProvider);
    try {
      _existingResume = resumes.firstWhere((r) => r.id == widget.resumeId);
      _fullNameCtrl.text = _existingResume!.fullName;
      _emailCtrl.text = _existingResume!.email;
      _phoneCtrl.text = _existingResume!.phoneNumber;
      _addressCtrl.text = _existingResume!.address;
      _linkedinCtrl.text = _existingResume!.linkedInUrl;
      _portfolioCtrl.text = _existingResume!.portfolioUrl;
      
      _techSkillsCtrl.text = _existingResume!.technicalSkills.join(', ');
      _softSkillsCtrl.text = _existingResume!.softSkills.join(', ');
    } catch (e) {
      debugPrint('Error loading resume: $e');
    }
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _linkedinCtrl.dispose();
    _portfolioCtrl.dispose();
    _techSkillsCtrl.dispose();
    _softSkillsCtrl.dispose();
    super.dispose();
  }

  void _saveResume() async {
    if (!_formKey.currentState!.validate()) return;

    final techSkills = _techSkillsCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final softSkills = _softSkillsCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

    final resume = Resume(
      id: _existingResume?.id,
      fullName: _fullNameCtrl.text,
      email: _emailCtrl.text,
      phoneNumber: _phoneCtrl.text,
      address: _addressCtrl.text,
      linkedInUrl: _linkedinCtrl.text,
      portfolioUrl: _portfolioCtrl.text,
      technicalSkills: techSkills,
      softSkills: softSkills,
      education: _existingResume?.education ?? [],
      experience: _existingResume?.experience ?? [],
      createdAt: _existingResume?.createdAt,
    );

    try {
      if (_existingResume == null) {
        await ref.read(resumeNotifierProvider.notifier).addResume(resume);
      } else {
        await ref.read(resumeNotifierProvider.notifier).updateResume(resume);
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Resume saved successfully!'), backgroundColor: Colors.green),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving resume: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(widget.resumeId == null ? 'Create Resume' : 'Edit Resume'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Stepper(
            type: StepperType.vertical,
            currentStep: _currentStep,
            onStepContinue: () {
              if (_currentStep < 1) {
                setState(() => _currentStep += 1);
              } else {
                _saveResume();
              }
            },
            onStepCancel: () {
              if (_currentStep > 0) {
                setState(() => _currentStep -= 1);
              }
            },
            controlsBuilder: (context, details) {
              return Padding(
                padding: const EdgeInsets.only(top: 24.0),
                child: Row(
                  children: [
                    Expanded(
                      child: GradientButton(
                        text: _currentStep == 1 ? 'Save Resume' : 'Continue',
                        onPressed: details.onStepContinue!,
                      ),
                    ),
                    if (_currentStep > 0) ...[
                      const SizedBox(width: 16),
                      TextButton(
                        onPressed: details.onStepCancel,
                        child: const Text('Back'),
                      ),
                    ]
                  ],
                ),
              );
            },
            steps: [
              Step(
                title: const Text('Personal Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                content: GlassCard(
                  child: Column(
                    children: [
                      _buildTextField(controller: _fullNameCtrl, label: 'Full Name', required: true, icon: Icons.person_outline),
                      const SizedBox(height: 16),
                      _buildTextField(controller: _emailCtrl, label: 'Email', required: true, keyboardType: TextInputType.emailAddress, icon: Icons.email_outlined),
                      const SizedBox(height: 16),
                      _buildTextField(controller: _phoneCtrl, label: 'Phone Number', required: true, keyboardType: TextInputType.phone, icon: Icons.phone_outlined),
                      const SizedBox(height: 16),
                      _buildTextField(controller: _addressCtrl, label: 'Address', icon: Icons.location_on_outlined),
                      const SizedBox(height: 16),
                      _buildTextField(controller: _linkedinCtrl, label: 'LinkedIn URL', icon: Icons.link),
                      const SizedBox(height: 16),
                      _buildTextField(controller: _portfolioCtrl, label: 'Portfolio URL', icon: Icons.web_asset),
                    ],
                  ),
                ).animate().fadeIn().slideY(begin: 0.1),
                isActive: _currentStep >= 0,
                state: _currentStep > 0 ? StepState.complete : StepState.indexed,
              ),
              Step(
                title: const Text('Skills', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                content: GlassCard(
                  child: Column(
                    children: [
                      _buildTextField(controller: _techSkillsCtrl, label: 'Technical Skills', hint: 'Flutter, Dart, Firebase (Comma separated)', maxLines: 3, icon: Icons.code),
                      const SizedBox(height: 16),
                      _buildTextField(controller: _softSkillsCtrl, label: 'Soft Skills', hint: 'Leadership, Teamwork (Comma separated)', maxLines: 3, icon: Icons.psychology_outlined),
                    ],
                  ),
                ).animate().fadeIn().slideY(begin: 0.1),
                isActive: _currentStep >= 1,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    bool required = false,
    TextInputType? keyboardType,
    int maxLines = 1,
    IconData? icon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: required ? '$label *' : label,
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon) : null,
      ),
      validator: (value) {
        if (required) {
          final reqError = Validators.required(value, label);
          if (reqError != null) return reqError;
        }
        if (keyboardType == TextInputType.emailAddress) return Validators.email(value);
        if (keyboardType == TextInputType.phone) return Validators.phone(value);
        if (label.contains('URL')) return Validators.url(value);
        return null;
      },
    );
  }
}
