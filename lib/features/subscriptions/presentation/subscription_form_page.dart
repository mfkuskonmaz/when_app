import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widgets/success_check.dart';
import '../../../app/app_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/section_title.dart';
import '../../logos/data/icon_storage.dart';
import '../../logos/data/image_picker_provider.dart';
import '../../logos/data/logo_providers.dart';
import '../../logos/domain/brand_catalog.dart';
import '../../logos/domain/domain_guess.dart';
import '../../logos/presentation/subscription_avatar.dart';
import '../../scan/data/scan_providers.dart';
import '../../scan/domain/bill_parser.dart';
import '../../scan/domain/scanned_bill.dart';
import '../../currency/domain/exchange_rates.dart';
import '../../settings/data/language_providers.dart';
import '../../settings/data/settings_providers.dart';
import '../data/providers.dart';
import '../data/subscription_repository.dart';
import '../domain/billing_period.dart';
import '../domain/icon_source.dart';
import '../domain/price_change.dart';
import '../domain/service_templates.dart';
import '../domain/subscription.dart';
import '../../notifications/data/notification_providers.dart';
import 'widgets/template_picker_sheet.dart';
import '../../../l10n/l10n.dart';

// WhenApp uygulamasının abonelik ekleme ve düzenleme ekranını (SubscriptionFormPage) oluşturuyor.

const _categories = [
  'Eğlence',
  'Müzik',
  'Yazılım',
  'Fatura',
  'Eğitim',
  'Diğer',
];

enum _IconAction { pick, removePhoto }

class SubscriptionFormPage extends ConsumerStatefulWidget {
  const SubscriptionFormPage({super.key, this.subscription, this.template});

  final Subscription? subscription;
  final ServiceTemplate? template;

  @override
  ConsumerState<SubscriptionFormPage> createState() =>
      _SubscriptionFormPageState();
}

class _SubscriptionFormPageState extends ConsumerState<SubscriptionFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _amountController;
  late BillingPeriod _period;
  late String _currency;
  late String _category;
  late DateTime _startDate;
  late bool _isActive;
  late bool _isVariableAmount;
  DateTime? _trialEndDate;

  late final TextEditingController _websiteController;
  final _nameFocus = FocusNode();
  final _amountFocus = FocusNode();
  // Kullanıcı web sitesini elle yazdıysa ad değişince üzerine yazılmaz.
  late bool _websiteEdited;
  // Galeriden yeni seçilen, henüz kopyalanmamış dosya.
  String? _pickedPhoto;
  // Mevcut galeri fotoğrafı kaldırıldı; dosya kayıtta silinir.
  bool _photoRemoved = false;
  bool _consentAsked = false;
  // Kayıt ya da silme sürerken düğmelere tekrar basılması yok sayılır.
  bool _busy = false;
  // OCR okuma sürerken tarama düğmesi devre dışı kalır.
  bool _scanning = false;
  // Taramayla dolan alanlar kısa süre vurgulanır.
  Set<String> _highlightedFields = const {};
  Timer? _highlightTimer;

  bool get _isEdit => widget.subscription != null;

  @override
  void initState(){
    super.initState();
    final s = widget.subscription;
    final t = s == null ? widget.template : null;
    final initialName = s?.name ?? t?.name ?? '';
    _nameController = TextEditingController(text: initialName);
    _websiteController = TextEditingController(
      text: s?.website ?? t?.website ?? guessDomain(initialName) ?? '',
    );
    _websiteEdited = s?.website != null || t?.website != null;
    _nameController.addListener(_onNameChanged);
    _nameFocus.addListener(() {
      if (!_nameFocus.hasFocus) _askLogoConsent();
    });
    _isVariableAmount = s?.isVariableAmount ?? t?.isVariableAmount ?? false;
    _amountController = TextEditingController(
      text: s == null || s.isVariableAmount
          ? ''
          : s.amount.toString().replaceAll('.', decimalSeparator),
    );
    _period = s?.period ?? t?.period ?? BillingPeriod.monthly;
    _currency = s?.currency ??
        (t != null && supportedCurrencies.contains(t.currency) ? t.currency!
            : ref.read(homeCountryProvider).currency);
    _category = s?.category ??
        (t != null && _categories.contains(t.category)
            ? t.category
            : _categories.first);
    _startDate = s?.startDate ?? DateTime.now();
    _isActive = s?.isActive ?? true;
    _trialEndDate = s?.trialEndDate;

    if (t != null && !t.isVariableAmount) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _amountFocus.requestFocus();
      });
    }
  }
  @override
  void dispose() {
    _highlightTimer?.cancel();
    _nameController.dispose();
    _amountController.dispose();
    _websiteController.dispose();
    _nameFocus.dispose();
    _amountFocus.dispose();
    super.dispose();
  }

  void _onNameChanged() {
    if (!_websiteEdited) {
      _websiteController.text = guessDomain(_nameController.text) ?? '';
    }
    setState(() {}); // avatar ve web sitesi alanı ada göre güncellenir
  }

  bool get _needsLogoLookup =>
      _nameController.text.trim().isNotEmpty &&
      matchBrand(_nameController.text) == null;

  bool _websiteVisible(bool? logoLookup) =>
      logoLookup == true && _needsLogoLookup;

  bool get _hasGalleryPhoto =>
      _pickedPhoto != null ||
      (widget.subscription?.iconSource == IconSource.gallery && !_photoRemoved);

  /// İnternetten logo izni henüz sorulmadıysa bu oturumda bir kez sorar.
  Future<void> _askLogoConsent() async {
    if (!mounted ||
        _consentAsked ||
        !_needsLogoLookup ||
        ref.read(logoLookupProvider) != null ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    _consentAsked = true;
    final allow = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.logoConsentTitle),
        content: Text(
          context.l10n.logoConsentBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.no),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.yes),
          ),
        ],
      ),
    );
    if (allow != null && mounted) {
      await ref.read(logoLookupProvider.notifier).set(allow);
    }
  }

  /// Formdaki değerlerle avatar önizlemesi için geçici abonelik.
  Subscription get _preview {
    final original = widget.subscription;
    final keepOriginal = !_photoRemoved && _pickedPhoto == null;
    return Subscription(
      name: _nameController.text,
      amount: 0,
      period: _period,
      startDate: _startDate,
      iconPath: _pickedPhoto ?? (keepOriginal ? original?.iconPath : null),
      iconSource: _pickedPhoto != null
          ? IconSource.gallery
          : (keepOriginal ? original?.iconSource : null),
    );
  }

  Future<void> _chooseIcon() async {
    final action = await showModalBottomSheet<_IconAction>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(context.l10n.pickFromGallery),
              onTap: () => Navigator.pop(context, _IconAction.pick),
            ),
            if (_hasGalleryPhoto)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: Text(context.l10n.removePhoto),
                subtitle: Text(context.l10n.removePhotoHint),
                onTap: () => Navigator.pop(context, _IconAction.removePhoto),
              ),
          ],
        ),
      ),
    );
    switch (action) {
      case _IconAction.pick:
        final path = await ref.read(imagePickerProvider)();
        if (path != null && mounted) setState(() => _pickedPhoto = path);
      case _IconAction.removePhoto:
        setState(() {
          _pickedPhoto = null;
          _photoRemoved = widget.subscription?.iconSource == IconSource.gallery;
        });
      case null:
        break;
    }
  }

  /// Sonlu bir sayı değilse (NaN, Infinity dahil) null döner.
  double? _parseAmount(String text) {
    final value = double.tryParse(text.trim().replaceAll(',', '.'));
    return value != null && value.isFinite ? value : null;
  }

  String _formatScannedAmount(double amount) {
    if (amount == amount.roundToDouble()) {
      return amount.toInt().toString();
    }
    return amount.toStringAsFixed(2).replaceAll('.', decimalSeparator);
  }

  Future<void> _scanBill() async {
    if (_scanning || _busy) return;
    final source = await showModalBottomSheet<ScanSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(context.l10n.camera),
              onTap: () => Navigator.pop(context, ScanSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(context.l10n.gallery),
              onTap: () => Navigator.pop(context, ScanSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;

    setState(() => _scanning = true);
    try {
      final path = await ref.read(billImagePickerProvider)(source);
      if (path == null || !mounted) return;
      final text = await ref.read(textRecognizerProvider)(path);
      if (!mounted) return;
      final bill = parseBill(text);
      if (bill.isEmpty) {
        _showError(context.l10n.scanNothing);
        return;
      }
      _applyScannedBill(bill);
    } catch (error) {
      debugPrint('Fatura okunamadı: $error');
      _showError(context.l10n.scanNothing);
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  void _applyScannedBill(ScannedBill bill) {
    final filled = <String>{};
    if (bill.website != null) {
      _websiteEdited = true;
      _websiteController.text = bill.website!;
      filled.add('website');
    }
    if (bill.name != null) {
      _nameController.text = bill.name!;
      filled.add('name');
    }
    if (bill.amount != null) {
      _amountController.text = _formatScannedAmount(bill.amount!);
      filled.add('amount');
    }
    setState(() {
      if (bill.currency != null && supportedCurrencies.contains(bill.currency)) {
        _currency = bill.currency!;
        filled.add('currency');
      }
      if (bill.category != null && _categories.contains(bill.category)) {
        _category = bill.category!;
        filled.add('category');
      }
      if (bill.date != null) {
        _startDate = bill.date!;
        filled.add('date');
      }
      if (bill.period != null) {
        _period = bill.period!;
        filled.add('period');
      }
      if (bill.variableAmount) {
        _isVariableAmount = true;
        filled.add('variable');
      }
      _highlightedFields = filled;
    });
    _highlightTimer?.cancel();
    _highlightTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _highlightedFields = const {});
    });
    _showError(context.l10n.scanCheck);
  }

  Color? _fieldHighlight(BuildContext context, String field) {
    if (!_highlightedFields.contains(field)) return null;
    return Theme.of(
      context,
    ).colorScheme.primaryContainer.withValues(alpha: 0.45);
  }

  Future<void> _pickTemplate() async {
    if (_scanning || _busy) return;
    final template = await showTemplatePickerSheet(context);
    if (template == null || !mounted) return;
    if (template.website != null) {
      _websiteEdited = true;
      _websiteController.text = template.website!;
    } else {
      _websiteEdited = false;
      _websiteController.text = '';
    }
    _nameController.text = template.name;
    setState(() {
      _currency = supportedCurrencies.contains(template.currency)
          ? template.currency!
          : ref.read(homeCountryProvider).currency;
      _category = _categories.contains(template.category)
          ? template.category
          : _categories.last;
      _period = template.period;
      _isVariableAmount = template.isVariableAmount;
    });
    if (!template.isVariableAmount) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _amountFocus.requestFocus();
      });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _startDate = picked);
  }
  Future<void> _pickTrialDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _trialEndDate ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _trialEndDate = picked);
  }

  Future<void> _save() async {
    if (_busy) return;
    if (!_formKey.currentState!.validate()) return;
    _busy = true;
    try {
      await _askLogoConsent();
      if (!mounted) return;
      if (!await _persist()) return;
      if (!mounted) return;
      await showSuccessCheck(context);
      if (!mounted) return;
      // Form hem rota (düzenleme) hem OpenContainer (yeni) olarak açılır.
      Navigator.of(context).pop();
    } finally {
      _busy = false;
    }
  }

  /// Aboneliği yazar; başarısızsa kullanıcıya söyler ve false döner.
  Future<bool> _persist() async {

    final name = _nameController.text.trim();
    final website = _websiteController.text.trim();
    final subscription = Subscription(
      id: widget.subscription?.id,
      name: name,
      amount: _isVariableAmount ? 0 : _parseAmount(_amountController.text)!,
      currency: _currency,
      period: _period,
      startDate: _startDate,
      category: _category,
      isActive: _isActive,
      trialEndDate: _trialEndDate,
      isVariableAmount: _isVariableAmount,
      // Alan gizliyse (marka eşleşti ya da izin yok) mevcut değer korunur.
      // Adın tahmini saklanmaz; böylece ad değişince tahmin de değişir.
      website: _websiteVisible(ref.read(logoLookupProvider))
          ? (website.isEmpty || website == guessDomain(name) ? null : website)
          : widget.subscription?.website,
    );

    final repository = ref.read(subscriptionRepositoryProvider);
    final storage = ref.read(iconStorageProvider);
    final notifications = ref.read(notificationServiceProvider);
    final int id;
    try {
      if (_isEdit) {
        id = subscription.id!;
        await repository.update(subscription);
      } else {
        id = await repository.add(subscription);
      }
    } catch (error) {
      debugPrint('Abonelik kaydedilemedi: $error');
      _showError(currentL10n.saveFailed);
      return false;
    }
    // Abonelik yazıldı; izin isteği ve görsel hatası kaydı geri almaz.
    if (!_isEdit) {
      await notifications.requestPermission().catchError((_) => false);
    }
    await _saveIcon(repository, storage, subscription.copyWith(id: id));
    return true;
  }

  Future<void> _delete() async {
    if (_busy) return;
    final s = widget.subscription!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.deleteTitle),
        content: Text(context.l10n.deleteBody(s.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    _busy = true;
    try {
      await ref.read(subscriptionRepositoryProvider).delete(s.id!);
    } catch (error) {
      debugPrint('Abonelik silinemedi: $error');
      _showError(currentL10n.deleteFailed);
      _busy = false;
      return;
    }
    await _deleteQuietly(ref.read(iconStorageProvider), s.iconPath);
    _busy = false;
    if (mounted) Navigator.of(context).pop();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  /// Görsel değişikliklerini [SubscriptionRepository.setIcon] ile yazar ve
  /// artık kullanılmayan dosyayı siler.
  Future<void> _saveIcon(
    SubscriptionRepository repository,
    IconStorage storage,
    Subscription saved,
  ) async {
    final id = saved.id!;
    final original = widget.subscription;
    final oldPath = original?.iconPath;
    // İndirilen logo eski alan adına aitse temizlenir; senkron yeniden indirir.
    final staleLogo = original != null &&
        original.iconSource == IconSource.downloaded &&
        _logoDomain(saved) != _logoDomain(original);

    if (_pickedPhoto != null) {
      String? copied;
      try {
        copied = await storage.copyFile(id, _pickedPhoto!);
        await repository.setIcon(id, path: copied, source: IconSource.gallery);
      } catch (_) {
        // Abonelik kaydedildi; fotoğrafsız kalır, kayıt yarım bırakılmaz.
        await _deleteQuietly(storage, copied);
        return;
      }
      await _deleteQuietly(storage, oldPath);
    } else if (_photoRemoved || staleLogo) {
      await repository.setIcon(id, path: null, source: null);
      await _deleteQuietly(storage, oldPath);
    }
  }

  static String? _logoDomain(Subscription s) =>
      s.website ?? guessDomain(s.name);

  // Eski dosya silinemezse kayıt yine de tamamlanır.
  static Future<void> _deleteQuietly(IconStorage storage, String? path) =>
      storage.delete(path).catchError((_) {});

  @override
  Widget build(BuildContext context) {
    final showWebsite = _websiteVisible(ref.watch(logoLookupProvider));

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? context.l10n.editSubscription : context.l10n.newSubscription),
        actions: [
          if (_isEdit)
            IconButton(
              tooltip: context.l10n.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Center(
              child: Tooltip(
                message: context.l10n.changeImage,
                child: InkWell(
                  borderRadius: BorderRadius.circular(26),
                  onTap: _chooseIcon,
                  child: SubscriptionAvatar(
                    subscription: _preview,
                    size: 88,
                    heroTag: _isEdit ? 'avatar-${widget.subscription!.id}' : null,
                  ),
                ),
              ),
            ),
            if (!_isEdit) ...[
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    key: const Key('scan-button'),
                    onPressed: _scanning ? null : _scanBill,
                    icon: _scanning
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.photo_camera_outlined),
                    label: Text(_scanning ? context.l10n.scanning : context.l10n.scanBill),
                  ),
                  OutlinedButton.icon(
                    key: const Key('template-button'),
                    onPressed: _scanning ? null : _pickTemplate,
                    icon: const Icon(Icons.bolt_outlined),
                    label: Text(context.l10n.pickTemplate),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            SectionTitle(context.l10n.sectionSubscription),
            TextFormField(
              controller: _nameController,
              focusNode: _nameFocus,
              maxLength: 100,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: context.l10n.fieldName,
                counterText: '',
                hintText: context.l10n.fieldNameHint,
                fillColor: _fieldHighlight(context, 'name'),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return context.l10n.fieldNameRequired;
                }
                return null;
              },
            ),
            if (showWebsite) ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _websiteController,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: context.l10n.fieldWebsite,
                  hintText: context.l10n.fieldWebsiteHint,
                  helperText: context.l10n.fieldWebsiteHelper,
                  fillColor: _fieldHighlight(context, 'website'),
                ),
                onChanged: (_) => _websiteEdited = true,
              ),
            ],
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              key: ValueKey('category-$_category'),
              initialValue: _category,
              decoration: InputDecoration(
                labelText: context.l10n.fieldCategory,
                fillColor: _fieldHighlight(context, 'category'),
              ),
              items: [
                for (final c in _categories)
                  DropdownMenuItem(
                    value: c,
                    child: Text(context.l10n.category(c)),
                  ),
              ],
              onChanged: (value) => setState(() => _category = value!),
            ),
            const SizedBox(height: 24),
            SectionTitle(context.l10n.sectionPayment),
            SwitchListTile(
              key: const Key('variable-switch'),
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.fieldVariable),
              value: _isVariableAmount,
              onChanged: (value) => setState(() => _isVariableAmount = value),
            ),
            if (!_isVariableAmount) ...[
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      key: const Key('amount-field'),
                      controller: _amountController,
                      focusNode: _amountFocus,
                      keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: context.l10n.fieldAmount,
                        fillColor: _fieldHighlight(context, 'amount'),
                      ),
                      validator: (value) {
                        final amount = _parseAmount(value ?? '');
                        if (amount == null || amount <= 0) {
                          return context.l10n.fieldAmountInvalid;
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      key: ValueKey('currency-$_currency'),
                      initialValue: _currency,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: context.l10n.fieldCurrency,
                        fillColor: _fieldHighlight(context, 'currency'),
                      ),
                      items: [
                        for (final c in supportedCurrencies)
                          DropdownMenuItem(value: c, child: Text(c)),
                      ],
                      onChanged: (value) => setState(() => _currency = value!),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            SegmentedButton<BillingPeriod>(
              showSelectedIcon: false,
              segments: [
                for (final p in BillingPeriod.values)
                  ButtonSegment(value: p, label: Text(context.l10n.period(p))),
              ],
              selected: {_period},
              onSelectionChanged: (selection) =>
                  setState(() => _period = selection.first),
            ),
            const SizedBox(height: 16),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: context.appColors.border),
              ),
              tileColor:
                  _fieldHighlight(context, 'date') ??
                  context.appColors.surfaceCard,
              title: Text(context.l10n.fieldStartDate),
              subtitle: Text(formatDate(_startDate)),
              trailing: const Icon(Icons.calendar_today),
              onTap: _pickDate,
            ),
            const SizedBox(height: 16),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(color: context.appColors.border),
              ),
              tileColor: context.appColors.surfaceCard,
              title: Text(context.l10n.fieldTrialEnd),
              subtitle: Text(
                _trialEndDate == null
                    ? context.l10n.noTrial
                    : formatDate(_trialEndDate!),
              ),
              trailing: _trialEndDate == null
                  ? const Icon(Icons.hourglass_bottom)
                  : IconButton(
                icon: const Icon(Icons.close),
                tooltip: context.l10n.removeTrial,
                onPressed: () => setState(() => _trialEndDate = null),
              ),
              onTap: _pickTrialDate,
            ),
            if (_isEdit) ...[
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(context.l10n.tracking),
                subtitle: Text(
                  _isActive
                      ? context.l10n.trackingOn
                      : context.l10n.trackingOff,
                ),
                value: _isActive,
                onChanged: (value) => setState(() => _isActive = value),
              ),
              _PriceHistory(subscriptionId: widget.subscription!.id),
            ],

            const SizedBox(height: 24),
            PrimaryButton(
              label: _isEdit ? context.l10n.save : context.l10n.add,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}



/// Düzenleme ekranında aboneliğin geçmiş fiyat değişikliklerini listeler.
class _PriceHistory extends ConsumerWidget {
  const _PriceHistory({required this.subscriptionId});

  final int? subscriptionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(priceChangesProvider).asData?.value ?? const [];
    final changes = sortedChanges(
      all.where((c) => c.subscriptionId == subscriptionId).toList(),
    ).reversed.toList();
    if (changes.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);
    return Padding(
      key: const Key('price-history'),
      padding: const EdgeInsets.only(top: 16),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.priceHistory, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final c in changes)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${formatDate(c.changedAt)}  ·  '
                        '${formatMoney(c.oldAmount, c.currency)} → '
                        '${formatMoney(c.newAmount, c.currency)}',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    Text(
                      percentChangeLabel(c.percent),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: c.isIncrease
                            ? theme.colorScheme.error
                            : context.appColors.positive,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
