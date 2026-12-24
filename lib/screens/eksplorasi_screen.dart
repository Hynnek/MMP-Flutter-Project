import 'package:bungkus_lagi/food/food_bloc.dart';
import 'package:bungkus_lagi/food/food_event.dart';
import 'package:bungkus_lagi/food/food_state.dart';
import 'package:bungkus_lagi/models/food.dart';
import 'package:bungkus_lagi/screens/ai_assistant_screen.dart';
import 'package:bungkus_lagi/screens/food_detail_screen.dart';
import 'package:bungkus_lagi/theme/app_theme.dart';
import 'package:bungkus_lagi/widgets/category_chip_bar.dart';
import 'package:bungkus_lagi/widgets/empty_state_view.dart';
import 'package:bungkus_lagi/widgets/food_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EksplorasiScreen extends StatefulWidget {
  const EksplorasiScreen({super.key});

  @override
  State<EksplorasiScreen> createState() => _EksplorasiScreenState();
}

class _EksplorasiScreenState extends State<EksplorasiScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: BlocBuilder<FoodBloc, FoodState>(
        builder: (context, state) {
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Eksplorasi',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Cari makanan surplus di sekitarmu atau tanya ide resep ke AI.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          context.read<FoodBloc>().add(
                            SearchFoods(query: value),
                          );
                        },
                        decoration: InputDecoration(
                          hintText: 'Cari nasi campur, roti, nama dapur...',
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.textSecondary,
                          ),
                          suffixIcon: state.searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () {
                                    _searchController.clear();
                                    context.read<FoodBloc>().add(
                                      const SearchFoods(query: ''),
                                    );
                                  },
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _AiPromoBanner(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const AiAssistantScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: CategoryChipBar(
                  categories: Food.categories,
                  selectedCategory: state.selectedCategory,
                  onSelected: (category) {
                    context.read<FoodBloc>().add(
                      GetFoodsByCategory(category: category),
                    );
                  },
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        FilterChip(
                          label: const Text('Hanya Gratis'),
                          selected: state.freeOnly,
                          selectedColor: AppColors.softGreenBg,
                          checkmarkColor: AppColors.primaryGreen,
                          labelStyle: TextStyle(
                            color: state.freeOnly
                                ? AppColors.primaryGreen
                                : AppColors.textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (selected) {
                            context.read<FoodBloc>().add(
                              FilterFreeOnly(freeOnly: selected),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Terdekat'),
                          selected: state.sortOption == FoodSortOption.nearest,
                          selectedColor: AppColors.softGreenBg,
                          onSelected: (_) => context.read<FoodBloc>().add(
                            const SortFoods(
                              sortOption: FoodSortOption.nearest,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Porsi Terbanyak'),
                          selected:
                              state.sortOption == FoodSortOption.mostPortions,
                          selectedColor: AppColors.softGreenBg,
                          onSelected: (_) => context.read<FoodBloc>().add(
                            const SortFoods(
                              sortOption: FoodSortOption.mostPortions,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Termurah'),
                          selected:
                              state.sortOption == FoodSortOption.lowestPrice,
                          selectedColor: AppColors.softGreenBg,
                          onSelected: (_) => context.read<FoodBloc>().add(
                            const SortFoods(
                              sortOption: FoodSortOption.lowestPrice,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (state.foods.isEmpty)
                SliverToBoxAdapter(
                  child: EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: 'Makanan tidak ditemukan',
                    subtitle:
                        'Coba ubah kata kunci pencarian atau reset filter yang aktif.',
                    actionLabel: 'Reset Filter',
                    onAction: () {
                      _searchController.clear();
                      final bloc = context.read<FoodBloc>();
                      bloc.add(const SearchFoods(query: ''));
                      bloc.add(const GetFoodsByCategory(category: 'Semua'));
                      bloc.add(const FilterFreeOnly(freeOnly: false));
                    },
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                  sliver: SliverList.separated(
                    itemCount: state.foods.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final food = state.foods[index];
                      return FoodCard(
                        food: food,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => FoodDetailScreen(foodId: food.id),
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
    );
  }
}

class _AiPromoBanner extends StatelessWidget {
  final VoidCallback onTap;

  const _AiPromoBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.softGreenBg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tanya Asisten Gemini AI',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.softGreenText,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Cek tips simpan & ide resep anti-waste',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.primaryGreen,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
