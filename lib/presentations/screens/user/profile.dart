//// filepath: c:\Users\patilat\Documents\Sadhana Tracker\SevaSpends\lib\presentations\screens\user\profile.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../data/models/project_model.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final profile = auth.userProfile;
    final projects = auth.getAccessibleProjects();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: profile == null
          ? const Center(child: Text('No user data. Please log in.'))
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    // Profile Card
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 32,
                              backgroundColor: Colors.blue.shade100,
                              child: Text(
                                (profile['firstName'] ?? 'U')[0].toUpperCase(),
                                style: TextStyle(
                                  fontSize: 32,
                                  color: Colors.blue.shade700,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 24),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${profile['firstName'] ?? ''} ${profile['lastName'] ?? ''}',
                                    style: const TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  _buildInfoRow(Icons.email, profile['email'] ?? 'N/A'),
                                  const SizedBox(height: 4),
                                  _buildInfoRow(Icons.phone, profile['whatsapp'] ?? 'N/A'),
                                  const SizedBox(height: 4),
                                  _buildInfoRow(Icons.badge, _getUserRole(profile)),
                                  const SizedBox(height: 4),
                                  _buildInfoRow(
                                    Icons.circle,
                                    profile['status'] ?? 'Unknown',
                                    color: _getStatusColor(profile['status']),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Detailed User Information Card
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.info_outline, color: Colors.blue.shade600),
                                const SizedBox(width: 8),
                                const Text(
                                  'Account Details',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildDetailRow('User ID', auth.user?.uid ?? 'N/A'),
                            _buildDetailRow('Project ID', profile['projectId'] ?? 'Not Assigned'),
                            _buildDetailRow('Created At', _formatDate(profile['createdAt'])),
                            const SizedBox(height: 16),
                            const Text(
                              'Roles & Permissions',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _buildRoleChip('User', profile['isUser'] ?? false),
                            _buildRoleChip('IYF Manager', profile['isIyfManager'] ?? false),
                            _buildRoleChip('Project Manager', profile['isProjectManager'] ?? false),
                            _buildRoleChip('Account Manager', profile['isAccountManager'] ?? false),
                            _buildRoleChip('Admin', profile['isAdmin'] ?? false),
                            const SizedBox(height: 16),
                            if (profile['managedProjects'] != null && (profile['managedProjects'] as List).isNotEmpty)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Managed Projects',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  ...((profile['managedProjects'] as List?) ?? []).map((projectId) =>
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 2),
                                      child: Text('• $projectId'),
                                    ),
                                  ),
                                ],
                              ),
                            if (profile['userProject'] != null && (profile['userProject'] as List).isNotEmpty)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 16),
                                  const Text(
                                    'User Projects',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  ...((profile['userProject'] as List?) ?? []).map((projectId) =>
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 2),
                                      child: Text('• $projectId'),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Projects Card
                    Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.folder, color: Colors.blue.shade600),
                                const SizedBox(width: 8),
                                const Text(
                                  'Projects Under You',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            projects.isEmpty
                                ? const Text('No projects assigned.')
                                : ListView.builder(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: projects.length,
                                    itemBuilder: (context, i) {
                                      final ProjectModel p = projects[i];
                                      return Container(
                                        margin: const EdgeInsets.only(bottom: 8),
                                        decoration: BoxDecoration(
                                          color: Colors.blue.shade50,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: ListTile(
                                          leading: Icon(
                                            p.isHeadProject ? Icons.business : Icons.folder,
                                            color: Colors.blue.shade400,
                                          ),
                                          title: Text(
                                            p.name,
                                            style: const TextStyle(fontWeight: FontWeight.w600),
                                          ),
                                          subtitle: Text(
                                            p.description.isNotEmpty ? p.description : 'No description',
                                            style: TextStyle(color: Colors.grey[700]),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),

                    // Sign Out Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await auth.signOut();
                          if (context.mounted) {
                            Navigator.pushReplacementNamed(context, '/login');
                          }
                        },
                        icon: const Icon(Icons.logout),
                        label: const Text('Sign Out'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade600,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text, {Color? color}) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color ?? Colors.grey),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: color ?? Colors.grey[700],
              fontWeight: color != null ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ),
          const Text(': '),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleChip(String roleName, bool isActive) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(
            isActive ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 16,
            color: isActive ? Colors.green : Colors.grey,
          ),
          const SizedBox(width: 8),
          Text(
            roleName,
            style: TextStyle(
              color: isActive ? Colors.green.shade700 : Colors.grey[600],
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  String _getUserRole(Map<String, dynamic> profile) {
    if (profile['isAdmin'] == true) return 'Admin';
    if (profile['isIyfManager'] == true) return 'IYF Manager';
    if (profile['isProjectManager'] == true) return 'Project Manager';
    if (profile['isAccountManager'] == true) return 'Account Manager';
    if (profile['isUser'] == true) return 'User';
    return 'No Role Assigned';
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'inactive':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(dynamic timestamp) {
    if (timestamp == null) return 'N/A';
    
    try {
      DateTime date;
      if (timestamp is int) {
        date = DateTime.fromMillisecondsSinceEpoch(timestamp);
      } else if (timestamp.toString().contains('Timestamp')) {
        // Handle Firestore Timestamp
        date = timestamp.toDate();
      } else {
        return timestamp.toString();
      }
      
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'Invalid Date';
    }
  }
}