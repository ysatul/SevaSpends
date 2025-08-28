import 'package:cloud_firestore/cloud_firestore.dart';

enum RoleType {
  headProjectManager, // IYF Manager
  projectManager,
  accountIncharge,
  user
}

class RoleModel {
  final String id;
  final String name;
  final RoleType type;
  final List<String> permissions;
  final DateTime? createdAt;

  RoleModel({
    required this.id,
    required this.name,
    required this.type,
    required this.permissions,
    this.createdAt,
  });

  factory RoleModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return RoleModel(
      id: doc.id,
      name: data['name'] ?? '',
      type: RoleType.values.firstWhere(
        (e) => e.toString() == 'RoleType.${data['type']}',
        orElse: () => RoleType.user,
      ),
      permissions: List<String>.from(data['permissions'] ?? []),
      createdAt: data['createdAt'] != null 
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type.toString().split('.').last,
      'permissions': permissions,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    };
  }
}