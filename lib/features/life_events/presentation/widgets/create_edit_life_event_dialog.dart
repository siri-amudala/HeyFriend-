import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../domain/entities/life_event.dart';
import 'package:uuid/uuid.dart';

class CreateEditLifeEventDialog extends StatefulWidget {
  final LifeEvent? event;
  final String userId;

  const CreateEditLifeEventDialog({super.key, this.event, required this.userId});

  @override
  State<CreateEditLifeEventDialog> createState() => _CreateEditLifeEventDialogState();
}

class _CreateEditLifeEventDialogState extends State<CreateEditLifeEventDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  String? _description;
  late String _category;
  late DateTime _eventDate;
  late String _emotionalImpact;

  final List<String> _categories = ['Education', 'Career', 'Relationship', 'Health', 'Personal Achievement', 'Other'];
  final List<String> _impacts = ['Positive', 'Neutral', 'Negative'];

  @override
  void initState() {
    super.initState();
    final ev = widget.event;
    _title = ev?.title ?? '';
    _description = ev?.description ?? '';
    _category = ev?.category ?? 'Personal Achievement';
    _eventDate = ev?.eventDate ?? DateTime.now();
    _emotionalImpact = ev?.emotionalImpact ?? 'Positive';
  }

  Future<void> _selectEventDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _eventDate,
      firstDate: DateTime.now().subtract(const Duration(days: 36500)), // 100 years ago
      lastDate: DateTime.now().add(const Duration(days: 365)), // 1 year in future
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF6C63FF),
              onPrimary: Colors.white,
              surface: Color(0xFF1E1E2F),
              onSurface: Colors.white,
            ),
            dialogTheme: const DialogThemeData(
              backgroundColor: Color(0xFF13132B),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _eventDate = picked;
      });
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final event = LifeEvent(
        id: widget.event?.id ?? const Uuid().v4(),
        userId: widget.userId,
        title: _title,
        description: _description,
        category: _category,
        eventDate: _eventDate,
        emotionalImpact: _emotionalImpact,
        createdAt: widget.event?.createdAt,
        updatedAt: DateTime.now(),
      );
      Navigator.pop(context, event);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.event != null;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2F),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFF6C63FF).withValues(alpha: 0.3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.5),
              blurRadius: 20,
              spreadRadius: 5,
            )
          ],
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isEdit ? 'Edit Milestone' : 'Add Life Milestone',
                        style: GoogleFonts.outfit(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white54),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Title field
                  TextFormField(
                    initialValue: _title,
                    decoration: _inputDecoration('Milestone Title *', Icons.star_border),
                    style: const TextStyle(color: Colors.white),
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please enter a title' : null,
                    onSaved: (val) => _title = val?.trim() ?? '',
                  ),
                  const SizedBox(height: 16),

                  // Description field
                  TextFormField(
                    initialValue: _description,
                    decoration: _inputDecoration('Description', Icons.description_outlined),
                    style: const TextStyle(color: Colors.white),
                    maxLines: 2,
                    onSaved: (val) => _description = val?.trim(),
                  ),
                  const SizedBox(height: 16),

                  // Category Dropdown
                  DropdownButtonFormField<String>(
                    initialValue: _category,
                    dropdownColor: const Color(0xFF1E1E2F),
                    decoration: _inputDecoration('Category', Icons.category_outlined),
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    items: _categories.map((c) {
                      return DropdownMenuItem(value: c, child: Text(c));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _category = val);
                    },
                  ),
                  const SizedBox(height: 16),

                  // Event Date & Emotional Impact Row
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: _selectEventDate,
                          child: InputDecorator(
                            decoration: _inputDecoration('Event Date', Icons.calendar_today),
                            child: Text(
                              '${_eventDate.day}/${_eventDate.month}/${_eventDate.year}',
                              style: const TextStyle(color: Colors.white, fontSize: 14),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _emotionalImpact,
                          dropdownColor: const Color(0xFF1E1E2F),
                          decoration: _inputDecoration('Emotional Impact', Icons.favorite_border),
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                          items: _impacts.map((i) {
                            return DropdownMenuItem(value: i, child: Text(i));
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setState(() => _emotionalImpact = val);
                          },
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 28),
                  
                  // Submit Button
                  ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6C63FF),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      isEdit ? 'Save Milestone' : 'Add Milestone',
                      style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String labelText, IconData icon) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: const TextStyle(color: Colors.white38, fontSize: 12),
      prefixIcon: Icon(icon, color: const Color(0xFF6C63FF).withValues(alpha: 0.7), size: 18),
      filled: true,
      fillColor: const Color(0xFF13132B).withValues(alpha: 0.4),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.white12),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }
}
