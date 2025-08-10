import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'task_list_screen.dart';
import 'charts_screen.dart';
import 'admin_dashboard_screen.dart';

class MainNavigation extends StatefulWidget {
  final String username;

  const MainNavigation({super.key, required this.username});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  List<Widget> _screens() => [
        HomeScreen(username: widget.username),
        TaskScreen(onBack: () => _onTabTapped(0), username: widget.username),
        const ChartsScreen(),
        if (widget.username.toLowerCase() == 'admin')
          const AdminDashboardScreen(),
      ];

  List<BottomNavigationBarItem> _items() => [
        const BottomNavigationBarItem(
          icon: Icon(Icons.home),
          label: 'Home',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.list),
          label: 'Tasks',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.bar_chart),
          label: 'Stats',
        ),
        if (widget.username.toLowerCase() == 'admin')
          const BottomNavigationBarItem(
            icon: Icon(Icons.admin_panel_settings),
            label: 'Dashboard',
          ),
      ];

  @override
  Widget build(BuildContext context) {
    print("👤 Logged in as: ${widget.username}");
    print("🧭 Should show admin tab: ${widget.username.toLowerCase() == 'admin'}");

    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        children: _screens(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF6C63FF),
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
        items: _items(),
      ),
    );
  }
}
