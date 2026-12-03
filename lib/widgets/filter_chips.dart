import 'package:flutter/material.dart';

import '../utils/restaurant_filter.dart';

/// Horizontal row of filter chips: All, Closest to me, Vegan, Lunch, Dinner.
class FilterChips extends StatelessWidget {
  final FoodFilter selected;
  final ValueChanged<FoodFilter> onSelected;

  const FilterChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: FoodFilter.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = FoodFilter.values[index];
          final isSelected = filter == selected;
          return ChoiceChip(
            label: Text(filter.label),
            selected: isSelected,
            onSelected: (_) => onSelected(filter),
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : Colors.black87,
            ),
          );
        },
      ),
    );
  }
}
