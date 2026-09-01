import 'package:flutter/material.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../shared_widgets/main_layout.dart';

class ReleaseLogItem {
  final String version;
  final String date;
  final String description;

  const ReleaseLogItem({
    required this.version,
    required this.date,
    required this.description,
  });
}

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  static const List<ReleaseLogItem> releaseLogs = [
    ReleaseLogItem(
      version: 'Release Version 2.6',
      date: '23 October 2025',
      description: 'New Functionality Bugs Fixed',
    ),
    ReleaseLogItem(
      version: 'Release Version 2.5',
      date: '22 September 2025',
      description: 'POS Terminal Logs implemented',
    ),
    ReleaseLogItem(
      version: 'Release Version 2.4',
      date: '23 August 2025',
      description: 'New Login Flow Implemented',
    ),
    ReleaseLogItem(
      version: 'Release Version 2.3',
      date: '14 July 2025',
      description: 'Collapisble Side Bar and New Bug Fixes',
    ),
    ReleaseLogItem(
      version: 'Release Version 2.2',
      date: '07 July 2025',
      description: 'Solved all Bugs in Config Files and Schedule Config Files',
    ),
    ReleaseLogItem(
      version: 'Release Version 2.1',
      date: '03 July 2025',
      description: 'Implemented Config Files and Schedule Config Files',
    ),
    ReleaseLogItem(
      version: 'Release Version 2.0',
      date: '18 June 2025',
      description: 'Updated Merchant and Terminal details dynamically for Parameters',
    ),
    ReleaseLogItem(
      version: 'Release Version 1.9',
      date: '12 June 2025',
      description:
          'Transaction Page UI changed , UI fixes done and removed unnecessary Network API calls',
    ),
    ReleaseLogItem(
      version: 'Release Version 1.8',
      date: '09 June 2025',
      description: 'Validation, API payload changes and bulk upload errors',
    ),
    ReleaseLogItem(
      version: 'Release Version 1.7',
      date: '05 June 2025',
      description: 'SonarQube Issues Fixed(Critical Major and Minor)',
    ),
    ReleaseLogItem(
      version: 'Release Version 1.6',
      date: '26 May 2025',
      description: 'Bug fixes in Parameters, Change Password and Device Overview',
    ),
    ReleaseLogItem(
      version: 'Release Version 1.5',
      date: '21 May 2025',
      description: 'Export to Excel Functionality Implemented along with schedule parameter bugs',
    ),
    ReleaseLogItem(
      version: 'Release Version 1.4',
      date: '20 April 2025',
      description: 'Updated UI as per Figma Design',
    ),
    ReleaseLogItem(
      version: 'Release Version 1.3',
      date: '03 March 2025',
      description:
          'Included Various Reports to have a track and overview on all the operations in the system',
    ),
    ReleaseLogItem(
      version: 'Release Version 1.2',
      date: '19 February 2025',
      description: 'Added Features like Devices , Models ,Merchants , Stores and Parameters.',
    ),
    ReleaseLogItem(
      version: 'Release Version 1.1',
      date: '03 February 2025',
      description:
          'Implemented user and role management with functionalities for account control and security with KeyCloak',
    ),
    ReleaseLogItem(
      version: 'Release Version 1.0',
      date: '23 January 2025',
      description:
          'Initial Draft outlining the basic structure and scope of the system documentation',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      currentRoute: AppRoutes.history,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Breadcrumb
          const Text(
            'History',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: const [
              Text(
                'History',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(width: 6),
              Icon(Icons.chevron_right, size: 16, color: Color(0xFF94A3B8)),
              SizedBox(width: 6),
              Text(
                'Release Logs',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF1E293B),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Release Timeline List
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: releaseLogs.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final log = releaseLogs[index];

              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 0.8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          log.version,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2563EB),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            log.date,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Divider(color: Color(0xFFF1F5F9), height: 1),
                    const SizedBox(height: 12),
                    Text(
                      log.description,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF334155),
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
