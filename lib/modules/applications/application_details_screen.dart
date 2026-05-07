import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/application_provider.dart';
import '../../providers/resume_provider.dart';
import '../../models/application.dart';
import '../common/widgets/glass_card.dart';
import '../common/widgets/animated_status_chip.dart';

class ApplicationDetailsScreen extends ConsumerWidget {
  final String applicationId;

  const ApplicationDetailsScreen({super.key, required this.applicationId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final applications = ref.watch(applicationNotifierProvider);
    final application = applications.firstWhere(
      (app) => app.id == applicationId,
      orElse: () => throw Exception('Application not found'),
    );

    final resumes = ref.watch(resumeNotifierProvider);
    final resume = resumes.firstWhere(
      (r) => r.id == application.resumeId,
      orElse: () => throw Exception('Resume not found'),
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Application Details'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(context, application),
                    const SizedBox(height: 24),
                    _buildResumeLinkCard(context, resume),
                    const SizedBox(height: 24),
                    const Text('Status Timeline', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    _buildTimeline(context, application, ref),
                    const SizedBox(height: 24),
                    const Text('Notes', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    GlassCard(
                      child: Text(
                        application.notes.isEmpty ? 'No notes provided.' : application.notes,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8)),
                      ),
                    ).animate().fadeIn(delay: 400.ms),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Application application) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    application.companyName.isNotEmpty ? application.companyName[0].toUpperCase() : '?',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
                  ),
                ),
              ).animate().scale(curve: Curves.easeOutBack),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(application.jobRole, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(application.companyName, style: TextStyle(fontSize: 16, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7))),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Current Status', style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5))),
                  const SizedBox(height: 4),
                  AnimatedStatusChip(status: application.status),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Applied On', style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5))),
                  const SizedBox(height: 4),
                  Text(DateFormat('MMM dd, yyyy').format(application.dateApplied), style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          )
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.2);
  }

  Widget _buildResumeLinkCard(BuildContext context, resume) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(Icons.description, color: Theme.of(context).colorScheme.secondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Resume Used', style: TextStyle(fontSize: 12, color: Colors.grey)),
                Text(resume.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideX(begin: 0.1);
  }

  Widget _buildTimeline(BuildContext context, Application application, WidgetRef ref) {
    final history = application.statusHistory.reversed.toList();
    return Column(
      children: [
        ...history.asMap().entries.map((entry) {
          final index = entry.key;
          final hist = entry.value;
          final isLast = index == history.length - 1;
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: index == 0 ? Theme.of(context).colorScheme.primary : Colors.grey.shade400,
                        shape: BoxShape.circle,
                        border: Border.all(color: Theme.of(context).scaffoldBackgroundColor, width: 3),
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: Colors.grey.shade300,
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 24.0),
                    child: GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(hist.status.displayName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              Text(DateFormat('MMM dd • HH:mm').format(hist.date), style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                            ],
                          ),
                          if (hist.note != null && hist.note!.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(hist.note!, style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8))),
                          ]
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: (index * 150 + 300).ms).slideY(begin: 0.2);
        }),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          onPressed: () => _showUpdateStatusDialog(context, ref, application),
          icon: const Icon(Icons.update),
          label: const Text('Update Status'),
        ).animate().fadeIn(delay: 800.ms),
      ],
    );
  }

  void _showUpdateStatusDialog(BuildContext context, WidgetRef ref, Application application) {
    ApplicationStatus selectedStatus = application.status;
    String note = '';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Theme.of(context).colorScheme.surface,
              title: const Text('Update Status'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<ApplicationStatus>(
                    value: selectedStatus,
                    items: ApplicationStatus.values.map((status) {
                      return DropdownMenuItem(
                        value: status,
                        child: Text(status.displayName),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => selectedStatus = val);
                    },
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    decoration: const InputDecoration(labelText: 'Note (Optional)'),
                    maxLines: 2,
                    onChanged: (val) => note = val,
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    ref.read(applicationNotifierProvider.notifier).updateApplicationStatus(
                          applicationId,
                          selectedStatus,
                          note: note,
                        );
                    Navigator.pop(context);
                  },
                  child: const Text('Update'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
