// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SubscriptionsTable extends Subscriptions
    with TableInfo<$SubscriptionsTable, SubscriptionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubscriptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 100,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('TRY'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<BillingPeriod, String> period =
      GeneratedColumn<String>(
        'period',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<BillingPeriod>($SubscriptionsTable.$converterperiod);
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Diğer'),
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _trialEndDateMeta = const VerificationMeta(
    'trialEndDate',
  );
  @override
  late final GeneratedColumn<DateTime> trialEndDate = GeneratedColumn<DateTime>(
    'trial_end_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _iconPathMeta = const VerificationMeta(
    'iconPath',
  );
  @override
  late final GeneratedColumn<String> iconPath = GeneratedColumn<String>(
    'icon_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<IconSource?, String> iconSource =
      GeneratedColumn<String>(
        'icon_source',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<IconSource?>($SubscriptionsTable.$convertericonSourcen);
  static const VerificationMeta _websiteMeta = const VerificationMeta(
    'website',
  );
  @override
  late final GeneratedColumn<String> website = GeneratedColumn<String>(
    'website',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isVariableAmountMeta = const VerificationMeta(
    'isVariableAmount',
  );
  @override
  late final GeneratedColumn<bool> isVariableAmount = GeneratedColumn<bool>(
    'is_variable_amount',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_variable_amount" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    amount,
    currency,
    period,
    startDate,
    category,
    isActive,
    trialEndDate,
    iconPath,
    iconSource,
    website,
    isVariableAmount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subscriptions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SubscriptionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('trial_end_date')) {
      context.handle(
        _trialEndDateMeta,
        trialEndDate.isAcceptableOrUnknown(
          data['trial_end_date']!,
          _trialEndDateMeta,
        ),
      );
    }
    if (data.containsKey('icon_path')) {
      context.handle(
        _iconPathMeta,
        iconPath.isAcceptableOrUnknown(data['icon_path']!, _iconPathMeta),
      );
    }
    if (data.containsKey('website')) {
      context.handle(
        _websiteMeta,
        website.isAcceptableOrUnknown(data['website']!, _websiteMeta),
      );
    }
    if (data.containsKey('is_variable_amount')) {
      context.handle(
        _isVariableAmountMeta,
        isVariableAmount.isAcceptableOrUnknown(
          data['is_variable_amount']!,
          _isVariableAmountMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SubscriptionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SubscriptionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      period: $SubscriptionsTable.$converterperiod.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}period'],
        )!,
      ),
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      trialEndDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}trial_end_date'],
      ),
      iconPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_path'],
      ),
      iconSource: $SubscriptionsTable.$convertericonSourcen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}icon_source'],
        ),
      ),
      website: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}website'],
      ),
      isVariableAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_variable_amount'],
      )!,
    );
  }

  @override
  $SubscriptionsTable createAlias(String alias) {
    return $SubscriptionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<BillingPeriod, String, String> $converterperiod =
      const EnumNameConverter<BillingPeriod>(BillingPeriod.values);
  static JsonTypeConverter2<IconSource, String, String> $convertericonSource =
      const EnumNameConverter<IconSource>(IconSource.values);
  static JsonTypeConverter2<IconSource?, String?, String?>
  $convertericonSourcen = JsonTypeConverter2.asNullable($convertericonSource);
}

class SubscriptionRow extends DataClass implements Insertable<SubscriptionRow> {
  final int id;
  final String name;
  final double amount;
  final String currency;
  final BillingPeriod period;
  final DateTime startDate;
  final String category;
  final bool isActive;
  final DateTime? trialEndDate;
  final String? iconPath;
  final IconSource? iconSource;
  final String? website;
  final bool isVariableAmount;
  const SubscriptionRow({
    required this.id,
    required this.name,
    required this.amount,
    required this.currency,
    required this.period,
    required this.startDate,
    required this.category,
    required this.isActive,
    this.trialEndDate,
    this.iconPath,
    this.iconSource,
    this.website,
    required this.isVariableAmount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['amount'] = Variable<double>(amount);
    map['currency'] = Variable<String>(currency);
    {
      map['period'] = Variable<String>(
        $SubscriptionsTable.$converterperiod.toSql(period),
      );
    }
    map['start_date'] = Variable<DateTime>(startDate);
    map['category'] = Variable<String>(category);
    map['is_active'] = Variable<bool>(isActive);
    if (!nullToAbsent || trialEndDate != null) {
      map['trial_end_date'] = Variable<DateTime>(trialEndDate);
    }
    if (!nullToAbsent || iconPath != null) {
      map['icon_path'] = Variable<String>(iconPath);
    }
    if (!nullToAbsent || iconSource != null) {
      map['icon_source'] = Variable<String>(
        $SubscriptionsTable.$convertericonSourcen.toSql(iconSource),
      );
    }
    if (!nullToAbsent || website != null) {
      map['website'] = Variable<String>(website);
    }
    map['is_variable_amount'] = Variable<bool>(isVariableAmount);
    return map;
  }

  SubscriptionsCompanion toCompanion(bool nullToAbsent) {
    return SubscriptionsCompanion(
      id: Value(id),
      name: Value(name),
      amount: Value(amount),
      currency: Value(currency),
      period: Value(period),
      startDate: Value(startDate),
      category: Value(category),
      isActive: Value(isActive),
      trialEndDate: trialEndDate == null && nullToAbsent
          ? const Value.absent()
          : Value(trialEndDate),
      iconPath: iconPath == null && nullToAbsent
          ? const Value.absent()
          : Value(iconPath),
      iconSource: iconSource == null && nullToAbsent
          ? const Value.absent()
          : Value(iconSource),
      website: website == null && nullToAbsent
          ? const Value.absent()
          : Value(website),
      isVariableAmount: Value(isVariableAmount),
    );
  }

  factory SubscriptionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SubscriptionRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      amount: serializer.fromJson<double>(json['amount']),
      currency: serializer.fromJson<String>(json['currency']),
      period: $SubscriptionsTable.$converterperiod.fromJson(
        serializer.fromJson<String>(json['period']),
      ),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      category: serializer.fromJson<String>(json['category']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      trialEndDate: serializer.fromJson<DateTime?>(json['trialEndDate']),
      iconPath: serializer.fromJson<String?>(json['iconPath']),
      iconSource: $SubscriptionsTable.$convertericonSourcen.fromJson(
        serializer.fromJson<String?>(json['iconSource']),
      ),
      website: serializer.fromJson<String?>(json['website']),
      isVariableAmount: serializer.fromJson<bool>(json['isVariableAmount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'amount': serializer.toJson<double>(amount),
      'currency': serializer.toJson<String>(currency),
      'period': serializer.toJson<String>(
        $SubscriptionsTable.$converterperiod.toJson(period),
      ),
      'startDate': serializer.toJson<DateTime>(startDate),
      'category': serializer.toJson<String>(category),
      'isActive': serializer.toJson<bool>(isActive),
      'trialEndDate': serializer.toJson<DateTime?>(trialEndDate),
      'iconPath': serializer.toJson<String?>(iconPath),
      'iconSource': serializer.toJson<String?>(
        $SubscriptionsTable.$convertericonSourcen.toJson(iconSource),
      ),
      'website': serializer.toJson<String?>(website),
      'isVariableAmount': serializer.toJson<bool>(isVariableAmount),
    };
  }

  SubscriptionRow copyWith({
    int? id,
    String? name,
    double? amount,
    String? currency,
    BillingPeriod? period,
    DateTime? startDate,
    String? category,
    bool? isActive,
    Value<DateTime?> trialEndDate = const Value.absent(),
    Value<String?> iconPath = const Value.absent(),
    Value<IconSource?> iconSource = const Value.absent(),
    Value<String?> website = const Value.absent(),
    bool? isVariableAmount,
  }) => SubscriptionRow(
    id: id ?? this.id,
    name: name ?? this.name,
    amount: amount ?? this.amount,
    currency: currency ?? this.currency,
    period: period ?? this.period,
    startDate: startDate ?? this.startDate,
    category: category ?? this.category,
    isActive: isActive ?? this.isActive,
    trialEndDate: trialEndDate.present ? trialEndDate.value : this.trialEndDate,
    iconPath: iconPath.present ? iconPath.value : this.iconPath,
    iconSource: iconSource.present ? iconSource.value : this.iconSource,
    website: website.present ? website.value : this.website,
    isVariableAmount: isVariableAmount ?? this.isVariableAmount,
  );
  SubscriptionRow copyWithCompanion(SubscriptionsCompanion data) {
    return SubscriptionRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      amount: data.amount.present ? data.amount.value : this.amount,
      currency: data.currency.present ? data.currency.value : this.currency,
      period: data.period.present ? data.period.value : this.period,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      category: data.category.present ? data.category.value : this.category,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      trialEndDate: data.trialEndDate.present
          ? data.trialEndDate.value
          : this.trialEndDate,
      iconPath: data.iconPath.present ? data.iconPath.value : this.iconPath,
      iconSource: data.iconSource.present
          ? data.iconSource.value
          : this.iconSource,
      website: data.website.present ? data.website.value : this.website,
      isVariableAmount: data.isVariableAmount.present
          ? data.isVariableAmount.value
          : this.isVariableAmount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SubscriptionRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('period: $period, ')
          ..write('startDate: $startDate, ')
          ..write('category: $category, ')
          ..write('isActive: $isActive, ')
          ..write('trialEndDate: $trialEndDate, ')
          ..write('iconPath: $iconPath, ')
          ..write('iconSource: $iconSource, ')
          ..write('website: $website, ')
          ..write('isVariableAmount: $isVariableAmount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    amount,
    currency,
    period,
    startDate,
    category,
    isActive,
    trialEndDate,
    iconPath,
    iconSource,
    website,
    isVariableAmount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SubscriptionRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.amount == this.amount &&
          other.currency == this.currency &&
          other.period == this.period &&
          other.startDate == this.startDate &&
          other.category == this.category &&
          other.isActive == this.isActive &&
          other.trialEndDate == this.trialEndDate &&
          other.iconPath == this.iconPath &&
          other.iconSource == this.iconSource &&
          other.website == this.website &&
          other.isVariableAmount == this.isVariableAmount);
}

class SubscriptionsCompanion extends UpdateCompanion<SubscriptionRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<double> amount;
  final Value<String> currency;
  final Value<BillingPeriod> period;
  final Value<DateTime> startDate;
  final Value<String> category;
  final Value<bool> isActive;
  final Value<DateTime?> trialEndDate;
  final Value<String?> iconPath;
  final Value<IconSource?> iconSource;
  final Value<String?> website;
  final Value<bool> isVariableAmount;
  const SubscriptionsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.period = const Value.absent(),
    this.startDate = const Value.absent(),
    this.category = const Value.absent(),
    this.isActive = const Value.absent(),
    this.trialEndDate = const Value.absent(),
    this.iconPath = const Value.absent(),
    this.iconSource = const Value.absent(),
    this.website = const Value.absent(),
    this.isVariableAmount = const Value.absent(),
  });
  SubscriptionsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required double amount,
    this.currency = const Value.absent(),
    required BillingPeriod period,
    required DateTime startDate,
    this.category = const Value.absent(),
    this.isActive = const Value.absent(),
    this.trialEndDate = const Value.absent(),
    this.iconPath = const Value.absent(),
    this.iconSource = const Value.absent(),
    this.website = const Value.absent(),
    this.isVariableAmount = const Value.absent(),
  }) : name = Value(name),
       amount = Value(amount),
       period = Value(period),
       startDate = Value(startDate);
  static Insertable<SubscriptionRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<double>? amount,
    Expression<String>? currency,
    Expression<String>? period,
    Expression<DateTime>? startDate,
    Expression<String>? category,
    Expression<bool>? isActive,
    Expression<DateTime>? trialEndDate,
    Expression<String>? iconPath,
    Expression<String>? iconSource,
    Expression<String>? website,
    Expression<bool>? isVariableAmount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (period != null) 'period': period,
      if (startDate != null) 'start_date': startDate,
      if (category != null) 'category': category,
      if (isActive != null) 'is_active': isActive,
      if (trialEndDate != null) 'trial_end_date': trialEndDate,
      if (iconPath != null) 'icon_path': iconPath,
      if (iconSource != null) 'icon_source': iconSource,
      if (website != null) 'website': website,
      if (isVariableAmount != null) 'is_variable_amount': isVariableAmount,
    });
  }

  SubscriptionsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<double>? amount,
    Value<String>? currency,
    Value<BillingPeriod>? period,
    Value<DateTime>? startDate,
    Value<String>? category,
    Value<bool>? isActive,
    Value<DateTime?>? trialEndDate,
    Value<String?>? iconPath,
    Value<IconSource?>? iconSource,
    Value<String?>? website,
    Value<bool>? isVariableAmount,
  }) {
    return SubscriptionsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      period: period ?? this.period,
      startDate: startDate ?? this.startDate,
      category: category ?? this.category,
      isActive: isActive ?? this.isActive,
      trialEndDate: trialEndDate ?? this.trialEndDate,
      iconPath: iconPath ?? this.iconPath,
      iconSource: iconSource ?? this.iconSource,
      website: website ?? this.website,
      isVariableAmount: isVariableAmount ?? this.isVariableAmount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (period.present) {
      map['period'] = Variable<String>(
        $SubscriptionsTable.$converterperiod.toSql(period.value),
      );
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (trialEndDate.present) {
      map['trial_end_date'] = Variable<DateTime>(trialEndDate.value);
    }
    if (iconPath.present) {
      map['icon_path'] = Variable<String>(iconPath.value);
    }
    if (iconSource.present) {
      map['icon_source'] = Variable<String>(
        $SubscriptionsTable.$convertericonSourcen.toSql(iconSource.value),
      );
    }
    if (website.present) {
      map['website'] = Variable<String>(website.value);
    }
    if (isVariableAmount.present) {
      map['is_variable_amount'] = Variable<bool>(isVariableAmount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubscriptionsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('period: $period, ')
          ..write('startDate: $startDate, ')
          ..write('category: $category, ')
          ..write('isActive: $isActive, ')
          ..write('trialEndDate: $trialEndDate, ')
          ..write('iconPath: $iconPath, ')
          ..write('iconSource: $iconSource, ')
          ..write('website: $website, ')
          ..write('isVariableAmount: $isVariableAmount')
          ..write(')'))
        .toString();
  }
}

class $PriceChangesTable extends PriceChanges
    with TableInfo<$PriceChangesTable, PriceChangeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PriceChangesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _subscriptionIdMeta = const VerificationMeta(
    'subscriptionId',
  );
  @override
  late final GeneratedColumn<int> subscriptionId = GeneratedColumn<int>(
    'subscription_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _oldAmountMeta = const VerificationMeta(
    'oldAmount',
  );
  @override
  late final GeneratedColumn<double> oldAmount = GeneratedColumn<double>(
    'old_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _newAmountMeta = const VerificationMeta(
    'newAmount',
  );
  @override
  late final GeneratedColumn<double> newAmount = GeneratedColumn<double>(
    'new_amount',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changedAtMeta = const VerificationMeta(
    'changedAt',
  );
  @override
  late final GeneratedColumn<DateTime> changedAt = GeneratedColumn<DateTime>(
    'changed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    subscriptionId,
    oldAmount,
    newAmount,
    currency,
    changedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'price_changes';
  @override
  VerificationContext validateIntegrity(
    Insertable<PriceChangeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('subscription_id')) {
      context.handle(
        _subscriptionIdMeta,
        subscriptionId.isAcceptableOrUnknown(
          data['subscription_id']!,
          _subscriptionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_subscriptionIdMeta);
    }
    if (data.containsKey('old_amount')) {
      context.handle(
        _oldAmountMeta,
        oldAmount.isAcceptableOrUnknown(data['old_amount']!, _oldAmountMeta),
      );
    } else if (isInserting) {
      context.missing(_oldAmountMeta);
    }
    if (data.containsKey('new_amount')) {
      context.handle(
        _newAmountMeta,
        newAmount.isAcceptableOrUnknown(data['new_amount']!, _newAmountMeta),
      );
    } else if (isInserting) {
      context.missing(_newAmountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('changed_at')) {
      context.handle(
        _changedAtMeta,
        changedAt.isAcceptableOrUnknown(data['changed_at']!, _changedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_changedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PriceChangeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PriceChangeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      subscriptionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}subscription_id'],
      )!,
      oldAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}old_amount'],
      )!,
      newAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}new_amount'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      changedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}changed_at'],
      )!,
    );
  }

  @override
  $PriceChangesTable createAlias(String alias) {
    return $PriceChangesTable(attachedDatabase, alias);
  }
}

class PriceChangeRow extends DataClass implements Insertable<PriceChangeRow> {
  final int id;
  final int subscriptionId;
  final double oldAmount;
  final double newAmount;
  final String currency;
  final DateTime changedAt;
  const PriceChangeRow({
    required this.id,
    required this.subscriptionId,
    required this.oldAmount,
    required this.newAmount,
    required this.currency,
    required this.changedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['subscription_id'] = Variable<int>(subscriptionId);
    map['old_amount'] = Variable<double>(oldAmount);
    map['new_amount'] = Variable<double>(newAmount);
    map['currency'] = Variable<String>(currency);
    map['changed_at'] = Variable<DateTime>(changedAt);
    return map;
  }

  PriceChangesCompanion toCompanion(bool nullToAbsent) {
    return PriceChangesCompanion(
      id: Value(id),
      subscriptionId: Value(subscriptionId),
      oldAmount: Value(oldAmount),
      newAmount: Value(newAmount),
      currency: Value(currency),
      changedAt: Value(changedAt),
    );
  }

  factory PriceChangeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PriceChangeRow(
      id: serializer.fromJson<int>(json['id']),
      subscriptionId: serializer.fromJson<int>(json['subscriptionId']),
      oldAmount: serializer.fromJson<double>(json['oldAmount']),
      newAmount: serializer.fromJson<double>(json['newAmount']),
      currency: serializer.fromJson<String>(json['currency']),
      changedAt: serializer.fromJson<DateTime>(json['changedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'subscriptionId': serializer.toJson<int>(subscriptionId),
      'oldAmount': serializer.toJson<double>(oldAmount),
      'newAmount': serializer.toJson<double>(newAmount),
      'currency': serializer.toJson<String>(currency),
      'changedAt': serializer.toJson<DateTime>(changedAt),
    };
  }

  PriceChangeRow copyWith({
    int? id,
    int? subscriptionId,
    double? oldAmount,
    double? newAmount,
    String? currency,
    DateTime? changedAt,
  }) => PriceChangeRow(
    id: id ?? this.id,
    subscriptionId: subscriptionId ?? this.subscriptionId,
    oldAmount: oldAmount ?? this.oldAmount,
    newAmount: newAmount ?? this.newAmount,
    currency: currency ?? this.currency,
    changedAt: changedAt ?? this.changedAt,
  );
  PriceChangeRow copyWithCompanion(PriceChangesCompanion data) {
    return PriceChangeRow(
      id: data.id.present ? data.id.value : this.id,
      subscriptionId: data.subscriptionId.present
          ? data.subscriptionId.value
          : this.subscriptionId,
      oldAmount: data.oldAmount.present ? data.oldAmount.value : this.oldAmount,
      newAmount: data.newAmount.present ? data.newAmount.value : this.newAmount,
      currency: data.currency.present ? data.currency.value : this.currency,
      changedAt: data.changedAt.present ? data.changedAt.value : this.changedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PriceChangeRow(')
          ..write('id: $id, ')
          ..write('subscriptionId: $subscriptionId, ')
          ..write('oldAmount: $oldAmount, ')
          ..write('newAmount: $newAmount, ')
          ..write('currency: $currency, ')
          ..write('changedAt: $changedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    subscriptionId,
    oldAmount,
    newAmount,
    currency,
    changedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PriceChangeRow &&
          other.id == this.id &&
          other.subscriptionId == this.subscriptionId &&
          other.oldAmount == this.oldAmount &&
          other.newAmount == this.newAmount &&
          other.currency == this.currency &&
          other.changedAt == this.changedAt);
}

class PriceChangesCompanion extends UpdateCompanion<PriceChangeRow> {
  final Value<int> id;
  final Value<int> subscriptionId;
  final Value<double> oldAmount;
  final Value<double> newAmount;
  final Value<String> currency;
  final Value<DateTime> changedAt;
  const PriceChangesCompanion({
    this.id = const Value.absent(),
    this.subscriptionId = const Value.absent(),
    this.oldAmount = const Value.absent(),
    this.newAmount = const Value.absent(),
    this.currency = const Value.absent(),
    this.changedAt = const Value.absent(),
  });
  PriceChangesCompanion.insert({
    this.id = const Value.absent(),
    required int subscriptionId,
    required double oldAmount,
    required double newAmount,
    required String currency,
    required DateTime changedAt,
  }) : subscriptionId = Value(subscriptionId),
       oldAmount = Value(oldAmount),
       newAmount = Value(newAmount),
       currency = Value(currency),
       changedAt = Value(changedAt);
  static Insertable<PriceChangeRow> custom({
    Expression<int>? id,
    Expression<int>? subscriptionId,
    Expression<double>? oldAmount,
    Expression<double>? newAmount,
    Expression<String>? currency,
    Expression<DateTime>? changedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (subscriptionId != null) 'subscription_id': subscriptionId,
      if (oldAmount != null) 'old_amount': oldAmount,
      if (newAmount != null) 'new_amount': newAmount,
      if (currency != null) 'currency': currency,
      if (changedAt != null) 'changed_at': changedAt,
    });
  }

  PriceChangesCompanion copyWith({
    Value<int>? id,
    Value<int>? subscriptionId,
    Value<double>? oldAmount,
    Value<double>? newAmount,
    Value<String>? currency,
    Value<DateTime>? changedAt,
  }) {
    return PriceChangesCompanion(
      id: id ?? this.id,
      subscriptionId: subscriptionId ?? this.subscriptionId,
      oldAmount: oldAmount ?? this.oldAmount,
      newAmount: newAmount ?? this.newAmount,
      currency: currency ?? this.currency,
      changedAt: changedAt ?? this.changedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (subscriptionId.present) {
      map['subscription_id'] = Variable<int>(subscriptionId.value);
    }
    if (oldAmount.present) {
      map['old_amount'] = Variable<double>(oldAmount.value);
    }
    if (newAmount.present) {
      map['new_amount'] = Variable<double>(newAmount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (changedAt.present) {
      map['changed_at'] = Variable<DateTime>(changedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PriceChangesCompanion(')
          ..write('id: $id, ')
          ..write('subscriptionId: $subscriptionId, ')
          ..write('oldAmount: $oldAmount, ')
          ..write('newAmount: $newAmount, ')
          ..write('currency: $currency, ')
          ..write('changedAt: $changedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SubscriptionsTable subscriptions = $SubscriptionsTable(this);
  late final $PriceChangesTable priceChanges = $PriceChangesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    subscriptions,
    priceChanges,
  ];
}

typedef $$SubscriptionsTableCreateCompanionBuilder =
    SubscriptionsCompanion Function({
      Value<int> id,
      required String name,
      required double amount,
      Value<String> currency,
      required BillingPeriod period,
      required DateTime startDate,
      Value<String> category,
      Value<bool> isActive,
      Value<DateTime?> trialEndDate,
      Value<String?> iconPath,
      Value<IconSource?> iconSource,
      Value<String?> website,
      Value<bool> isVariableAmount,
    });
typedef $$SubscriptionsTableUpdateCompanionBuilder =
    SubscriptionsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<double> amount,
      Value<String> currency,
      Value<BillingPeriod> period,
      Value<DateTime> startDate,
      Value<String> category,
      Value<bool> isActive,
      Value<DateTime?> trialEndDate,
      Value<String?> iconPath,
      Value<IconSource?> iconSource,
      Value<String?> website,
      Value<bool> isVariableAmount,
    });

class $$SubscriptionsTableFilterComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<BillingPeriod, BillingPeriod, String>
  get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get trialEndDate => $composableBuilder(
    column: $table.trialEndDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconPath => $composableBuilder(
    column: $table.iconPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<IconSource?, IconSource, String>
  get iconSource => $composableBuilder(
    column: $table.iconSource,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get website => $composableBuilder(
    column: $table.website,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isVariableAmount => $composableBuilder(
    column: $table.isVariableAmount,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SubscriptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get period => $composableBuilder(
    column: $table.period,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get trialEndDate => $composableBuilder(
    column: $table.trialEndDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconPath => $composableBuilder(
    column: $table.iconPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconSource => $composableBuilder(
    column: $table.iconSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get website => $composableBuilder(
    column: $table.website,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isVariableAmount => $composableBuilder(
    column: $table.isVariableAmount,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SubscriptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BillingPeriod, String> get period =>
      $composableBuilder(column: $table.period, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get trialEndDate => $composableBuilder(
    column: $table.trialEndDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iconPath =>
      $composableBuilder(column: $table.iconPath, builder: (column) => column);

  GeneratedColumnWithTypeConverter<IconSource?, String> get iconSource =>
      $composableBuilder(
        column: $table.iconSource,
        builder: (column) => column,
      );

  GeneratedColumn<String> get website =>
      $composableBuilder(column: $table.website, builder: (column) => column);

  GeneratedColumn<bool> get isVariableAmount => $composableBuilder(
    column: $table.isVariableAmount,
    builder: (column) => column,
  );
}

class $$SubscriptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubscriptionsTable,
          SubscriptionRow,
          $$SubscriptionsTableFilterComposer,
          $$SubscriptionsTableOrderingComposer,
          $$SubscriptionsTableAnnotationComposer,
          $$SubscriptionsTableCreateCompanionBuilder,
          $$SubscriptionsTableUpdateCompanionBuilder,
          (
            SubscriptionRow,
            BaseReferences<_$AppDatabase, $SubscriptionsTable, SubscriptionRow>,
          ),
          SubscriptionRow,
          PrefetchHooks Function()
        > {
  $$SubscriptionsTableTableManager(_$AppDatabase db, $SubscriptionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubscriptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubscriptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubscriptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> amount = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<BillingPeriod> period = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime?> trialEndDate = const Value.absent(),
                Value<String?> iconPath = const Value.absent(),
                Value<IconSource?> iconSource = const Value.absent(),
                Value<String?> website = const Value.absent(),
                Value<bool> isVariableAmount = const Value.absent(),
              }) => SubscriptionsCompanion(
                id: id,
                name: name,
                amount: amount,
                currency: currency,
                period: period,
                startDate: startDate,
                category: category,
                isActive: isActive,
                trialEndDate: trialEndDate,
                iconPath: iconPath,
                iconSource: iconSource,
                website: website,
                isVariableAmount: isVariableAmount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required double amount,
                Value<String> currency = const Value.absent(),
                required BillingPeriod period,
                required DateTime startDate,
                Value<String> category = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime?> trialEndDate = const Value.absent(),
                Value<String?> iconPath = const Value.absent(),
                Value<IconSource?> iconSource = const Value.absent(),
                Value<String?> website = const Value.absent(),
                Value<bool> isVariableAmount = const Value.absent(),
              }) => SubscriptionsCompanion.insert(
                id: id,
                name: name,
                amount: amount,
                currency: currency,
                period: period,
                startDate: startDate,
                category: category,
                isActive: isActive,
                trialEndDate: trialEndDate,
                iconPath: iconPath,
                iconSource: iconSource,
                website: website,
                isVariableAmount: isVariableAmount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SubscriptionsTable, SubscriptionRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SubscriptionsTable,
                    SubscriptionRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SubscriptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubscriptionsTable,
      SubscriptionRow,
      $$SubscriptionsTableFilterComposer,
      $$SubscriptionsTableOrderingComposer,
      $$SubscriptionsTableAnnotationComposer,
      $$SubscriptionsTableCreateCompanionBuilder,
      $$SubscriptionsTableUpdateCompanionBuilder,
      (
        SubscriptionRow,
        BaseReferences<_$AppDatabase, $SubscriptionsTable, SubscriptionRow>,
      ),
      SubscriptionRow,
      PrefetchHooks Function()
    >;
typedef $$PriceChangesTableCreateCompanionBuilder =
    PriceChangesCompanion Function({
      Value<int> id,
      required int subscriptionId,
      required double oldAmount,
      required double newAmount,
      required String currency,
      required DateTime changedAt,
    });
typedef $$PriceChangesTableUpdateCompanionBuilder =
    PriceChangesCompanion Function({
      Value<int> id,
      Value<int> subscriptionId,
      Value<double> oldAmount,
      Value<double> newAmount,
      Value<String> currency,
      Value<DateTime> changedAt,
    });

class $$PriceChangesTableFilterComposer
    extends Composer<_$AppDatabase, $PriceChangesTable> {
  $$PriceChangesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get subscriptionId => $composableBuilder(
    column: $table.subscriptionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get oldAmount => $composableBuilder(
    column: $table.oldAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get newAmount => $composableBuilder(
    column: $table.newAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PriceChangesTableOrderingComposer
    extends Composer<_$AppDatabase, $PriceChangesTable> {
  $$PriceChangesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get subscriptionId => $composableBuilder(
    column: $table.subscriptionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get oldAmount => $composableBuilder(
    column: $table.oldAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get newAmount => $composableBuilder(
    column: $table.newAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get changedAt => $composableBuilder(
    column: $table.changedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PriceChangesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PriceChangesTable> {
  $$PriceChangesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get subscriptionId => $composableBuilder(
    column: $table.subscriptionId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get oldAmount =>
      $composableBuilder(column: $table.oldAmount, builder: (column) => column);

  GeneratedColumn<double> get newAmount =>
      $composableBuilder(column: $table.newAmount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<DateTime> get changedAt =>
      $composableBuilder(column: $table.changedAt, builder: (column) => column);
}

class $$PriceChangesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PriceChangesTable,
          PriceChangeRow,
          $$PriceChangesTableFilterComposer,
          $$PriceChangesTableOrderingComposer,
          $$PriceChangesTableAnnotationComposer,
          $$PriceChangesTableCreateCompanionBuilder,
          $$PriceChangesTableUpdateCompanionBuilder,
          (
            PriceChangeRow,
            BaseReferences<_$AppDatabase, $PriceChangesTable, PriceChangeRow>,
          ),
          PriceChangeRow,
          PrefetchHooks Function()
        > {
  $$PriceChangesTableTableManager(_$AppDatabase db, $PriceChangesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PriceChangesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PriceChangesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PriceChangesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> subscriptionId = const Value.absent(),
                Value<double> oldAmount = const Value.absent(),
                Value<double> newAmount = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<DateTime> changedAt = const Value.absent(),
              }) => PriceChangesCompanion(
                id: id,
                subscriptionId: subscriptionId,
                oldAmount: oldAmount,
                newAmount: newAmount,
                currency: currency,
                changedAt: changedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int subscriptionId,
                required double oldAmount,
                required double newAmount,
                required String currency,
                required DateTime changedAt,
              }) => PriceChangesCompanion.insert(
                id: id,
                subscriptionId: subscriptionId,
                oldAmount: oldAmount,
                newAmount: newAmount,
                currency: currency,
                changedAt: changedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PriceChangesTable, PriceChangeRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $PriceChangesTable,
                    PriceChangeRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PriceChangesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PriceChangesTable,
      PriceChangeRow,
      $$PriceChangesTableFilterComposer,
      $$PriceChangesTableOrderingComposer,
      $$PriceChangesTableAnnotationComposer,
      $$PriceChangesTableCreateCompanionBuilder,
      $$PriceChangesTableUpdateCompanionBuilder,
      (
        PriceChangeRow,
        BaseReferences<_$AppDatabase, $PriceChangesTable, PriceChangeRow>,
      ),
      PriceChangeRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SubscriptionsTableTableManager get subscriptions =>
      $$SubscriptionsTableTableManager(_db, _db.subscriptions);
  $$PriceChangesTableTableManager get priceChanges =>
      $$PriceChangesTableTableManager(_db, _db.priceChanges);
}
