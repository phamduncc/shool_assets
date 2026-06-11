import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../helpers/database_helper.dart';
import '../theme/app_theme.dart';
import '../widgets/shared_widgets.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  Map<String, int> _stats = {};
  List<Map<String, dynamic>> _categoryData = [];
  List<Map<String, dynamic>> _roomData = [];
  List<Map<String, dynamic>> _statusData = [];
  bool _isLoading = true;

  final List<Color> _chartColors = [
    const Color(0xFF1565C0),
    const Color(0xFF00ACC1),
    const Color(0xFF4CAF50),
    const Color(0xFFFF9800),
    const Color(0xFFF44336),
    const Color(0xFF9C27B0),
    const Color(0xFF795548),
    const Color(0xFF607D8B),
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final stats = await DatabaseHelper.instance.getDeviceStats();
    final categoryData = await DatabaseHelper.instance
        .getDeviceCountByCategory();
    final roomData = await DatabaseHelper.instance.getDeviceCountByRoomStats();
    final statusData = await DatabaseHelper.instance.getDeviceCountByStatus();

    setState(() {
      _stats = stats;
      _categoryData = categoryData;
      _roomData = roomData;
      _statusData = statusData;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(title: 'Statistics', showBackButton: false),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildOverviewCards(),
                    const SizedBox(height: 24),
                    if (_statusData.isNotEmpty) _buildStatusChart(),
                    const SizedBox(height: 24),
                    if (_categoryData.isNotEmpty) _buildCategoryChart(),
                    const SizedBox(height: 24),
                    if (_roomData.isNotEmpty) _buildRoomChart(),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildOverviewCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Overview',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.5,
          children: [
            _buildMiniStatCard(
              'Total Devices',
              '${_stats['total'] ?? 0}',
              Icons.devices,
              AppTheme.primaryColor,
            ),
            _buildMiniStatCard(
              'Available',
              '${_stats['active'] ?? 0}',
              Icons.check_circle,
              AppTheme.statusActive,
            ),
            _buildMiniStatCard(
              'In Use',
              '${_stats['inUse'] ?? 0}',
              Icons.play_circle_filled,
              AppTheme.statusInUse,
            ),
            _buildMiniStatCard(
              'Broken Devices',
              '${_stats['broken'] ?? 0}',
              Icons.error,
              AppTheme.statusBroken,
            ),
            _buildMiniStatCard(
              'Under Repair',
              '${_stats['repairing'] ?? 0}',
              Icons.build,
              AppTheme.statusRepairing,
            ),
            _buildMiniStatCard(
              'Disposed',
              '${_stats['disposed'] ?? 0}',
              Icons.delete_forever,
              AppTheme.statusDisposed,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMiniStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        boxShadow: AppTheme.cardShadow,
        border: Border(left: BorderSide(color: color, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChart() {
    final total = _statusData.fold<int>(
      0,
      (sum, item) => sum + (item['total'] as num).toInt(),
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'By Status',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: total > 0
                ? PieChart(
                    PieChartData(
                      sections: _statusData.asMap().entries.map((entry) {
                        final _ = entry.key;
                        final item = entry.value;
                        final value = (item['total'] as num).toDouble();
                        final status = item['status'] as String;
                        final color = AppTheme.getStatusColor(status);

                        return PieChartSectionData(
                          color: color,
                          value: value,
                          title: '${(value / total * 100).toStringAsFixed(0)}%',
                          radius: 60,
                          titleStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        );
                      }).toList(),
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                    ),
                  )
                : const Center(child: Text('No data yet')),
          ),
          const SizedBox(height: 16),
          ..._statusData.map((item) {
            final status = item['status'] as String;
            final count = (item['total'] as num).toInt();
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: AppTheme.getStatusColor(status),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(status, style: const TextStyle(fontSize: 13)),
                  ),
                  Text(
                    '$count',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCategoryChart() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'By Device Type',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: _categoryData.isNotEmpty
                ? BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY:
                          _categoryData.fold<double>(0, (max, item) {
                            final val = (item['total'] as num).toDouble();
                            return val > max ? val : max;
                          }) *
                          1.3,
                      barGroups: _categoryData.asMap().entries.map((entry) {
                        final index = entry.key;
                        final value = (entry.value['total'] as num).toDouble();
                        return BarChartGroupData(
                          x: index,
                          barRods: [
                            BarChartRodData(
                              toY: value,
                              color: _chartColors[index % _chartColors.length],
                              width: 20,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();
                              if (index < _categoryData.length) {
                                final name =
                                    (_categoryData[index]['category'] as String)
                                        .replaceAll(' Equipment', '');
                                return SideTitleWidget(
                                  meta: meta,
                                  child: Text(
                                    name,
                                    style: const TextStyle(fontSize: 9),
                                    textAlign: TextAlign.center,
                                  ),
                                );
                              }
                              return const SizedBox();
                            },
                            reservedSize: 30,
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                value.toInt().toString(),
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: AppTheme.textSecondary,
                                ),
                              );
                            },
                          ),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: 1,
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: Colors.grey[200]!,
                            strokeWidth: 1,
                          );
                        },
                      ),
                      borderData: FlBorderData(show: false),
                    ),
                  )
                : const Center(child: Text('No data yet')),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomChart() {
    final filteredRoomData = _roomData
        .where((item) => (item['total'] as num).toInt() > 0)
        .toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'By Room',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          if (filteredRoomData.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Text(
                  'No data yet',
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
              ),
            )
          else
            ...filteredRoomData.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final roomName = item['room_name'] as String;
              final count = (item['total'] as num).toInt();
              final maxCount = filteredRoomData.fold<int>(0, (max, i) {
                final val = (i['total'] as num).toInt();
                return val > max ? val : max;
              });
              final percentage = maxCount > 0 ? count / maxCount : 0.0;
              final color = _chartColors[index % _chartColors.length];

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            roomName,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Text(
                          '$count devices',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: percentage,
                        backgroundColor: color.withValues(alpha: 0.1),
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                        minHeight: 8,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}
