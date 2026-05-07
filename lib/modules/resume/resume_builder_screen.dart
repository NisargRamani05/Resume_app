import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/resume_provider.dart';
import '../../models/resume.dart';
import '../../core/utils/validators.dart';

class ResumeBuilderScreen extends ConsumerStatefulWidget {
  final String? resumeId;
  const ResumeBuilderScreen({super.key, this.resumeId});

  @override
  ConsumerState<ResumeBuilderScreen> createState() => _ResumeBuilderScreenState();
}

class _ResumeBuilderScreenState extends ConsumerState<ResumeBuilderScreen> {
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
      // Resume not found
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
      education: _existingResume?.education ?? [], // Keep existing if edit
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
          const SnackBar(content: Text('Resume saved successfully!')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving resume: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.resumeId == null ? 'Create Resume' : 'Edit Resume'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveResume,
          )
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildSectionTitle('Personal Details'),
            _buildTextField(controller: _fullNameCtrl, label: 'Full Name', required: true),
            const SizedBox(height: 12),
            _buildTextField(controller: _emailCtrl, label: 'Email', required: true, keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 12),
            _buildTextField(controller: _phoneCtrl, label: 'Phone Number', required: true, keyboardType: TextInputType.phone),
            const SizedBox(height: 12),
            _buildTextField(controller: _addressCtrl, label: 'Address'),
            const SizedBox(height: 12),
            _buildTextField(controller: _linkedinCtrl, label: 'LinkedIn URL'),
            const SizedBox(height: 12),
            _buildTextField(controller: _portfolioCtrl, label: 'Portfolio URL'),
            
            const SizedBox(height: 24),
            _buildSectionTitle('Skills (Comma separated)'),
            _buildTextField(controller: _techSkillsCtrl, label: 'Technical Skills (e.g. Flutter, Dart, Firebase)', maxLines: 2),
            const SizedBox(height: 12),
            _buildTextField(controller: _softSkillsCtrl, label: 'Soft Skills (e.g. Leadership, Communication)', maxLines: 2),

            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _saveResume,
              child: const Text('Save Resume'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    bool required = false,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: required ? '$label *' : label,
        alignLabelWithHint: maxLines > 1,
      ),
      validator: (value) {
        if (required) {
          final reqError = Validators.required(value, label);
          if (reqError != null) return reqError;
        }
        if (keyboardType == TextInputType.emailAddress) {
          return Validators.email(value);
        }
        if (keyboardType == TextInputType.phone) {
          return Validators.phone(value);
        }
        if (label.contains('URL')) {
          return Validators.url(value);
        }
        return null;
      },
    );
  }
}
