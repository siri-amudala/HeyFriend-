import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../domain/entities/goal.dart';
import 'package:uuid/uuid.dart';

class CreateEditGoalDialog extends StatefulWidget {
  final Goal? goal;
  final String userId;

  const CreateEditGoalDialog({super.key, this.goal, required this.userId});

  @override
  State<CreateEditGoalDialog> createState() => _CreateEditGoalDialogState();
}

class _CreateEditGoalDialogState extends State<CreateEditGoalDialog> {
  final _formKey = GlobalKey<FormState>();
  late String _title;
  String? _description;
  late String _category;
  late String _type;
  late DateTime _targetDate;
  late String _priority;
  late int _progressPercentage;
  late String _status;
  String? _notes;

  final List<String> _categories = ['Academic', 'Career', 'Health', 'Personal Development', 'Other'];
  final List<String> _types = ['Short-Term', 'Long-Term'];
  final List<String> _priorities = ['Low', 'Medium', 'High'];
  final List<String> _statuses = ['Not Started', 'In Progress', 'Completed', 'On Hold'];

  @override
  void initState() {
    super.initState();
    final g = widget.goal;
    _title = g?.title ?? '';
    _description = g?.description ?? '';
    _category = g?.category ?? 'Personal Development';
    _type = g?.type ?? 'Short-Term';
    _targetDate = g?.targetDate ?? DateTime.now().add(const Duration(days: 30));
    _priority = g?.priority ?? 'Medium';
    _progressPercentage = g?.progressPercentage ?? 0;
    _status = g?.status ?? 'Not Started';
    _notes = g?.notes ?? '';
  }

  Future<void> _selectTargetDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFA7BC73),
              onPrimary: Colors.white,
              surface: Color(0xFFFCFBF8),
              onSurface: Color(0xFF2F3437),
            ),
            dialogTheme: DialogThemeData(
              backgroundColor: const Color(0xFFFCFBF8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _targetDate = picked;
      });
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      final goal = Goal(
        id: widget.goal?.id ?? const Uuid().v4(),
        userId: widget.userId,
        title: _title,
        description: _description,
        category: _category,
        type: _type,
        startDate: widget.goal?.startDate ?? DateTime.now(),
        targetDate: _targetDate,
        priority: _priority,
        progressPercentage: _progressPercentage,
        status: _status,
        notes: _notes,
        createdAt: widget.goal?.createdAt,
        updatedAt: DateTime.now(),
      );
      Navigator.pop(context, goal);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.goal != null;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFFCFBF8),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFEAE4D8)),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2F3437).withValues(alpha: 0.15),
              blurRadius: 25,
              spreadRadius: 2,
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
                        isEdit ? 'Edit Goal' : 'Create New Goal',
                        style: GoogleFonts.outfit(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2F3437),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Color(0xFF6F746B)),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Title field
                  TextFormField(
                    initialValue: _title,
                    decoration: _inputDecoration('Goal Title *', Icons.title),
                    style: GoogleFonts.outfit(color: const Color(0xFF2F3437)),
                    validator: (val) => val == null || val.trim().isEmpty ? 'Please enter a title' : null,
                    onSaved: (val) => _title = val?.trim() ?? '',
                  ),
                  const SizedBox(height: 16),

                  // Description field
                  TextFormField(
                    initialValue: _description,
                    decoration: _inputDecoration('Description', Icons.description_outlined),
                    style: GoogleFonts.outfit(color: const Color(0xFF2F3437)),
                    maxLines: 2,
                    onSaved: (val) => _description = val?.trim(),
                  ),
                  const SizedBox(height: 16),

                  // Category
                  DropdownButtonFormField<String>(
                    initialValue: _category,
                    dropdownColor: const Color(0xFFFCFBF8),
                    decoration: _inputDecoration('Category', Icons.category_outlined),
                    style: GoogleFonts.outfit(color: const Color(0xFF2F3437), fontSize: 13),
                    items: _categories.map((c) {
                      return DropdownMenuItem(
                        value: c,
                        child: Text(c, style: GoogleFonts.outfit(color: const Color(0xFF2F3437))),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _category = val);
                    },
                  ),
                  const SizedBox(height: 16),

                  // Duration Type
                  DropdownButtonFormField<String>(
                    initialValue: _type,
                    dropdownColor: const Color(0xFFFCFBF8),
                    decoration: _inputDecoration('Duration Type', Icons.timer_outlined),
                    style: GoogleFonts.outfit(color: const Color(0xFF2F3437), fontSize: 13),
                    items: _types.map((t) {
                      return DropdownMenuItem(
                        value: t,
                        child: Text(t, style: GoogleFonts.outfit(color: const Color(0xFF2F3437))),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _type = val);
                    },
                  ),
                  const SizedBox(height: 16),

                  // Target Date
                  InkWell(
                    onTap: _selectTargetDate,
                    child: InputDecorator(
                      decoration: _inputDecoration('Target Date', Icons.calendar_today),
                      child: Text(
                        '${_targetDate.day}/${_targetDate.month}/${_targetDate.year}',
                        style: GoogleFonts.outfit(color: const Color(0xFF2F3437), fontSize: 13),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Priority
                  DropdownButtonFormField<String>(
                    initialValue: _priority,
                    dropdownColor: const Color(0xFFFCFBF8),
                    decoration: _inputDecoration('Priority', Icons.flag_outlined),
                    style: GoogleFonts.outfit(color: const Color(0xFF2F3437), fontSize: 13),
                    items: _priorities.map((p) {
                      return DropdownMenuItem(
                        value: p,
                        child: Text(p, style: GoogleFonts.outfit(color: const Color(0xFF2F3437))),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _priority = val);
                    },
                  ),
                  
                  // Additional Edit Fields (Status, Slider, Notes)
                  if (isEdit) ...[
                    const SizedBox(height: 20),
                    const Divider(color: Color(0xFFEAE4D8), height: 1),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _status,
                      dropdownColor: const Color(0xFFFCFBF8),
                      decoration: _inputDecoration('Status', Icons.check_circle_outline),
                      style: GoogleFonts.outfit(color: const Color(0xFF2F3437), fontSize: 13),
                      items: _statuses.map((s) {
                        return DropdownMenuItem(
                          value: s,
                          child: Text(s, style: GoogleFonts.outfit(color: const Color(0xFF2F3437))),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _status = val;
                            if (val == 'Completed') {
                              _progressPercentage = 100;
                            }
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Progress: $_progressPercentage%',
                          style: GoogleFonts.outfit(color: const Color(0xFF6F746B), fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                        Slider(
                          value: _progressPercentage.toDouble(),
                          min: 0,
                          max: 100,
                          divisions: 10,
                          activeColor: const Color(0xFFA7BC73),
                          inactiveColor: const Color(0xFFEAE4D8),
                          onChanged: (val) {
                            setState(() {
                              _progressPercentage = val.toInt();
                              if (_progressPercentage == 100) {
                                _status = 'Completed';
                              } else if (_progressPercentage > 0 && _status == 'Not Started') {
                                _status = 'In Progress';
                              }
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      initialValue: _notes,
                      decoration: _inputDecoration('Notes / Remarks', Icons.note_alt_outlined),
                      style: GoogleFonts.outfit(color: const Color(0xFF2F3437)),
                      maxLines: 2,
                      onSaved: (val) => _notes = val?.trim(),
                    ),
                  ],
                  
                  const SizedBox(height: 28),
                  
                  // Submit Button
                  ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFA7BC73),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      isEdit ? 'Save Changes' : 'Create Goal',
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
      labelStyle: GoogleFonts.outfit(color: const Color(0xFF6F746B), fontSize: 12),
      prefixIcon: Icon(icon, color: const Color(0xFFA7BC73), size: 18),
      filled: true,
      fillColor: const Color(0xFFFCFBF8),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFEAE4D8)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFA7BC73), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }
}
