import 'package:flutter/material.dart';

class MealTypeSelector extends StatelessWidget {
  final String selectedMealType;
  final Function(String) onMealTypeChanged;

  const MealTypeSelector({
    super.key,
    required this.selectedMealType,
    required this.onMealTypeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final mealTypes = [
      {'key': 'breakfast', 'label': 'Breakfast', 'icon': Icons.free_breakfast},
      {'key': 'lunch', 'label': 'Lunch', 'icon': Icons.lunch_dining},
      {'key': 'dinner', 'label': 'Dinner', 'icon': Icons.dinner_dining},
      {'key': 'snack', 'label': 'Snacks', 'icon': Icons.cookie},
    ];

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: mealTypes.length,
        itemBuilder: (context, index) {
          final mealType = mealTypes[index];
          final isSelected = selectedMealType == mealType['key'];

          return Container(
            margin: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () => onMealTypeChanged(mealType['key'] as String),
              child: Container(
                width: 80,
                decoration: BoxDecoration(
                  color: isSelected
                      ? Theme.of(context).primaryColor
                      : Colors.grey[200],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? Theme.of(context).primaryColor
                        : Colors.grey[300]!,
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      mealType['icon'] as IconData,
                      size: 32,
                      color: isSelected ? Colors.white : Colors.grey[600],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      mealType['label'] as String,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : Colors.grey[700],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
