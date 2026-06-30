import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:heyfriend/core/widgets/hey_friend_logo.dart';
import 'login_page.dart';
import 'signup_page.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  String _selectedLanguage = 'English';

  final List<Map<String, dynamic>> _pagesData = [
    {
      'title': 'Meet HeyFriend',
      'description': 'A gentle, nature-inspired space designed to support your mental well-being and growth.',
      'icon': Icons.spa_rounded,
      'color': Color(0xFFA7BC73),
    },
    {
      'title': 'Voice-First Companion',
      'description': 'Speak freely and express your thoughts. Talking naturally helps process emotions and reflect on your day.',
      'icon': Icons.mic_rounded,
      'color': Color(0xFFB9C98A),
    },
    {
      'title': 'Privacy & Security',
      'description': 'Your space is safe. All conversations are private, secure, and kept confidential.',
      'icon': Icons.security_rounded,
      'color': Color(0xFFEAE4D8),
    },
  ];

  Future<void> _completeOnboarding({required bool toSignup}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);
    await prefs.setString('preferred_language', _selectedLanguage);
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => toSignup ? const SignupPage() : const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F1),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Skip Button
              Align(
                alignment: Alignment.topRight,
                child: _currentPage < 3
                    ? TextButton(
                        onPressed: () => _completeOnboarding(toSignup: false),
                        child: Text(
                          'Skip',
                          style: GoogleFonts.outfit(
                            color: const Color(0xFF6F746B),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    : const SizedBox(height: 48),
              ),

              // Page Content
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (int page) {
                    setState(() {
                      _currentPage = page;
                    });
                  },
                  children: [
                    ..._pagesData.map((data) => _buildPage(
                          title: data['title'],
                          description: data['description'],
                          icon: data['icon'],
                          iconColor: data['color'],
                        )),
                    _buildLanguagePage(),
                  ],
                ),
              ),

              // Bottom Area (Indicators & Button)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Indicators
                  Row(
                    children: List.generate(
                      4,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.only(right: 8),
                        height: 8,
                        width: _currentPage == index ? 24 : 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? const Color(0xFFA7BC73)
                              : const Color(0xFFEAE4D8),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),

                  // Action Button
                  ElevatedButton(
                    onPressed: () {
                      if (_currentPage < 3) {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        _completeOnboarding(toSignup: true);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFA7BC73),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                    ),
                    child: Text(
                      _currentPage == 3 ? 'Get Started' : 'Next',
                      style: GoogleFonts.outfit(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPage({
    required String title,
    required String description,
    required IconData icon,
    required Color iconColor,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: const Color(0xFFFCFBF8),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2F3437).withOpacity(0.04),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: icon == Icons.spa_rounded
              ? HeyFriendLogo(
                  size: 80,
                  color: iconColor,
                  heartColor: const Color(0xFFFCFBF8),
                )
              : Icon(
                  icon,
                  size: 80,
                  color: iconColor,
                ),
        ),
        const SizedBox(height: 48),
        Text(
          title,
          textAlign: TextAlign.center,
          style: GoogleFonts.outfit(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2F3437),
          ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            description,
            textAlign: TextAlign.center,
            style: GoogleFonts.outfit(
              fontSize: 16,
              color: const Color(0xFF6F746B),
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLanguagePage() {
    final languages = ['English', 'Hindi', 'Telugu'];
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(28),
          decoration: const BoxDecoration(
            color: Color(0xFFFCFBF8),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.translate_rounded,
            size: 64,
            color: Color(0xFFA7BC73),
          ),
        ),
        const SizedBox(height: 36),
        Text(
          'Preferred Language',
          textAlign: TextAlign.center,
          style: GoogleFonts.outfit(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: const Color(0xFF2F3437),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Select your preferred speaking language',
          textAlign: TextAlign.center,
          style: GoogleFonts.outfit(
            fontSize: 14,
            color: const Color(0xFF6F746B),
          ),
        ),
        const SizedBox(height: 32),
        ...languages.map((lang) {
          final isSelected = _selectedLanguage == lang;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedLanguage = lang;
                });
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFA7BC73).withOpacity(0.12) : const Color(0xFFFCFBF8),
                  border: Border.all(
                    color: isSelected ? const Color(0xFFA7BC73) : const Color(0xFFEAE4D8),
                    width: 1.5,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      lang,
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: const Color(0xFF2F3437),
                      ),
                    ),
                    if (isSelected)
                      const Icon(
                        Icons.check_circle_rounded,
                        color: Color(0xFFA7BC73),
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
