import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:intl/intl.dart';
import '../../core/models/memory.dart';
import '../../core/providers/memory_provider.dart';
import '../../shared/widgets/empty_state.dart';

class MemoriesMapScreen extends ConsumerStatefulWidget {
  const MemoriesMapScreen({super.key});

  @override
  ConsumerState<MemoriesMapScreen> createState() => _MemoriesMapScreenState();
}

class _MemoriesMapScreenState extends ConsumerState<MemoriesMapScreen> {
  Memory? _selected;

  @override
  Widget build(BuildContext context) {
    final memories = ref.watch(memoryProvider);
    final theme = Theme.of(context);

    final pinned = memories
        .where((m) => m.latitude != null && m.longitude != null)
        .toList();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
        title: const Text('Memory Map'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${pinned.length} pinned',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: pinned.isEmpty
          ? EmptyState(
              emoji: '🗺️',
              title: 'No locations yet',
              subtitle:
                  'Add locations to your memories and they\'ll appear as pins on this map.',
            )
          : Stack(
              children: [
                FlutterMap(
                  options: MapOptions(
                    initialCenter: _centerOf(pinned),
                    initialZoom: 3,
                    onTap: (_, __) => setState(() => _selected = null),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.lifedocumenter.app',
                    ),
                    MarkerLayer(
                      markers: pinned.map((memory) {
                        final isSelected = _selected?.id == memory.id;
                        return Marker(
                          point: LatLng(
                              memory.latitude!, memory.longitude!),
                          width: isSelected ? 64 : 48,
                          height: isSelected ? 64 : 48,
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selected = memory),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.secondary,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: (isSelected
                                            ? theme.colorScheme.primary
                                            : theme.colorScheme.secondary)
                                        .withOpacity(0.45),
                                    blurRadius: 12,
                                    spreadRadius: 2,
                                  ),
                                ],
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2.5,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  memory.category.emoji,
                                  style: TextStyle(
                                      fontSize: isSelected ? 22 : 18),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
                // Bottom card for selected memory
                if (_selected != null)
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 32,
                    child: _MemoryMapCard(
                      memory: _selected!,
                      onTap: () =>
                          context.push('/memory/${_selected!.id}'),
                      onClose: () => setState(() => _selected = null),
                    ),
                  ),
              ],
            ),
    );
  }

  LatLng _centerOf(List<Memory> memories) {
    if (memories.isEmpty) return const LatLng(48.8566, 2.3522);
    final avgLat =
        memories.map((m) => m.latitude!).reduce((a, b) => a + b) /
            memories.length;
    final avgLng =
        memories.map((m) => m.longitude!).reduce((a, b) => a + b) /
            memories.length;
    return LatLng(avgLat, avgLng);
  }
}

class _MemoryMapCard extends StatelessWidget {
  final Memory memory;
  final VoidCallback onTap;
  final VoidCallback onClose;

  const _MemoryMapCard({
    required this.memory,
    required this.onTap,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Uint8List? imageBytes;
    if (memory.photoBase64 != null && memory.photoBase64!.isNotEmpty) {
      try {
        imageBytes = base64Decode(memory.photoBase64!);
      } catch (_) {}
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A1625) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(20)),
              child: imageBytes != null
                  ? Image.memory(
                      imageBytes,
                      width: 90,
                      height: 90,
                      fit: BoxFit.cover,
                    )
                  : Container(
                      width: 90,
                      height: 90,
                      color: theme.colorScheme.primary.withOpacity(0.1),
                      child: Center(
                        child: Text(
                          memory.category.emoji,
                          style: const TextStyle(fontSize: 32),
                        ),
                      ),
                    ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      memory.title,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      memory.locationName,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.5),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('MMM d, yyyy').format(memory.dateTime),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Column(
              children: [
                IconButton(
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: onClose,
                  color: theme.colorScheme.onSurface.withOpacity(0.4),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_forward_ios, size: 16),
                  onPressed: onTap,
                  color: theme.colorScheme.primary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
