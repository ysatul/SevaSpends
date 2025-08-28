import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:seva_spends/providers/auth_provider.dart';

class SignupPage extends StatelessWidget {
  const SignupPage({super.key});

  @override
  Widget build(BuildContext context) {
    final smallScreen = MediaQuery.of(context).size.width < 360;

    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        return Scaffold(
          backgroundColor: Colors.grey[50],
          appBar: AppBar(
            title: const Text('Signup'),
            backgroundColor: Colors.white,
            foregroundColor: Colors.black87,
            elevation: 0,
          ),
          body: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                  horizontal: smallScreen ? 16 : 32, vertical: 24),
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.account_circle_rounded,
                        size: smallScreen ? 48 : 60,
                        color: Colors.blue.shade700,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Create your account',
                        style: TextStyle(
                          fontSize: smallScreen ? 20 : 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade700,
                        ),
                      ),
                      const SizedBox(height: 24),

                      // First Name
                      _buildInputField(
                        controller: authProvider.firstNameController,
                        hintText: 'First Name',
                        icon: Icons.person_outline,
                        smallScreen: smallScreen,
                      ),
                      const SizedBox(height: 16),

                      // Last Name
                      _buildInputField(
                        controller: authProvider.lastNameController,
                        hintText: 'Last Name',
                        icon: Icons.person_outline,
                        smallScreen: smallScreen,
                      ),
                      const SizedBox(height: 16),

                      // Email
                      _buildInputField(
                        controller: authProvider.emailController,
                        hintText: 'Email',
                        icon: Icons.email_rounded,
                        keyboardType: TextInputType.emailAddress,
                        smallScreen: smallScreen,
                      ),
                      const SizedBox(height: 16),

                      // WhatsApp
                      _buildInputField(
                        controller: authProvider.whatsappController,
                        hintText: 'WhatsApp Number',
                        icon: Icons.phone,
                        keyboardType: TextInputType.phone,
                        smallScreen: smallScreen,
                      ),
                      const SizedBox(height: 16),

                      // Password
                      _buildInputField(
                        controller: authProvider.passwordController,
                        hintText: 'Password',
                        icon: Icons.lock_rounded,
                        obscureText: true,
                        smallScreen: smallScreen,
                      ),
                      const SizedBox(height: 16),

                      // Confirm Password
                      _buildInputField(
                        controller: authProvider.confirmPasswordController,
                        hintText: 'Confirm Password',
                        icon: Icons.lock_outline_rounded,
                        obscureText: true,
                        smallScreen: smallScreen,
                      ),
                      const SizedBox(height: 24),

                      authProvider.isLoading
                          ? const CircularProgressIndicator()
                          : SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () => authProvider.signup(context),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue.shade700,
                                  foregroundColor: Colors.white,
                                  padding: EdgeInsets.symmetric(
                                    vertical: smallScreen ? 12 : 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 0,
                                ),
                                child: const Text(
                                  'Signup',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    bool smallScreen = false,
  }) {
    return TextField(
      controller: controller,
      style: const TextStyle(
        color: Colors.black87,
        fontWeight: FontWeight.w500,
        fontSize: 16,
      ),
      obscureText: obscureText,
      keyboardType: keyboardType,
      cursorColor: Colors.blue,
      cursorWidth: 2.0,
      decoration: InputDecoration(
        prefixIcon: Icon(
          icon,
          color: Colors.blue.shade400,
          size: smallScreen ? 18 : 20,
        ),
        hintText: hintText,
        hintStyle: TextStyle(
          color: Colors.blueGrey[200],
          fontSize: smallScreen ? 14 : 15,
        ),
        filled: true,
        fillColor: Colors.grey[100],
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue.shade100, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue.shade700, width: 2),
        ),
      ),
    );
  }
}
