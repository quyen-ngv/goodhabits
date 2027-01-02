import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/memory_repository.dart';
import '../../../domain/models/memory.dart';
import '../../../l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_toast.dart';

/// Opens what [companionName] remembers as a sheet from the bottom.
Future<void> showMemoriesSheet(
  BuildContext context, {
  required String companionName,
}) {
  final memories = context.read<MemoryRepository>();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => MemoriesSheet(
      title: AppLocalizations.of(context).memoriesTitle(companionName),
      load: memories.all,
      delete: memories.delete,
      restore: (memory) => memories.add(memory.fact),
    ),
  );
}

/// What the companion remembers about the user, each of which can be
/// taken away again.
class MemoriesSheet extends StatefulWidget {
  const MemoriesSheet({
    super.key,
    required this.title,
    required this.load,
    required this.delete,
    required this.restore,
  });

  final String title;
  final Future<List<Memory>> Function() load;
  final Future<void> Function(int memoryId) delete;
  final Future<void> Function(Memory memory) restore;

  @override
  State<MemoriesSheet> createState() => _MemoriesSheetState();
}

class _MemoriesSheetState extends State<MemoriesSheet> {
  List<Memory>? _memories;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final memories = await widget.load();
    if (mounted) setState(() => _memories = memories);
  }

  Future<void> _delete(Memory memory) async {
    final l10n = AppLocalizations.of(context);
    final toast = AppToast.of(context);
    await widget.delete(memory.id);
    await _reload();
    toast.show(
      l10n.itemDeleted,
      icon: LucideIcons.trash,
      actionLabel: l10n.undo,
      onAction: () async {
        await widget.restore(memory);
        await _reload();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final memories = _memories;
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Text(widget.title, style: theme.textTheme.titleLarge),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (memories == null)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (memories.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  l10n.memoriesEmpty,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  itemCount: memories.length,
                  itemBuilder: (context, index) {
                    final memory = memories[index];
                    return ListTile(
                      key: ValueKey(memory.id),
                      title: Text(memory.fact),
                      trailing: IconButton(
                        tooltip: l10n.delete,
                        icon: const Icon(LucideIcons.x),
                        onPressed: () => _delete(memory),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
