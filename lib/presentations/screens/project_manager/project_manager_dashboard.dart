//// filepath: c:\Users\patilat\Documents\Sadhana Tracker\SevaSpends\lib\presentations\screens\project_manager\project_manager_dashboard.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/project_model.dart';
import '../../../providers/auth_provider.dart';

class ProjectManagerDashboard extends StatefulWidget {
  const ProjectManagerDashboard({Key? key}) : super(key: key);

  @override
  State<ProjectManagerDashboard> createState() =>
      _ProjectManagerDashboardState();
}

class _ProjectManagerDashboardState extends State<ProjectManagerDashboard>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<ProjectModel> _projects = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    final authProvider = context.read<AuthProvider>();
    try {
      final accessibleProjects = await authProvider.getAccessibleProjects();
      setState(() {
        _projects = accessibleProjects;
      });
    } catch (e) {
      // Handle error gracefully
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load projects: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Project Manager Dashboard'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Projects'),
            Tab(text: 'Approvals'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildProjectsTab(),
          _buildApprovalsTab(),
        ],
      ),
    );
  }

  Widget _buildProjectsTab() {
    if (_projects.isEmpty) {
      return const Center(child: Text('No projects found.'));
    }
    return ListView.builder(
      itemCount: _projects.length,
      itemBuilder: (context, index) {
        final project = _projects[index];
        return Card(
          child: ListTile(
            title: Text(project.name ?? 'Unnamed Project'),
            subtitle: Text('ID: ${project.id}'),
            trailing: const Icon(Icons.arrow_forward),
            onTap: () {
              // Navigate or show project details
            },
          ),
        );
      },
    );
  }

  Widget _buildApprovalsTab() {
    // Replace with actual approval or expense data
    return const Center(child: Text('Pending approvals or tasks here.'));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}