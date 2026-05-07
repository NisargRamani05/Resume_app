import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import '../../providers/dashboard_provider.dart';
import '../../models/application.dart';


class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(dashboardStatsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryCards(stats, context),
            const SizedBox(height: 24),
            const Text('Applications Overview', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: _buildPieChart(stats),
            ),
            const SizedBox(height: 24),
            const Text('Recent Applications', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildRecentApplications(stats, context),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards(DashboardStats stats, BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.5,
      children: [
        _buildStatCard('Total', stats.totalApplications, Colors.blue),
        _buildStatCard('Shortlisted', stats.shortlistedCount, Colors.orange),
        _buildStatCard('Interviews', stats.interviewScheduledCount, Colors.purple),
        _buildStatCard('Selected', stats.selectedCount, Colors.green),
      ],
    );
  }

  Widget _buildStatCard(String title, int count, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title, style: const TextStyle(fontSize: 14, color: Colors.grey)),
            const SizedBox(height: 8),
            Text(
              count.toString(),
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPieChart(DashboardStats stats) {
    if (stats.totalApplications == 0) {
      return const Center(child: Text('No applications yet.'));
    }

    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 40,
        sections: [
          if (stats.appliedCount > 0)
            PieChartSectionData(color: Colors.blue, value: stats.appliedCount.toDouble(), title: '${stats.appliedCount}', radius: 50),
          if (stats.shortlistedCount > 0)
            PieChartSectionData(color: Colors.orange, value: stats.shortlistedCount.toDouble(), title: '${stats.shortlistedCount}', radius: 50),
          if (stats.interviewScheduledCount > 0)
            PieChartSectionData(color: Colors.purple, value: stats.interviewScheduledCount.toDouble(), title: '${stats.interviewScheduledCount}', radius: 50),
          if (stats.rejectedCount > 0)
            PieChartSectionData(color: Colors.red, value: stats.rejectedCount.toDouble(), title: '${stats.rejectedCount}', radius: 50),
          if (stats.selectedCount > 0)
            PieChartSectionData(color: Colors.green, value: stats.selectedCount.toDouble(), title: '${stats.selectedCount}', radius: 50),
        ],
      ),
    );
  }

  Widget _buildRecentApplications(DashboardStats stats, BuildContext context) {
    if (stats.recentApplications.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text('No recent applications.'),
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: stats.recentApplications.length,
      separatorBuilder: (_, __) => const Divider(),
      itemBuilder: (context, index) {
        final app = stats.recentApplications[index];
        return ListTile(
          title: Text(app.jobRole, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('${app.companyName} • ${app.status.displayName}'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.goNamed('application_details', pathParameters: {'id': app.id}),
        );
      },
    );
  }
}
