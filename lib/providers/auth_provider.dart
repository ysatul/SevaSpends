import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:seva_spends/data/models/project_model.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add controllers for email and password
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController whatsappController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  
  User? _user;
  bool _isLoading = true;
  String _errorMessage = '';
  Map<String, dynamic>? _userProfile;
  
  User? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  Map<String, dynamic>? get userProfile => _userProfile;
  
  AuthProvider() {
    _auth.authStateChanges().listen(_authStateChanges);
  }
  
  void _authStateChanges(User? user) async {
    print("=== AUTH STATE CHANGE ===");
    print("Previous user: ${_user?.uid}");
    print("New user: ${user?.uid}");
    print("Firebase current user: ${_auth.currentUser?.uid}");
    
    _user = user;
    if (user != null) {
      print("Loading user profile...");
      await _loadUserProfile();
    } else {
      _userProfile = null;
    }
    _isLoading = false;
    print("isAuthenticated: $isAuthenticated");
    print("=== END AUTH STATE CHANGE ===");
    notifyListeners();
  }
  
  Future<void> _loadUserProfile() async {
    if (_user != null) {
      try {
        DocumentSnapshot doc = await _firestore
            .collection('users')
            .doc(_user!.uid)
            .get();
        
        if (doc.exists) {
          _userProfile = doc.data() as Map<String, dynamic>?;
        }
      } catch (e) {
        print('Error loading user profile: $e');
      }
    }
  }
  
  Future<bool> signIn(String email, String password) async {
    try {
      _isLoading = true;
      _errorMessage = '';
      notifyListeners();
      
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = e.message ?? 'Login failed';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  
  Future<void> signOut() async {
    try {
      print("SignOut method called");
      _isLoading = true;
      notifyListeners();
      
      await _auth.signOut();
      print("Firebase signOut completed");
      
      // Clear user data
      _user = null;
      _userProfile = null;
      _errorMessage = '';
      
      // Clear ALL form controllers
      emailController.clear();
      passwordController.clear();
      firstNameController.clear();
      lastNameController.clear();
      whatsappController.clear();
      confirmPasswordController.clear();
      
      print("All form controllers cleared");
      print("Email controller text: '${emailController.text}'");
      print("Password controller text: '${passwordController.text}'");
      
    } catch (e) {
      print('Error signing out: $e');
      _errorMessage = 'Failed to sign out';
    } finally {
      _isLoading = false;
      notifyListeners();
      print("SignOut method completed, notifyListeners called");
    }
  }
  
  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }

  Future<void> login(BuildContext context) async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showErrorDialog(context, 'Please fill in all fields.');
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Navigate to the home page
      Navigator.of(context).pushReplacementNamed('/home');
    } on FirebaseAuthException catch (e) {
      _showErrorDialog(context, e.message ?? 'An error occurred. Please try again.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signup(BuildContext context) async {
    print("=== SIGNUP METHOD CALLED ===");
    final firstName = firstNameController.text.trim();
    final lastName = lastNameController.text.trim();
    final email = emailController.text.trim();
    final whatsapp = whatsappController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    print("Email: $email, Password length: ${password.length}");

    if (firstName.isEmpty ||
        lastName.isEmpty ||
        email.isEmpty ||
        whatsapp.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      _showErrorDialog(context, 'Please fill in all fields.');
      return false;
    }

    if (password != confirmPassword) {
      _showErrorDialog(context, 'Passwords do not match.');
      return false;
    }

    if (password.length < 6) {
      _showErrorDialog(context, 'Password must be at least 6 characters long.');
      return false;
    }

    _isLoading = true;
    notifyListeners();

    try {
      print("Creating Firebase user...");
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      print("Firebase user created: ${result.user?.uid}");
      print("Auth current user: ${_auth.currentUser?.uid}");
      print("Provider user: ${_user?.uid}");
      print("isAuthenticated: $isAuthenticated");

      // Create user profile
      print("Creating Firestore document...");
      await _firestore.collection('users').doc(result.user!.uid).set({
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'whatsapp': whatsapp,
        'createdAt': FieldValue.serverTimestamp(),
        'isUser': true,
        'isIyfManager': false,
        'isProjectManager': false,
        'isAccountManager': false,
        'isAdmin': false,
        'status': 'active',
        'managedProjects': [], // Assuming no projects managed initially
        'userProject': [], // Assuming project is empty for now
      });
      print("Firestore document created");

      // Clear form fields
      firstNameController.clear();
      lastNameController.clear();
      emailController.clear();
      whatsappController.clear();
      passwordController.clear();
      confirmPasswordController.clear();

      // Wait for auth state to update
      await Future.delayed(const Duration(milliseconds: 1000));
      print("After delay - isAuthenticated: $isAuthenticated");
      print("Auth current user after delay: ${_auth.currentUser?.uid}");

      // Show success message and navigate
      _showSuccessDialog(context, 'Account created successfully!');
      
      return true;
    } on FirebaseAuthException catch (e) {
      print("Firebase Auth Error: ${e.code} - ${e.message}");
      _errorMessage = e.message ?? 'Registration failed';
      _showErrorDialog(context, _errorMessage);
      return false;
    } catch (e) {
      print("General Error: $e");
      _showErrorDialog(context, 'An unexpected error occurred');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _showErrorDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Success'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop(); // Close dialog
              // The AuthWrapper will automatically navigate to HomePage
              // since the user is now authenticated
              Navigator.of(context).pushNamedAndRemoveUntil(
              '/home',
              (route) => false,
            );
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<List<ProjectModel>> getAccessibleProjects() async {
    if (_user == null) {
      return [];
    }
    // Production implementation would look like this:
    
    try {
      // Get user roles from project_user_roles collection
      final userRolesSnapshot = await _firestore
          .collection('project_user_roles')
          .where('userId', isEqualTo: _user!.uid)
          .get();
      
      // Extract project IDs from user roles
      final projectIds = userRolesSnapshot.docs
          .map((doc) => doc['projectId'] as String)
          .toSet()
          .toList();
      
      // If user has no projects, return empty list
      if (projectIds.isEmpty) {
        return [];
      }
      
      List<ProjectModel> projects = [];
      
      // Firestore has a limit of 10 items for whereIn queries
      // Process in batches of 10
      for (int i = 0; i < projectIds.length; i += 10) {
        final end = (i + 10 < projectIds.length) ? i + 10 : projectIds.length;
        final batch = projectIds.sublist(i, end);
        
        final batchSnapshot = await _firestore
            .collection('projects')
            .where(FieldPath.documentId, whereIn: batch)
            .get();
        
        projects.addAll(batchSnapshot.docs
            .map((doc) => ProjectModel.fromFirestore(doc))
            .toList());
      }
      
      return projects;
    } catch (e) {
      print('Error getting accessible projects: $e');
      return [];
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    whatsappController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}