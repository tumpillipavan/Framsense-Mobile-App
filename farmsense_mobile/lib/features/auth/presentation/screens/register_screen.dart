import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/widgets/common_widgets.dart';
import '../../../../theme/app_theme.dart';
import '../../../../routes/app_router.dart';
import '../../domain/auth_notifier.dart';

/// Register Screen
class RegisterScreen extends ConsumerStatefulWidget {
  final String? userRole; // Kept for potential future use or if passed by router, but not used in logic
  const RegisterScreen({super.key, this.userRole});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _emailController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _farmNameController = TextEditingController();
  final _farmLocationController = TextEditingController();
  final _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _farmNameController.dispose();
    _farmLocationController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    final authNotifier = ref.read(authProvider.notifier);
    final isOwner = widget.userRole == 'owner';

    try {
      if (isOwner) {
        // validate farm fields manually if not covered by form key (though they should be)
        if (_farmNameController.text.isEmpty || _farmLocationController.text.isEmpty) {
           ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Farm Name and Location are required for owners')),
          );
          return;
        }

        await authNotifier.registerFarmOwner(
          username: _usernameController.text,
          email: _emailController.text,
          password: _passwordController.text,
          farmName: _farmNameController.text,
          farmLocation: _farmLocationController.text,
          phoneNumber: _phoneController.text.isNotEmpty ? _phoneController.text : null,
        );
      } else {
        // Labourer Registration
        await authNotifier.registerLabourer(
          username: _usernameController.text,
          email: _emailController.text,
          password: _passwordController.text,
          phoneNumber: _phoneController.text.isNotEmpty ? _phoneController.text : null,
          // Skills/Marketing not yet in UI, sending defaults
        );
      }

      if (mounted) {
        // No need to navigate manually; AuthNotifier updates state -> AppRouter redirect handles it.
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account and Profile created! Logging in...'),
            backgroundColor: FarmColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Registration failed: ${e.toString()}'),
            backgroundColor: FarmColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isOwner = widget.userRole == 'owner';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: FarmColors.dark),
          onPressed: () => context.pop(),
        ),
        title: ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [FarmColors.primaryGreen, FarmColors.lightGreen],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bounds),
          child: Text(
            isOwner ? 'Farm Owner Register' : 'Farm Labourer Register',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 22, // Slightly larger for better effect
            ),
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      isOwner 
                          ? 'Create your farm management account'
                          : 'Create your farm account',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: FarmColors.dark,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Info Card (Labourer Only)
                  if (!isOwner) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6FA8FF), Color(0xFF4A90E2)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline, color: Colors.white, size: 28),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                                Text(
                                  "Next Steps",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  "After registration, you can choose to create a farm or join an existing one.",
                                  style: TextStyle(color: Colors.white, height: 1.4),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),

                  ],

                  // Account Information Section
                  Text(
                    'Account Information',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Input Fields (Email & Username)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth > 600) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildEmailField(authState)),
                            const SizedBox(width: 16),
                            Expanded(child: _buildUsernameField()),
                          ],
                        );
                      } else {
                        return Column(
                          children: [
                            _buildEmailField(authState),
                            const SizedBox(height: 16),
                            _buildUsernameField(),
                          ],
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildPhoneField(),
                  const SizedBox(height: 16),
                  
                  // Password Fields
                  LayoutBuilder(
                     builder: (context, constraints) {
                      if (constraints.maxWidth > 600) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                             Expanded(child: _buildPasswordField(authState)),
                             const SizedBox(width: 16),
                             Expanded(child: _buildConfirmPasswordField()),
                          ]
                        );
                      } else {
                        return Column(
                          children: [
                             _buildPasswordField(authState),
                             const SizedBox(height: 16),
                             _buildConfirmPasswordField(),
                          ]
                        );
                      }
                     }
                  ),
                  
                  // Farm Information Section (Owner Only)
                  if (isOwner) ...[
                    const SizedBox(height: 32),
                    Text(
                      'Farm Information',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth > 600) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: _buildFarmNameField()),
                              const SizedBox(width: 16),
                              Expanded(child: _buildFarmLocationField()),
                            ],
                          );
                        } else {
                          return Column(
                            children: [
                              _buildFarmNameField(),
                              const SizedBox(height: 16),
                              _buildFarmLocationField(),
                            ],
                          );
                        }
                      },
                    ),
                  ],

                  const SizedBox(height: 32),

                  // Buttons Section
                  Row(
                    children: [
                      // Cancel Button
                      Expanded(
                        child: TextButton(
                          onPressed: () => context.pop(),
                          style: TextButton.styleFrom(
                            backgroundColor: FarmColors.lightGrey,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                              color: FarmColors.dark,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Create Account Button
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              // Using slightly different gradient for owner if desired, or same
                              colors: [FarmColors.success, FarmColors.orange], 
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: FarmColors.success.withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: authState.isLoading ? null : _handleRegister,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: authState.isLoading
                                ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'Create Account',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Bottom Text
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Already have an account? ',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      GestureDetector(
                        onTap: () => context.pop(),
                        child: Text(
                          'Login',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: FarmColors.success,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ... (previous build methods stay, adding new ones)

  Widget _buildFarmNameField() {
    return CustomTextField(
      label: 'Farm Name *',
      controller: _farmNameController,
      validator: (value) {
        if (value == null || value.isEmpty) return 'Farm name is required';
        return null;
      },
    );
  }

  Widget _buildFarmLocationField() {
    return CustomTextField(
      label: 'Farm Location *',
      controller: _farmLocationController,
      validator: (value) {
        if (value == null || value.isEmpty) return 'Location is required';
        return null;
      },
    );
  }

  Widget _buildEmailField(AuthState authState) {
    return CustomTextField(
      label: 'Email Address *',
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      validator: (value) {
        if (value == null || value.isEmpty) return 'Email is required';
        if (!value.contains('@')) return 'Invalid email';
        return null;
      },
      errorText: authState.getFieldError('email'),
    );
  }

  Widget _buildUsernameField() {
    return CustomTextField(
      label: 'Username *',
      controller: _usernameController,
      validator: (value) {
        if (value == null || value.isEmpty) return 'Username is required';
        return null;
      },
    );
  }

  Widget _buildPasswordField(AuthState authState) {
    return CustomTextField(
      label: 'Password *',
      controller: _passwordController,
      obscureText: true,
      validator: (value) {
        if (value == null || value.isEmpty) return 'Password is required';
        if (value.length < 8) return 'Min 8 chars';
        return null;
      },
      errorText: authState.getFieldError('password'),
    );
  }

  Widget _buildConfirmPasswordField() {
    return CustomTextField(
      label: 'Confirm Password *',
      controller: _confirmPasswordController,
      obscureText: true,
      validator: (value) {
        if (value == null || value.isEmpty) return 'Confirm password';
        if (value != _passwordController.text) return 'Passwords do not match';
        return null;
      },
    );
  }

  Widget _buildPhoneField() {
    return CustomTextField(
      label: 'Phone Number (Optional)',
      controller: _phoneController,
      keyboardType: TextInputType.phone,
    );
  }


}
