import 'package:flutter/material.dart';
import 'earnings_screen.dart';
import 'home_screen.dart';
import 'training_screen.dart';
import 'agent_tasks_screen.dart';
import 'campaign_list_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      const HomeScreen(),
      const CampaignListScreen(),
      const AgentTasksScreen(), // Visits
      const TrainingScreen(),
      const EarningsScreen(),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: pages[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5)),
          ],
        ),
        child: BottomNavigationBar(
          items: _buildNavItems(),
          currentIndex: _selectedIndex,
          selectedItemColor: const Color(0xFFF97316),
          unselectedItemColor: Colors.black38,
          backgroundColor: Colors.white,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          selectedLabelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          unselectedLabelStyle: const TextStyle(fontSize: 11),
        ),
      ),
    );
  }

  List<BottomNavigationBarItem> _buildNavItems() {
    return const [
      BottomNavigationBarItem(icon: Icon(Icons.home_outlined, size: 22), activeIcon: Icon(Icons.home_filled, size: 22), label: 'Home'),
      BottomNavigationBarItem(icon: Icon(Icons.campaign_outlined, size: 22), activeIcon: Icon(Icons.campaign, size: 22), label: 'Campaign'),
      BottomNavigationBarItem(icon: Icon(Icons.assignment_outlined, size: 22), activeIcon: Icon(Icons.assignment, size: 22), label: 'Visits'),
      BottomNavigationBarItem(icon: Icon(Icons.school_outlined, size: 22), activeIcon: Icon(Icons.school, size: 22), label: 'Training'),
      BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_outlined, size: 22), activeIcon: Icon(Icons.account_balance_wallet, size: 22), label: 'Earning'),
    ];
  }
}
