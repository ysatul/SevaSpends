import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:seva_spends/presentations/screens/account_incharge/account_incharge_dashboard.dart';
import 'package:seva_spends/presentations/screens/admin/admin_dashboard.dart';
import 'package:seva_spends/presentations/screens/expense/transactions.dart';
import 'package:seva_spends/presentations/screens/iyf_manager/iyf_manager_dashboard.dart';
import 'package:seva_spends/presentations/screens/project_manager/project_manager_dashboard.dart';
import 'package:seva_spends/presentations/screens/user/user_dashboard.dart';

import 'providers/auth_provider.dart';
import 'providers/expense_provider.dart';
import 'providers/theme_provider.dart';
import 'presentations/screens/user/login.dart';
import 'presentations/screens/user/signup.dart';
import 'presentations/screens/home/home.dart';
import 'presentations/screens/expense/add_expense.dart';
import 'presentations/screens/user/profile.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const SevaSpends());
}

class SevaSpends extends StatelessWidget {
  const SevaSpends({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ExpenseProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'SevaSpends - Expense Tracker',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            debugShowCheckedModeBanner: false,
            home: const AuthWrapper(),
            routes: {
              '/login': (context) => const LoginPage(),
              '/signup': (context) => const SignupPage(),
              '/register': (context) => const SignupPage(),
              '/home': (context) => const SevaSpends(),
              '/add-expense': (context) => const AddExpensePage(),
              '/view-expenses': (context) => const TransactionsPage(),
              '/profile': (context) => const ProfilePage(),
              '/iyf-manager-dashboard': (context) => const IYFManagerDashboard(),
              '/project-manager-dashboard': (context) => const ProjectManagerDashboard(),
              '/account-incharge-dashboard': (context) => const AccountInchargeDashboard(),
              '/user-dashboard/' : (context) => const UserDashboardPage(),
            },
          );
        },
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        print("AuthWrapper - isLoading: ${authProvider.isLoading}, isAuthenticated: ${authProvider.isAuthenticated}");
        
        if (authProvider.isLoading) {
          return const SplashScreen();
        }
        
        if (authProvider.isAuthenticated) {
          return const MainLayout();
        } else {
          return const LoginPage();
        }
      },
    );
  }
}

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;
  
  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final userProfile = authProvider.userProfile;
        final userRole = userProfile?['role'] ?? 'user';
        final userName = userProfile?['firstName'] ?? 'User';
        
        return Scaffold(
          backgroundColor: Colors.grey[50],
          body: Column(
            children: [
              // Header
              _buildHeader(context, userName),
              
              // Body
              Expanded(
                child: _getBodyContent(userRole),
              ),
            ],
          ),
          
          // Bottom Navigation Bar
          bottomNavigationBar: _buildBottomNavigationBar(userRole),
        );
      },
    );
  }
  
  Widget _buildHeader(BuildContext context, String userName) {
    return Container(
      padding: const EdgeInsets.only(top: 40, left: 16, right: 16, bottom: 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF3498DB), Color(0xFF2980B9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.white.withOpacity(0.2),
            child: Text(
              userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hare Krishna,',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
                Text(
                  userName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              // Temporary fix - navigate to profile instead
              Navigator.pushNamed(context, '/profile');
              // Or disable completely:
              // ScaffoldMessenger.of(context).showSnackBar(
              //   const SnackBar(content: Text('Settings coming soon!')),
              // );
            },
            icon: const Icon(Icons.settings, color: Colors.white),
          ),
        ],
      ),
    );
  }
  
  Widget _getBodyContent(String userRole) {
    try {
      switch (_selectedIndex) {
        case 0:
          return const HomePage();
        case 1:
          return _getDashboardForRole(userRole);
        // case 2:
        //   return const AddExpensePage();
        case 2:
          return const ProfilePage();
        default:
          return const HomePage();
      }
    } catch (e) {
      return Center(
        child: Text('Error loading content: $e'),
      );
    }
  }
  
  Widget _getDashboardForRole(String userRole) {
    try {
      switch (userRole) {
        case 'iyf_manager':
          return const IYFManagerDashboard();
        case 'project_manager':
          return const ProjectManagerDashboard();
        case 'account_incharge':
          return const AccountInchargeDashboard();
        case 'admin':
          return const AdminDashboardPage();
        default:
          return const AccountInchargeDashboard();
      }
    } catch (e) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text('Dashboard Error: $e'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
              child: const Text('Go to Login'),
            ),
          ],
        ),
      );
    }
  }
  
  Widget _buildBottomNavigationBar(String userRole) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.blue.shade600,
        unselectedItemColor: Colors.grey[600],
        selectedFontSize: 12,
        unselectedFontSize: 12,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.dashboard),
            label: _getDashboardLabel(userRole),
          ),
  
          // const BottomNavigationBarItem(
          //   icon: Icon(Icons.add_circle),
          //   label: 'Add Expense',
          // ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
  
  String _getDashboardLabel(String userRole) {
    switch (userRole) {
      case 'iyf_manager':
        return 'IYF Dashboard';
      case 'project_manager':
        return 'PM Dashboard';
      case 'account_incharge':
        return 'Account Dashboard';
      default:
        return 'Dashboard';
    }
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}