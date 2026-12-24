import 'package:bungkus_lagi/food/food_bloc.dart';
import 'package:bungkus_lagi/food/food_event.dart';
import 'package:bungkus_lagi/food/food_state.dart';
import 'package:bungkus_lagi/location/location_bloc.dart';
import 'package:bungkus_lagi/location/location_event.dart';
import 'package:bungkus_lagi/location/location_state.dart';
import 'package:bungkus_lagi/models/food.dart';
import 'package:bungkus_lagi/screens/food_detail_screen.dart';
import 'package:bungkus_lagi/screens/notifikasi_screen.dart';
import 'package:bungkus_lagi/theme/app_theme.dart';
import 'package:bungkus_lagi/widgets/category_chip_bar.dart';
import 'package:bungkus_lagi/widgets/empty_state_view.dart';
import 'package:bungkus_lagi/widgets/food_card.dart';
import 'package:bungkus_lagi/widgets/impact_banner_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BerandaScreen extends StatelessWidget {
  final VoidCallback? onSeeAllTap;

  const BerandaScreen({super.key, this.onSeeAllTap});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.primaryGreen,
        onRefresh: () async {
          context.read<FoodBloc>().add(const RefreshFoods());
          context.read<LocationBloc>().add(const FetchCurrentLocation());
        },
        child: BlocBuilder<FoodBloc, FoodState>(
          builder: (context, foodState) {
            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                    child: _HeaderSection(
                      unreadCount: foodState.unreadNotificationCount,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                    child: ImpactBannerCard(
                      savedPortions: foodState.totalSavedPortions,
                      wastePreventedKg: foodState.totalWastePreventedKg,
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
                    child: _SectionHeader(onSeeAllTap: onSeeAllTap),
                  ),
                ),
                SliverToBoxAdapter(
                  child: CategoryChipBar(
                    categories: Food.categories,
                    selectedCategory: foodState.selectedCategory,
                    onSelected: (category) {
                      context.read<FoodBloc>().add(
                        GetFoodsByCategory(category: category),
                      );
                    },
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
                if (foodState.status == FoodStatus.loading)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryGreen,
                        ),
                      ),
                    ),
                  )
                else if (foodState.foods.isEmpty)
                  SliverToBoxAdapter(
                    child: EmptyStateView(
                      icon: Icons.no_food_outlined,
                      title: 'Belum ada makanan di kategori ini',
                      subtitle:
                          'Coba pilih kategori lain atau bagikan makanan berlebih di sekitarmu.',
                      actionLabel: 'Tampilkan Semua',
                      onAction: () => context.read<FoodBloc>().add(
                        const GetFoodsByCategory(category: 'Semua'),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                    sliver: SliverList.separated(
                      itemCount: foodState.foods.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final food = foodState.foods[index];
                        return FoodCard(
                          food: food,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    FoodDetailScreen(foodId: food.id),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HeaderSection extends StatelessWidget {
  final int unreadCount;

  const _HeaderSection({required this.unreadCount});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Selamat pagi,',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Halo, Dira!',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 6),
              BlocBuilder<LocationBloc, LocationState>(
                builder: (context, locState) {
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      context.read<LocationBloc>().add(
                        const FetchCurrentLocation(),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: AppColors.primaryGreen,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              locState.location.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.primaryGreen,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 2),
                          if (locState.status == LocationStatus.loading)
                            const SizedBox(
                              width: 12,
                              height: 12,
                              child: CircularProgressIndicator(
                                strokeWidth: 1.8,
                                color: AppColors.primaryGreen,
                              ),
                            )
                          else
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: AppColors.primaryGreen,
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Material(
          color: AppColors.surface,
          shape: const CircleBorder(
            side: BorderSide(color: AppColors.border, width: 1),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotifikasiScreen()),
              );
            },
            child: SizedBox(
              width: 46,
              height: 46,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(
                    Icons.notifications_none_rounded,
                    color: AppColors.textPrimary,
                    size: 24,
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      top: 11,
                      right: 12,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.accentOrange,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final VoidCallback? onSeeAllTap;

  const _SectionHeader({this.onSeeAllTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TEMUKAN DI SEKITARMU',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.primaryGreen,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.7,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Makanan tersedia',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onSeeAllTap,
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Lihat semua',
                  style: TextStyle(
                    color: AppColors.primaryGreen,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: AppColors.primaryGreen,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
