import 'package:material_ui/material_ui.dart';

import '../data/scan_store.dart';
import '../models/scan_model.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../widgets/choice_chip_row.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/empty_state.dart';
import '../widgets/scan_card.dart';
import 'detail_screen.dart';
import 'scan_screen.dart';

enum SortOption {
  newest('Newest first'),
  oldest('Oldest first'),
  confidence('Highest confidence');

  final String label;

  const SortOption(this.label);
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  String _crop = 'All';
  SortOption _sort = SortOption.newest;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Makes searches work with spaces, underscores and hyphens.
  String _normalise(String value) {
    return value
        .toLowerCase()
        .replaceAll('_', ' ')
        .replaceAll('-', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  // Search by crop or disease, then apply crop filtering and sorting.
  List<Scan> _visible(List<Scan> all) {
    final query = _normalise(_searchController.text);
    final selectedCrop = _normalise(_crop);

    final list = all.where((scan) {
      final crop = _normalise(scan.crop);
      final disease = _normalise(scan.disease);

      final cropOk = selectedCrop == 'all' || crop == selectedCrop;

      final queryOk =
          query.isEmpty || crop.contains(query) || disease.contains(query);

      return cropOk && queryOk;
    }).toList();

    switch (_sort) {
      case SortOption.newest:
        list.sort((a, b) => b.date.compareTo(a.date));

      case SortOption.oldest:
        list.sort((a, b) => a.date.compareTo(b.date));

      case SortOption.confidence:
        list.sort(
          (a, b) => b.confidence.compareTo(a.confidence),
        );
    }

    return list;
  }

  void _openScan() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ScanScreen(),
      ),
    );
  }

  void _openDetail(Scan scan) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetailScreen(scanId: scan.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(title: 'LeafDoc'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openScan,
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.text,
        elevation: 2,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Scan',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: ListenableBuilder(
        listenable: ScanStore.instance,
        builder: (context, _) {
          final all = ScanStore.instance.scans;

          if (all.isEmpty) {
            return Center(
              child: SingleChildScrollView(
                child: EmptyState(
                  title: 'No scans yet',
                  message: 'Start scanning a leaf to see your results here.',
                  actionLabel: '+ Scan Leaf',
                  onAction: _openScan,
                ),
              ),
            );
          }

          final cropOptions = <String>{
            'All',
            ...all.map((scan) => scan.crop),
          }.toList()
            ..sort((a, b) {
              if (a == 'All') return -1;
              if (b == 'All') return 1;
              return a.compareTo(b);
            });

          if (!cropOptions.contains(_crop)) {
            _crop = 'All';
          }

          final scans = _visible(all);

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            children: [
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                style: AppTextStyles.body,
                decoration: InputDecoration(
                  hintText: 'Search crop or disease',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        ),
                ),
              ),
              const SizedBox(height: 8),
              ChoiceChipRow(
                options: cropOptions,
                selected: _crop,
                onSelected: (crop) {
                  setState(() {
                    _crop = crop;
                  });
                },
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: PopupMenuButton<SortOption>(
                  tooltip: 'Sort',
                  onSelected: (sort) {
                    setState(() {
                      _sort = sort;
                    });
                  },
                  itemBuilder: (_) => [
                    for (final sort in SortOption.values)
                      PopupMenuItem(
                        value: sort,
                        child: Text(sort.label),
                      ),
                  ],
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: 48,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Sort: ${_sort.label}',
                          style: AppTextStyles.section,
                        ),
                        const Icon(
                          Icons.arrow_drop_down_rounded,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (scans.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 32),
                  child: EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No matching scans',
                    message: 'Try a different crop or search word.',
                  ),
                )
              else
                for (final scan in scans)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: ScanCard(
                      scan: scan,
                      onTap: () => _openDetail(scan),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}
