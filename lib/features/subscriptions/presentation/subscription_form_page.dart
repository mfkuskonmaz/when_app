import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/formatters.dart';
import '../data/providers.dart';
import '../domain/billing_period.dart';
import '../domain/subscription.dart';
import '../../notifications/data/notification_providers.dart';

// WhenApp uygulamasının abonelik ekleme ve düzenleme ekranını (SubscriptionFormPage) oluşturuyor.

const _currencies = ['TRY', 'USD', 'EUR'];
const _categories = [
  'Eğlence',
  'Müzik',
  'Yazılım',
  'Fatura',
  'Eğitim',
  'Diğer',
];

class SubscriptionFormPage extends ConsumerStatefulWidget {
  const SubscriptionFormPage({super.key, this.subscription});

  final Subscription? subscription;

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
  DateTime? _trialEndDate;

  bool get _isEdit => widget.subscription != null;

  @override
  void initState(){
    super.initState();
    final s = widget.subscription;
    _nameController = TextEditingController(text: s?.name ?? '');
    _amountController = TextEditingController(text: s?.amount.toString().replaceAll('.',','),
    );
    _period = s?.period ?? BillingPeriod.monthly;
    _currency = s?.currency ?? 'TRY';
    _category = s?.category ?? _categories.first;
    _startDate = s?.startDate ?? DateTime.now();
    _isActive = s?.isActive ?? true;
    _trialEndDate = s?.trialEndDate;
  }
  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  double? _parseAmount(String text) {
    return double.tryParse(text.trim().replaceAll(',', '.'));
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _startDate = picked);

    Future<void> _pickTrialDate() async {
      final picked = await showDatePicker(
        context: context,
        initialDate: _trialEndDate ?? DateTime.now().add(const Duration(days: 7)),
        firstDate: DateTime(2000),
        lastDate: DateTime(2100),
      );
      if (picked != null) setState(() => _trialEndDate = picked);
    }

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
    if (!_formKey.currentState!.validate()) return;

    final subscription = Subscription(
      id: widget.subscription?.id,
      name: _nameController.text.trim(),
      amount: _parseAmount(_amountController.text)!,
      currency: _currency,
      period: _period,
      startDate: _startDate,
      category: _category,
      isActive: _isActive,
      trialEndDate: _trialEndDate,
    );

    final repository = ref.read(subscriptionRepositoryProvider);
    if (_isEdit) {
      await repository.update(subscription);
    } else {
      await repository.add(subscription);
      await ref.read(notificationServiceProvider).requestPermission();

    }

    if (!mounted) return;
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Aboneliği düzenle' : 'Yeni abonelik'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Ad',
                hintText: 'Netflix, Spotify, kira...',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Bir ad gir';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _amountController,
                    keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Tutar',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final amount = _parseAmount(value ?? '');
                      if (amount == null || amount <= 0) {
                        return 'Geçerli bir tutar gir';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _currency,
                    decoration: const InputDecoration(
                      labelText: 'Para birimi',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final c in _currencies)
                        DropdownMenuItem(value: c, child: Text(c)),
                    ],
                    onChanged: (value) => setState(() => _currency = value!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SegmentedButton<BillingPeriod>(
              segments: [
                for (final p in BillingPeriod.values)
                  ButtonSegment(value: p, label: Text(p.label)),
              ],
              selected: {_period},
              onSelectionChanged: (selection) =>
                  setState(() => _period = selection.first),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final c in _categories)
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (value) => setState(() => _category = value!),
            ),
            const SizedBox(height: 16),
            ListTile(
              shape: RoundedRectangleBorder(
                side: BorderSide(color: Theme.of(context).colorScheme.outline),
                borderRadius: BorderRadius.circular(4),
              ),
              title: const Text('Başlangıç tarihi'),
              subtitle: Text(formatDate(_startDate)),
              trailing: const Icon(Icons.calendar_today),
              onTap: _pickDate,
            ),
            const SizedBox(height: 16),
            ListTile(
              shape: RoundedRectangleBorder(
                side: BorderSide(color: Theme.of(context).colorScheme.outline),
                borderRadius: BorderRadius.circular(4),
              ),
              title: const Text('Deneme süresi bitişi (isteğe bağlı)'),
              subtitle: Text(
                _trialEndDate == null
                    ? 'Deneme yok'
                    : formatDate(_trialEndDate!),
              ),
              trailing: _trialEndDate == null
                  ? const Icon(Icons.hourglass_bottom)
                  : IconButton(
                icon: const Icon(Icons.close),
                tooltip: 'Denemeyi kaldır',
                onPressed: () => setState(() => _trialEndDate = null),
              ),
              onTap: _pickTrialDate,
            ),
            if (_isEdit) ...[
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Takip ediliyor'),
                subtitle: Text(
                  _isActive
                      ? 'Toplama, takvime ve bildirimlere dahil'
                      : 'Duraklatıldı: toplamdan, takvimden ve bildirimlerden çıkar',
                ),
                value: _isActive,
                onChanged: (value) => setState(() => _isActive = value),
              ),
            ],

            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              child: Text(_isEdit ? 'Kaydet' : 'Ekle'),
            ),
          ],
        ),
      ),
    );
  }
}

