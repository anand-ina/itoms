import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../data/models/report_chart_model.dart';
import '../../constants/home_constants.dart';

class DeviceInsightsChart extends StatefulWidget {
  final ReportChartData onlineReport;
  final ReportChartData newlyActivatedReport;
  final String selectedFilter;
  final bool isLoading;
  final ValueChanged<String> onFilterChanged;

  const DeviceInsightsChart({
    super.key,
    required this.onlineReport,
    required this.newlyActivatedReport,
    required this.selectedFilter,
    this.isLoading = false,
    required this.onFilterChanged,
  });

  @override
  State<DeviceInsightsChart> createState() => _DeviceInsightsChartState();
}

class _DeviceInsightsChartState extends State<DeviceInsightsChart>
    with TickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _animation;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  int? _activeSeriesIndex; // null = both, 0 = online, 1 = activated
  int? _touchedSpotIndex;

  @override
  void initState() {
    super.initState();
    // Entry Animation with elastic spring curve
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _animation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutBack,
    );
    _animController.forward();

    // Pulse Animation for Live Status
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.25, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(covariant DeviceInsightsChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedFilter != widget.selectedFilter ||
        oldWidget.onlineReport != widget.onlineReport ||
        oldWidget.newlyActivatedReport != widget.newlyActivatedReport) {
      _animController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  String _formatDateLabel(String rawDate) {
    if (rawDate.contains('-')) {
      final parts = rawDate.split('-');
      if (parts.length == 3) {
        final month = int.tryParse(parts[1]) ?? 0;
        final day = parts[2];
        const monthNames = [
          '',
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec'
        ];
        if (month >= 1 && month <= 12) {
          return '$day ${monthNames[month]}';
        }
      }
    }
    return rawDate;
  }

  @override
  Widget build(BuildContext context) {
    final datesSet = <String>{
      ...widget.onlineReport.dateValues.keys,
      ...widget.newlyActivatedReport.dateValues.keys,
    };
    final dates = datesSet.toList()..sort();

    final totalOnline = widget.onlineReport.dateValues.values
        .fold(0, (sum, val) => sum + val);
    final totalActivated = widget.newlyActivatedReport.dateValues.values
        .fold(0, (sum, val) => sum + val);

    return AnimatedBuilder(
      animation: Listenable.merge([_animation, _pulseAnimation]),
      builder: (context, child) {
        final animProgress = _animation.value.clamp(0.0, 1.0);

        final onlineSpots = <FlSpot>[];
        final activatedSpots = <FlSpot>[];

        for (int i = 0; i < dates.length; i++) {
          final date = dates[i];
          final onlineVal = (widget.onlineReport.dateValues[date] ?? 0) * animProgress;
          final activatedVal =
              (widget.newlyActivatedReport.dateValues[date] ?? 0) * animProgress;

          onlineSpots.add(FlSpot(i.toDouble(), onlineVal));
          activatedSpots.add(FlSpot(i.toDouble(), activatedVal));
        }

        // Determine max Y scale
        double maxDataY = 0;
        for (final spot in onlineSpots) {
          if (spot.y > maxDataY) maxDataY = spot.y;
        }
        for (final spot in activatedSpots) {
          if (spot.y > maxDataY) maxDataY = spot.y;
        }
        if (onlineSpots.isEmpty && activatedSpots.isEmpty) {
          maxDataY = 7;
        }

        double maxY = ((maxDataY / 5).ceil() * 5).toDouble();
        if (maxY < 10) maxY = 10;

        const double yInterval = 5;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row: Title with Live Badge & Filter Segment
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFDBEAFE)),
                        ),
                        child: const Icon(
                          Icons.insights_rounded,
                          size: 18,
                          color: Color(0xFF2563EB),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            HomeConstants.deviceInsightsTitle,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.3,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          Row(
                            children: [
                              Opacity(
                                opacity: _pulseAnimation.value,
                                child: Container(
                                  width: 6,
                                  height: 6,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF16A34A),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                HomeConstants.realtimeInsightsLabel,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),

                  // Segmented Filter Selector
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        _buildFilterSegment('last_week', HomeConstants.weekLabel),
                        _buildFilterSegment('last_month', HomeConstants.monthLabel),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Summary Metric Cards / Legend Bar
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard(
                      index: 0,
                      activeColor: const Color(0xFF2563EB),
                      label: HomeConstants.onlineLegend,
                      count: totalOnline,
                      icon: Icons.wifi_rounded,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildMetricCard(
                      index: 1,
                      activeColor: const Color(0xFF64748B),
                      label: HomeConstants.activatedLegend,
                      count: totalActivated,
                      icon: Icons.bolt_rounded,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Chart Canvas Area
              SizedBox(
                height: 240,
                child: Stack(
                  children: [
                    LineChart(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      LineChartData(
                        lineTouchData: LineTouchData(
                          enabled: !widget.isLoading,
                          touchSpotThreshold: 20,
                          touchCallback: (FlTouchEvent event, LineTouchResponse? response) {
                            if (response != null && response.lineBarSpots != null && response.lineBarSpots!.isNotEmpty) {
                              setState(() {
                                _touchedSpotIndex = response.lineBarSpots!.first.x.toInt();
                              });
                            } else {
                              setState(() {
                                _touchedSpotIndex = null;
                              });
                            }
                          },
                          getTouchedSpotIndicator: (LineChartBarData barData, List<int> spotIndexes) {
                            return spotIndexes.map((spotIndex) {
                              return TouchedSpotIndicatorData(
                                FlLine(
                                  color: const Color(0xFF64748B).withValues(alpha: 0.3),
                                  strokeWidth: 1.5,
                                  dashArray: [4, 4],
                                ),
                                FlDotData(
                                  show: true,
                                  getDotPainter: (spot, percent, barData, index) {
                                    return FlDotCirclePainter(
                                      radius: 6,
                                      color: Colors.white,
                                      strokeWidth: 2.5,
                                      strokeColor: barData.color ?? const Color(0xFF2563EB),
                                    );
                                  },
                                ),
                              );
                            }).toList();
                          },
                          touchTooltipData: LineTouchTooltipData(
                            tooltipBgColor: const Color(0xFF1E293B),
                            tooltipRoundedRadius: 10,
                            tooltipPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            tooltipMargin: 8,
                            getTooltipItems: (List<LineBarSpot> touchedSpots) {
                              if (touchedSpots.isEmpty) return [];
                              final index = touchedSpots.first.x.toInt();
                              final rawDate = (index >= 0 && index < dates.length)
                                  ? dates[index]
                                  : '';
                              final formattedDate = _formatDateLabel(rawDate);

                              final onlineVal = (index >= 0 && index < onlineSpots.length)
                                  ? (widget.onlineReport.dateValues[rawDate] ?? 0)
                                  : 0;
                              final activatedVal = (index >= 0 && index < activatedSpots.length)
                                  ? (widget.newlyActivatedReport.dateValues[rawDate] ?? 0)
                                  : 0;

                              return touchedSpots.map((spot) {
                                if (spot == touchedSpots.first) {
                                  return LineTooltipItem(
                                    '$formattedDate\nOnline: $onlineVal   •   Activated: $activatedVal',
                                    const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                      height: 1.4,
                                    ),
                                  );
                                }
                                return null;
                              }).toList();
                            },
                          ),
                        ),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (value) {
                            return FlLine(
                              color: const Color(0xFFF1F5F9),
                              strokeWidth: 1,
                            );
                          },
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              interval: yInterval,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  value.toInt().toString(),
                                  style: const TextStyle(
                                    color: Color(0xFF94A3B8),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                );
                              },
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              interval: (dates.length > 10)
                                  ? (dates.length / 5).floorToDouble()
                                  : 1,
                              getTitlesWidget: (value, meta) {
                                final index = value.toInt();
                                if (index >= 0 && index < dates.length) {
                                  final fullDate = dates[index];
                                  final displayDate = _formatDateLabel(fullDate);
                                  final isTouched = _touchedSpotIndex == index;

                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      displayDate,
                                      style: TextStyle(
                                        color: isTouched
                                            ? const Color(0xFF2563EB)
                                            : const Color(0xFF64748B),
                                        fontSize: 11,
                                        fontWeight: isTouched
                                            ? FontWeight.bold
                                            : FontWeight.w500,
                                      ),
                                    ),
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(
                          show: true,
                          border: const Border(
                            bottom: BorderSide(
                                color: Color(0xFFE2E8F0), width: 1),
                            left: BorderSide(
                                color: Color(0xFFE2E8F0), width: 1),
                          ),
                        ),
                        minX: 0,
                        maxX: dates.isEmpty ? 6 : (dates.length - 1).toDouble(),
                        minY: 0,
                        maxY: maxY,
                        lineBarsData: [
                          // ONLINE Line Bar (Clean Blue)
                          if (_activeSeriesIndex == null || _activeSeriesIndex == 0)
                            LineChartBarData(
                              spots: onlineSpots.isEmpty
                                  ? [
                                      FlSpot(0, 7 * animProgress),
                                      FlSpot(1, 4 * animProgress),
                                      FlSpot(2, 2 * animProgress),
                                      FlSpot(3, 2 * animProgress),
                                      FlSpot(4, 2 * animProgress),
                                      FlSpot(5, 1 * animProgress),
                                      FlSpot(6, 0 * animProgress),
                                    ]
                                  : onlineSpots,
                              isCurved: true,
                              curveSmoothness: 0.35,
                              color: const Color(0xFF2563EB),
                              barWidth: 2.8,
                              isStrokeCapRound: true,
                              dotData: FlDotData(
                                show: true,
                                getDotPainter: (spot, percent, barData, index) {
                                  return FlDotCirclePainter(
                                    radius: 4,
                                    color: Colors.white,
                                    strokeWidth: 2,
                                    strokeColor: const Color(0xFF2563EB),
                                  );
                                },
                              ),
                              belowBarData: BarAreaData(
                                show: true,
                                color: const Color(0xFF2563EB).withValues(alpha: 0.08),
                              ),
                            ),

                          // ACTIVATED Line Bar (Clean Slate Grey)
                          if (_activeSeriesIndex == null || _activeSeriesIndex == 1)
                            LineChartBarData(
                              spots: activatedSpots.isEmpty
                                  ? [
                                      FlSpot(0, 0 * animProgress),
                                      FlSpot(1, 0 * animProgress),
                                      FlSpot(2, 0 * animProgress),
                                      FlSpot(3, 0 * animProgress),
                                      FlSpot(4, 0 * animProgress),
                                      FlSpot(5, 6 * animProgress),
                                      FlSpot(6, 6 * animProgress),
                                    ]
                                  : activatedSpots,
                              isCurved: true,
                              curveSmoothness: 0.35,
                              color: const Color(0xFF64748B),
                              barWidth: 2.5,
                              isStrokeCapRound: true,
                              dotData: FlDotData(
                                show: true,
                                getDotPainter: (spot, percent, barData, index) {
                                  return FlDotCirclePainter(
                                    radius: 4,
                                    color: Colors.white,
                                    strokeWidth: 2,
                                    strokeColor: const Color(0xFF64748B),
                                  );
                                },
                              ),
                              belowBarData: BarAreaData(
                                show: true,
                                color: const Color(0xFF64748B).withValues(alpha: 0.06),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (widget.isLoading)
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFF2563EB),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterSegment(String filterKey, String label) {
    final isSelected = widget.selectedFilter == filterKey;

    return InkWell(
      onTap: () => widget.onFilterChanged(filterKey),
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2563EB) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required int index,
    required Color activeColor,
    required String label,
    required int count,
    required IconData icon,
  }) {
    final isSelected = _activeSeriesIndex == null || _activeSeriesIndex == index;

    return InkWell(
      onTap: () {
        setState(() {
          if (_activeSeriesIndex == index) {
            _activeSeriesIndex = null;
          } else {
            _activeSeriesIndex = index;
          }
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF8FAFC) : const Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? activeColor.withValues(alpha: 0.3) : const Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: activeColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 14, color: activeColor),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$count',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
