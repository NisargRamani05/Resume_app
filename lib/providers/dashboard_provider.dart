import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/application.dart';
import 'application_provider.dart';


part 'dashboard_provider.g.dart';

class DashboardStats {
  final int totalApplications;
  final int appliedCount;
  final int shortlistedCount;
  final int interviewScheduledCount;
  final int rejectedCount;
  final int selectedCount;
  final List<Application> recentApplications;

  DashboardStats({
    required this.totalApplications,
    required this.appliedCount,
    required this.shortlistedCount,
    required this.interviewScheduledCount,
    required this.rejectedCount,
    required this.selectedCount,
    required this.recentApplications,
  });
}

@riverpod
DashboardStats dashboardStats(DashboardStatsRef ref) {
  final applications = ref.watch(applicationNotifierProvider);
  
  int applied = 0;
  int shortlisted = 0;
  int interview = 0;
  int rejected = 0;
  int selected = 0;

  for (var app in applications) {
    switch (app.status) {
      case ApplicationStatus.applied:
        applied++;
        break;
      case ApplicationStatus.shortlisted:
        shortlisted++;
        break;
      case ApplicationStatus.interviewScheduled:
        interview++;
        break;
      case ApplicationStatus.rejected:
        rejected++;
        break;
      case ApplicationStatus.selected:
        selected++;
        break;
    }
  }

  // Get 5 most recent applications
  final recentApps = applications.take(5).toList();

  return DashboardStats(
    totalApplications: applications.length,
    appliedCount: applied,
    shortlistedCount: shortlisted,
    interviewScheduledCount: interview,
    rejectedCount: rejected,
    selectedCount: selected,
    recentApplications: recentApps,
  );
}
