import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../../core/models/memory.dart';
import '../../core/providers/memory_provider.dart';
import '../../core/router/app_router.dart';
import '../../core/services/gemini_service.dart';
import '../../shared/widgets/app_loading.dart';

class AddMemoryScreen extends ConsumerStatefulWidget {
  final String? editId;

  const AddMemoryScreen({super.key, this.editId});

  @override
  ConsumerState<AddMemoryScreen> createState() => _AddMemoryScreenState();
}

class _AddMemoryScreenState extends ConsumerState<AddMemoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final _locationNameController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  Mood _selectedMood = Mood.happy;
  MemoryCategory _selectedCategory = MemoryCategory.personal;
  String? _photoBase64;
  double? _latitude;
  double? _longitude;
  String _aiStory = '';
  bool _isGenerating = false;
  bool _isSaving = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadEditData());
  }

  void _loadEditData() {
    if (widget.editId != null) {
      final memory = ref.read(memoryByIdProvider(widget.editId!));
      if (memory != null) {
        setState(() {
          _isEditing = true;
          _titleController.text = memory.title;
          _notesController.text = memory.notes;
          _locationNameController.text = memory.locationName;
          _selectedDate = memory.dateTime;
          _selectedMood = memory.mood;
          _selectedCategory = memory.category;
          _photoBase64 = memory.photoBase64;
          _latitude = memory.latitude;
          _longitude = memory.longitude;
          _aiStory = memory.aiStory;
        });
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _locationNameController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 80,
    );
    if (xFile == null) return;
    final bytes = await xFile.readAsBytes();
    setState(() => _photoBase64 = base64Encode(bytes));
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (date == null) return;
    if (!mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDate),
    );
    if (!mounted) return;
    setState(() {
      _selectedDate = DateTime(
        date.year,
        date.month,
        date.day,
        time?.hour ?? _selectedDate.hour,
        time?.minute ?? _selectedDate.minute,
      );
    });
  }

  Future<void> _pickLocation() async {
    final result = await context.push<Map<String, dynamic>>(
      AppRoutes.locationPicker,
      extra: {
        'lat': _latitude,
        'lng': _longitude,
        'name': _locationNameController.text,
      },
    );
    if (result != null) {
      setState(() {
        _latitude = result['lat'] as double?;
        _longitude = result['lng'] as double?;
        _locationNameController.text = result['name'] as String? ?? '';
      });
    }
  }

  Future<void> _generateStory() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title first.')),
      );
      return;
    }
    setState(() => _isGenerating = true);
    try {
      final story = await GeminiService.generateStory(
        title: _titleController.text.trim(),
        notes: _notesController.text.trim(),
        mood: _selectedMood,
        category: _selectedCategory,
        locationName: _locationNameController.text.trim(),
        dateTime: _selectedDate,
      );
      setState(() => _aiStory = story);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not generate story: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);

    try {
      final memory = Memory(
        id: widget.editId ?? const Uuid().v4(),
        title: _titleController.text.trim(),
        notes: _notesController.text.trim(),
        aiStory: _aiStory,
        dateTime: _selectedDate,
        mood: _selectedMood,
        category: _selectedCategory,
        photoBase64: _photoBase64,
        locationName: _locationNameController.text.trim(),
        latitude: _latitude,
        longitude: _longitude,
        createdAt: _isEditing
            ? ref.read(memoryByIdProvider(widget.editId!))?.createdAt ??
                DateTime.now()
            : DateTime.now(),
      );

      if (_isEditing) {
        await ref.read(memoryProvider.notifier).updateMemory(memory);
      } else {
        await ref.read(memoryProvider.notifier).addMemory(memory);
      }

      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving memory: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return LoadingOverlay(
      isLoading: _isSaving,
      message: 'Saving your memory…',
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => context.pop(),
          ),
          title: Text(_isEditing ? 'Edit Memory' : 'New Memory'),
          actions: [
            TextButton(
              onPressed: _isSaving ? null : _save,
              child: Text(
                _isEditing ? 'Update' : 'Save',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
            children: [
              // Photo section
              GestureDetector(
                onTap: _pickPhoto,
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF1A1625)
                        : theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: theme.colorScheme.primary.withOpacity(0.2),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _photoBase64 != null
                      ? Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.memory(
                              base64Decode(_photoBase64!),
                              fit: BoxFit.cover,
                            ),
                            Positioned(
                              top: 12,
                              right: 12,
                              child: GestureDetector(
                                onTap: () =>
                                    setState(() => _photoBase64 = null),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close,
                                      color: Colors.white, size: 18),
                                ),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 40,
                              color: theme.colorScheme.primary.withOpacity(0.5),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Add a Photo',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.primary
                                    .withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                ),
              ).animate().fadeIn(delay: 50.ms),
              const SizedBox(height: 24),

              // Title
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Memory Title',
                  hintText: 'Give this moment a name…',
                ),
                style: GoogleFonts.playfairDisplay(fontSize: 18),
                textCapitalization: TextCapitalization.sentences,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Title is required' : null,
              ).animate().fadeIn(delay: 100.ms),
              const SizedBox(height: 16),

              // Notes
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Personal Notes',
                  hintText: 'What happened? How did it feel?',
                  alignLabelWithHint: true,
                ),
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
              ).animate().fadeIn(delay: 150.ms),
              const SizedBox(height: 16),

              // Date picker
              InkWell(
                onTap: _pickDate,
                borderRadius: BorderRadius.circular(16),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date & Time',
                    prefixIcon: Icon(Icons.calendar_today_outlined),
                  ),
                  child: Text(
                    DateFormat('EEEE, MMMM d, yyyy · h:mm a')
                        .format(_selectedDate),
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ).animate().fadeIn(delay: 200.ms),
              const SizedBox(height: 16),

              // Location picker
              InkWell(
                onTap: _pickLocation,
                borderRadius: BorderRadius.circular(16),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Location',
                    prefixIcon: Icon(Icons.location_on_outlined),
                    hintText: 'Tap to pick a location',
                  ),
                  child: Text(
                    _locationNameController.text.isEmpty
                        ? 'Tap to pick a location'
                        : _locationNameController.text,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: _locationNameController.text.isEmpty
                          ? theme.colorScheme.onSurface.withOpacity(0.4)
                          : null,
                    ),
                  ),
                ),
              ).animate().fadeIn(delay: 250.ms),
              const SizedBox(height: 24),

              // Mood selector
              _SectionHeader(label: 'How did you feel?'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: Mood.values.map((mood) {
                  final selected = _selectedMood == mood;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedMood = mood),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${mood.emoji} ${mood.label}',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? theme.colorScheme.onPrimary
                              : theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ).animate().fadeIn(delay: 300.ms),
              const SizedBox(height: 24),

              // Category selector
              _SectionHeader(label: 'Category'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: MemoryCategory.values.map((cat) {
                  final selected = _selectedCategory == cat;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected
                            ? theme.colorScheme.secondary
                            : theme.colorScheme.secondary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${cat.emoji} ${cat.label}',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: selected
                              ? theme.colorScheme.onSecondary
                              : theme.colorScheme.secondary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ).animate().fadeIn(delay: 350.ms),
              const SizedBox(height: 32),

              // AI Story section
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: theme.colorScheme.primary.withOpacity(0.15),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text('✨', style: TextStyle(fontSize: 20)),
                        const SizedBox(width: 8),
                        Text(
                          'Documentary Story',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const Spacer(),
                        if (GeminiService.isMockMode)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.amber.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'MOCK',
                              style: GoogleFonts.inter(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: Colors.amber.shade700,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (_isGenerating)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: Column(
                            children: [
                              CircularProgressIndicator(strokeWidth: 2),
                              SizedBox(height: 12),
                              Text('Crafting your story…'),
                            ],
                          ),
                        ),
                      )
                    else if (_aiStory.isNotEmpty)
                      Text(
                        _aiStory,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 14,
                          height: 1.8,
                          fontStyle: FontStyle.italic,
                          color:
                              theme.colorScheme.onSurface.withOpacity(0.8),
                        ),
                      )
                    else
                      Text(
                        'Generate a cinematic story from your memory using AI.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color:
                              theme.colorScheme.onSurface.withOpacity(0.5),
                        ),
                      ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _isGenerating ? null : _generateStory,
                        icon: const Icon(Icons.auto_awesome, size: 18),
                        label: Text(_aiStory.isEmpty
                            ? 'Generate Story'
                            : 'Regenerate'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: theme.colorScheme.primary,
                          side: BorderSide(
                            color:
                                theme.colorScheme.primary.withOpacity(0.5),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 400.ms),
              const SizedBox(height: 32),

              // Save button
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: Icon(_isEditing ? Icons.check : Icons.bookmark_add),
                  label: Text(_isEditing ? 'Update Memory' : 'Save Memory'),
                ),
              ).animate().fadeIn(delay: 450.ms),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;

  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      label.toUpperCase(),
      style: GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.5,
        color: theme.colorScheme.primary,
      ),
    );
  }
}
