import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../providers/application_provider.dart';
import '../../providers/resume_provider.dart';
import '../../models/application.dart';

class ApplicationDetailsScreen extends ConsumerWidget {
  final String applicationId;
  const ApplicationDetailsScreen({super.key, required this.applicationId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final applications = ref.watch(applicationNotifierProvider);
    final appIndex = applications.indexWhere((a) => a.id == applicationId);
    
    if (appIndex == -1) {
      return Scaffold(
        appBar: AppBar(title: const Text('Details')),
        body: const Center(child: Text('Application not found')),
      );
    }

    final app = applications[appIndex];
    final resumes = ref.watch(resumeNotifierProvider);
    final resume = resumes.where((r) => r.id == app.resumeId).firstOrNull;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Application Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => _confirmDelete(context, ref, app),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderCard(context, app),
            const SizedBox(height: 24),
            _buildResumeInfo(context, resume),
            const SizedBox(height: 24),
            const Text('Status Tracker', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildStatusUpdater(context, ref, app),
            const SizedBox(height: 24),
            _buildTimeline(app),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context, Application app) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(app.jobRole, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.business, color: Colors.grey),
                const SizedBox(width: 8),
                Text(app.companyName, style: const TextStyle(fontSize: 18)),
              ],
            ),
            const SizedBox(height: 16),
            Text('Notes:', style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(app.notes.isNotEmpty ? app.notes : 'No notes provided.'),
          ],
        ),
      ),
    );
  }

  Widget _buildResumeInfo(BuildContext context, resume) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.description),
        title: const Text('Resume Used'),
        subtitle: Text(resume?.fullName ?? 'Resume Deleted / Not Found'),
        trailing: resume != null ? const Icon(Icons.check_circle, color: Colors.green) : const Icon(Icons.warning, color: Colors.red),
      ),
    );
  }

  Widget _buildStatusUpdater(BuildContext context, WidgetRef ref, Application app) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Update Status', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            DropdownButtonFormField<ApplicationStatus>(
              value: app.status,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: ApplicationStatus.values.map((s) {
                return DropdownMenuItem(value: s, child: Text(s.displayName));
              }).toList(),
              onChanged: (newStatus) {
                if (newStatus != null && newStatus != app.status) {
                  _showUpdateNoteDialog(context, ref, app.id, newStatus);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showUpdateNoteDialog(BuildContext context, WidgetRef ref, String appId, ApplicationStatus newStatus) {
    final noteCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Update to ${newStatus.displayName}'),
        content: TextField(
          controller: noteCtrl,
          decoration: const InputDecoration(hintText: 'Add a note (optional)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              ref.read(applicationNotifierProvider.notifier).updateApplicationStatus(appId, newStatus, note: noteCtrl.text);
              Navigator.pop(context);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline(Application app) {
    final history = app.statusHistory.reversed.toList();
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: history.length,
      itemBuilder: (context, index) {
        final entry = history[index];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Column(
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: const BoxDecoration(color: Colors.blue, shape: BoxShape.circle),
              ),
              if (index != history.length - 1)
                Expanded(child: Container(width: 2, color: Colors.blue.withOpacity(0.3))),
            ],
          ),
          title: Text(entry.status.displayName, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(DateFormat.yMMMd().add_jm().format(entry.date)),
              if (entry.note != null && entry.note!.isNotEmpty)
                Text(entry.note!, style: const TextStyle(fontStyle: FontStyle.italic)),
            ],
          ),
        );
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Application app) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Application'),
        content: const Text('Are you sure you want to delete this job application?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (result == true) {
      await ref.read(applicationNotifierProvider.notifier).deleteApplication(app.id);
      if (context.mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Application deleted')));
      }
    }
  }
}
