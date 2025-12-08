import 'package:flutter/material.dart';

class FilterTabs extends StatelessWidget {
  final String selectedFilter;
  final Function(String) onFilterChanged;
  final int activeCount;
  final int completedCount;
  final int cancelledCount;

  const FilterTabs({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
    this.activeCount = 0,
    this.completedCount = 0,
    this.cancelledCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? Colors.blue : Colors.blue;
    final backgroundColor = isDark ? Colors.grey[900] : Colors.grey[100];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          _buildFilterChip(
            context,
            label: 'Ativos',
            count: activeCount,
            value: 'active',
            isSelected: selectedFilter == 'active',
            onTap: () => onFilterChanged('active'),
            primaryColor: primaryColor,
            backgroundColor: backgroundColor,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            context,
            label: 'Concluídos',
            count: completedCount,
            value: 'completed',
            isSelected: selectedFilter == 'completed',
            onTap: () => onFilterChanged('completed'),
            primaryColor: primaryColor,
            backgroundColor: backgroundColor,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            context,
            label: 'Cancelados',
            count: cancelledCount,
            value: 'cancelled',
            isSelected: selectedFilter == 'cancelled',
            onTap: () => onFilterChanged('cancelled'),
            primaryColor: primaryColor,
            backgroundColor: backgroundColor,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context, {
    required String label,
    required int count,
    required String value,
    required bool isSelected,
    required VoidCallback onTap,
    required Color primaryColor,
    required Color? backgroundColor,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : backgroundColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? primaryColor : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : Colors.grey[700],
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withOpacity(0.3) : Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? Colors.white : Colors.grey[700],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
