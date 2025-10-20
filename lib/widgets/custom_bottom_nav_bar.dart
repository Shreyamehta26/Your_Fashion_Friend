import 'package:flutter/material.dart';

class CustomCurvedBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final Color selectedItemColor;
  final Color unselectedItemColor;
  final List<BottomNavigationBarItem> items;
  final Color backgroundColor;

  const CustomCurvedBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.selectedItemColor,
    required this.unselectedItemColor,
    required this.items,
    this.backgroundColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    // We wrap the standard BottomNavigationBar inside a ClipRRect
    // to achieve a simple curved top border effect.
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(30.0), // Curved corner
        topRight: Radius.circular(30.0), // Curved corner
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: currentIndex,
        onTap: onTap,
        selectedItemColor: selectedItemColor,
        unselectedItemColor: unselectedItemColor,
        backgroundColor: backgroundColor,
        items: items,
        elevation: 10,
      ),
    );
  }
}
