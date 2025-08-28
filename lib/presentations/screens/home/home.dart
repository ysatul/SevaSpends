import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seva_spends/providers/auth_provider.dart';
import 'package:seva_spends/providers/expense_provider.dart';
import 'dart:ui';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  int _selectedPeriod = 0; // 0: Today, 1: This Week, 2: This Month
  
  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
    
    // Load expenses when home page loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final expenseProvider = Provider.of<ExpenseProvider>(context, listen: false);
      if (authProvider.user != null) {
        expenseProvider.loadExpenses(authProvider.user!.uid);
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final smallScreen = screenSize.width < 360;
    
    return Consumer2<AuthProvider, ExpenseProvider>(
      builder: (context, authProvider, expenseProvider, child) {
        final userProfile = authProvider.userProfile;
        final userName = userProfile != null
            ? '${userProfile['firstName'] ?? ''} ${userProfile['lastName'] ?? ''}'.trim()
            : 'User';

        return Scaffold(
          backgroundColor: const Color(0xFFF5F7FA),
          body: FadeTransition(
            opacity: _fadeAnimation,
            child: RefreshIndicator(
              onRefresh: () async {
                if (authProvider.user != null) {
                  await expenseProvider.loadExpenses(authProvider.user!.uid);
                }
              },
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // Content
                  SliverPadding(
                    padding: EdgeInsets.symmetric(
                      horizontal: smallScreen ? 12 : 16,
                      vertical: 20,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Summary card
                          _buildSummaryCard(expenseProvider, smallScreen),
                          const SizedBox(height: 24),
                          
                          // Period Selector - more compact design
                          _buildPeriodSelector(smallScreen),
                          const SizedBox(height: 24),
                          
                          // Expense Categories
                          _buildCategorySection(expenseProvider, smallScreen),
                          const SizedBox(height: 24),
                          
                          // Quick Actions - adaptive grid
                          _buildQuickActionsGrid(context, smallScreen),
                          const SizedBox(height: 24),
                          
                          // Recent Transactions
                          _buildRecentTransactions(expenseProvider, smallScreen),
                          // Extra space at bottom
                          SizedBox(height: smallScreen ? 80 : 100),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          floatingActionButton: _buildFAB(context),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        );
      },
    );
  }

  Widget _buildSummaryCard(ExpenseProvider expenseProvider, bool smallScreen) {
    return Container(
      padding: EdgeInsets.all(smallScreen ? 16 : 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3498DB), Color(0xFF2980B9)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3498DB).withOpacity(0.3),
            offset: const Offset(0, 5),
            blurRadius: 15,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total Balance',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Rs.${expenseProvider.totalExpenses.toStringAsFixed(2)}',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: smallScreen ? 24 : 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.arrow_upward,
                      color: Colors.white,
                      size: smallScreen ? 12 : 14,
                    ),
                    const SizedBox(width: 2),
                    Text(
                      '12.5%',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: smallScreen ? 10 : 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSummaryItem(
                icon: Icons.arrow_downward_rounded,
                iconColor: Colors.green,
                label: 'Income',
                value: 'Rs.2,450.00',
                smallScreen: smallScreen,
              ),
              Container(
                height: smallScreen ? 25 : 30,
                width: 1,
                color: Colors.white.withOpacity(0.2),
              ),
              _buildSummaryItem(
                icon: Icons.arrow_upward_rounded,
                iconColor: Colors.redAccent,
                label: 'Expenses',
                value: 'Rs.1,240.00',
                smallScreen: smallScreen,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    required bool smallScreen,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: iconColor,
            size: smallScreen ? 14 : 16,
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Colors.white60,
                fontSize: smallScreen ? 10 : 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                color: Colors.white,
                fontSize: smallScreen ? 12 : 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPeriodSelector(bool smallScreen) {
    return Container(
      height: smallScreen ? 36 : 40,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildPeriodTab('Today', 0, smallScreen),
          _buildPeriodTab('Week', 1, smallScreen),
          _buildPeriodTab('Month', 2, smallScreen),
        ],
      ),
    );
  }

  Widget _buildPeriodTab(String text, int index, bool smallScreen) {
    final isSelected = _selectedPeriod == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedPeriod = index;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: EdgeInsets.all(smallScreen ? 3 : 4),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF3498DB) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF95A5A6),
                fontWeight: FontWeight.w600,
                fontSize: smallScreen ? 12 : 13,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySection(ExpenseProvider expenseProvider, bool smallScreen) {
    return Container(
      padding: EdgeInsets.all(smallScreen ? 16 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Spending by Category',
                style: TextStyle(
                  fontSize: smallScreen ? 15 : 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2C3E50),
                ),
              ),
              IconButton(
                onPressed: () {
                  // Navigate to detailed analytics
                },
                icon: Icon(
                  Icons.insights_rounded,
                  color: const Color(0xFF95A5A6),
                  size: smallScreen ? 20 : 22,
                ),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Category bars - modern style
          _buildCategoryBar('Food & Dining', 450.00, 0.6, const Color(0xFFF39C12), smallScreen),
          _buildCategoryBar('Transportation', 230.00, 0.35, const Color(0xFF3498DB), smallScreen),
          _buildCategoryBar('Shopping', 120.00, 0.2, const Color(0xFF9B59B6), smallScreen),
          _buildCategoryBar('Others', 80.00, 0.15, const Color(0xFF2ECC71), smallScreen),
        ],
      ),
    );
  }

  Widget _buildCategoryBar(String category, double amount, double progress, Color color, bool smallScreen) {
    return Padding(
      padding: EdgeInsets.only(bottom: smallScreen ? 12 : 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: smallScreen ? 10 : 12,
                    height: smallScreen ? 10 : 12,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  SizedBox(width: smallScreen ? 6 : 8),
                  Text(
                    category,
                    style: TextStyle(
                      fontSize: smallScreen ? 12 : 13,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF2C3E50),
                    ),
                  ),
                ],
              ),
              Text(
                'Rs.${amount.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: smallScreen ? 12 : 13,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2C3E50),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Stack(
            children: [
              // Background
              Container(
                height: smallScreen ? 6 : 7,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFECF0F1),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              // Progress
              AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
                height: smallScreen ? 6 : 7,
                width: MediaQuery.of(context).size.width * progress * 0.7,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                  boxShadow: [
                    BoxShadow(
                      color: color.withOpacity(0.4),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsGrid(BuildContext context, bool smallScreen) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: TextStyle(
            fontSize: smallScreen ? 15 : 16,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF2C3E50),
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            // Consider making the tiles larger since we only have 3 now
            final itemWidth = (constraints.maxWidth - 10) / 2;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _buildActionTile(
                  context: context,
                  icon: Icons.add_rounded,
                  title: 'Add Expense',
                  subtitle: 'Record new transaction',
                  color: const Color(0xFF3498DB),
                  width: itemWidth,
                  route: '/add-expense',
                  smallScreen: smallScreen,
                ),
                _buildActionTile(
                  context: context,
                  icon: Icons.receipt_rounded,
                  title: 'View All',
                  subtitle: 'See all transactions',
                  color: const Color(0xFF2ECC71),
                  width: itemWidth,
                  route: '/view-expenses',
                  smallScreen: smallScreen,
                ),
                _buildActionTile(
                  context: context,
                  icon: Icons.bar_chart_rounded,
                  title: 'Reports',
                  subtitle: 'View analytics',
                  color: const Color(0xFF9B59B6),
                  width: itemWidth,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Coming soon: Detailed reports')),
                    );
                  },
                  smallScreen: smallScreen,
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required double width,
    String? route,
    VoidCallback? onTap,
    required bool smallScreen,
  }) {
    return Container(
      width: width,
      padding: EdgeInsets.all(smallScreen ? 12 : 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap ?? (route != null ? () => Navigator.of(context).pushNamed(route) : null),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: smallScreen ? 18 : 20,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: smallScreen ? 13 : 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2C3E50),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: smallScreen ? 10 : 11,
                    color: const Color(0xFF95A5A6),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecentTransactions(ExpenseProvider expenseProvider, bool smallScreen) {
    final recentExpenses = expenseProvider.expenses.take(3).toList();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Transactions',
              style: TextStyle(
                fontSize: smallScreen ? 15 : 16,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF2C3E50),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pushNamed('/view-expenses'),
              child: Text(
                'See All',
                style: TextStyle(
                  color: const Color(0xFF3498DB),
                  fontWeight: FontWeight.w600,
                  fontSize: smallScreen ? 12 : 13,
                ),
              ),
              style: TextButton.styleFrom(
                minimumSize: Size.zero,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (recentExpenses.isEmpty)
          Container(
            padding: EdgeInsets.symmetric(
              vertical: smallScreen ? 30 : 40,
              horizontal: smallScreen ? 20 : 30,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Icon(
                  Icons.receipt_long_rounded,
                  size: smallScreen ? 40 : 48,
                  color: const Color(0xFFBDC3C7),
                ),
                const SizedBox(height: 12),
                Text(
                  'No transactions yet',
                  style: TextStyle(
                    color: const Color(0xFF7F8C8D),
                    fontSize: smallScreen ? 14 : 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Add your first expense to get started',
                  style: TextStyle(
                    color: const Color(0xFFBDC3C7),
                    fontSize: smallScreen ? 12 : 13,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: recentExpenses.asMap().entries.map((entry) {
                final index = entry.key;
                final expense = entry.value;
                final isLast = index == recentExpenses.length - 1;
                
                return Column(
                  children: [
                    _buildTransactionTile(expense, smallScreen),
                    if (!isLast)
                      Divider(
                        height: 1,
                        thickness: 1,
                        indent: 16,
                        endIndent: 16,
                        color: const Color(0xFFF5F7FA),
                      ),
                  ],
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  Widget _buildTransactionTile(dynamic expense, bool smallScreen) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: smallScreen ? 12 : 16,
        vertical: smallScreen ? 10 : 12,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getCategoryColor(expense.category).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getCategoryIcon(expense.category),
              color: _getCategoryColor(expense.category),
              size: smallScreen ? 18 : 20,
            ),
          ),
          SizedBox(width: smallScreen ? 8 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: smallScreen ? 13 : 14,
                    color: const Color(0xFF2C3E50),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${expense.category} • ${_formatDate(expense.date)}',
                  style: TextStyle(
                    color: const Color(0xFF95A5A6),
                    fontSize: smallScreen ? 11 : 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            'Rs.${expense.amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: smallScreen ? 14 : 15,
              color: expense.type == 'income' ? const Color(0xFF2ECC71) : const Color(0xFF2C3E50),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAB(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: FloatingActionButton(
        onPressed: () => Navigator.of(context).pushNamed('/add-expense'),
        backgroundColor: const Color(0xFF3498DB),
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 26),
      ),
    );
  }

  void _showLogoutSheet(AuthProvider authProvider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const Text(
                'Sign Out',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Are you sure you want to sign out?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF7F8C8D),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFECF0F1),
                        foregroundColor: const Color(0xFF2C3E50),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.of(context).pop();
                        await authProvider.signOut();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE74C3C),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Sign Out',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'Grocery':
        return const Color(0xFFF39C12);
      case 'Vegetables':
        return const Color(0xFF3498DB);
      case 'Dairy':
        return const Color(0xFF9B59B6);
      case 'Bills':
        return const Color(0xFFE74C3C);
      case 'Yatra':
        return const Color(0xFF1ABC9C);
      default:
        return const Color(0xFF7F8C8D);
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'Grocery':
        return Icons.local_grocery_store_rounded;
      case 'Vegetables':
        return Icons.local_florist_rounded;
      case 'Dairy':
        return Icons.store;
      case 'Bills':
        return Icons.receipt_rounded;
      case 'Yatra':
        return Icons.temple_hindu_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;
    
    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Yesterday';
    } else if (difference < 7) {
      return '${difference}d ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}