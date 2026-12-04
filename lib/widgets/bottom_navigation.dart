import 'package:flutter/material.dart';

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;

  Widget _buildItem(int index, String label, String iconName) {
    final selected = selectedIndex == index;

    final imagePath = selected
        ? 'assets/images/${iconName}_selected.png'
        : 'assets/images/$iconName.png';

    return Expanded(
      child: InkWell(
        onTap: selected ? null : () => onTap(index),
        child: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            children: [
              Image.asset(
                imagePath,
                width: 22,
                height: 22,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFFF5F5F5),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 12),
              if (selected)
                Container(
                  width: 38,
                  height: 3,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE4B84C),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1C1C1C),
        border: Border(
          top: BorderSide(color: Color(0xFF3B3B3B)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildItem(0, 'Home', 'home'),
              _buildItem(1, 'Add', 'add'),
              _buildItem(2, 'History', 'history'),
              _buildItem(3, 'BMI', 'bmi'),
              _buildItem(4, 'Profile', 'profile'),
            ],
          ),
        ),
      ),
    );
  }
}
