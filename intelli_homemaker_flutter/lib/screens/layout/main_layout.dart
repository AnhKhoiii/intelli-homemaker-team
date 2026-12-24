import 'package:flutter/material.dart';
import '../../shared/theme/app_colors.dart';

// TODO: Import các trang chi tiết sau khi hoàn thiện
// import 'home_screen.dart';
// import 'tasks_screen.dart';
// import 'fridge_screen.dart';
// import 'plan_screen.dart';
// import 'settings_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, dynamic>> _tabs = [
    {
      'title': 'Home',
      'label': 'Home',
      'icon': Icons.home_outlined,
      'activeIcon': Icons.home,
    },
    {
      'title': 'Tasks',
      'label': 'Tasks',
      'icon': Icons.checklist_rtl_outlined,
      'activeIcon': Icons.checklist_rtl,
    },
    {
      'title': 'My Fridge',
      'label': 'Fridge',
      'icon': Icons.kitchen_outlined,
      'activeIcon': Icons.kitchen,
    },
    {
      'title': 'Meal Plan',
      'label': 'Plan',
      'icon': Icons.calendar_month_outlined,
      'activeIcon': Icons.calendar_month,
    },
    {
      'title': 'Overview & Family',
      'label': 'Settings',
      'icon': Icons.settings_outlined,
      'activeIcon': Icons.settings,
    },
  ];

  // Chỉ search cho tab Tasks và Fridge
  bool get _canSearch => _currentIndex == 1 || _currentIndex == 2;

  // Chuyển tab
  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
      _isSearching = false;
      _searchController.clear();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          Center(child: Text('Home Screen Component')),
          Center(child: Text('Tasks Screen Component')),
          Center(child: Text('Fridge Screen Component')),
          Center(child: Text('Meal Plan Screen Component')),
          Center(child: Text('Settings Screen Component')),
        ],
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _onTabTapped,
        destinations: _tabs.map((tab) {
          return NavigationDestination(
            icon: Icon(tab['icon']),
            selectedIcon: Icon(tab['activeIcon']),
            label: tab['label'],
          );
        }).toList(),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        _tabs[_currentIndex]['title'],
        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
      ),
      actions: [
        if (_canSearch)
          IconButton(
            icon: Icon(
              _isSearching ? Icons.close : Icons.search,
              color: AppColors.textPrimary,
            ),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) _searchController.clear();
              });
            },
          ),
        Padding(
          padding: const EdgeInsets.only(right: 16.0, left: 8.0),
          child: GestureDetector(
            onTap: () => _onTabTapped(4),
            child: const CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.primary,
              child: Text(
                'MC',
                style: TextStyle(
                  color: AppColors.onPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ),
      ],

      bottom: _isSearching && _canSearch
          ? PreferredSize(
              preferredSize: const Size.fromHeight(60),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: _currentIndex == 1
                        ? 'Search tasks...'
                        : 'Search your fridge...',
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
