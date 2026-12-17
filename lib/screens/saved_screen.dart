import 'package:material_ui/material_ui.dart';

import '../app_state.dart';
import '../theme.dart';
import '../units.dart';

/// Favorite unit pairs and recent conversions.
class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  bool _showHistory = false;

  Future<void> _confirmClear(AppState state) async {
    final clear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear history?'),
        content: const Text('All recent conversions will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (clear ?? false) {
      state.clearHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved'),
        actions: [
          if (_showHistory && state.history.isNotEmpty)
            IconButton(
              tooltip: 'Clear history',
              icon: const Icon(Icons.delete_sweep_rounded),
              onPressed: () => _confirmClear(state),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: false,
                    icon: const Icon(Icons.star_rounded),
                    label: Text('Favorites (${state.favorites.length})'),
                  ),
                  ButtonSegment(
                    value: true,
                    icon: const Icon(Icons.history_rounded),
                    label: Text('History (${state.history.length})'),
                  ),
                ],
                selected: {_showHistory},
                onSelectionChanged: (value) =>
                    setState(() => _showHistory = value.first),
              ),
            ),
          ),
          Expanded(
            child: _showHistory
                ? _HistoryList(state: state)
                : _FavoritesList(state: state),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF2A2560) : Brand.mist,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoritesList extends StatelessWidget {
  const _FavoritesList({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    if (state.favorites.isEmpty) {
      return const _EmptyState(
        icon: Icons.star_outline_rounded,
        title: 'No favorites yet',
        message: 'Tap the star on the converter to keep a pair of units here.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: state.favorites.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final favorite = state.favorites[index];
        final category = categoryNamed(favorite.category);
        return Dismissible(
          key: ValueKey(favorite.encode()),
          direction: DismissDirection.endToStart,
          background: const _DeleteBackground(),
          onDismissed: (_) => state.removeFavorite(favorite),
          child: _SavedCard(
            icon: category.icon,
            title: '${favorite.from}  →  ${favorite.to}',
            subtitle: category.name,
            onTap: () {
              state.tap();
              state.open(
                favorite.category,
                fromName: favorite.from,
                toName: favorite.to,
              );
              Navigator.of(context).maybePop();
            },
          ),
        );
      },
    );
  }
}

class _HistoryList extends StatelessWidget {
  const _HistoryList({required this.state});

  final AppState state;

  String _ago(DateTime time) {
    final minutes = DateTime.now().difference(time).inMinutes;
    if (minutes < 1) {
      return 'Just now';
    }
    if (minutes < 60) {
      return '$minutes min ago';
    }
    if (minutes < 1440) {
      return '${minutes ~/ 60} h ago';
    }
    return '${minutes ~/ 1440} d ago';
  }

  @override
  Widget build(BuildContext context) {
    if (state.history.isEmpty) {
      return const _EmptyState(
        icon: Icons.history_rounded,
        title: 'No history yet',
        message: 'Your recent conversions will show up here.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: state.history.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final entry = state.history[index];
        final category = categoryNamed(entry.category);
        final from = unitNamed(category, entry.from);
        final to = unitNamed(category, entry.to);
        if (from == null || to == null) {
          return const SizedBox.shrink();
        }
        final converter = AppState.preview(entry.input, from, to);
        return Dismissible(
          key: ValueKey(entry.time.microsecondsSinceEpoch),
          direction: DismissDirection.endToStart,
          background: const _DeleteBackground(),
          onDismissed: (_) => state.removeHistory(entry),
          child: _SavedCard(
            icon: category.icon,
            title:
                '${state.format(converter.$1)} ${from.symbol} = '
                '${state.format(converter.$2)} ${to.symbol}',
            subtitle: '${category.name} · ${_ago(entry.time)}',
            onTap: () {
              state.tap();
              state.open(
                entry.category,
                fromName: entry.from,
                toName: entry.to,
                withInput: entry.input,
              );
              Navigator.of(context).maybePop();
            },
          ),
        );
      },
    );
  }
}

class _SavedCard extends StatelessWidget {
  const _SavedCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2A2560) : Brand.mist,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: theme.colorScheme.primary),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Icon(
        Icons.delete_rounded,
        color: Theme.of(context).colorScheme.onErrorContainer,
      ),
    );
  }
}
