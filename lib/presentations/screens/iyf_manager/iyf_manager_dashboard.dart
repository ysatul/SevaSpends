//// filepath: c:\Users\patilat\Documents\Sadhana Tracker\SevaSpends\lib\presentations\screens\iyf_manager\iyf_manager_dashboard.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:seva_spends/presentations/screens/iyf_manager/create_project.dart';
import 'package:seva_spends/presentations/screens/iyf_manager/iyf_user_management.dart';
import '../../../providers/auth_provider.dart';

class IYFManagerDashboard extends StatefulWidget {
  const IYFManagerDashboard({Key? key}) : super(key: key);

  @override
  State<IYFManagerDashboard> createState() => _IYFManagerDashboardState();
}

class _IYFManagerDashboardState extends State<IYFManagerDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<Map<String, dynamic>> _projects = [];
  String? _selectedProjectId;
  bool _isLoading = true;

  // Controllers for forms
  final TextEditingController _projectNameController = TextEditingController();
  final TextEditingController _projectDescriptionController = TextEditingController();
  final TextEditingController _corpusAmountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final snapshot = await _firestore
          .collection('projects')
          .where('status', isEqualTo: 'active')
          .orderBy('createdAt', descending: true)
          .get();

      setState(() {
        _projects = snapshot.docs.map((doc) {
          final data = doc.data();
          return {
            'id': doc.id,
            'name': data['name'] ?? '',
            'description': data['description'] ?? '',
            'corpus': data['corpus'] ?? 0.0,
            'status': data['status'] ?? 'active',
            'createdAt': data['createdAt'],
            'projectManagerId': data['projectManagerId'],
          };
        }).toList();

        if (_selectedProjectId == null && _projects.isNotEmpty) {
          _selectedProjectId = _projects.first['id'];
        }
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading projects: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final profile = auth.userProfile;
    final userName = profile?['firstName'] ?? 'IYF Manager';

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.blue.shade600, Colors.blue.shade700],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: SafeArea(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome, $userName',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'IYF Manager Dashboard',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        // Quick Actions
                        _buildQuickActions(),
                        const SizedBox(height: 20),

                        // Statistics Cards
                        _buildStatisticsCards(),
                        const SizedBox(height: 20),

                        // Project Selector
                        _buildProjectSelector(),
                        const SizedBox(height: 20),

                        // Tabs
                        _buildTabBar(),
                        const SizedBox(height: 16),

                        // Tab Content
                        SizedBox(
                          height: 500,
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              _buildProjectsTab(),
                              _buildCorpusTab(),
                              _buildUsersTab(),
                              _buildAnalyticsTab(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildQuickActions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const CreateProjectPage()),
                    );
                    if (result == true) {
                      _loadProjects(); // Refresh projects
                    }
                  },
                  icon: const Icon(Icons.add, size: 20),
                  label: const Text('Create Project'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const IYFUserManagementPage()),
                  ),
                  icon: const Icon(Icons.people, size: 20),
                  label: const Text('Manage Users'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsCards() {
    final totalProjects = _projects.length;
    final totalCorpus = _projects.fold(0.0, (sum, project) => sum + (project['corpus'] as double));

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total Projects',
            totalProjects.toString(),
            Icons.folder,
            Colors.blue.shade600,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Total Corpus',
            'Rs. ${totalCorpus.toStringAsFixed(0)}',
            Icons.account_balance_wallet,
            Colors.green.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProjectSelector() {
    if (_projects.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.orange.shade200),
        ),
        child: const Row(
          children: [
            Icon(Icons.warning_rounded, color: Colors.orange),
            SizedBox(width: 12),
            Text('No projects found. Create your first project!'),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Select Project',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _selectedProjectId,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
            ),
            items: _projects.map((p) {
              return DropdownMenuItem<String>(
                value: p['id'] as String,
                child: Row(
                  children: [
                    Icon(
                      Icons.folder,
                      color: Colors.blue.shade600,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(p['name']),
                  ],
                ),
              );
            }).toList(),
            onChanged: (v) => setState(() => _selectedProjectId = v),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        labelColor: Colors.blue.shade700,
        unselectedLabelColor: Colors.grey[600],
        indicatorColor: Colors.blue.shade700,
        isScrollable: true,
        tabs: const [
          Tab(text: 'Projects'),
          Tab(text: 'Corpus'),
          Tab(text: 'Users'),
          Tab(text: 'Analytics'),
        ],
      ),
    );
  }

  Widget _buildProjectsTab() {
    if (_projects.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_open, size: 48, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text('No projects found'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CreateProjectPage()),
                );
                if (result == true) {
                  _loadProjects();
                }
              },
              child: const Text('Create First Project'),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: _projects.length,
        itemBuilder: (context, i) {
          final p = _projects[i];
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              leading: Icon(
                Icons.folder,
                color: Colors.blue.shade600,
              ),
              title: Text(p['name']),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p['description']),
                  Text(
                    'Corpus: Rs. ${(p['corpus'] as double).toStringAsFixed(2)}',
                    style: TextStyle(
                      color: Colors.green.shade600,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              trailing: PopupMenuButton(
                icon: const Icon(Icons.more_vert),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'view',
                    child: Row(
                      children: [
                        Icon(Icons.visibility),
                        SizedBox(width: 8),
                        Text('View Details'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit),
                        SizedBox(width: 8),
                        Text('Edit Project'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'corpus',
                    child: Row(
                      children: [
                        Icon(Icons.account_balance_wallet),
                        SizedBox(width: 8),
                        Text('Update Corpus'),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) {
                  switch (value) {
                    case 'view':
                      _showProjectDetails(p);
                      break;
                    case 'edit':
                      _showEditProjectDialog(p);
                      break;
                    case 'corpus':
                      _showUpdateCorpusDialog(p);
                      break;
                  }
                },
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCorpusTab() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          // Summary Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.account_balance_wallet, color: Colors.green.shade600),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Corpus Amount',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    Text(
                      'Rs. ${_projects.fold(0.0, (sum, item) => sum + (item['corpus'] as double)).toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Corpus List
          Expanded(
            child: ListView.builder(
              itemCount: _projects.length,
              itemBuilder: (context, index) {
                final project = _projects[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.green.shade100,
                    child: Icon(Icons.account_balance, color: Colors.green.shade600),
                  ),
                  title: Text(project['name']),
                  subtitle: Text('Project corpus allocation'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Rs. ${(project['corpus'] as double).toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _showUpdateCorpusDialog(project),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsersTab() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('users').limit(10).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final users = snapshot.data!.docs;

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recent Users',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const IYFUserManagementPage()),
                      ),
                      child: const Text('Manage All'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    final userData = user.data() as Map<String, dynamic>;
                    
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue.shade100,
                        child: Text(
                          (userData['firstName'] ?? 'U')[0].toUpperCase(),
                          style: TextStyle(
                            color: Colors.blue.shade700,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text('${userData['firstName'] ?? ''} ${userData['lastName'] ?? ''}'),
                      subtitle: Text(userData['email'] ?? ''),
                      trailing: Chip(
                        label: Text(userData['status'] ?? 'unknown'),
                        backgroundColor: userData['status'] == 'active' 
                            ? Colors.green.shade100 
                            : Colors.red.shade100,
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAnalyticsTab() {
    final activeProjects = _projects.where((p) => p['status'] == 'active').length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          // Summary cards
          Row(
            children: [
              Expanded(
                child: _buildAnalyticsCard(
                  'Total Projects',
                  _projects.length.toString(),
                  Icons.folder,
                  Colors.blue.shade600,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildAnalyticsCard(
                  'Active Projects',
                  activeProjects.toString(),
                  Icons.check_circle,
                  Colors.green.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildAnalyticsCard(
                  'Total Users',
                  'Loading...',
                  Icons.people,
                  Colors.orange.shade600,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildAnalyticsCard(
                  'Total Corpus',
                  'Rs. ${_projects.fold(0.0, (sum, p) => sum + (p['corpus'] as double)).toStringAsFixed(0)}',
                  Icons.account_balance_wallet,
                  Colors.purple.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Expanded(
            child: Center(
              child: Text(
                'Detailed analytics coming soon...',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showProjectDetails(Map<String, dynamic> project) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(project['name']),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Description: ${project['description']}'),
            Text('Corpus: Rs. ${(project['corpus'] as double).toStringAsFixed(2)}'),
            Text('Status: ${project['status']}'),
            Text('Project ID: ${project['id']}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showEditProjectDialog(Map<String, dynamic> project) {
    _projectNameController.text = project['name'];
    _projectDescriptionController.text = project['description'];
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Project'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _projectNameController,
              decoration: const InputDecoration(
                labelText: 'Project Name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _projectDescriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => _updateProject(project),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showUpdateCorpusDialog(Map<String, dynamic> project) {
    _corpusAmountController.text = (project['corpus'] as double).toString();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Update Corpus - ${project['name']}'),
        content: TextField(
          controller: _corpusAmountController,
          decoration: const InputDecoration(
            labelText: 'Corpus Amount',
            border: OutlineInputBorder(),
            prefixText: 'Rs. ',
          ),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => _updateCorpus(project),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Future<void> _updateProject(Map<String, dynamic> project) async {
    try {
      await _firestore.collection('projects').doc(project['id']).update({
        'name': _projectNameController.text.trim(),
        'description': _projectDescriptionController.text.trim(),
      });

      Navigator.pop(context);
      _loadProjects();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Project updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating project: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
    
    _projectNameController.clear();
    _projectDescriptionController.clear();
  }

  Future<void> _updateCorpus(Map<String, dynamic> project) async {
    try {
      final newCorpus = double.tryParse(_corpusAmountController.text.trim());
      if (newCorpus == null || newCorpus < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter a valid corpus amount'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      await _firestore.collection('projects').doc(project['id']).update({
        'corpus': newCorpus,
      });

      Navigator.pop(context);
      _loadProjects();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Corpus updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating corpus: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
    
    _corpusAmountController.clear();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _projectNameController.dispose();
    _projectDescriptionController.dispose();
    _corpusAmountController.dispose();
    super.dispose();
  }
}