import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/time/today_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/success_check.dart';
import '../../logos/presentation/subscription_avatar.dart';
import '../../notifications/data/notification_providers.dart';
import '../../subscriptions/data/providers.dart';
import '../data/statement_providers.dart';
import '../domain/statement_candidate.dart';
import '../domain/statement_parser.dart';
import '../../../l10n/l10n.dart';

/// Kredi kartı ekstresi PDF'inden abonelikleri cihaz üzerinde topluca bulup
/// kullanıcının onayıyla kaydeden ekran.
class StatementImportPage extends ConsumerStatefulWidget {
  const StatementImportPage({super.key});

  @override
  ConsumerState<StatementImportPage> createState() =>
      _StatementImportPageState();
}

class _StatementImportPageState extends ConsumerState<StatementImportPage> {
  bool _loading = false;
  bool _saving = false;
  bool _hasScanned = false;
  List<StatementCandidate> _candidates = const [];
  Set<int> _selectedIndices = {};

  Future<void> _pickAndScan() async {
    if (_loading || _saving) return;
    setState(() => _loading = true);
    try {
      final bytes = await ref.read(pdfFilePickerProvider)();
      if (bytes == null || !mounted) return;
      final text = await _extractTextWithPasswordPrompt(bytes);
      if (text == null || !mounted) return;

      final today = ref.read(todayProvider);
      final parsed = parseStatement(text, fallbackDate: today);
      final existing =
          ref.read(subscriptionsProvider).asData?.value ??
          await ref.read(subscriptionRepositoryProvider).watchAll().first;
      final candidates = markExistingCandidates(parsed, existing);

      setState(() {
        _hasScanned = true;
        _candidates = candidates;
        _selectedIndices = {
          for (var i = 0; i < candidates.length; i++)
            if (!candidates[i].alreadyExists) i,
        };
      });
    } catch (error) {
      debugPrint('Ekstre okunamadı: $error');
      _showMessage(currentL10n.pdfUnreadable);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Şifreli banka ekstreleri için gerekirse kullanıcıdan PDF şifresi ister.
  Future<String?> _extractTextWithPasswordPrompt(Uint8List bytes) async {
    final extract = ref.read(pdfTextExtractorProvider);
    String? password;
    var wrongPassword = false;

    while (mounted) {
      try {
        return await extract(bytes, password: password);
      } on PdfPasswordRequiredException {
        if (!mounted) return null;
        setState(() => _loading = false);
        password = await _askPdfPassword(wrongPassword: wrongPassword);
        if (password == null || !mounted) return null;
        setState(() => _loading = true);
        wrongPassword = true;
      }
    }
    return null;
  }

  Future<String?> _askPdfPassword({required bool wrongPassword}) {
    return showDialog<String>(
      context: context,
      builder: (context) => _PdfPasswordDialog(wrongPassword: wrongPassword),
    );
  }

  void _toggleIndex(int index) {
    setState(() {
      if (_selectedIndices.contains(index)) {
        _selectedIndices = {..._selectedIndices}..remove(index);
      } else {
        _selectedIndices = {..._selectedIndices, index};
      }
    });
  }

  void _toggleSelectAll() {
    setState(() {
      if (_selectedIndices.length == _candidates.length) {
        _selectedIndices = {};
      } else {
        _selectedIndices = {for (var i = 0; i < _candidates.length; i++) i};
      }
    });
  }

  Future<void> _saveSelected() async {
    if (_saving || _selectedIndices.isEmpty) return;
    setState(() => _saving = true);
    try {
      final repo = ref.read(subscriptionRepositoryProvider);
      final notifications = ref.read(notificationServiceProvider);
      final indices = _selectedIndices.toList()..sort();
      for (final i in indices) {
        await repo.add(_candidates[i].toSubscription());
      }
      await notifications.requestPermission().catchError((_) => false);
      if (!mounted) return;
      await showSuccessCheck(context);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (error) {
      debugPrint('Abonelikler kaydedilemedi: $error');
      _showMessage(context.l10n.saveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    // Mevcut abonelikler hazır tutulsun diye stream izlenir.
    ref.watch(subscriptionsProvider);
    final theme = Theme.of(context);
    final selectedCount = _selectedIndices.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.importTitle),
        actions: [
          if (_hasScanned && !_loading)
            IconButton(
              tooltip: context.l10n.pickAnotherPdf,
              icon: const Icon(Icons.upload_file_outlined),
              onPressed: _pickAndScan,
            ),
        ],
      ),
      body: _loading
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(context.l10n.readingStatement),
                ],
              ),
            )
          : !_hasScanned
              ? _IntroBody(onPick: _pickAndScan)
              : _candidates.isEmpty
                  ? _EmptyResultsBody(onPick: _pickAndScan)
                  : Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  context.l10n.foundCount(_candidates.length),
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                              TextButton(
                                onPressed: _toggleSelectAll,
                                child: Text(
                                  selectedCount == _candidates.length
                                      ? context.l10n.clear
                                      : context.l10n.selectAll,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                            itemCount: _candidates.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, i) {
                              final c = _candidates[i];
                              final selected = _selectedIndices.contains(i);
                              final preview = c.toSubscription();
                              return AppCard(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 10,
                                ),
                                onTap: () => _toggleIndex(i),
                                child: Row(
                                  children: [
                                    Checkbox(
                                      value: selected,
                                      onChanged: (_) => _toggleIndex(i),
                                    ),
                                    SubscriptionAvatar(subscription: preview),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Flexible(
                                                child: Text(
                                                  c.name,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: theme
                                                      .textTheme.titleMedium,
                                                ),
                                              ),
                                              if (c.alreadyExists) ...[
                                                const SizedBox(width: 8),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 2,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: theme.colorScheme
                                                        .surfaceContainerHighest,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      8,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    context.l10n.alreadyAdded,
                                                    style: theme
                                                        .textTheme.labelSmall,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${formatDate(c.date)} · ${context.l10n.category(c.category)}',
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      amountLabel(preview),
                                      style: theme.textTheme.titleSmall,
                                    ),
                                    const SizedBox(width: 6),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        SafeArea(
                          top: false,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                            child: Opacity(
                              opacity: selectedCount > 0 && !_saving ? 1 : 0.45,
                              child: IgnorePointer(
                                ignoring: selectedCount == 0 || _saving,
                                child: PrimaryButton(
                                  key: const Key('save-selected-button'),
                                  label: selectedCount == 0
                                      ? context.l10n.addSelected
                                      : '${context.l10n.addSelected} ($selectedCount)',
                                  onPressed: _saveSelected,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
    );
  }
}

class _IntroBody extends StatelessWidget {
  const _IntroBody({required this.onPick});

  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.picture_as_pdf_outlined,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.importHeading,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              context.l10n.importBody,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              key: const Key('pick-pdf-button'),
              label: context.l10n.pickPdf,
              onPressed: onPick,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyResultsBody extends StatelessWidget {
  const _EmptyResultsBody({required this.onPick});

  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_outlined,
              size: 64,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.importEmptyTitle,
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.importEmptyBody,
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              key: const Key('retry-pdf-button'),
              onPressed: onPick,
              icon: const Icon(Icons.upload_file_outlined),
              label: Text(context.l10n.pickAnotherPdf),
            ),
          ],
        ),
      ),
    );
  }
}

class _PdfPasswordDialog extends StatefulWidget {
  const _PdfPasswordDialog({required this.wrongPassword});

  final bool wrongPassword;

  @override
  State<_PdfPasswordDialog> createState() => _PdfPasswordDialogState();
}

class _PdfPasswordDialogState extends State<_PdfPasswordDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(context.l10n.pdfLocked),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.wrongPassword
                ? context.l10n.pdfWrongPassword
                : context.l10n.pdfEnterPassword,
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('pdf-password-field'),
            controller: _controller,
            obscureText: true,
            autofocus: true,
            decoration: InputDecoration(
              labelText: context.l10n.pdfPassword,
            ),
            onSubmitted: (value) => Navigator.pop(context, value),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.l10n.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(context.l10n.open),
        ),
      ],
    );
  }
}
