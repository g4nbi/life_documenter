import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/models/memory.dart';
import '../../core/providers/memory_provider.dart';
import '../../core/router/app_router.dart';
import '../../shared/widgets/empty_state.dart';
import 'widgets/memory_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Memory> _filtered(List<Memory> memories) {
    if (_searchQuery.isEmpty) return memories;
    final q = _searchQuery.toLowerCase();
    return memories.where((m) {
      return m.title.toLowerCase().contains(q) ||
          m.notes.toLowerCase().contains(q) ||
          m.locationName.toLowerCase().contains(q) ||
          m.category.label.toLowerCase().contains(q) ||
          m.mood.label.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _deleteMemory(BuildContext context, String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Delete Memory',
          style: GoogleFonts.playfairDisplay(fontWeight: FontWeight.w600),
        ),
        content: const Text(
          'This memory will be permanently deleted. This action cannot be undone.',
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
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(memoryProvider.notifier).deleteMemory(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final memories = ref.watch(memoryProvider);
    final theme = Theme.of(context);
    final filtered = _filtered(memories);

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            expandedHeight: 140,
            floating: true,
            snap: true,
            pinned: false,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              title: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Life Documenter',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    '${memories.length} ${memories.length == 1 ? 'memory' : 'memories'}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.map_outlined),
                tooltip: 'Memories Map',
                onPressed: () => context.push(AppRoutes.memoriesMap),
              ),
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                tooltip: 'Settings',
                onPressed: () => context.push(AppRoutes.settings),
              ),
            ],
          ),
        ],
        body: memories.isEmpty
            ? EmptyState(
                emoji: '📷',
                title: 'No memories yet',
                subtitle:
                    'Start documenting the moments that matter to you.',
                actionLabel: 'Add First Memory',
                onAction: () => context.push(AppRoutes.addMemory),
              )
            : CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (v) =>
                            setState(() => _searchQuery = v),
                        decoration: InputDecoration(
                          hintText: 'Search memories…',
                          prefixIcon: const Icon(Icons.search, size: 20),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _searchQuery = '');
                                  },
                                )
                              : null,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                      ),
                    ),
                  ),
                  if (filtered.isEmpty && _searchQuery.isNotEmpty)
                    SliverFillRemaining(
                      child: EmptyState(
                        emoji: '🔍',
                        title: 'Nothing found',
                        subtitle:
                            'Try searching with a different word or phrase.',
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final memory = filtered[index];
                            return MemoryCard(
                              memory: memory,
                              index: index,
                              onTap: () =>
                                  context.push('/memory/${memory.id}'),
                              onDelete: () =>
                                  _deleteMemory(context, memory.id),
                            );
                          },
                          childCount: filtered.length,
                        ),
                      ),
                    ),
                ],
              ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.addMemory),
        icon: const Icon(Icons.add),
        label: const Text('Add Memory'),
      ).animate().scale(delay: 400.ms, curve: Curves.elasticOut),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) {
          if (i == 1) {
            context.push(AppRoutes.memoriesMap);
          } else if (i == 2) {
            context.push(AppRoutes.settings);
          } else {
            setState(() => _selectedIndex = i);
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Timeline',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.map_outlined),
            activeIcon: Icon(Icons.map),
            label: 'Map',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined),
            activeIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
