import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../core/widgets/custom_loader.dart';
import '../../../../shared_widgets/main_layout.dart';
import '../../constants/home_constants.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import '../widgets/device_insights_chart.dart';
import '../widgets/device_models_chart.dart';
import '../widgets/stat_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    context.read<HomeCubit>().fetchDashboardData();
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      currentRoute: AppRoutes.dashboard,
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, state) {
          if (state is HomeLoading || state is HomeInitial) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 80),
              child: CustomLoader(message: 'Loading dashboard data...'),
            );
          } else if (state is HomeError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, color: Color(0xFF1E293B)),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () => context.read<HomeCubit>().fetchDashboardData(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          } else if (state is HomeLoaded) {
            final userName = state.userDetails.preferredUsername ??
                state.userDetails.name ??
                'tjs';
            final dateStr = Helpers.getTodayFormattedDate();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Header
                Text(
                  '${HomeConstants.welcomePrefix}$userName',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${HomeConstants.overviewSubtitle}$dateStr.',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: Colors.grey,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 10),

                // Stat Cards in 2 Rows
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        title: HomeConstants.merchantsTitle,
                        count: state.counts.merchantCount,
                        icon: Icons.groups_outlined,
                        iconBackgroundColor: const Color(0xFF0284C7),
                        iconColor:  Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        title: HomeConstants.storesTitle,
                        count: state.counts.storeCount,
                        icon: Icons.storefront_outlined,
                        iconBackgroundColor: const Color(0xFF9333EA),
                        iconColor: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        title: HomeConstants.terminalsTitle,
                        count: state.counts.terminalCount,
                        icon: Icons.phone_android_outlined,
                        iconBackgroundColor: const Color(0xFFEA580C),
                        iconColor: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        title: HomeConstants.modelsTitle,
                        count: state.counts.modelCount,
                        icon: Icons.subtitles_outlined,
                        iconBackgroundColor: const Color(0xFF4F46E5),
                        iconColor: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Device Insights Chart
                DeviceInsightsChart(
                  onlineReport: state.onlineReport,
                  newlyActivatedReport: state.newlyActivatedReport,
                  selectedFilter: state.selectedFilter,
                  isLoading: state.isChartLoading,
                  onFilterChanged: (sortBy) {
                    context.read<HomeCubit>().updateInsightsFilter(sortBy);
                  },
                ),
                const SizedBox(height: 10),

                // Device Models Chart
                DeviceModelsChart(
                  modelReport: state.modelReport,
                ),
              ],
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
