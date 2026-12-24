import 'package:bungkus_lagi/screens/beranda_screen.dart';
import 'package:bungkus_lagi/food/food_bloc.dart';
import 'package:bungkus_lagi/food/food_event.dart';
import 'package:bungkus_lagi/food/food_state.dart';
import 'package:bungkus_lagi/location/location_bloc.dart';
import 'package:bungkus_lagi/location/location_state.dart';
import 'package:bungkus_lagi/screens/bagikan_screen.dart';
import 'package:bungkus_lagi/screens/eksplorasi_screen.dart';
import 'package:bungkus_lagi/screens/profil_screen.dart';
import 'package:bungkus_lagi/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  void _openBagikan() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const BagikanScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<LocationBloc, LocationState>(
          listener: (context, locState) {
            if (locState.status == LocationStatus.loaded ||
                locState.status == LocationStatus.fallback) {
              context.read<FoodBloc>().add(
                UpdateDistances(
                  latitude: locState.location.latitude,
                  longitude: locState.location.longitude,
                ),
              );
            }
          },
        ),
        BlocListener<FoodBloc, FoodState>(
          listenWhen: (prev, curr) =>
              prev.infoMessage != curr.infoMessage ||
              prev.errorMessage != curr.errorMessage,
          listener: (context, state) {
            final messenger = ScaffoldMessenger.of(context);
            if (state.infoMessage != null) {
              messenger.showSnackBar(
                SnackBar(
                  content: Text(state.infoMessage!),
                  backgroundColor: AppColors.primaryGreen,
                ),
              );
              context.read<FoodBloc>().add(const ClearFoodFeedback());
            } else if (state.errorMessage != null &&
                state.status != FoodStatus.error) {
              messenger.showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage!),
                  backgroundColor: AppColors.errorRed,
                ),
              );
              context.read<FoodBloc>().add(const ClearFoodFeedback());
            }
          },
        ),
      ],
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: [
            BerandaScreen(
              onSeeAllTap: () => setState(() => _currentIndex = 1),
            ),
            const EksplorasiScreen(),
            const ProfilScreen(),
          ],
        ),
        bottomNavigationBar: _BungkusBottomBar(
          currentIndex: _currentIndex,
          onSelectTab: (index) => setState(() => _currentIndex = index),
          onBagikanTap: _openBagikan,
        ),
      ),
    );
  }
}

class _BungkusBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onBagikanTap;

  const _BungkusBottomBar({
    required this.currentIndex,
    required this.onSelectTab,
    required this.onBagikanTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: const Border(
          top: BorderSide(color: AppColors.border, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              Expanded(
                child: _NavItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: 'Beranda',
                  isActive: currentIndex == 0,
                  onTap: () => onSelectTab(0),
                ),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.search_rounded,
                  activeIcon: Icons.search_rounded,
                  label: 'Eksplorasi',
                  isActive: currentIndex == 1,
                  onTap: () => onSelectTab(1),
                ),
              ),
              Expanded(
                child: _BagikanButton(onTap: onBagikanTap),
              ),
              Expanded(
                child: _NavItem(
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  label: 'Profil',
                  isActive: currentIndex == 2,
                  onTap: () => onSelectTab(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.primaryGreen : AppColors.textSecondary;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isActive ? activeIcon : icon, color: color, size: 24),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _BagikanButton extends StatelessWidget {
  final VoidCallback onTap;

  const _BagikanButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Transform.translate(
            offset: const Offset(0, -10),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.accentOrange,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentOrange.withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -7),
            child: const Text(
              'Bagikan',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
