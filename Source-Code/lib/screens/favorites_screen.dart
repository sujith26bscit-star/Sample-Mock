import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../state/mendora_controller.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/local_repair_shop_card.dart';
import '../widgets/recommendation_card.dart';
import 'guide_detail_screen.dart';
import 'local_repairs_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, required this.controller});

  final MendoraController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = Theme.of(context);
        final colors = theme.colorScheme;
        final guides = controller.favoriteGuides;
        final shops = controller.favoriteShops;

        return DefaultTabController(
          length: 2,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Saved Favorites'),
              bottom: TabBar(
                labelColor: colors.primary,
                unselectedLabelColor: colors.onSurfaceVariant,
                indicatorColor: colors.primary,
                indicatorWeight: 3,
                tabs: [
                  Tab(text: 'Guides (${guides.length})'),
                  Tab(text: 'Local Shops (${shops.length})'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                // Tab 1: Favorite DIY repair guides
                guides.isEmpty
                    ? EmptyStateView(
                        icon: Icons.favorite_border_rounded,
                        title: 'No favorite guides yet',
                        message:
                            'Tap the heart icon on any repair recommendation to keep it handy here.',
                        actionLabel: 'Browse Guides',
                        onAction: () => Navigator.of(context).pop(),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        itemCount: guides.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final rec = guides[index];
                          final topic = controller.topicById(rec.topicId);
                          return RecommendationCard(
                            recommendation: rec,
                            topic: topic,
                            status: controller.statusForRecommendation(rec.id),
                            isFavorite: true,
                            averageRating:
                                controller.guideAverageRating(rec.id),
                            ratingCount: controller.guideRatingCount(rec.id),
                            stepProgress: controller.stepProgressFor(rec),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => GuideDetailScreen(
                                    controller: controller,
                                    recommendation: rec,
                                  ),
                                ),
                              );
                            },
                            onToggleSave: () =>
                                controller.toggleSaveRecommendation(rec),
                          );
                        },
                      ),
                // Tab 2: Favorite local repair shops
                shops.isEmpty
                    ? EmptyStateView(
                        icon: Icons.storefront_outlined,
                        title: 'No saved shops yet',
                        message:
                            'Bookmark trusted local repair shops to reach them quickly when you need service.',
                        actionLabel: 'Explore Local Shops',
                        onAction: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  LocalRepairsScreen(controller: controller),
                            ),
                          );
                        },
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        itemCount: shops.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final shop = shops[index];
                          final labels = shop.categoryIds
                              .map((id) => controller.topicById(id).name)
                              .toList();
                          final ratingSummary =
                              controller.shopRatingSummary(shop);
                          return LocalRepairShopCard(
                            shop: shop,
                            categoryLabels: labels,
                            isFavorite: true,
                            displayRating: ratingSummary.rating,
                            displayReviewCount: ratingSummary.reviewCount,
                            onToggleFavorite: () =>
                                controller.toggleFavoriteShop(shop.id),
                            onCall: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Call ${shop.name}: ${shop.phone}',
                                  ),
                                ),
                              );
                            },
                            onDirections: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Directions ready: ${shop.address}, ${shop.neighborhood}',
                                  ),
                                ),
                              );
                            },
                            onLogVisit: () {
                              controller.addCustomWork(
                                title: 'Service visit: ${shop.name}',
                                topicId: shop.categoryIds.isNotEmpty
                                    ? shop.categoryIds.first
                                    : controller.topics.first.id,
                                status: RepairStatus.saved,
                                durationMinutes: 45,
                                costSaved: 0,
                                notes: '${shop.specialty} • ${shop.phone}',
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Saved "${shop.name}" to your Work Log.',
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
              ],
            ),
          ),
        );
      },
    );
  }
}
