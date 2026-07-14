import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/providers/memory_provider.dart';
import '../../core/providers/settings_provider.dart';
import '../../core/services/gemini_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final memories = ref.watch(memoryProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 48),
        children: [
          // App info card
          _SettingsCard(
            children: [
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Center(
                      child: Text('🎬', style: TextStyle(fontSize: 28)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Life Documenter',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Version 1.0.0',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ).animate().fadeIn(delay: 50.ms),
          const SizedBox(height: 12),

          // Stats
          _SettingsCard(
            children: [
              _SettingsSectionTitle(label: 'Your Stats'),
              const SizedBox(height: 16),
              Row(
                children: [
                  _StatTile(
                    value: '${memories.length}',
                    label: 'Memories',
                    emoji: '📖',
                  ),
                  const SizedBox(width: 12),
                  _StatTile(
                    value:
                        '${memories.where((m) => m.latitude != null).length}',
                    label: 'Pinned',
                    emoji: '📍',
                  ),
                  const SizedBox(width: 12),
                  _StatTile(
                    value:
                        '${memories.where((m) => m.photoBase64 != null).length}',
                    label: 'Photos',
                    emoji: '📷',
                  ),
                ],
              ),
            ],
          ).animate().fadeIn(delay: 100.ms),
          const SizedBox(height: 12),

          // Appearance
          _SettingsCard(
            children: [
              _SettingsSectionTitle(label: 'Appearance'),
              const SizedBox(height: 12),
              ...ThemeMode.values.map((mode) {
                final labels = {
                  ThemeMode.system: 'System Default',
                  ThemeMode.light: 'Light Mode',
                  ThemeMode.dark: 'Dark Mode',
                };
                final icons = {
                  ThemeMode.system: Icons.brightness_auto_outlined,
                  ThemeMode.light: Icons.light_mode_outlined,
                  ThemeMode.dark: Icons.dark_mode_outlined,
                };
                return RadioListTile<ThemeMode>(
                  value: mode,
                  groupValue: settings.themeMode,
                  onChanged: (v) {
                    if (v != null) {
                      ref.read(settingsProvider.notifier).setThemeMode(v);
                    }
                  },
                  title: Text(
                    labels[mode]!,
                    style: theme.textTheme.bodyMedium,
                  ),
                  secondary: Icon(
                    icons[mode]!,
                    color: theme.colorScheme.primary,
                  ),
                  contentPadding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                );
              }),
            ],
          ).animate().fadeIn(delay: 150.ms),
          const SizedBox(height: 12),

          // AI / Gemini
          _SettingsCard(
            children: [
              _SettingsSectionTitle(label: 'AI Integration'),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('✨', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Gemini API',
                            style: theme.textTheme.titleSmall),
                        Text(
                          GeminiService.isMockMode
                              ? 'Running in mock mode — set GEMINI_API_KEY env variable to enable real AI stories.'
                              : 'Connected — real AI stories enabled.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color:
                                theme.colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: GeminiService.isMockMode
                          ? Colors.amber.withOpacity(0.2)
                          : Colors.green.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      GeminiService.isMockMode ? 'Mock' : 'Live',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: GeminiService.isMockMode
                            ? Colors.amber.shade700
                            : Colors.green.shade700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.primary.withOpacity(0.12),
                  ),
                ),
                child: Text(
                  'To enable Gemini AI stories, set the environment variable:\n\nGEMINI_API_KEY=your_key_here\n\nThen rebuild the app with:\nflutter run --dart-define=GEMINI_API_KEY=your_key',
                  style: GoogleFonts.robotoMono(
                    fontSize: 12,
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ).animate().fadeIn(delay: 200.ms),
          const SizedBox(height: 12),

          // Danger zone
          _SettingsCard(
            children: [
              _SettingsSectionTitle(label: 'Data'),
              const SizedBox(height: 12),
              ListTile(
                leading: Icon(Icons.delete_forever_outlined,
                    color: theme.colorScheme.error),
                title: Text(
                  'Delete All Memories',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
                subtitle: Text(
                  'Permanently removes all saved data',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error.withOpacity(0.7),
                  ),
                ),
                onTap: () => _confirmDeleteAll(context, ref),
                contentPadding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ],
          ).animate().fadeIn(delay: 250.ms),
          const SizedBox(height: 24),
          Text(
            'All data stored locally on your device.\nNo cloud sync. No tracking.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withOpacity(0.4),
              height: 1.6,
            ),
          ).animate().fadeIn(delay: 300.ms),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteAll(BuildContext context, WidgetRef ref) async {
    final memories = ref.read(memoryProvider);
    if (memories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No memories to delete.')),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Delete Everything?',
          style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w700),
        ),
        content: Text(
          'This will permanently delete all ${memories.length} memories. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final notifier = ref.read(memoryProvider.notifier);
      for (final m in memories) {
        await notifier.deleteMemory(m.id);
      }
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All memories deleted.')),
        );
      }
    }
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;

  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1625) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

class _SettingsSectionTitle extends StatelessWidget {
  final String label;

  const _SettingsSectionTitle({required this.label});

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

class _StatTile extends StatelessWidget {
  final String value;
  final String label;
  final String emoji;

  const _StatTile({
    required this.value,
    required this.label,
    required this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withOpacity(0.06),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 6),
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withOpacity(0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
