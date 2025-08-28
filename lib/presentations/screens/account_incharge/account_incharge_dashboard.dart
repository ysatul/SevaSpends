import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seva_spends/providers/auth_provider.dart';
import 'package:seva_spends/providers/expense_provider.dart';
import 'package:seva_spends/data/models/expense_model.dart';
import 'package:seva_spends/data/models/project_model.dart';

class AccountInchargeDashboard extends StatefulWidget {
  const AccountInchargeDashboard({super.key});

  @override
  State<AccountInchargeDashboard> createState() => _AccountInchargeDashboardState();
}

class _AccountInchargeDashboardState extends State<AccountInchargeDashboard> 
    with TickerProviderStateMixin {
  late TabController _tabController;
  ProjectModel? _assignedProject;
  int _selectedTimeRange = 0;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    print("Dashboard initialized"); // Debug log
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print("Post frame callback triggered"); // Debug log
      try {
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        print("AuthProvider obtained: ${authProvider.isAuthenticated}"); // Debug log
        
        final accessibleProjects = authProvider.getAccessibleProjects();
        print("Accessible projects: ${accessibleProjects.length}"); // Debug log
        
        // Account Incharge should only have one assigned project
        if (accessibleProjects.isNotEmpty) {
          setState(() {
            _assignedProject = accessibleProjects.first; // Take the first (and should be only) project
          });
          print("Assigned project: ${_assignedProject?.name}"); // Debug log
        }
      } catch (e) {
        print("Error in initState: $e"); // Debug log
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    print("Building dashboard"); // Debug log
    
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 600;
    
    return Consumer2<AuthProvider, ExpenseProvider>(
      builder: (context, authProvider, expenseProvider, child) {
        print("Consumer builder called"); // Debug log
        print("Auth state: ${authProvider.isAuthenticated}"); // Debug log
        print("User profile: ${authProvider.userProfile}"); // Debug log
        
        // Add safety check
        if (!authProvider.isAuthenticated) {
          print("User not authenticated, showing login prompt"); // Debug log
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, size: 48, color: Colors.red),
                  SizedBox(height: 16),
                  Text('Please log in to access this page'),
                  SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
                    child: Text('Go to Login'),
                  ),
                ],
              ),
            ),
          );
        }

        final userProfile = authProvider.userProfile;
        final userName = userProfile?['firstName'] ?? 'Account Incharge';
        
        print("User name: $userName"); // Debug log
        print("Assigned project: ${_assignedProject?.name}"); // Debug log
        
        return Scaffold(
          backgroundColor: Colors.grey[50],
          appBar: AppBar(
            title: Text('Account Incharge Dashboard'),
            backgroundColor: Colors.blue.shade600,
            foregroundColor: Colors.white,
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(isSmallScreen ? 12.0 : 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Debug info card
                  Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Debug Info:', style: TextStyle(fontWeight: FontWeight.bold)),
                          Text('User: $userName'),
                          Text('Project: ${_assignedProject?.name ?? "No Project"}'),
                          Text('Expenses: ${expenseProvider.expenses.length}'),
                          Text('Screen: ${isSmallScreen ? "Small" : "Large"}'),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  
                  // Welcome section
                  Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.blue.shade100,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.account_balance_wallet_rounded,
                              color: Colors.blue.shade700,
                              size: 28,
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Welcome back,',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  userName,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 16),
                  
                  // Project info (display only, no selection)
                  _buildProjectInfo(_assignedProject, isSmallScreen),
                  SizedBox(height: 16),
                  
                  // Summary cards
                  _buildSummaryCards(expenseProvider, isSmallScreen),
                  SizedBox(height: 16),
                  
                  // Tabs
                  _buildTabSection(authProvider, expenseProvider, isSmallScreen),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProjectInfo(ProjectModel? project, bool isSmallScreen) {
    print("Building project info for: ${project?.name}"); // Debug log
    
    if (project == null) {
      return Card(
        color: Colors.red.shade50,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.error_rounded, color: Colors.red),
              SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'No Project Assigned',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.red.shade700,
                      ),
                    ),
                    Text(
                      'Please contact your administrator to assign you to a project.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  project.isHeadProject ? Icons.business : Icons.folder,
                  color: Colors.blue.shade600,
                  size: 24,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Managing Project',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        project.name,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                        ),
                      ),
                      if (project.description.isNotEmpty)
                        Text(
                          project.description,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: project.status == 'active' ? Colors.green.shade100 : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    project.status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: project.status == 'active' ? Colors.green.shade700 : Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards(ExpenseProvider expenseProvider, bool isSmallScreen) {
    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            'Total',
            'Rs.${expenseProvider.totalExpenses.toStringAsFixed(0)}',
            Icons.arrow_upward_rounded,
            Colors.red.shade400,
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: _buildSummaryCard(
            'Pending',
            '12',
            Icons.pending_actions_rounded,
            Colors.orange.shade400,
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: _buildSummaryCard(
            'Approved',
            '45',
            Icons.check_circle_rounded,
            Colors.green.shade400,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                Spacer(),
              ],
            ),
            SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabSection(AuthProvider authProvider, ExpenseProvider expenseProvider, bool isSmallScreen) {
    return Container(
      height: 400,
      child: DefaultTabController(
        length: 5,
        child: Column(
          children: [
            TabBar(
              labelColor: Colors.blue.shade700,
              unselectedLabelColor: Colors.grey[600],
              indicatorColor: Colors.blue.shade700,
              isScrollable: true,
              tabs: [
                Tab(text: 'Overview'),
                Tab(text: 'Expenses'),
                Tab(text: 'Approvals'),
                Tab(text: 'Reports'),
                Tab(text: 'Reimburse'),
              ],
            ),
            SizedBox(height: 16),
            Expanded(
              child: TabBarView(
                children: [
                  _buildOverviewTab(expenseProvider),
                  _buildExpensesTab(expenseProvider),
                  _buildApprovalsTab(expenseProvider),
                  _buildReportsTab(),
                  _buildReimbursementsTab(expenseProvider),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewTab(ExpenseProvider expenseProvider) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent Activity',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 16),
            if (expenseProvider.expenses.isEmpty)
              Center(
                child: Column(
                  children: [
                    Icon(Icons.receipt_long, size: 48, color: Colors.grey),
                    SizedBox(height: 8),
                    Text('No expenses found'),
                  ],
                ),
              )
            else
              ...expenseProvider.expenses.take(3).map((expense) => 
                ListTile(
                  leading: Icon(Icons.receipt),
                  title: Text(expense.title),
                  subtitle: Text('Rs.${expense.amount.toStringAsFixed(0)}'),
                  trailing: Text(_formatDate(expense.date)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildExpensesTab(ExpenseProvider expenseProvider) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'All Expenses',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 16),
            Expanded(
              child: expenseProvider.expenses.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.receipt_long, size: 48, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('No expenses found'),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: expenseProvider.expenses.length,
                      itemBuilder: (context, index) {
                        final expense = expenseProvider.expenses[index];
                        return ListTile(
                          leading: Icon(Icons.receipt),
                          title: Text(expense.title),
                          subtitle: Text('${expense.category} • ${_formatDate(expense.date)}'),
                          trailing: Text('Rs.${expense.amount.toStringAsFixed(0)}'),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildApprovalsTab(ExpenseProvider expenseProvider) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle_outline, size: 48, color: Colors.green),
              SizedBox(height: 16),
              Text('No pending approvals'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildReportsTab() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              leading: Icon(Icons.bar_chart, color: Colors.blue),
              title: Text('Monthly Report'),
              subtitle: Text('Generate monthly expense report'),
              trailing: Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _generateReport('monthly'),
            ),
            ListTile(
              leading: Icon(Icons.pie_chart, color: Colors.green),
              title: Text('Category Report'),
              subtitle: Text('Breakdown by categories'),
              trailing: Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _generateReport('category'),
            ),
            ListTile(
              leading: Icon(Icons.file_download, color: Colors.orange),
              title: Text('Export Data'),
              subtitle: Text('Export to CSV/Excel'),
              trailing: Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => _exportData(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReimbursementsTab(ExpenseProvider expenseProvider) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reimbursement Requests',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 16),
            Expanded(
              child: expenseProvider.reimbursements.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.money_off, size: 48, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('No reimbursement requests'),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: expenseProvider.reimbursements.length,
                      itemBuilder: (context, index) {
                        final reimbursement = expenseProvider.reimbursements[index];
                        return ListTile(
                          leading: Icon(Icons.monetization_on, color: Colors.green),
                          title: Text(reimbursement.title),
                          subtitle: Text(_formatDate(reimbursement.date)),
                          trailing: Text('Rs.${reimbursement.amount.toStringAsFixed(0)}'),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _generateReport(String type) {
    print("Generating $type report"); // Debug log
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Generating $type report...')),
    );
  }

  void _exportData() {
    print("Exporting data"); // Debug log
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Exporting data...')),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}