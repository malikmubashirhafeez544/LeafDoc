import 'package:material_ui/material_ui.dart';

import '../data/scan_store.dart';
import '../models/scan_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/choice_chip_row.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/empty_state.dart';
import '../widgets/leaf_card.dart';
import '../widgets/stat_bar.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  static const List<String> _periods = ['7 Days', '30 Days', 'All Time'];
  String _period = 'All Time';

  List<Scan> _periodScans(List<Scan> scans) {
    if (_period == 'All Time') return scans;

    final days = _period == '7 Days' ? 7 : 30;
    final cutoff = DateTime.now().subtract(Duration(days: days));

    return scans.where((scan) => !scan.date.isBefore(cutoff)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ScanStore.instance,
      builder: (context, _) {
        final scans = _periodScans(ScanStore.instance.scans);
        final counts = <String, int>{};

        for (final scan in scans) {
          counts.update(
            scan.disease,
            (value) => value + 1,
            ifAbsent: () => 1,
          );
        }

        final maxCount = counts.values.fold<int>(
          0,
          (max, value) => value > max ? value : max,
        );

        return Scaffold(
          appBar: const CustomAppBar(title: 'Statistics'),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SizedBox(
                width: double.infinity,
                child: LeafCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('TOTAL SCANS', style: AppTextStyles.caption),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${scans.length}',
                            style: AppTextStyles.heading.copyWith(
                              fontSize: 40,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 6),
                              child: Text(
                                '${counts.length} disease classes',
                                style: AppTextStyles.caption,
                                textAlign: TextAlign.end,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ChoiceChipRow(
                options: _periods,
                selected: _period,
                onSelected: (period) => setState(() => _period = period),
              ),
              const SizedBox(height: 16),
              const Text('Scans per disease', style: AppTextStyles.section),
              const SizedBox(height: 16),
              if (scans.isEmpty)
                const EmptyState(
                  icon: Icons.bar_chart_rounded,
                  title: 'No statistics yet',
                  message: 'Save a scan to see statistics here.',
                )
              else
                for (final entry in counts.entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: StatBar(
                      label: entry.key,
                      count: entry.value,
                      maxCount: maxCount,
                      color: entry.key.toLowerCase() == 'healthy'
                          ? AppColors.accent
                          : AppColors.primary,
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}
