import 'package:quest_ph_app/create_manage_screen.dart';
import 'package:quest_ph_app/feed_screen.dart';
import 'package:quest_ph_app/providers/user_provider.dart';
import 'package:quest_ph_app/screens/conversations_screen.dart';
import 'package:quest_ph_app/screens/profile_screen.dart';
import 'package:quest_ph_app/search_screen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const List<Widget> _widgetOptions = <Widget>[
    FeedScreen(),
    SearchScreen(),
    CreateManageScreen(),
    ConversationsScreen(),
    ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    Provider.of<UserProvider>(context, listen: false).setSelectedIndex(index);
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final selectedIndex = userProvider.selectedIndex;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Image.asset(
          'assets/images/app_logo.png', // Path to your logo
          height: 60, // Adjust height as needed
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              // Reset index before logging out
              Provider.of<UserProvider>(context, listen: false).setSelectedIndex(0);
              Provider.of<UserProvider>(context, listen: false).clearUserProfile();
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      body: _widgetOptions.elementAt(selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        items: <BottomNavigationBarItem>[
          const BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
          userProvider.userRole == UserRole.client
              ? const BottomNavigationBarItem(
                  icon: Icon(Icons.add_circle_outline),
                  label: 'Post Job',
                )
              : const BottomNavigationBarItem(
                  icon: Icon(Icons.work_history_outlined),
                  label: 'Applications',
                ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.mail_outline),
            label: 'Messages',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Profile',
          ),
        ],
        currentIndex: selectedIndex,
        onTap: _onItemTapped,
        // These properties are important for a 5-item navigation bar
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).primaryColor,
        unselectedItemColor: Colors.grey,
      ),
    );
  }
}