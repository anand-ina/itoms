import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../data/models/model_count_report_model.dart';
import '../../constants/home_constants.dart';

class DeviceModelsChart extends StatefulWidget {
  final ModelCountReportModel modelReport;

  const DeviceModelsChart({
    super.key,
    required this.modelReport,
  });

  static const List<Color> sectionColors = [
    Color(0xFF2563EB),
    Color(0xFF38BDF8),
    Color(0xFF818CF8),
    Color(0xFFA7F3D0),
    Color(0xFFFDE047),
    Color(0xFFF43F5E),
  ];

  @override
  State<DeviceModelsChart> createState() => _DeviceModelsChartState();
}

class _DeviceModelsChartState extends State<DeviceModelsChart>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _animation;
  int _touchedIndex = -1;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animation = CurvedAnimation(
      parent: _animController,
      curve: Curves.fastOutSlowIn,
    );
    _animController.forward();
  }

  @override
  void didUpdateWidget(covariant DeviceModelsChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.modelReport != widget.modelReport) {
      _animController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final animProgress = _animation.value;

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Title with Icon
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF38BDF8).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.pie_chart_rounded,
                      size: 18,
                      color: Color(0xFF0284C7),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    HomeConstants.deviceModelsTitle,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Pie Chart Area with Center Total & Touch Effects
              SizedBox(
                height: 210,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PieChart(
                      swapAnimationDuration: const Duration(milliseconds: 600),
                      swapAnimationCurve: Curves.easeInOutCubic,
                      PieChartData(
                        pieTouchData: PieTouchData(
                          touchCallback: (FlTouchEvent event, pieTouchResponse) {
                            setState(() {
                              if (!event.isInterestedForInteractions ||
                                  pieTouchResponse == null ||
                                  pieTouchResponse.touchedSection == null) {
                                _touchedIndex = -1;
                                return;
                              }
                              _touchedIndex = pieTouchResponse
                                  .touchedSection!.touchedSectionIndex;
                            });
                          },
                        ),
                        sectionsSpace: 3,
                        centerSpaceRadius: 62,
                        startDegreeOffset: 270 - ((1 - animProgress) * 90),
                        sections: _buildSections(animProgress),
                      ),
                    ),
                    _buildCenterInfo(),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Legend Breakdown List
              if (widget.modelReport.items.isNotEmpty) ...[
                const Divider(color: Color(0xFFF1F5F9), height: 1),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.start,
                  children: List.generate(widget.modelReport.items.length, (i) {
                    final item = widget.modelReport.items[i];
                    final color = DeviceModelsChart.sectionColors[
                        i % DeviceModelsChart.sectionColors.length];
                    final isTouched = (i == _touchedIndex);
                    final percentage = widget.modelReport.totalCount > 0
                        ? ((item.count / widget.modelReport.totalCount) * 100)
                            .toStringAsFixed(0)
                        : '0';

                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: isTouched
                            ? color.withValues(alpha: 0.12)
                            : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isTouched
                              ? color
                              : const Color(0xFFE2E8F0),
                          width: isTouched ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            item.name,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isTouched
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: const Color(0xFF334155),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${item.count} ($percentage%)',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildCenterInfo() {
    if (_touchedIndex >= 0 &&
        _touchedIndex < widget.modelReport.items.length) {
      final item = widget.modelReport.items[_touchedIndex];
      final color = DeviceModelsChart.sectionColors[
          _touchedIndex % DeviceModelsChart.sectionColors.length];
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            item.name,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${item.count}',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text(
          HomeConstants.totalDevicesLabel,
          style: TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${widget.modelReport.totalCount}',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }

  List<PieChartSectionData> _buildSections(double animProgress) {
    if (widget.modelReport.items.isEmpty || widget.modelReport.totalCount == 0) {
      return [
        PieChartSectionData(
          color: const Color(0xFFF1F5F9),
          value: 1,
          showTitle: false,
          radius: 18,
        ),
      ];
    }

    return List.generate(widget.modelReport.items.length, (i) {
      final item = widget.modelReport.items[i];
      final isTouched = (i == _touchedIndex);
      final radius = (isTouched ? 24.0 : 18.0) * animProgress;
      final val = item.count.toDouble() * animProgress;

      return PieChartSectionData(
        color: DeviceModelsChart.sectionColors[
            i % DeviceModelsChart.sectionColors.length],
        value: val > 0 ? val : 0.001,
        showTitle: false,
        radius: radius,
      );
    });
  }
}
