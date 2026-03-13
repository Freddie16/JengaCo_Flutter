import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/models.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';
import '../../utils/formatters.dart';
import '../../widgets/app_widgets.dart';

class DashboardScreen extends StatefulWidget {
  final Project project;
  const DashboardScreen({super.key, required this.project});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<Activity> _activities = [];
  List<Milestone> _milestones = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(DashboardScreen old) {
    super.didUpdateWidget(old);
    if (old.project.id != widget.project.id) _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        ApiService.getActivity(widget.project.id, limit: 5),
        ApiService.getMilestones(widget.project.id),
      ]);
      setState(() {
        _activities = (results[0]['activities'] as List)
            .map((a) => Activity.fromJson(a))
            .toList();
        _milestones = (results[1]['milestones'] as List)
            .map((m) => Milestone.fromJson(m))
            .toList();
      });
    } catch (_) {}
    finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.project;
    final completedMilestones = _milestones.where((m) => m.status == 'Paid').length;

    return RefreshIndicator(
      onRefresh: _load,
      color: AppConstants.primary,
      backgroundColor: AppConstants.surface,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Budget overview card
            GlassCard(
              borderColor: AppConstants.primary.withOpacity(0.3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total Budget',
                              style: TextStyle(color: AppConstants.textSecondary, fontSize: 13)),
                          const SizedBox(height: 4),
                          Text(
                            Formatters.currency(p.budget),
                            style: const TextStyle(
                              color: AppConstants.textPrimary,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      StatusBadge(status: p.status),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: p.progress,
                      backgroundColor: AppConstants.surfaceLight,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        p.progress > 0.9 ? AppConstants.error : AppConstants.primary,
                      ),
                      minHeight: 8,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Spent: ${Formatters.currency(p.spent)}',
                          style: const TextStyle(color: AppConstants.textSecondary, fontSize: 12)),
                      Text('Remaining: ${Formatters.currency(p.remaining)}',
                          style: TextStyle(
                            color: p.remaining < 0 ? AppConstants.error : AppConstants.success,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          )),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Stats row
            Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Milestones',
                    value: '$completedMilestones/${_milestones.length}',
                    color: AppConstants.success,
                    icon: Icons.flag_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatCard(
                    label: 'Progress',
                    value: Formatters.percent(p.spent, p.budget),
                    color: AppConstants.primary,
                    icon: Icons.trending_up_rounded,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Spending chart
            if (p.spendingHistory.isNotEmpty) ...[
              const SectionHeader(title: 'Spending History'),
              const SizedBox(height: 12),
              GlassCard(
                child: SizedBox(
                  height: 180,
                  child: _loading
                      ? const LoadingOverlay()
                      : LineChart(
                          LineChartData(
                            gridData: FlGridData(
                              drawHorizontalLine: true,
                              drawVerticalLine: false,
                              getDrawingHorizontalLine: (_) => FlLine(
                                color: AppConstants.border.withOpacity(0.5),
                                strokeWidth: 1,
                              ),
                            ),
                            titlesData: FlTitlesData(
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (val, _) {
                                    final idx = val.toInt();
                                    if (idx < 0 || idx >= p.spendingHistory.length) {
                                      return const SizedBox();
                                    }
                                    return Text(
                                      p.spendingHistory[idx].month,
                                      style: const TextStyle(
                                        color: AppConstants.textSecondary,
                                        fontSize: 10,
                                      ),
                                    );
                                  },
                                  reservedSize: 24,
                                ),
                              ),
                              leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            ),
                            borderData: FlBorderData(show: false),
                            lineBarsData: [
                              LineChartBarData(
                                spots: p.spendingHistory
                                    .asMap()
                                    .entries
                                    .map((e) => FlSpot(e.key.toDouble(), e.value.spent))
                                    .toList(),
                                isCurved: true,
                                color: AppConstants.primary,
                                barWidth: 3,
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: AppConstants.primary.withOpacity(0.1),
                                ),
                                dotData: FlDotData(show: false),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // Recent activity
            SectionHeader(
              title: 'Recent Activity',
              action: GestureDetector(
                onTap: _load,
                child: const Icon(Icons.refresh, color: AppConstants.textSecondary, size: 18),
              ),
            ),
            const SizedBox(height: 12),

            if (_loading)
              const LoadingOverlay()
            else if (_activities.isEmpty)
              const EmptyState(
                message: 'No activity yet',
                icon: Icons.history_rounded,
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _activities.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final a = _activities[i];
                  return GlassCard(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: AppConstants.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.bolt_rounded,
                            color: AppConstants.primary,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(a.title,
                                  style: const TextStyle(
                                    color: AppConstants.textPrimary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  )),
                              Text(a.description,
                                  style: const TextStyle(
                                    color: AppConstants.textSecondary,
                                    fontSize: 12,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                        Text(
                          Formatters.timeAgo(a.createdAt),
                          style: const TextStyle(
                            color: AppConstants.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}
