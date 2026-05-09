import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../controllers/notes_controller.dart';
import '../widgets/error_view.dart';
import '../widgets/history_list.dart';
import '../widgets/input_field.dart';

class AiNotesPage extends ConsumerStatefulWidget {
  const AiNotesPage({super.key});

  @override
  ConsumerState<AiNotesPage> createState() => _AiNotesPageState();
}

class _AiNotesPageState extends ConsumerState<AiNotesPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    await ref.read(notesControllerProvider.notifier).generateSummary(text);
  }

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear history?'),
        content: const Text('All saved summaries will be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(notesControllerProvider.notifier).clearHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notesControllerProvider);
    final isLoading = state.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Notes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            tooltip: 'Clear history',
            onPressed: state.value?.isNotEmpty == true ? _confirmClear : null,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InputField(
              controller: _controller,
              enabled: !isLoading,
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: isLoading ? null : _generate,
              icon: isLoading
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome),
              label: Text(isLoading ? 'Generating…' : 'Generate Summary'),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            Text(
              'Recent summaries',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Expanded(
              child: state.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (err, _) => ErrorView(
                  error: err,
                  onRetry: _generate,
                ),
                data: (notes) => HistoryList(notes: notes),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
