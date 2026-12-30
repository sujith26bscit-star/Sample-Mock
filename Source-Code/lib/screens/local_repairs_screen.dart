import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../data/models/local_repair_shop.dart';
import '../state/mendora_controller.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/local_repair_shop_card.dart';
import 'submit_recommendation_screen.dart';

class LocalRepairsScreen extends StatefulWidget {
  const LocalRepairsScreen({super.key, required this.controller});

  final MendoraController controller;

  @override
  State<LocalRepairsScreen> createState() => _LocalRepairsScreenState();
}

enum _ShopSort { nearest, topRated }

class _LocalRepairsScreenState extends State<LocalRepairsScreen> {
  final _searchController = TextEditingController();
  String? _selectedCategoryId;
  bool _openOnly = false;
  _ShopSort _sortBy = _ShopSort.nearest;

  @override
  void initState() {
    super.initState();
    // Refresh from Cloud Firestore on entry without blocking initial paint.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.controller.loadLocalRepairs();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<LocalRepairShop> _filtered(List<LocalRepairShop> shops) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = shops.where((shop) {
      if (_openOnly && !shop.isOpenNow) return false;
      if (_selectedCategoryId != null &&
          !shop.categoryIds.contains(_selectedCategoryId)) {
        return false;
      }
      if (query.isEmpty) return true;
      return shop.name.toLowerCase().contains(query) ||
          shop.specialty.toLowerCase().contains(query) ||
          shop.neighborhood.toLowerCase().contains(query);
    }).toList();

    filtered.sort((a, b) {
      if (_sortBy == _ShopSort.nearest) {
        return a.distanceKm.compareTo(b.distanceKm);
      }
      return b.rating.compareTo(a.rating);
    });
    return filtered;
  }

  void _logShopVisit(LocalRepairShop shop) {
    final topicId = shop.categoryIds.isNotEmpty
        ? shop.categoryIds.first
        : widget.controller.topics.first.id;
    widget.controller.addCustomWork(
      title: 'Service visit: ${shop.name}',
      topicId: topicId,
      status: RepairStatus.saved,
      durationMinutes: 45,
      costSaved: 0,
      notes: '${shop.specialty} • ${shop.address} (${shop.phone})',
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Saved "${shop.name}" to your Work Log.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final shops = _filtered(controller.localRepairs);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Local Repair Shops'),
            actions: [
              IconButton(
                tooltip: 'Refresh from Firebase',
                onPressed: controller.isLoadingLocalRepairs
                    ? null
                    : controller.loadLocalRepairs,
                icon: controller.isLoadingLocalRepairs
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => SubmitRecommendationScreen(
                    controller: controller,
                    initialMode: RecommendationSubmitMode.shop,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.add_business_outlined),
            label: const Text('Recommend Shop'),
          ),
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.sm,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Firebase Firestore source indicator
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: colors.outline),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                controller.isLocalRepairsFromFirebase
                                    ? Icons.cloud_done_rounded
                                    : Icons.cloud_queue_rounded,
                                size: 18,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  controller.localRepairsStatusNote ??
                                      'Synced with Cloud Firestore.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.onPrimaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Search shop name, area, or specialty...',
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: colors.primary,
                            ),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {});
                                    },
                                    icon: const Icon(Icons.close_rounded),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              FilterChip(
                                label: const Text('Open Now'),
                                selected: _openOnly,
                                onSelected: (value) =>
                                    setState(() => _openOnly = value),
                              ),
                              const SizedBox(width: 8),
                              ChoiceChip(
                                label: const Text('Nearest'),
                                selected: _sortBy == _ShopSort.nearest,
                                onSelected: (_) =>
                                    setState(() => _sortBy = _ShopSort.nearest),
                              ),
                              const SizedBox(width: 8),
                              ChoiceChip(
                                label: const Text('Top Rated'),
                                selected: _sortBy == _ShopSort.topRated,
                                onSelected: (_) => setState(
                                  () => _sortBy = _ShopSort.topRated,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              ChoiceChip(
                                label: const Text('All Categories'),
                                selected: _selectedCategoryId == null,
                                onSelected: (_) =>
                                    setState(() => _selectedCategoryId = null),
                              ),
                              const SizedBox(width: 8),
                              for (final topic in controller.topics.take(5)) ...[
                                ChoiceChip(
                                  label: Text(topic.name),
                                  selected: _selectedCategoryId == topic.id,
                                  onSelected: (_) => setState(
                                    () => _selectedCategoryId = topic.id,
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (shops.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyStateView(
                      icon: Icons.location_off_outlined,
                      title: 'No shops match filters',
                      message:
                          'Try clearing the search query or selecting all categories.',
                      actionLabel: 'Reset Filters',
                      onAction: () {
                        _searchController.clear();
                        setState(() {
                          _selectedCategoryId = null;
                          _openOnly = false;
                        });
                      },
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.sm,
                      AppSpacing.md,
                      AppSpacing.lg,
                    ),
                    sliver: SliverList.separated(
                      itemCount: shops.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final shop = shops[index];
                        final labels = shop.categoryIds
                            .map((id) => controller.topicById(id).name)
                            .toList();
                        return LocalRepairShopCard(
                          shop: shop,
                          categoryLabels: labels,
                          onCall: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Call ${shop.name}: ${shop.phone}'),
                              ),
                            );
                          },
                          onDirections: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Directions ready: ${shop.address}, ${shop.neighborhood} (${shop.distanceKm} km)',
                                ),
                              ),
                            );
                          },
                          onLogVisit: () => _logShopVisit(shop),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
