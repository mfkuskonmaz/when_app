import 'billing_period.dart';
import 'icon_source.dart';

class Subscription {
  const Subscription({
    this.id,
    required this.name,
    required this.amount,
    this.currency = 'TRY',
    required this.period,
    required this.startDate,
    this.category = 'Diğer',
    this.isActive = true,
    this.trialEndDate,
    this.iconPath,
    this.iconSource,
    this.website,
    this.isVariableAmount = false,
  });

  final int? id;
  final String name;
  final double amount;
  final String currency;
  final BillingPeriod period;
  final DateTime startDate;
  final String category;
  final bool isActive;

  /// Ücretsiz deneme süresinin bittiği gün. Deneme yoksa null.
  final DateTime? trialEndDate;

  /// Yerel görsel dosyasının yolu (galeri veya indirilen logo).
  final String? iconPath;
  final IconSource? iconSource;

  /// Logo aramak için kullanılan site adresi.
  final String? website;

  /// Tutarı her ay değişen fatura; tutar 0 saklanır ve toplamlara girmez.
  final bool isVariableAmount;

  Subscription copyWith({
    int? id,
    String? name,
    double? amount,
    String? currency,
    BillingPeriod? period,
    DateTime? startDate,
    String? category,
    bool? isActive,
    DateTime? trialEndDate,
    bool clearTrialEndDate = false,
    String? iconPath,
    IconSource? iconSource,
    String? website,
    bool clearIcon = false,
    bool clearWebsite = false,
    bool? isVariableAmount,
  }) {
    return Subscription(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      period: period ?? this.period,
      startDate: startDate ?? this.startDate,
      category: category ?? this.category,
      isActive: isActive ?? this.isActive,
      trialEndDate:
      clearTrialEndDate ? null : (trialEndDate ?? this.trialEndDate),
      iconPath: clearIcon ? null : (iconPath ?? this.iconPath),
      iconSource: clearIcon ? null : (iconSource ?? this.iconSource),
      website: clearWebsite ? null : (website ?? this.website),
      isVariableAmount: isVariableAmount ?? this.isVariableAmount,
    );
  }

  factory Subscription.fromMap(Map<String, Object?> map) {
    final trial = map['trialEndDate'] as String?;
    final source = map['iconSource'] as String?;
    return Subscription(
      id: map['id'] as int?,
      name: map['name'] as String,
      amount: (map['amount'] as num).toDouble(),
      currency: map['currency'] as String,
      period: BillingPeriod.values.byName(map['period'] as String),
      startDate: DateTime.parse(map['startDate'] as String),
      category: map['category'] as String,
      isActive: (map['isActive'] as int) == 1,
      trialEndDate: trial == null ? null : DateTime.parse(trial),
      iconPath: map['iconPath'] as String?,
      iconSource: source == null ? null : IconSource.values.byName(source),
      website: map['website'] as String?,
      isVariableAmount: (map['isVariableAmount'] as int? ?? 0) == 1,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'currency': currency,
      'period': period.name,
      'startDate': startDate.toIso8601String(),
      'category': category,
      'isActive': isActive ? 1 : 0,
      'trialEndDate': trialEndDate?.toIso8601String(),
      'iconPath': iconPath,
      'iconSource': iconSource?.name,
      'website': website,
      'isVariableAmount': isVariableAmount ? 1 : 0,
    };
  }
}