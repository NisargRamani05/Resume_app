import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/application.dart';
import 'application_provider.dart';
import 'resume_provider.dart';

class DashboardStats {
  final int totalApplications;
  final int totalResumes;
  final Map<ApplicationStatus, int> applicationsByStatus;
  final List<Application> recentApplications;

  DashboardStats({
    required this.totalApplications,
    required this.totalResumes,
    required this.applicationsByStatus,
    required this.recentApplications,
  });
}

final dashboardStatsProvider = Provider<DashboardStats>((ref) {
  final applications = ref.watch(applicationNotifierProvider);
  final resumes = ref.watch(resumeNotifierProvider);
  
  Map<ApplicationStatus, int> statusCounts = {
    for (var status in ApplicationStatus.values) status: 0
  };

  for (var app in applications) {
    statusCounts[app.status] = (statusCounts[app.status] ?? 0) + 1;
  }

  // Get 5 most recent applications
  final recentApps = applications.toList()..sort((a, b) => b.dateApplied.compareTo(a.dateApplied));
  final top5 = recentApps.take(5).toList();

  return DashboardStats(
    totalApplications: applications.length,
    totalResumes: resumes.length,
    applicationsByStatus: statusCounts,
    recentApplications: top5,
  );
});
