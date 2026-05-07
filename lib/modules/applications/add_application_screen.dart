import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../providers/application_provider.dart';
import '../../providers/resume_provider.dart';
import '../../models/application.dart';
import '../../core/utils/validators.dart';

class AddApplicationScreen extends ConsumerStatefulWidget {
  const AddApplicationScreen({super.key});

  @override
  ConsumerState<AddApplicationScreen> createState() => _AddApplicationScreenState();
}

class _AddApplicationScreenState extends ConsumerState<AddApplicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _companyCtrl = TextEditingController();
  final _roleCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  String? _selectedResumeId;

  @override
  void dispose() {
    _companyCtrl.dispose();
    _roleCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _saveApplication() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedResumeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a resume')));
      return;
    }

    final application = Application(
      companyName: _companyCtrl.text,
      jobRole: _roleCtrl.text,
      dateApplied: _selectedDate,
      resumeId: _selectedResumeId!,
      notes: _notesCtrl.text,
    );

    try {
      await ref.read(applicationNotifierProvider.notifier).addApplication(application);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Application tracked successfully')));
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final resumes = ref.watch(resumeNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Add Application')),
      body: resumes.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('You need to create a resume before tracking applications.', textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.pop();
                        context.goNamed('resume_builder');
                      },
                      child: const Text('Create Resume'),
                    )
                  ],
                ),
              ),
            )
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  _buildTextField(controller: _companyCtrl, label: 'Company Name', required: true),
                  const SizedBox(height: 16),
                  _buildTextField(controller: _roleCtrl, label: 'Job Role', required: true),
                  const SizedBox(height: 16),
                  ListTile(
                    title: const Text('Date Applied'),
                    subtitle: Text(DateFormat.yMMMd().format(_selectedDate)),
                    trailing: const Icon(Icons.calendar_today),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        setState(() => _selectedDate = date);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Select Resume *',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    value: _selectedResumeId,
                    items: resumes.map((r) {
                      return DropdownMenuItem(value: r.id, child: Text(r.fullName));
                    }).toList(),
                    onChanged: (val) {
                      setState(() => _selectedResumeId = val);
                    },
                    validator: (val) => val == null ? 'Please select a resume' : null,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(controller: _notesCtrl, label: 'Notes (Optional)', maxLines: 3),
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _saveApplication,
                    child: const Text('Track Application'),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    bool required = false,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: required ? '$label *' : label,
        alignLabelWithHint: maxLines > 1,
      ),
      validator: (value) {
        if (required) {
          return Validators.required(value, label);
        }
        return null;
      },
    );
  }
}
