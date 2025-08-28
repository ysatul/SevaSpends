import 'package:cloud_firestore/cloud_firestore.dart';

class ProjectModel {
  final String id;
  final String name;
  final String description;
  final double corpus; // Project budget/corpus amount
  final double threshold; // Low corpus alert threshold
  final bool isHeadProject; // true for IYF, false for sub-projects
  final String? parentId; // null for IYF, reference to parent project for others
  final String status; // active, inactive
  final String? createdBy; // User ID who created the project
  final DateTime? createdAt;

  ProjectModel({
    required this.id,
    required this.name,
    required this.description,
    required this.corpus,
    required this.threshold,
    this.isHeadProject = false,
    this.parentId,
    this.status = 'active',
    this.createdBy,
    this.createdAt,
  });

  factory ProjectModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return ProjectModel(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      corpus: (data['corpus'] ?? 0.0).toDouble(),
      threshold: (data['threshold'] ?? 0.0).toDouble(),
      isHeadProject: data['isHeadProject'] ?? false,
      parentId: data['parentId'],
      status: data['status'] ?? 'active',
      createdBy: data['createdBy'],
      createdAt: data['createdAt'] != null 
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'corpus': corpus,
      'threshold': threshold,
      'isHeadProject': isHeadProject,
      'parentId': parentId,
      'status': status,
      'createdBy': createdBy,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : FieldValue.serverTimestamp(),
    };
  }
  
  ProjectModel copyWith({
    String? id,
    String? name,
    String? description,
    double? corpus,
    double? threshold,
    bool? isHeadProject,
    String? parentId,
    String? status,
    String? createdBy,
    DateTime? createdAt,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      corpus: corpus ?? this.corpus,
      threshold: threshold ?? this.threshold,
      isHeadProject: isHeadProject ?? this.isHeadProject,
      parentId: parentId ?? this.parentId,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // Helper methods for corpus management
  bool get isLowCorpus => corpus <= threshold;
  
  double get remainingCorpus => corpus;
  
  bool canAfford(double amount) => corpus >= amount;
}