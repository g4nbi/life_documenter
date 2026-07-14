import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/providers/memory_provider.dart';

class MemoryDetailScreen extends ConsumerWidget {
  final String memoryId;

  const MemoryDetailScreen({super.key, required this.memoryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memory = ref.watch(memoryByIdProvider(memoryId));
    final theme = Theme.of(context);

    if (memory == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🌫️', style: TextStyle(fontSize: 48)),
              const SizedBox(height: 16),
              Text('Memory not found',
                  style: theme.textTheme.titleMedium),
            ],
          ),
        ),
      );
    }

    Uint8List? imageBytes;
    if (memory.photoBase64 != null && memory.photoBase64!.isNotEmpty) {
      try {
        imageBytes = base64Decode(memory.photoBase64!);
      } catch (_) {}
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: imageBytes != null ? 320 : 0,
            pinned: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new),
              onPressed: () => context.pop(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => context.push('/edit/${memory.id}'),
              ),
            ],
            flexibleSpace: imageBytes != null
                ? FlexibleSpaceBar(
                    background: Image.memory(
                      imageBytes,
                      fit: BoxFit.cover,
                    ),
                  )
                : null,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category + mood
                  Wrap(
                    spacing: 8,
                    children: [
                      _DetailChip(
                        label:
                            '${memory.category.emoji} ${memory.category.label}',
                        color: theme.colorScheme.primary.withOpacity(0.12),
                        textColor: theme.colorScheme.primary,
                      ),
                      _DetailChip(
                        label: '${memory.mood.emoji} ${memory.mood.label}',
                        color: theme.colorScheme.secondary.withOpacity(0.12),
                        textColor: theme.colorScheme.secondary,
                      ),
                    ],
                  ).animate().fadeIn(delay: 100.ms),
                  const SizedBox(height: 16),
                  // Title
                  Text(
                    memory.title,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                      height: 1.25,
                    ),
                  ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.1),
                  const SizedBox(height: 16),
                  // Meta
                  _MetaRow(
                    icon: Icons.calendar_today_outlined,
                    text: DateFormat('EEEE, MMMM d, yyyy · h:mm a')
                        .format(memory.dateTime),
                  ).animate().fadeIn(delay: 200.ms),
                  if (memory.locationName.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    _MetaRow(
                      icon: Icons.location_on_outlined,
                      text: memory.locationName,
                    ).animate().fadeIn(delay: 250.ms),
                  ],
                  const SizedBox(height: 28),
                  // Divider
                  Divider(
                    color: theme.colorScheme.onSurface.withOpacity(0.1),
                  ).animate().fadeIn(delay: 300.ms),
                  const SizedBox(height: 24),
                  if (memory.notes.isNotEmpty) ...[
                    _SectionLabel(label: 'Personal Notes'),
                    const SizedBox(height: 12),
                    Text(
                      memory.notes,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color:
                            theme.colorScheme.onSurface.withOpacity(0.8),
                        height: 1.7,
                      ),
                    ).animate().fadeIn(delay: 350.ms),
                    const SizedBox(height: 32),
                  ],
                  if (memory.aiStory.isNotEmpty) ...[
                    _SectionLabel(label: 'Documentary Story'),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: theme.colorScheme.primary.withOpacity(0.15),
                        ),
                      ),
                      child: Text(
                        memory.aiStory,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 16,
                          height: 1.85,
                          color: theme.colorScheme.onSurface.withOpacity(0.85),
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.1),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailChip extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;

  const _DetailChip({
    required this.label,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MetaRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 16,
            color: theme.colorScheme.onSurface.withOpacity(0.45)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;

  const _SectionLabel({required this.label});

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
