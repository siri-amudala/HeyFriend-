import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsSubpage extends StatefulWidget {
  const SettingsSubpage({super.key});

  @override
  State<SettingsSubpage> createState() => _SettingsSubpageState();
}

class _SettingsSubpageState extends State<SettingsSubpage> {
  double _voiceSpeed = 1.0;
  double _voiceVolume = 0.8;
  String _voiceGender = 'Female';
  String _preferredLanguage = 'English';
  bool _darkModeEnabled = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _voiceSpeed = prefs.getDouble('settings_voice_speed') ?? 1.0;
      _voiceVolume = prefs.getDouble('settings_voice_volume') ?? 0.8;
      _voiceGender = prefs.getString('settings_voice_gender') ?? 'Female';
      _preferredLanguage = prefs.getString('preferred_language') ?? 'English';
      _darkModeEnabled = prefs.getBool('settings_dark_mode') ?? false;
    });
  }

  Future<void> _savePreference(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is double) {
      await prefs.setDouble(key, value);
    } else if (value is String) {
      await prefs.setString(key, value);
    } else if (value is bool) {
      await prefs.setBool(key, value);
    }
  }

  void _exportData() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFCFBF8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Export Conversations', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: const Color(0xFF2F3437))),
        content: const Text('Your secure conversations log has been prepared and encrypted. Would you like to share or download the file?', style: TextStyle(color: Color(0xFF6F746B))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.outfit(color: const Color(0xFF6F746B))),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Logs exported successfully.', style: GoogleFonts.outfit(color: Colors.white)),
                  backgroundColor: const Color(0xFF74A86A),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              );
            },
            child: Text('Export', style: GoogleFonts.outfit(color: const Color(0xFFA7BC73), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _deleteData() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFFCFBF8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Delete All Data', style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: const Color(0xFFD97A7A))),
        content: const Text('This action will delete all local mood logs, check-ins, and shared settings. This cannot be undone. Are you sure?', style: TextStyle(color: Color(0xFF6F746B))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: GoogleFonts.outfit(color: const Color(0xFF6F746B))),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('All data deleted successfully.', style: GoogleFonts.outfit(color: Colors.white)),
                    backgroundColor: const Color(0xFFD97A7A),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                );
              }
            },
            child: Text('Delete', style: GoogleFonts.outfit(color: const Color(0xFFD97A7A), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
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
          'Settings',
          style: GoogleFonts.outfit(color: const Color(0xFF2F3437), fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(24.0),
          children: [
            // Voice Settings
            _buildSectionHeader('Voice & Interaction'),
            _buildSettingCard(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Voice Speed', style: GoogleFonts.outfit(color: const Color(0xFF2F3437), fontWeight: FontWeight.bold)),
                      Text('${_voiceSpeed.toStringAsFixed(1)}x', style: GoogleFonts.outfit(color: const Color(0xFFA7BC73), fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Slider(
                    value: _voiceSpeed,
                    min: 0.5,
                    max: 2.0,
                    divisions: 15,
                    activeColor: const Color(0xFFA7BC73),
                    inactiveColor: const Color(0xFFEAE4D8),
                    onChanged: (val) {
                      setState(() => _voiceSpeed = val);
                      _savePreference('settings_voice_speed', val);
                    },
                  ),
                  const Divider(height: 24, color: Color(0xFFEAE4D8)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Voice Volume', style: GoogleFonts.outfit(color: const Color(0xFF2F3437), fontWeight: FontWeight.bold)),
                      Text('${(_voiceVolume * 100).toInt()}%', style: GoogleFonts.outfit(color: const Color(0xFFA7BC73), fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Slider(
                    value: _voiceVolume,
                    min: 0.0,
                    max: 1.0,
                    divisions: 10,
                    activeColor: const Color(0xFFA7BC73),
                    inactiveColor: const Color(0xFFEAE4D8),
                    onChanged: (val) {
                      setState(() => _voiceVolume = val);
                      _savePreference('settings_voice_volume', val);
                    },
                  ),
                  const Divider(height: 24, color: Color(0xFFEAE4D8)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Voice Assistant', style: GoogleFonts.outfit(color: const Color(0xFF2F3437), fontWeight: FontWeight.bold)),
                      DropdownButton<String>(
                        value: _voiceGender,
                        underline: const SizedBox(),
                        dropdownColor: const Color(0xFFFCFBF8),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _voiceGender = val);
                            _savePreference('settings_voice_gender', val);
                          }
                        },
                        items: const [
                          DropdownMenuItem(value: 'Male', child: Text('Male Voice', style: TextStyle(color: Color(0xFF2F3437)))),
                          DropdownMenuItem(value: 'Female', child: Text('Female Voice', style: TextStyle(color: Color(0xFF2F3437)))),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Preferences
            _buildSectionHeader('General Preferences'),
            _buildSettingCard(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Language', style: GoogleFonts.outfit(color: const Color(0xFF2F3437), fontWeight: FontWeight.bold)),
                      DropdownButton<String>(
                        value: _preferredLanguage,
                        underline: const SizedBox(),
                        dropdownColor: const Color(0xFFFCFBF8),
                        onChanged: (val) {
                          if (val != null) {
                            setState(() => _preferredLanguage = val);
                            _savePreference('preferred_language', val);
                          }
                        },
                        items: const [
                          DropdownMenuItem(value: 'English', child: Text('English', style: TextStyle(color: Color(0xFF2F3437)))),
                          DropdownMenuItem(value: 'Hindi', child: Text('Hindi', style: TextStyle(color: Color(0xFF2F3437)))),
                          DropdownMenuItem(value: 'Telugu', child: Text('Telugu', style: TextStyle(color: Color(0xFF2F3437)))),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 24, color: Color(0xFFEAE4D8)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Dark Mode (Aesthetic)', style: GoogleFonts.outfit(color: const Color(0xFF2F3437), fontWeight: FontWeight.bold)),
                      Switch(
                        value: _darkModeEnabled,
                        activeThumbColor: const Color(0xFFA7BC73),
                        activeTrackColor: const Color(0xFFA7BC73).withValues(alpha: 0.3),
                        onChanged: (val) {
                          setState(() => _darkModeEnabled = val);
                          _savePreference('settings_dark_mode', val);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Data settings
            _buildSectionHeader('Data Management'),
            _buildSettingCard(
              child: Column(
                children: [
                  InkWell(
                    onTap: _exportData,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.download_rounded, color: Color(0xFFA7BC73)),
                              const SizedBox(width: 12),
                              Text('Export Chats', style: GoogleFonts.outfit(color: const Color(0xFF2F3437), fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFF6F746B)),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 12, color: Color(0xFFEAE4D8)),
                  InkWell(
                    onTap: _deleteData,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.delete_forever_rounded, color: Color(0xFFD97A7A)),
                              const SizedBox(width: 12),
                              Text('Delete Data', style: GoogleFonts.outfit(color: const Color(0xFFD97A7A), fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFF6F746B)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // About settings
            _buildSectionHeader('Legal & Help'),
            _buildSettingCard(
              child: Column(
                children: [
                  _buildHelpRow('Privacy Policy', Icons.lock_outline),
                  const Divider(height: 12, color: Color(0xFFEAE4D8)),
                  _buildHelpRow('About HeyFriend', Icons.info_outline_rounded),
                  const Divider(height: 12, color: Color(0xFFEAE4D8)),
                  _buildHelpRow('Help & Support', Icons.help_outline_rounded),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, bottom: 8.0),
      child: Text(
        label.toUpperCase(),
        style: GoogleFonts.outfit(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
          color: const Color(0xFF6F746B),
        ),
      ),
    );
  }

  Widget _buildSettingCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFCFBF8),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2F3437).withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildHelpRow(String label, IconData icon) {
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$label will open in your browser.', style: GoogleFonts.outfit(color: Colors.white)),
            backgroundColor: const Color(0xFFA7BC73),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: const Color(0xFF6F746B)),
                const SizedBox(width: 12),
                Text(label, style: GoogleFonts.outfit(color: const Color(0xFF2F3437), fontWeight: FontWeight.bold)),
              ],
            ),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Color(0xFF6F746B)),
          ],
        ),
      ),
    );
  }
}
