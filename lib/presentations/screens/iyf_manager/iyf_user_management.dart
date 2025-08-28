import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class IYFUserManagementPage extends StatefulWidget {
  const IYFUserManagementPage({Key? key}) : super(key: key);

  @override
  State<IYFUserManagementPage> createState() => _IYFUserManagementPageState();
}

class _IYFUserManagementPageState extends State<IYFUserManagementPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final List<String> roles = [
    'User',
    'IyfManager',
    'ProjectManager',
    'AccountManager',
  ];

  List<Map<String, dynamic>> projects = [];

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    try {
      final snapshot = await _firestore
          .collection('projects')
          .where('status', isEqualTo: 'active')
          .get();
      
      setState(() {
        // Use a Set to ensure unique project IDs
        final projectSet = <String>{};
        projects = snapshot.docs.where((doc) {
          // Only add if we haven't seen this ID before
          if (projectSet.contains(doc.id)) {
            return false;
          }
          projectSet.add(doc.id);
          return true;
        }).map((doc) {
          final data = doc.data();
          return {
            'id': doc.id,
            'name': data['name'] ?? 'Unknown Project',
          };
        }).toList();
        
        // Additional safety check - remove any remaining duplicates
        final uniqueProjects = <String, Map<String, dynamic>>{};
        for (var project in projects) {
          uniqueProjects[project['id']] = project;
        }
        projects = uniqueProjects.values.toList();
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading projects: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> updateUserRole(String userId, String role) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'isUser': role == 'User',
        'isIyfManager': role == 'IyfManager',
        'isProjectManager': role == 'ProjectManager',
        'isAccountManager': role == 'AccountManager',
        'isAdmin': false, // IYF Manager cannot assign admin role
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User role updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating role: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> assignUserToProject(String userId, String? projectId) async {
    try {
      if (projectId == null) {
        // Remove project assignment
        await _firestore.collection('users').doc(userId).update({
          'projectId': FieldValue.delete(),
        });
      } else {
        // Update user's projectId field
        await _firestore.collection('users').doc(userId).update({
          'projectId': projectId,
        });

        // Optionally, create a project_user_roles entry
        await _firestore.collection('project_user_roles').add({
          'projectId': projectId,
          'userId': userId,
          'roleId': 'user', // Default role in project
          'assignedAt': FieldValue.serverTimestamp(),
        });
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('User project assignment updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating project assignment: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String getCurrentRole(Map<String, dynamic> userData) {
    if (userData['isIyfManager'] == true) return 'IyfManager';
    if (userData['isProjectManager'] == true) return 'ProjectManager';
    if (userData['isAccountManager'] == true) return 'AccountManager';
    return 'User';
  }

  String getCurrentProject(Map<String, dynamic> userData) {
    final projectId = userData['projectId'] as String?;
    if (projectId == null) return 'No Project';
    
    final project = projects.firstWhere(
      (p) => p['id'] == projectId,
      orElse: () => {'name': 'Unknown Project'},
    );
    return project['name'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final users = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              final userData = user.data() as Map<String, dynamic>;
              final currentRole = getCurrentRole(userData);
              final currentProjectId = userData['projectId'] as String?;

              // Validate that currentProjectId exists in projects list or is null
              final validProjectId = currentProjectId != null && 
                  projects.any((p) => p['id'] == currentProjectId) 
                  ? currentProjectId 
                  : null;

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${userData['firstName'] ?? ''} ${userData['lastName'] ?? ''}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        userData['email'] ?? '',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Status: ${userData['status'] ?? 'Unknown'}',
                        style: TextStyle(
                          color: userData['status'] == 'active' ? Colors.green : Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      // Role Assignment
                      Row(
                        children: [
                          const Text('Role:', style: TextStyle(fontWeight: FontWeight.w500)),
                          const SizedBox(width: 8),
                          DropdownButton<String>(
                            value: currentRole,
                            items: roles.map((role) {
                              return DropdownMenuItem(
                                value: role,
                                child: Text(role),
                              );
                            }).toList(),
                            onChanged: (newRole) async {
                              if (newRole != null) {
                                await updateUserRole(user.id, newRole);
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      
                      // Project Assignment
                      Row(
                        children: [
                          const Text('Project:', style: TextStyle(fontWeight: FontWeight.w500)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButton<String?>(
                              value: validProjectId,
                              isExpanded: true,
                              items: [
                                const DropdownMenuItem<String?>(
                                  value: null,
                                  child: Text('No Project'),
                                ),
                                // Use toSet() to ensure unique values and then map
                                ...projects.map((project) {
                                  final projectId = project['id'] as String;
                                  final projectName = project['name'] as String;
                                  return DropdownMenuItem<String?>(
                                    value: projectId,
                                    child: Text(projectName),
                                  );
                                }).toSet().toList(), // Convert to Set then back to List to remove duplicates
                              ],
                              onChanged: (newProjectId) async {
                                await assignUserToProject(user.id, newProjectId);
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}