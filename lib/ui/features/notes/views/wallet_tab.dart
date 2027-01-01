import 'dart:io';

import 'package:flutter/material.dart';

import '../../plan/plan_gate.dart';
import '../../../../domain/models/wallet_item.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/centered_message.dart';
import '../view_models/wallet_view_model.dart';

/// Photos to have at hand: ID cards, tickets, notes on paper. Each has a
/// name, so it is found by typing a word of it.
class WalletTab extends StatelessWidget {
  const WalletTab({super.key, required this.viewModel});

  final WalletViewModel viewModel;

  Future<void> _add(BuildContext context, {required bool fromCamera}) async {
    if (!mayAdd(context)) return;
    final path = await viewModel.pick(fromCamera: fromCamera);
    if (path == null || !context.mounted) return;
    final title = await _askName(context, initial: '');
    if (title == null) return;
    await viewModel.add(sourcePath: path, title: title);
  }

  void _open(BuildContext context, WalletItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _PhotoScreen(viewModel: viewModel, item: item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      children: [
        Expanded(
          child: ListenableBuilder(
            listenable: viewModel,
            builder: (context, _) {
              if (viewModel.isLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (viewModel.hasError) {
                return CenteredMessage(
                  title: l10n.loadError,
                  action: TextButton(
                    onPressed: viewModel.load,
                    child: Text(l10n.retry),
                  ),
                );
              }
              if (viewModel.isEmpty) {
                return CenteredMessage(
                  title: l10n.walletEmptyTitle,
                  body: l10n.walletEmptyBody,
                );
              }
              final items = viewModel.items;
              return CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.sm,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: TextField(
                        textInputAction: TextInputAction.search,
                        decoration: InputDecoration(
                          hintText: l10n.walletSearch,
                          prefixIcon: const Icon(Icons.search_rounded),
                        ),
                        onChanged: viewModel.search,
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    sliver: SliverGrid.builder(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 240,
                            mainAxisSpacing: AppSpacing.sm + AppSpacing.xs,
                            crossAxisSpacing: AppSpacing.sm + AppSpacing.xs,
                            childAspectRatio: 0.95,
                          ),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return _PhotoCard(
                          key: ValueKey(item.id),
                          item: item,
                          onTap: () => _open(context, item),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.xs,
          ),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _add(context, fromCamera: true),
                  icon: const Icon(Icons.photo_camera_rounded),
                  label: Text(l10n.walletCamera),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => _add(context, fromCamera: false),
                  icon: const Icon(Icons.photo_library_rounded),
                  label: Text(l10n.walletGallery),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Text(
            l10n.walletPrivate,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}

/// Asks what to call a photo. Null when the user backed out.
Future<String?> _askName(BuildContext context, {required String initial}) {
  final l10n = AppLocalizations.of(context);
  return showTextDialog(
    context,
    icon: Icons.badge_outlined,
    title: l10n.walletNameLabel,
    hint: l10n.walletNameHint,
    initial: initial,
    confirmLabel: l10n.saveItem,
  );
}

class _PhotoCard extends StatelessWidget {
  const _PhotoCard({super.key, required this.item, required this.onTap});

  final WalletItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Image.file(
                File(item.path),
                fit: BoxFit.cover,
                // Small in memory: the card is a thumbnail.
                cacheWidth: 480,
                errorBuilder: (_, _, _) => Icon(
                  Icons.broken_image_rounded,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm + AppSpacing.xs,
                vertical: AppSpacing.sm,
              ),
              child: Text(
                item.title.isEmpty
                    ? MaterialLocalizations.of(
                        context,
                      ).formatMediumDate(item.createdAt)
                    : item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One photo, full screen, to zoom into, rename or delete.
class _PhotoScreen extends StatefulWidget {
  const _PhotoScreen({required this.viewModel, required this.item});

  final WalletViewModel viewModel;
  final WalletItem item;

  @override
  State<_PhotoScreen> createState() => _PhotoScreenState();
}

class _PhotoScreenState extends State<_PhotoScreen> {
  late String _title = widget.item.title;
  late WalletItem _item = widget.item;

  Future<void> _edit() async {
    final edited = await widget.viewModel.edit(
      _item,
      title: AppLocalizations.of(context).walletEditPhoto,
    );
    if (edited != null && mounted) setState(() => _item = edited);
  }

  Future<void> _rename() async {
    final title = await _askName(context, initial: _title);
    if (title == null || title.trim().isEmpty) return;
    await widget.viewModel.rename(_item, title);
    if (mounted) setState(() => _title = title.trim());
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final isSure = await showConfirmDialog(
      context,
      icon: Icons.delete_outline_rounded,
      title: l10n.walletDeleteQuestion,
      confirmLabel: l10n.delete,
      isDestructive: true,
    );
    if (!isSure) return;
    await widget.viewModel.delete(_item);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(_title),
        actions: [
          IconButton(
            tooltip: l10n.walletEditPhoto,
            icon: const Icon(Icons.crop_rotate_rounded),
            onPressed: _edit,
          ),
          IconButton(
            tooltip: l10n.editItem,
            icon: const Icon(Icons.edit_rounded),
            onPressed: _rename,
          ),
          IconButton(
            tooltip: l10n.delete,
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: _delete,
          ),
        ],
      ),
      body: InteractiveViewer(
        maxScale: 6,
        child: Center(
          child: Image.file(
            File(_item.path),
            // A photo that did not come along to a new phone.
            errorBuilder: (_, _, _) => const Icon(
              Icons.broken_image_outlined,
              color: Colors.white54,
              size: 48,
            ),
          ),
        ),
      ),
    );
  }
}
