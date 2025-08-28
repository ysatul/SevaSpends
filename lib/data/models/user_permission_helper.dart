import 'package:seva_spends/data/models/project_user_role_model.dart';
import 'package:seva_spends/data/models/role_model.dart';

extension UserPermissionHelper on List<ProjectUserRoleModel> {
  bool hasPermission(String projectId, String permission, Map<String, RoleModel> roles) {
    // Check if the user has any role for this project with the required permission
    for (final userRole in this) {
      if ((userRole.projectId == projectId || roles[userRole.roleId]?.type == RoleType.headProjectManager) && 
          roles[userRole.roleId]?.permissions.contains(permission) == true) {
        return true;
      }
    }
    return false;
  }
  
  bool isHeadProjectManager(Map<String, RoleModel> roles) {
    return any((userRole) => roles[userRole.roleId]?.type == RoleType.headProjectManager);
  }
  
  bool isProjectManager(String projectId, Map<String, RoleModel> roles) {
    return any((userRole) => 
      userRole.projectId == projectId && 
      roles[userRole.roleId]?.type == RoleType.projectManager
    );
  }
  
  bool isAccountIncharge(String projectId, Map<String, RoleModel> roles) {
    return any((userRole) => 
      userRole.projectId == projectId && 
      roles[userRole.roleId]?.type == RoleType.accountIncharge
    );
  }
  
  List<String> getProjectIds() {
    return map((userRole) => userRole.projectId).toSet().toList();
  }
}