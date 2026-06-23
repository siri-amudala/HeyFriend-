import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  int _currentStep = 0;
  final _step1FormKey = GlobalKey<FormState>();
  final _step2FormKey = GlobalKey<FormState>();
  final _step3FormKey = GlobalKey<FormState>();

  // Step 1 Controllers
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _fullNameController = TextEditingController();
  bool _obscurePassword = true;

  // Step 2 Controllers
  final _ageController = TextEditingController();
  String? _selectedGender;
  final _educationController = TextEditingController();
  final _occupationController = TextEditingController();

  // Step 3 Controllers
  final _bioController = TextEditingController();
  final _aspirationsController = TextEditingController();
  final _interestsController = TextEditingController(); // Comma-separated
  final _hobbiesController = TextEditingController(); // Comma-separated

  final List<String> _genders = ['Male', 'Female', 'Other', 'Prefer not to say'];

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _fullNameController.dispose();
    _ageController.dispose();
    _educationController.dispose();
    _occupationController.dispose();
    _bioController.dispose();
    _aspirationsController.dispose();
    _interestsController.dispose();
    _hobbiesController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep == 0) {
      if (_step1FormKey.currentState!.validate()) {
        setState(() => _currentStep++);
      }
    } else if (_currentStep == 1) {
      if (_step2FormKey.currentState!.validate()) {
        setState(() => _currentStep++);
      }
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  void _submit() {
    if (_step3FormKey.currentState!.validate()) {
      context.read<AuthBloc>().add(
            SignupSubmitted(
              email: _emailController.text.trim(),
              password: _passwordController.text,
              fullName: _fullNameController.text.trim(),
            ),
          );
    }
  }

  void _signUpWithGoogle() {
    context.read<AuthBloc>().add(GoogleSignInRequested());
  }

  void _updateFullProfile(dynamic user) {
    // Collect interest and hobby lists
    final interests = _interestsController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    final hobbies = _hobbiesController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    // Create updated profile
    final updatedProfile = user.copyWith(
      age: int.tryParse(_ageController.text.trim()),
      gender: _selectedGender,
      education: _educationController.text.trim(),
      occupation: _occupationController.text.trim(),
      interests: interests.isNotEmpty ? interests : null,
      hobbies: hobbies.isNotEmpty ? hobbies : null,
      personalBio: _bioController.text.trim(),
      careerAspirations: _aspirationsController.text.trim(),
      profileCompletionStatus: 100, // Fully completed
    );

    // Send profile update
    context.read<AuthBloc>().add(ProfileUpdated(profile: updatedProfile));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Create Account', style: GoogleFonts.outfit(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _currentStep > 0 ? _prevStep : () => Navigator.pop(context),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F0F1A), Color(0xFF1E1435)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: BlocConsumer<AuthBloc, AuthState>(
            listener: (context, state) {
              if (state is AuthError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Theme.of(context).colorScheme.error,
                  ),
                );
              } else if (state is Authenticated) {
                // If profile is not complete yet, write details
                if (state.user.profileCompletionStatus < 100) {
                  _updateFullProfile(state.user);
                } else {
                  // Profile is complete! Navigate to root
                  Navigator.of(context).popUntil((route) => route.isFirst);
                }
              }
            },
            builder: (context, state) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Step indicators
                    const SizedBox(height: 10),
                    _buildStepProgress(),
                    const SizedBox(height: 30),

                    // Forms based on step
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: state is AuthLoading
                            ? SizedBox(
                                height: MediaQuery.of(context).size.height * 0.5,
                                child: const Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      CircularProgressIndicator(color: Color(0xFF6C63FF)),
                                      SizedBox(height: 16),
                                      Text(
                                        'Setting up your secure profile...',
                                        style: TextStyle(color: Colors.white70),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : _buildFormContent(state),
                      ),
                    ),

                    // Step Navigation buttons
                    if (state is! AuthLoading) _buildNavigationButtons(),
                    const SizedBox(height: 20),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStepProgress() {
    return Row(
      children: List.generate(3, (index) {
        final isActive = index <= _currentStep;
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            height: 4,
            decoration: BoxDecoration(
              color: isActive ? const Color(0xFF6C63FF) : Colors.white12,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildFormContent(AuthState state) {
    switch (_currentStep) {
      case 0:
        return Form(
          key: _step1FormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Account Credentials',
                style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Let\'s create your base account login.',
                style: TextStyle(color: Colors.white54),
              ),
              const SizedBox(height: 24),
              _buildTextField(
                controller: _fullNameController,
                label: 'Full Name',
                icon: Icons.person_outline,
                validator: (v) => v == null || v.trim().isEmpty ? 'Please enter your full name' : null,
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: _emailController,
                label: 'Email Address',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Please enter your email';
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v.trim())) {
                    return 'Please enter a valid email address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: _passwordController,
                label: 'Password',
                icon: Icons.lock_outlined,
                obscureText: _obscurePassword,
                suffixIcon: IconButton(
                  icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
                validator: (v) => v == null || v.length < 6 ? 'Password must be at least 6 characters' : null,
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: _confirmPasswordController,
                label: 'Confirm Password',
                icon: Icons.lock_outline,
                obscureText: _obscurePassword,
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Please confirm your password';
                  if (v != _passwordController.text) return 'Passwords do not match';
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  const Expanded(child: Divider(color: Colors.white10)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      'OR',
                      style: GoogleFonts.outfit(
                        fontSize: 14,
                        color: Colors.white38,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Expanded(child: Divider(color: Colors.white10)),
                ],
              ),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: state is AuthLoading ? null : _signUpWithGoogle,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: Colors.white24),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  backgroundColor: Colors.white.withValues(alpha: 0.05),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.network(
                      'https://auth.supabase.io/v1/assets/google-icon.svg',
                      height: 20,
                      width: 20,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.g_mobiledata,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Sign Up with Google',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      case 1:
        return Form(
          key: _step2FormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Demographics',
                style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tell us a bit about yourself to personalize HeyFriend.',
                style: TextStyle(color: Colors.white54),
              ),
              const SizedBox(height: 24),
              _buildTextField(
                controller: _ageController,
                label: 'Age',
                icon: Icons.calendar_today_outlined,
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Please enter your age';
                  final age = int.tryParse(v.trim());
                  if (age == null || age <= 0 || age > 120) return 'Please enter a valid age';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              // Gender Dropdown
              DropdownButtonFormField<String>(
                // ignore: deprecated_member_use
                value: _selectedGender,
                items: _genders.map((g) {
                  return DropdownMenuItem<String>(
                    value: g,
                    child: Text(g),
                  );
                }).toList(),
                onChanged: (val) => setState(() => _selectedGender = val),
                decoration: InputDecoration(
                  labelText: 'Gender',
                  labelStyle: const TextStyle(color: Colors.white60),
                  prefixIcon: const Icon(Icons.wc_outlined, color: Colors.white60),
                  filled: true,
                  fillColor: const Color(0xFF1E1E2F).withValues(alpha: 0.8),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Colors.white10),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 1.5),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Theme.of(context).colorScheme.error),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Theme.of(context).colorScheme.error, width: 1.5),
                  ),
                ),
                validator: (v) => v == null ? 'Please select your gender' : null,
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: _educationController,
                label: 'Education',
                icon: Icons.school_outlined,
                validator: (v) => v == null || v.trim().isEmpty ? 'Please enter your educational background' : null,
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: _occupationController,
                label: 'Occupation',
                icon: Icons.work_outline,
                validator: (v) => v == null || v.trim().isEmpty ? 'Please enter your occupation' : null,
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      case 2:
        return Form(
          key: _step3FormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Personalization',
                style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Help HeyFriend understand your interests and aspirations.',
                style: TextStyle(color: Colors.white54),
              ),
              const SizedBox(height: 24),
              _buildTextField(
                controller: _interestsController,
                label: 'Interests (comma separated)',
                icon: Icons.star_border,
                placeholder: 'e.g. Psychology, Coding, Music',
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: _hobbiesController,
                label: 'Hobbies (comma separated)',
                icon: Icons.sports_esports_outlined,
                placeholder: 'e.g. Reading, Hiking, Gaming',
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: _bioController,
                label: 'Brief Bio',
                icon: Icons.description_outlined,
                maxLines: 3,
                validator: (v) => v == null || v.trim().isEmpty ? 'Please write a short bio about yourself' : null,
              ),
              const SizedBox(height: 20),
              _buildTextField(
                controller: _aspirationsController,
                label: 'Career Aspirations',
                icon: Icons.trending_up,
                maxLines: 2,
                validator: (v) => v == null || v.trim().isEmpty ? 'Please write down your career aspirations' : null,
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      default:
        return const SizedBox();
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool obscureText = false,
    Widget? suffixIcon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? placeholder,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        hintText: placeholder,
        hintStyle: const TextStyle(color: Colors.white30, fontSize: 13),
        labelStyle: const TextStyle(color: Colors.white60),
        prefixIcon: Icon(icon, color: Colors.white60),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: const Color(0xFF1E1E2F).withValues(alpha: 0.8),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.white10),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Theme.of(context).colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Theme.of(context).colorScheme.error, width: 1.5),
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildNavigationButtons() {
    final isLastStep = _currentStep == 2;
    return Row(
      children: [
        if (_currentStep > 0) ...[
          Expanded(
            child: OutlinedButton(
              onPressed: _prevStep,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: Colors.white24),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                'Back',
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(width: 16),
        ],
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: isLastStep ? _submit : _nextStep,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C63FF),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 4,
              shadowColor: const Color(0xFF6C63FF).withValues(alpha: 0.4),
            ),
            child: Text(
              isLastStep ? 'Create Account' : 'Continue',
              style: GoogleFonts.outfit(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
