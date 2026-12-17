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
      _showMessage('PDF okunamadı. Başka bir dosya dene.');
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
      _showMessage('Kaydedilemedi, tekrar dene.');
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
        title: const Text('Ekstreden bul'),
        actions: [
          if (_hasScanned && !_loading)
            IconButton(
              tooltip: 'Başka PDF seç',
              icon: const Icon(Icons.upload_file_outlined),
              onPressed: _pickAndScan,
            ),
        ],
      ),
      body: _loading
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Ekstre inceleniyor...'),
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
                                  '${_candidates.length} abonelik bulundu',
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                              TextButton(
                                onPressed: _toggleSelectAll,
                                child: Text(
                                  selectedCount == _candidates.length
                                      ? 'Temizle'
                                      : 'Tümünü seç',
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
                                                    'Zaten ekli',
                                                    style: theme
                                                        .textTheme.labelSmall,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${formatDate(c.date)} · ${c.category}',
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
                                child: GradientButton(
                                  key: const Key('save-selected-button'),
                                  label: selectedCount == 0
                                      ? 'Seçilenleri ekle'
                                      : 'Seçilenleri ekle ($selectedCount)',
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
              'Kredi kartı ekstrenden abonelikleri bul',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Banka ekstrenin PDF dosyasını seç. Netflix, Spotify, ChatGPT, '
              'iCloud, YouTube ve kurum faturaları tamamen cihazında ayrıştırılır; '
              'dosya saklanmaz ve internete gönderilmez.',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            GradientButton(
              key: const Key('pick-pdf-button'),
              label: 'PDF ekstre seç',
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
              'Ekstrede bilinen bir abonelik bulunamadı',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'PDF yalnızca taranmış görsel içeriyorsa metin çıkarılamayabilir. '
              'Bankanın dijital PDF ekstresini deneyebilirsin.',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              key: const Key('retry-pdf-button'),
              onPressed: onPick,
              icon: const Icon(Icons.upload_file_outlined),
              label: const Text('Başka PDF seç'),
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
      title: const Text('PDF şifre korumalı'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.wrongPassword
                ? 'Şifre hatalı. Tekrar dene.'
                : 'Ekstreyi açmak için PDF şifresini gir (genellikle TCKN veya doğum yılı).',
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('pdf-password-field'),
            controller: _controller,
            obscureText: true,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'PDF şifresi',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (value) => Navigator.pop(context, value),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Aç'),
        ),
      ],
    );
  }
}
