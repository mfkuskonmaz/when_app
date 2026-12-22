import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../logos/presentation/subscription_avatar.dart';
import '../../../settings/data/language_providers.dart';
import '../../domain/service_templates.dart';
import '../../domain/template_country.dart';
import '../../../../l10n/l10n.dart';

const _templateCategories = [
  'Eğlence',
  'Müzik',
  'Yazılım',
  'Fatura',
  'Eğitim',
  'Diğer',
];

/// Popüler servis ve faturalardan tek dokunuşla seçim yaptıran alt sayfa.
Future<ServiceTemplate?> showTemplatePickerSheet(BuildContext context) {
  return showModalBottomSheet<ServiceTemplate>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => const _TemplatePickerSheet(),
  );
}

class _TemplatePickerSheet extends ConsumerStatefulWidget {
  const _TemplatePickerSheet();

  @override
  ConsumerState<_TemplatePickerSheet> createState() => _TemplatePickerSheetState();
}

class _TemplatePickerSheetState extends ConsumerState<_TemplatePickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _category;
  // null: tüm ülkeler
  late TemplateCountry? _country = ref.read(homeCountryProvider);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final home = ref.watch(homeCountryProvider);
    final templates = [
      for (final t in serviceTemplates)
        t.resolve(
          country: _country ?? home,
          billName: (bill) => switch (bill) {
            GenericBill.electricity => l10n.billElectricity,
            GenericBill.gas => l10n.billGas,
            GenericBill.water => l10n.billWater,
          },
        ),
    ];
    final filtered = filterServiceTemplates(
      templates,
      query: _query,
      category: _category,
      country: _country,
      categoryLabel: l10n.category,
    );

    return FractionallySizedBox(
      heightFactor: 0.85,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.pickTemplate,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                _CountryButton(
                  country: _country,
                  onChanged: (c) => setState(() => _country = c),
                ),
                IconButton(
                  tooltip: context.l10n.close,
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              key: const Key('template-search-field'),
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: context.l10n.searchTemplates,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: context.l10n.clear,
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(context.l10n.all),
                    selected: _category == null,
                    onSelected: (_) => setState(() => _category = null),
                  ),
                ),
                for (final c in _templateCategories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(l10n.category(c)),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      context.l10n.noTemplates,
                      style: theme.textTheme.bodyMedium,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 16),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final t = filtered[i];
                      final elsewhere =
                          _country == null || !t.isIn(_country!);
                      final subtitle = [
                        l10n.category(t.category),
                        if (t.isVariableAmount)
                          l10n.variableAmount
                        else ...[l10n.period(t.period), t.currency!],
                        if (elsewhere && t.countries.isNotEmpty)
                          t.countries.map(l10n.countryName).join(', '),
                      ].join(' · ');
                      return ListTile(
                        leading: SubscriptionAvatar(
                          subscription: t.toPreviewSubscription(),
                        ),
                        title: Text(t.name),
                        subtitle: Text(subtitle),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.pop(context, t),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// Şablonların ülkesini seçtiren açılır menü.
class _CountryButton extends StatelessWidget {
  const _CountryButton({required this.country, required this.onChanged});

  final TemplateCountry? country;
  final ValueChanged<TemplateCountry?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    String label(TemplateCountry? c) =>
        c == null ? l10n.allCountries : l10n.countryName(c);

    return MenuAnchor(
      menuChildren: [
        for (final c in [...TemplateCountry.values, null])
          MenuItemButton(
            key: Key('country-${c?.name ?? 'all'}'),
            trailingIcon: c == country ? const Icon(Icons.check_rounded) : null,
            onPressed: () => onChanged(c),
            child: Text(label(c)),
          ),
      ],
      builder: (context, menu, _) => Tooltip(
        message: l10n.country,
        child: TextButton.icon(
          key: const Key('template-country-button'),
          onPressed: () => menu.isOpen ? menu.close() : menu.open(),
          icon: const Icon(Icons.public_rounded),
          label: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.sizeOf(context).width * 0.35,
            ),
            child: Text(
              label(country),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
