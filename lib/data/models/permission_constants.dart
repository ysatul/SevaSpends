class Permissions {
  // Project permissions
  static const String viewAllProjects = 'view_all_projects';
  static const String viewProject = 'view_project';
  static const String createProject = 'create_project';
  static const String updateProject = 'update_project';
  static const String deleteProject = 'delete_project';
  
  // User management permissions
  static const String viewAllUsers = 'view_all_users';
  static const String viewProjectUsers = 'view_project_users';
  static const String addUser = 'add_user';
  static const String updateUser = 'update_user';
  static const String deleteUser = 'delete_user';
  static const String assignRole = 'assign_role';
  
  // Expense permissions
  static const String viewAllExpenses = 'view_all_expenses';
  static const String viewProjectExpenses = 'view_project_expenses';
  static const String addExpense = 'add_expense';
  static const String updateExpense = 'update_expense';
  static const String deleteExpense = 'delete_expense';
  static const String approveExpense = 'approve_expense';
  
  // Reports permissions
  static const String viewAllReports = 'view_all_reports';
  static const String viewProjectReports = 'view_project_reports';
  static const String generateReport = 'generate_report';
}

// Standard role permission sets
class RolePermissions {
  static List<String> headProjectManagerPermissions = [
    Permissions.viewAllProjects,
    Permissions.viewProject,
    Permissions.createProject,
    Permissions.updateProject,
    Permissions.deleteProject,
    Permissions.viewAllUsers,
    Permissions.viewProjectUsers,
    Permissions.addUser,
    Permissions.updateUser,
    Permissions.deleteUser,
    Permissions.assignRole,
    Permissions.viewAllExpenses,
    Permissions.viewProjectExpenses,
    Permissions.addExpense,
    Permissions.updateExpense,
    Permissions.deleteExpense,
    Permissions.approveExpense,
    Permissions.viewAllReports,
    Permissions.viewProjectReports,
    Permissions.generateReport,
  ];
  
  static List<String> projectManagerPermissions = [
    Permissions.viewProject,
    Permissions.viewProjectUsers,
    Permissions.addUser,
    Permissions.updateUser,
    Permissions.assignRole,
    Permissions.viewProjectExpenses,
    Permissions.addExpense,
    Permissions.updateExpense,
    Permissions.approveExpense,
    Permissions.viewProjectReports,
    Permissions.generateReport,
  ];
  
  static List<String> accountInchargePermissions = [
    Permissions.viewProject,
    Permissions.viewProjectUsers,
    Permissions.viewProjectExpenses,
    Permissions.addExpense,
    Permissions.updateExpense,
    Permissions.approveExpense,
    Permissions.viewProjectReports,
    Permissions.generateReport,
  ];
  
  static List<String> userPermissions = [
    Permissions.viewProject,
    Permissions.addExpense,
    Permissions.updateExpense,
  ];
}