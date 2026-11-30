import 'package:flutter/material.dart';

import '../../../../../core/theme/app_theme.dart';

class DashboardBottomNavigation extends StatelessWidget {
  const DashboardBottomNavigation({
    super.key,
    required this.onItemTap,
    this.selectedLabel = 'BERANDA',
  });

  final ValueChanged<String> onItemTap;
  final String selectedLabel;

  static const _items = [
    _NavigationItem(label: 'BERANDA', icon: Icons.sports_soccer_outlined),
    _NavigationItem(label: 'BOOKING', icon: Icons.calendar_month_outlined),
    _NavigationItem(label: 'SPARRING', icon: Icons.sports_kabaddi_outlined),
    _NavigationItem(label: 'STATUS TANTANGAN', icon: Icons.task_alt_outlined),
    _NavigationItem(label: 'TIM', icon: Icons.shield_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        height: 64,
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(
            top: BorderSide(color: AppColors.surfaceHigh, width: 1),
          ),
        ),
        child: Row(
          children: [
            for (var index = 0; index < _items.length; index++)
              Expanded(
                child: _NavigationButton(
                  item: _items[index],
                  isSelected: _items[index].label == selectedLabel,
                  onTap: () => onItemTap(_items[index].label),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavigationItem {
  const _NavigationItem({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

class _NavigationButton extends StatelessWidget {
  const _NavigationButton({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  final _NavigationItem item;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.primary : AppColors.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: isSelected,
      label: item.label,
      child: Tooltip(
        message: item.label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: SizedBox.expand(
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withValues(alpha: 0.14)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(item.icon, color: color, size: 25),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
