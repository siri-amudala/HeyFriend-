import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MoodCheckInPage extends StatefulWidget {
  const MoodCheckInPage({super.key});

  @override
  State<MoodCheckInPage> createState() => _MoodCheckInPageState();
}

class _MoodCheckInPageState extends State<MoodCheckInPage> {
  String _selectedMood = '☀️ Calm';
  final List<String> _moods = ['☀️ Calm', '🍃 Peaceful', '🌱 Hopeful', '☁️ Reflective', '🌧️ Sensitive'];

  double _energyLevel = 3.0;
  double _sleepQuality = 3.0;
  int _waterIntakeOz = 16; // Start with 2 cups (16 oz)
  final _gratitudeController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _gratitudeController.dispose();
    super.dispose();
  }

  Future<void> _saveMoodCheckIn() async {
    setState(() {
      _isSaving = true;
    });

    final prefs = await SharedPreferences.getInstance();
    // Persist values
    await prefs.setString('last_mood', _selectedMood);
    await prefs.setDouble('last_energy', _energyLevel);
    await prefs.setDouble('last_sleep', _sleepQuality);
    await prefs.setInt('last_water', _waterIntakeOz);
    await prefs.setString('last_gratitude', _gratitudeController.text.trim());

    // Save history entry
    final timestamp = DateTime.now().toIso8601String();
    final entries = prefs.getStringList('mood_history') ?? [];
    entries.add('$timestamp|$_selectedMood|$_energyLevel|$_sleepQuality|$_waterIntakeOz');
    await prefs.setStringList('mood_history', entries);

    await Future.delayed(const Duration(milliseconds: 600));

    if (mounted) {
      setState(() {
        _isSaving = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Check-in saved. Have a wonderful day!',
            style: GoogleFonts.outfit(color: Colors.white, fontWeight: FontWeight.w600),
          ),
          backgroundColor: const Color(0xFF74A86A),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      );
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F1),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Color(0xFF2F3437), size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Daily Check-in',
          style: GoogleFonts.outfit(color: const Color(0xFF2F3437), fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Let\'s capture this moment.',
                textAlign: TextAlign.center,
                style: GoogleFonts.outfit(fontSize: 18, color: const Color(0xFF6F746B), fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 28),

              // Mood Selector Card
              _buildSectionCard(
                title: 'How is your spirit today?',
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: _moods.map((mood) {
                      final isSelected = _selectedMood == mood;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedMood = mood),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFFA7BC73).withValues(alpha: 0.12) : Colors.transparent,
                              border: Border.all(
                                color: isSelected ? const Color(0xFFA7BC73) : Colors.transparent,
                                width: 1.5,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              children: [
                                Text(mood.split(' ')[0], style: const TextStyle(fontSize: 28)),
                                const SizedBox(height: 4),
                                Text(
                                  mood.split(' ')[1],
                                  style: GoogleFonts.outfit(
                                    fontSize: 11,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    color: isSelected ? const Color(0xFFA7BC73) : const Color(0xFF6F746B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Sliders Card
              _buildSectionCard(
                title: 'Body & Sleep Check',
                child: Column(
                  children: [
                    _buildSliderRow(
                      label: 'Energy Level',
                      value: _energyLevel,
                      minLabel: 'Low',
                      maxLabel: 'Radiant',
                      onChanged: (val) => setState(() => _energyLevel = val),
                    ),
                    const Divider(height: 32, color: Color(0xFFEAE4D8)),
                    _buildSliderRow(
                      label: 'Sleep Quality',
                      value: _sleepQuality,
                      minLabel: 'Restless',
                      maxLabel: 'Deep',
                      onChanged: (val) => setState(() => _sleepQuality = val),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Water Tracker Card
              _buildSectionCard(
                title: 'Water Intake',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$_waterIntakeOz oz (target: 64 oz)',
                            style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold, color: const Color(0xFF2F3437)),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Keep hydrated for physical balance.',
                            style: GoogleFonts.outfit(fontSize: 12, color: const Color(0xFF6F746B)),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          onPressed: _waterIntakeOz > 0 ? () => setState(() => _waterIntakeOz -= 8) : null,
                          icon: const Icon(Icons.remove_circle_outline, color: Color(0xFF6F746B)),
                        ),
                        const Icon(Icons.local_drink_rounded, color: Color(0xFFA7BC73), size: 28),
                        IconButton(
                          onPressed: () => setState(() => _waterIntakeOz += 8),
                          icon: const Icon(Icons.add_circle_outline, color: Color(0xFFA7BC73)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Gratitude Journal Card
              _buildSectionCard(
                title: 'Gratitude Space',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'What is one tiny thing you are grateful for today?',
                      style: GoogleFonts.outfit(fontSize: 13, color: const Color(0xFF6F746B)),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _gratitudeController,
                      maxLines: 3,
                      maxLength: 180,
                      style: const TextStyle(color: Color(0xFF2F3437)),
                      decoration: InputDecoration(
                        hintText: 'I am grateful for...',
                        hintStyle: const TextStyle(color: Color(0xFF6F746B)),
                        filled: true,
                        fillColor: const Color(0xFFF8F6F1),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(color: Color(0xFFEAE4D8)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(color: Color(0xFFEAE4D8)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(20),
                          borderSide: const BorderSide(color: Color(0xFFA7BC73)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Save Button
              ElevatedButton(
                onPressed: _isSaving ? null : _saveMoodCheckIn,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFA7BC73),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  elevation: 0,
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Text(
                        'Complete Check-in',
                        style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({required String title, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFCFBF8),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2F3437).withValues(alpha: 0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.outfit(fontSize: 15, fontWeight: FontWeight.bold, color: const Color(0xFF2F3437)),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildSliderRow({
    required String label,
    required double value,
    required String minLabel,
    required String maxLabel,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: GoogleFonts.outfit(fontSize: 14, fontWeight: FontWeight.bold, color: const Color(0xFF2F3437))),
            Text(value.toStringAsFixed(1), style: GoogleFonts.outfit(fontSize: 14, color: const Color(0xFFA7BC73), fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: value,
          min: 1.0,
          max: 5.0,
          divisions: 4,
          activeColor: const Color(0xFFA7BC73),
          inactiveColor: const Color(0xFFEAE4D8),
          onChanged: onChanged,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(minLabel, style: const TextStyle(fontSize: 11, color: Color(0xFF6F746B))),
            Text(maxLabel, style: const TextStyle(fontSize: 11, color: Color(0xFF6F746B))),
          ],
        ),
      ],
    );
  }
}
