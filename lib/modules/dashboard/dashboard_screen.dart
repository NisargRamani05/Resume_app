import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/dashboard_provider.dart';
import '../../models/application.dart';
import '../common/widgets/glass_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(dashboardStatsProvider);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Good Morning,',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                                fontSize: 16,
                              ),
                            ).animate().fadeIn().slideX(begin: -0.2),
                            Text(
                              'Nisarg Ramani',
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ).animate().fadeIn(delay: 100.ms).slideX(begin: -0.2),
                          ],
                        ),
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                          child: const Icon(Icons.person),
                        ).animate().scale(delay: 200.ms, curve: Curves.easeOutBack),
                      ],
                    ),
                    const SizedBox(height: 32),
                    _buildQuickStats(context, stats),
                    const SizedBox(height: 32),
                    Text(
                      'Application Pipeline',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ).animate().fadeIn(delay: 400.ms),
                    const SizedBox(height: 16),
                    _buildChartCard(context, stats),
                    const SizedBox(height: 100), // padding for bottom nav
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats(BuildContext context, DashboardStats stats) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            title: 'Total Applications',
            value: stats.totalApplications.toString(),
            icon: Icons.work_outline,
            color: Theme.of(context).colorScheme.primary,
            delay: 200,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _StatCard(
            title: 'Total Resumes',
            value: stats.totalResumes.toString(),
            icon: Icons.description_outlined,
            color: Theme.of(context).colorScheme.secondary,
            delay: 300,
          ),
        ),
      ],
    );
  }

  Widget _buildChartCard(BuildContext context, DashboardStats stats) {
    if (stats.applicationsByStatus.isEmpty) {
      return GlassCard(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              children: [
                const Icon(Icons.pie_chart_outline, size: 48, color: Colors.grey),
                const SizedBox(height: 16),
                const Text('Not enough data to generate chart'),
              ],
            ),
          ),
        ),
      ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2);
    }

    final List<PieChartSectionData> sections = [];
    final colors = [Colors.blue, Colors.purple, Colors.orange, Colors.red, Colors.green];
    int colorIndex = 0;

    stats.applicationsByStatus.forEach((status, count) {
      if (count > 0) {
        sections.add(
          PieChartSectionData(
            value: count.toDouble(),
            title: '${(count / stats.totalApplications * 100).toStringAsFixed(1)}%',
            color: colors[colorIndex % colors.length],
            radius: 50,
            titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        );
        colorIndex++;
      }
    });

    return GlassCard(
      child: Column(
        children: [
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 4,
                centerSpaceRadius: 40,
                sections: sections,
              ),
            ).animate().scale(duration: 800.ms, curve: Curves.easeOutCubic),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: stats.applicationsByStatus.entries.map((e) {
              if (e.value == 0) return const SizedBox.shrink();
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 12, height: 12, decoration: BoxDecoration(shape: BoxShape.circle, color: colors[stats.applicationsByStatus.keys.toList().indexOf(e.key) % colors.length])),
                  const SizedBox(width: 4),
                  Text('${e.key.displayName}: ${e.value}', style: const TextStyle(fontSize: 12)),
                ],
              );
            }).toList(),
          ).animate().fadeIn(delay: 800.ms),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2);
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final int delay;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ).animate().fadeIn(duration: 1000.ms).scale(),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: delay.ms).slideY(begin: 0.2);
  }
}
