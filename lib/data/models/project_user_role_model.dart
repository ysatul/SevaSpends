import 'package:cloud_firestore/cloud_firestore.dart';

class ProjectUserRoleModel {
  final String id;
  final String projectId;
  final String userId;
  final String roleId;
  final DateTime? assignedAt;

  ProjectUserRoleModel({
    required this.id,
    required this.projectId,
    required this.userId,
    required this.roleId,
    this.assignedAt,
  });

  factory ProjectUserRoleModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return ProjectUserRoleModel(
      id: doc.id,
      projectId: data['projectId'] ?? '',
      userId: data['userId'] ?? '',
      roleId: data['roleId'] ?? '',
      assignedAt: data['assignedAt'] != null 
          ? (data['assignedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'projectId': projectId,
      'userId': userId,
      'roleId': roleId,
      'assignedAt': assignedAt != null ? Timestamp.fromDate(assignedAt!) : FieldValue.serverTimestamp(),
    };
  }
}