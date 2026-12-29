// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $AccountsTable extends Accounts with TableInfo<$AccountsTable, Account> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<AccountType, int> type =
      GeneratedColumn<int>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<AccountType>($AccountsTable.$convertertype);
  static const VerificationMeta _openingBalanceMeta = const VerificationMeta(
    'openingBalance',
  );
  @override
  late final GeneratedColumn<int> openingBalance = GeneratedColumn<int>(
    'opening_balance',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, type, openingBalance];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Account> instance, {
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
    if (data.containsKey('opening_balance')) {
      context.handle(
        _openingBalanceMeta,
        openingBalance.isAcceptableOrUnknown(
          data['opening_balance']!,
          _openingBalanceMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Account(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: $AccountsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}type'],
        )!,
      ),
      openingBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opening_balance'],
      )!,
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AccountType, int, int> $convertertype =
      const EnumIndexConverter<AccountType>(AccountType.values);
}

class Account extends DataClass implements Insertable<Account> {
  final int id;
  final String name;
  final AccountType type;
  final int openingBalance;
  const Account({
    required this.id,
    required this.name,
    required this.type,
    required this.openingBalance,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['type'] = Variable<int>($AccountsTable.$convertertype.toSql(type));
    }
    map['opening_balance'] = Variable<int>(openingBalance);
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      openingBalance: Value(openingBalance),
    );
  }

  factory Account.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: $AccountsTable.$convertertype.fromJson(
        serializer.fromJson<int>(json['type']),
      ),
      openingBalance: serializer.fromJson<int>(json['openingBalance']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<int>(
        $AccountsTable.$convertertype.toJson(type),
      ),
      'openingBalance': serializer.toJson<int>(openingBalance),
    };
  }

  Account copyWith({
    int? id,
    String? name,
    AccountType? type,
    int? openingBalance,
  }) => Account(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    openingBalance: openingBalance ?? this.openingBalance,
  );
  Account copyWithCompanion(AccountsCompanion data) {
    return Account(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      openingBalance: data.openingBalance.present
          ? data.openingBalance.value
          : this.openingBalance,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('openingBalance: $openingBalance')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, type, openingBalance);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.openingBalance == this.openingBalance);
}

class AccountsCompanion extends UpdateCompanion<Account> {
  final Value<int> id;
  final Value<String> name;
  final Value<AccountType> type;
  final Value<int> openingBalance;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.openingBalance = const Value.absent(),
  });
  AccountsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required AccountType type,
    this.openingBalance = const Value.absent(),
  }) : name = Value(name),
       type = Value(type);
  static Insertable<Account> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? type,
    Expression<int>? openingBalance,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (openingBalance != null) 'opening_balance': openingBalance,
    });
  }

  AccountsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<AccountType>? type,
    Value<int>? openingBalance,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      openingBalance: openingBalance ?? this.openingBalance,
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
    if (type.present) {
      map['type'] = Variable<int>(
        $AccountsTable.$convertertype.toSql(type.value),
      );
    }
    if (openingBalance.present) {
      map['opening_balance'] = Variable<int>(openingBalance.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('openingBalance: $openingBalance')
          ..write(')'))
        .toString();
  }
}

class $CategoriesTable extends Categories
    with TableInfo<$CategoriesTable, Category> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoriesTable(this.attachedDatabase, [this._alias]);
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CategoryKind, int> kind =
      GeneratedColumn<int>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<CategoryKind>($CategoriesTable.$converterkind);
  static const VerificationMeta _isDefaultMeta = const VerificationMeta(
    'isDefault',
  );
  @override
  late final GeneratedColumn<bool> isDefault = GeneratedColumn<bool>(
    'is_default',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_default" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, icon, kind, isDefault];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<Category> instance, {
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
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('is_default')) {
      context.handle(
        _isDefaultMeta,
        isDefault.isAcceptableOrUnknown(data['is_default']!, _isDefaultMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Category map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Category(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      kind: $CategoriesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}kind'],
        )!,
      ),
      isDefault: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_default'],
      )!,
    );
  }

  @override
  $CategoriesTable createAlias(String alias) {
    return $CategoriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CategoryKind, int, int> $converterkind =
      const EnumIndexConverter<CategoryKind>(CategoryKind.values);
}

class Category extends DataClass implements Insertable<Category> {
  final int id;
  final String name;
  final String icon;
  final CategoryKind kind;
  final bool isDefault;
  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.kind,
    required this.isDefault,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['icon'] = Variable<String>(icon);
    {
      map['kind'] = Variable<int>($CategoriesTable.$converterkind.toSql(kind));
    }
    map['is_default'] = Variable<bool>(isDefault);
    return map;
  }

  CategoriesCompanion toCompanion(bool nullToAbsent) {
    return CategoriesCompanion(
      id: Value(id),
      name: Value(name),
      icon: Value(icon),
      kind: Value(kind),
      isDefault: Value(isDefault),
    );
  }

  factory Category.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Category(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      icon: serializer.fromJson<String>(json['icon']),
      kind: $CategoriesTable.$converterkind.fromJson(
        serializer.fromJson<int>(json['kind']),
      ),
      isDefault: serializer.fromJson<bool>(json['isDefault']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'icon': serializer.toJson<String>(icon),
      'kind': serializer.toJson<int>(
        $CategoriesTable.$converterkind.toJson(kind),
      ),
      'isDefault': serializer.toJson<bool>(isDefault),
    };
  }

  Category copyWith({
    int? id,
    String? name,
    String? icon,
    CategoryKind? kind,
    bool? isDefault,
  }) => Category(
    id: id ?? this.id,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    kind: kind ?? this.kind,
    isDefault: isDefault ?? this.isDefault,
  );
  Category copyWithCompanion(CategoriesCompanion data) {
    return Category(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      icon: data.icon.present ? data.icon.value : this.icon,
      kind: data.kind.present ? data.kind.value : this.kind,
      isDefault: data.isDefault.present ? data.isDefault.value : this.isDefault,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Category(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('kind: $kind, ')
          ..write('isDefault: $isDefault')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, icon, kind, isDefault);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Category &&
          other.id == this.id &&
          other.name == this.name &&
          other.icon == this.icon &&
          other.kind == this.kind &&
          other.isDefault == this.isDefault);
}

class CategoriesCompanion extends UpdateCompanion<Category> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> icon;
  final Value<CategoryKind> kind;
  final Value<bool> isDefault;
  const CategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.icon = const Value.absent(),
    this.kind = const Value.absent(),
    this.isDefault = const Value.absent(),
  });
  CategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String icon,
    required CategoryKind kind,
    this.isDefault = const Value.absent(),
  }) : name = Value(name),
       icon = Value(icon),
       kind = Value(kind);
  static Insertable<Category> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? icon,
    Expression<int>? kind,
    Expression<bool>? isDefault,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (icon != null) 'icon': icon,
      if (kind != null) 'kind': kind,
      if (isDefault != null) 'is_default': isDefault,
    });
  }

  CategoriesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<String>? icon,
    Value<CategoryKind>? kind,
    Value<bool>? isDefault,
  }) {
    return CategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      kind: kind ?? this.kind,
      isDefault: isDefault ?? this.isDefault,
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
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (kind.present) {
      map['kind'] = Variable<int>(
        $CategoriesTable.$converterkind.toSql(kind.value),
      );
    }
    if (isDefault.present) {
      map['is_default'] = Variable<bool>(isDefault.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('icon: $icon, ')
          ..write('kind: $kind, ')
          ..write('isDefault: $isDefault')
          ..write(')'))
        .toString();
  }
}

class $OutingsTable extends Outings with TableInfo<$OutingsTable, Outing> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutingsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, title, date, categoryId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Outing> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Outing map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Outing(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
    );
  }

  @override
  $OutingsTable createAlias(String alias) {
    return $OutingsTable(attachedDatabase, alias);
  }
}

class Outing extends DataClass implements Insertable<Outing> {
  final int id;
  final String title;
  final DateTime date;
  final int categoryId;
  const Outing({
    required this.id,
    required this.title,
    required this.date,
    required this.categoryId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['date'] = Variable<DateTime>(date);
    map['category_id'] = Variable<int>(categoryId);
    return map;
  }

  OutingsCompanion toCompanion(bool nullToAbsent) {
    return OutingsCompanion(
      id: Value(id),
      title: Value(title),
      date: Value(date),
      categoryId: Value(categoryId),
    );
  }

  factory Outing.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Outing(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      date: serializer.fromJson<DateTime>(json['date']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'date': serializer.toJson<DateTime>(date),
      'categoryId': serializer.toJson<int>(categoryId),
    };
  }

  Outing copyWith({int? id, String? title, DateTime? date, int? categoryId}) =>
      Outing(
        id: id ?? this.id,
        title: title ?? this.title,
        date: date ?? this.date,
        categoryId: categoryId ?? this.categoryId,
      );
  Outing copyWithCompanion(OutingsCompanion data) {
    return Outing(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      date: data.date.present ? data.date.value : this.date,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Outing(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('date: $date, ')
          ..write('categoryId: $categoryId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, date, categoryId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Outing &&
          other.id == this.id &&
          other.title == this.title &&
          other.date == this.date &&
          other.categoryId == this.categoryId);
}

class OutingsCompanion extends UpdateCompanion<Outing> {
  final Value<int> id;
  final Value<String> title;
  final Value<DateTime> date;
  final Value<int> categoryId;
  const OutingsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.date = const Value.absent(),
    this.categoryId = const Value.absent(),
  });
  OutingsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required DateTime date,
    required int categoryId,
  }) : title = Value(title),
       date = Value(date),
       categoryId = Value(categoryId);
  static Insertable<Outing> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<DateTime>? date,
    Expression<int>? categoryId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (date != null) 'date': date,
      if (categoryId != null) 'category_id': categoryId,
    });
  }

  OutingsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<DateTime>? date,
    Value<int>? categoryId,
  }) {
    return OutingsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      categoryId: categoryId ?? this.categoryId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutingsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('date: $date, ')
          ..write('categoryId: $categoryId')
          ..write(')'))
        .toString();
  }
}

class $GiftsTable extends Gifts with TableInfo<$GiftsTable, Gift> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GiftsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _personMeta = const VerificationMeta('person');
  @override
  late final GeneratedColumn<String> person = GeneratedColumn<String>(
    'person',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<GiftSource, int> source =
      GeneratedColumn<int>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<GiftSource>($GiftsTable.$convertersource);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<InvestmentKind?, int> kind =
      GeneratedColumn<int>(
        'kind',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<InvestmentKind?>($GiftsTable.$converterkindn);
  @override
  late final GeneratedColumnWithTypeConverter<CoinType?, int> coinType =
      GeneratedColumn<int>(
        'coin_type',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<CoinType?>($GiftsTable.$convertercoinTypen);
  static const VerificationMeta _coinSootMeta = const VerificationMeta(
    'coinSoot',
  );
  @override
  late final GeneratedColumn<int> coinSoot = GeneratedColumn<int>(
    'coin_soot',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _occasionMeta = const VerificationMeta(
    'occasion',
  );
  @override
  late final GeneratedColumn<String> occasion = GeneratedColumn<String>(
    'occasion',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _toInvestmentsMeta = const VerificationMeta(
    'toInvestments',
  );
  @override
  late final GeneratedColumn<bool> toInvestments = GeneratedColumn<bool>(
    'to_investments',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("to_investments" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    person,
    title,
    source,
    date,
    amount,
    kind,
    coinType,
    coinSoot,
    name,
    quantity,
    occasion,
    toInvestments,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gifts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Gift> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('person')) {
      context.handle(
        _personMeta,
        person.isAcceptableOrUnknown(data['person']!, _personMeta),
      );
    } else if (isInserting) {
      context.missing(_personMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('coin_soot')) {
      context.handle(
        _coinSootMeta,
        coinSoot.isAcceptableOrUnknown(data['coin_soot']!, _coinSootMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('occasion')) {
      context.handle(
        _occasionMeta,
        occasion.isAcceptableOrUnknown(data['occasion']!, _occasionMeta),
      );
    }
    if (data.containsKey('to_investments')) {
      context.handle(
        _toInvestmentsMeta,
        toInvestments.isAcceptableOrUnknown(
          data['to_investments']!,
          _toInvestmentsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Gift map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Gift(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      person: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      source: $GiftsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}source'],
        )!,
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      ),
      kind: $GiftsTable.$converterkindn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}kind'],
        ),
      ),
      coinType: $GiftsTable.$convertercoinTypen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}coin_type'],
        ),
      ),
      coinSoot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}coin_soot'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      ),
      occasion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occasion'],
      )!,
      toInvestments: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}to_investments'],
      )!,
    );
  }

  @override
  $GiftsTable createAlias(String alias) {
    return $GiftsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<GiftSource, int, int> $convertersource =
      const EnumIndexConverter<GiftSource>(GiftSource.values);
  static JsonTypeConverter2<InvestmentKind, int, int> $converterkind =
      const EnumIndexConverter<InvestmentKind>(InvestmentKind.values);
  static JsonTypeConverter2<InvestmentKind?, int?, int?> $converterkindn =
      JsonTypeConverter2.asNullable($converterkind);
  static JsonTypeConverter2<CoinType, int, int> $convertercoinType =
      const EnumIndexConverter<CoinType>(CoinType.values);
  static JsonTypeConverter2<CoinType?, int?, int?> $convertercoinTypen =
      JsonTypeConverter2.asNullable($convertercoinType);
}

class Gift extends DataClass implements Insertable<Gift> {
  final int id;
  final String person;
  final String title;
  final GiftSource source;

  /// Unknown for some gifts given before the app.
  final DateTime? date;
  final int? amount;

  /// What left the investments, or the coin or gold received.
  final InvestmentKind? kind;
  final CoinType? coinType;
  final int? coinSoot;
  final String name;
  final double? quantity;
  final String occasion;

  /// A received coin or gold that counts among the investments.
  final bool toInvestments;
  const Gift({
    required this.id,
    required this.person,
    required this.title,
    required this.source,
    this.date,
    this.amount,
    this.kind,
    this.coinType,
    this.coinSoot,
    required this.name,
    this.quantity,
    required this.occasion,
    required this.toInvestments,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['person'] = Variable<String>(person);
    map['title'] = Variable<String>(title);
    {
      map['source'] = Variable<int>($GiftsTable.$convertersource.toSql(source));
    }
    if (!nullToAbsent || date != null) {
      map['date'] = Variable<DateTime>(date);
    }
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<int>(amount);
    }
    if (!nullToAbsent || kind != null) {
      map['kind'] = Variable<int>($GiftsTable.$converterkindn.toSql(kind));
    }
    if (!nullToAbsent || coinType != null) {
      map['coin_type'] = Variable<int>(
        $GiftsTable.$convertercoinTypen.toSql(coinType),
      );
    }
    if (!nullToAbsent || coinSoot != null) {
      map['coin_soot'] = Variable<int>(coinSoot);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || quantity != null) {
      map['quantity'] = Variable<double>(quantity);
    }
    map['occasion'] = Variable<String>(occasion);
    map['to_investments'] = Variable<bool>(toInvestments);
    return map;
  }

  GiftsCompanion toCompanion(bool nullToAbsent) {
    return GiftsCompanion(
      id: Value(id),
      person: Value(person),
      title: Value(title),
      source: Value(source),
      date: date == null && nullToAbsent ? const Value.absent() : Value(date),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
      kind: kind == null && nullToAbsent ? const Value.absent() : Value(kind),
      coinType: coinType == null && nullToAbsent
          ? const Value.absent()
          : Value(coinType),
      coinSoot: coinSoot == null && nullToAbsent
          ? const Value.absent()
          : Value(coinSoot),
      name: Value(name),
      quantity: quantity == null && nullToAbsent
          ? const Value.absent()
          : Value(quantity),
      occasion: Value(occasion),
      toInvestments: Value(toInvestments),
    );
  }

  factory Gift.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Gift(
      id: serializer.fromJson<int>(json['id']),
      person: serializer.fromJson<String>(json['person']),
      title: serializer.fromJson<String>(json['title']),
      source: $GiftsTable.$convertersource.fromJson(
        serializer.fromJson<int>(json['source']),
      ),
      date: serializer.fromJson<DateTime?>(json['date']),
      amount: serializer.fromJson<int?>(json['amount']),
      kind: $GiftsTable.$converterkindn.fromJson(
        serializer.fromJson<int?>(json['kind']),
      ),
      coinType: $GiftsTable.$convertercoinTypen.fromJson(
        serializer.fromJson<int?>(json['coinType']),
      ),
      coinSoot: serializer.fromJson<int?>(json['coinSoot']),
      name: serializer.fromJson<String>(json['name']),
      quantity: serializer.fromJson<double?>(json['quantity']),
      occasion: serializer.fromJson<String>(json['occasion']),
      toInvestments: serializer.fromJson<bool>(json['toInvestments']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'person': serializer.toJson<String>(person),
      'title': serializer.toJson<String>(title),
      'source': serializer.toJson<int>(
        $GiftsTable.$convertersource.toJson(source),
      ),
      'date': serializer.toJson<DateTime?>(date),
      'amount': serializer.toJson<int?>(amount),
      'kind': serializer.toJson<int?>($GiftsTable.$converterkindn.toJson(kind)),
      'coinType': serializer.toJson<int?>(
        $GiftsTable.$convertercoinTypen.toJson(coinType),
      ),
      'coinSoot': serializer.toJson<int?>(coinSoot),
      'name': serializer.toJson<String>(name),
      'quantity': serializer.toJson<double?>(quantity),
      'occasion': serializer.toJson<String>(occasion),
      'toInvestments': serializer.toJson<bool>(toInvestments),
    };
  }

  Gift copyWith({
    int? id,
    String? person,
    String? title,
    GiftSource? source,
    Value<DateTime?> date = const Value.absent(),
    Value<int?> amount = const Value.absent(),
    Value<InvestmentKind?> kind = const Value.absent(),
    Value<CoinType?> coinType = const Value.absent(),
    Value<int?> coinSoot = const Value.absent(),
    String? name,
    Value<double?> quantity = const Value.absent(),
    String? occasion,
    bool? toInvestments,
  }) => Gift(
    id: id ?? this.id,
    person: person ?? this.person,
    title: title ?? this.title,
    source: source ?? this.source,
    date: date.present ? date.value : this.date,
    amount: amount.present ? amount.value : this.amount,
    kind: kind.present ? kind.value : this.kind,
    coinType: coinType.present ? coinType.value : this.coinType,
    coinSoot: coinSoot.present ? coinSoot.value : this.coinSoot,
    name: name ?? this.name,
    quantity: quantity.present ? quantity.value : this.quantity,
    occasion: occasion ?? this.occasion,
    toInvestments: toInvestments ?? this.toInvestments,
  );
  Gift copyWithCompanion(GiftsCompanion data) {
    return Gift(
      id: data.id.present ? data.id.value : this.id,
      person: data.person.present ? data.person.value : this.person,
      title: data.title.present ? data.title.value : this.title,
      source: data.source.present ? data.source.value : this.source,
      date: data.date.present ? data.date.value : this.date,
      amount: data.amount.present ? data.amount.value : this.amount,
      kind: data.kind.present ? data.kind.value : this.kind,
      coinType: data.coinType.present ? data.coinType.value : this.coinType,
      coinSoot: data.coinSoot.present ? data.coinSoot.value : this.coinSoot,
      name: data.name.present ? data.name.value : this.name,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      occasion: data.occasion.present ? data.occasion.value : this.occasion,
      toInvestments: data.toInvestments.present
          ? data.toInvestments.value
          : this.toInvestments,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Gift(')
          ..write('id: $id, ')
          ..write('person: $person, ')
          ..write('title: $title, ')
          ..write('source: $source, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('kind: $kind, ')
          ..write('coinType: $coinType, ')
          ..write('coinSoot: $coinSoot, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('occasion: $occasion, ')
          ..write('toInvestments: $toInvestments')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    person,
    title,
    source,
    date,
    amount,
    kind,
    coinType,
    coinSoot,
    name,
    quantity,
    occasion,
    toInvestments,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Gift &&
          other.id == this.id &&
          other.person == this.person &&
          other.title == this.title &&
          other.source == this.source &&
          other.date == this.date &&
          other.amount == this.amount &&
          other.kind == this.kind &&
          other.coinType == this.coinType &&
          other.coinSoot == this.coinSoot &&
          other.name == this.name &&
          other.quantity == this.quantity &&
          other.occasion == this.occasion &&
          other.toInvestments == this.toInvestments);
}

class GiftsCompanion extends UpdateCompanion<Gift> {
  final Value<int> id;
  final Value<String> person;
  final Value<String> title;
  final Value<GiftSource> source;
  final Value<DateTime?> date;
  final Value<int?> amount;
  final Value<InvestmentKind?> kind;
  final Value<CoinType?> coinType;
  final Value<int?> coinSoot;
  final Value<String> name;
  final Value<double?> quantity;
  final Value<String> occasion;
  final Value<bool> toInvestments;
  const GiftsCompanion({
    this.id = const Value.absent(),
    this.person = const Value.absent(),
    this.title = const Value.absent(),
    this.source = const Value.absent(),
    this.date = const Value.absent(),
    this.amount = const Value.absent(),
    this.kind = const Value.absent(),
    this.coinType = const Value.absent(),
    this.coinSoot = const Value.absent(),
    this.name = const Value.absent(),
    this.quantity = const Value.absent(),
    this.occasion = const Value.absent(),
    this.toInvestments = const Value.absent(),
  });
  GiftsCompanion.insert({
    this.id = const Value.absent(),
    required String person,
    required String title,
    required GiftSource source,
    this.date = const Value.absent(),
    this.amount = const Value.absent(),
    this.kind = const Value.absent(),
    this.coinType = const Value.absent(),
    this.coinSoot = const Value.absent(),
    this.name = const Value.absent(),
    this.quantity = const Value.absent(),
    this.occasion = const Value.absent(),
    this.toInvestments = const Value.absent(),
  }) : person = Value(person),
       title = Value(title),
       source = Value(source);
  static Insertable<Gift> custom({
    Expression<int>? id,
    Expression<String>? person,
    Expression<String>? title,
    Expression<int>? source,
    Expression<DateTime>? date,
    Expression<int>? amount,
    Expression<int>? kind,
    Expression<int>? coinType,
    Expression<int>? coinSoot,
    Expression<String>? name,
    Expression<double>? quantity,
    Expression<String>? occasion,
    Expression<bool>? toInvestments,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (person != null) 'person': person,
      if (title != null) 'title': title,
      if (source != null) 'source': source,
      if (date != null) 'date': date,
      if (amount != null) 'amount': amount,
      if (kind != null) 'kind': kind,
      if (coinType != null) 'coin_type': coinType,
      if (coinSoot != null) 'coin_soot': coinSoot,
      if (name != null) 'name': name,
      if (quantity != null) 'quantity': quantity,
      if (occasion != null) 'occasion': occasion,
      if (toInvestments != null) 'to_investments': toInvestments,
    });
  }

  GiftsCompanion copyWith({
    Value<int>? id,
    Value<String>? person,
    Value<String>? title,
    Value<GiftSource>? source,
    Value<DateTime?>? date,
    Value<int?>? amount,
    Value<InvestmentKind?>? kind,
    Value<CoinType?>? coinType,
    Value<int?>? coinSoot,
    Value<String>? name,
    Value<double?>? quantity,
    Value<String>? occasion,
    Value<bool>? toInvestments,
  }) {
    return GiftsCompanion(
      id: id ?? this.id,
      person: person ?? this.person,
      title: title ?? this.title,
      source: source ?? this.source,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      kind: kind ?? this.kind,
      coinType: coinType ?? this.coinType,
      coinSoot: coinSoot ?? this.coinSoot,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      occasion: occasion ?? this.occasion,
      toInvestments: toInvestments ?? this.toInvestments,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (person.present) {
      map['person'] = Variable<String>(person.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (source.present) {
      map['source'] = Variable<int>(
        $GiftsTable.$convertersource.toSql(source.value),
      );
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (kind.present) {
      map['kind'] = Variable<int>(
        $GiftsTable.$converterkindn.toSql(kind.value),
      );
    }
    if (coinType.present) {
      map['coin_type'] = Variable<int>(
        $GiftsTable.$convertercoinTypen.toSql(coinType.value),
      );
    }
    if (coinSoot.present) {
      map['coin_soot'] = Variable<int>(coinSoot.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (occasion.present) {
      map['occasion'] = Variable<String>(occasion.value);
    }
    if (toInvestments.present) {
      map['to_investments'] = Variable<bool>(toInvestments.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GiftsCompanion(')
          ..write('id: $id, ')
          ..write('person: $person, ')
          ..write('title: $title, ')
          ..write('source: $source, ')
          ..write('date: $date, ')
          ..write('amount: $amount, ')
          ..write('kind: $kind, ')
          ..write('coinType: $coinType, ')
          ..write('coinSoot: $coinSoot, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('occasion: $occasion, ')
          ..write('toInvestments: $toInvestments')
          ..write(')'))
        .toString();
  }
}

class $InvestmentsTable extends Investments
    with TableInfo<$InvestmentsTable, Investment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvestmentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<InvestmentKind, int> kind =
      GeneratedColumn<int>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<InvestmentKind>($InvestmentsTable.$converterkind);
  @override
  late final GeneratedColumnWithTypeConverter<CoinType?, int> coinType =
      GeneratedColumn<int>(
        'coin_type',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<CoinType?>($InvestmentsTable.$convertercoinTypen);
  static const VerificationMeta _coinSootMeta = const VerificationMeta(
    'coinSoot',
  );
  @override
  late final GeneratedColumn<int> coinSoot = GeneratedColumn<int>(
    'coin_soot',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _enteredAtMeta = const VerificationMeta(
    'enteredAt',
  );
  @override
  late final GeneratedColumn<DateTime> enteredAt = GeneratedColumn<DateTime>(
    'entered_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    amount,
    date,
    kind,
    coinType,
    coinSoot,
    name,
    quantity,
    note,
    description,
    enteredAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'investments';
  @override
  VerificationContext validateIntegrity(
    Insertable<Investment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('coin_soot')) {
      context.handle(
        _coinSootMeta,
        coinSoot.isAcceptableOrUnknown(data['coin_soot']!, _coinSootMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('entered_at')) {
      context.handle(
        _enteredAtMeta,
        enteredAt.isAcceptableOrUnknown(data['entered_at']!, _enteredAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Investment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Investment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      kind: $InvestmentsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}kind'],
        )!,
      ),
      coinType: $InvestmentsTable.$convertercoinTypen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}coin_type'],
        ),
      ),
      coinSoot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}coin_soot'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      enteredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}entered_at'],
      ),
    );
  }

  @override
  $InvestmentsTable createAlias(String alias) {
    return $InvestmentsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<InvestmentKind, int, int> $converterkind =
      const EnumIndexConverter<InvestmentKind>(InvestmentKind.values);
  static JsonTypeConverter2<CoinType, int, int> $convertercoinType =
      const EnumIndexConverter<CoinType>(CoinType.values);
  static JsonTypeConverter2<CoinType?, int?, int?> $convertercoinTypen =
      JsonTypeConverter2.asNullable($convertercoinType);
}

class Investment extends DataClass implements Insertable<Investment> {
  final int id;
  final int amount;
  final DateTime date;
  final InvestmentKind kind;
  final CoinType? coinType;

  /// The weight of one Parsian coin in soot.
  final int? coinSoot;
  final String name;

  /// Soot of gold, a number of coins, or units of what [name] says.
  final double? quantity;
  final String note;

  /// Anything else to remember, such as the price of gold that day.
  final String? description;

  /// When it was typed in, which orders the rows of one day. Null for rows
  /// from before version 17.
  final DateTime? enteredAt;
  const Investment({
    required this.id,
    required this.amount,
    required this.date,
    required this.kind,
    this.coinType,
    this.coinSoot,
    required this.name,
    this.quantity,
    required this.note,
    this.description,
    this.enteredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['amount'] = Variable<int>(amount);
    map['date'] = Variable<DateTime>(date);
    {
      map['kind'] = Variable<int>($InvestmentsTable.$converterkind.toSql(kind));
    }
    if (!nullToAbsent || coinType != null) {
      map['coin_type'] = Variable<int>(
        $InvestmentsTable.$convertercoinTypen.toSql(coinType),
      );
    }
    if (!nullToAbsent || coinSoot != null) {
      map['coin_soot'] = Variable<int>(coinSoot);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || quantity != null) {
      map['quantity'] = Variable<double>(quantity);
    }
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || enteredAt != null) {
      map['entered_at'] = Variable<DateTime>(enteredAt);
    }
    return map;
  }

  InvestmentsCompanion toCompanion(bool nullToAbsent) {
    return InvestmentsCompanion(
      id: Value(id),
      amount: Value(amount),
      date: Value(date),
      kind: Value(kind),
      coinType: coinType == null && nullToAbsent
          ? const Value.absent()
          : Value(coinType),
      coinSoot: coinSoot == null && nullToAbsent
          ? const Value.absent()
          : Value(coinSoot),
      name: Value(name),
      quantity: quantity == null && nullToAbsent
          ? const Value.absent()
          : Value(quantity),
      note: Value(note),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      enteredAt: enteredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(enteredAt),
    );
  }

  factory Investment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Investment(
      id: serializer.fromJson<int>(json['id']),
      amount: serializer.fromJson<int>(json['amount']),
      date: serializer.fromJson<DateTime>(json['date']),
      kind: $InvestmentsTable.$converterkind.fromJson(
        serializer.fromJson<int>(json['kind']),
      ),
      coinType: $InvestmentsTable.$convertercoinTypen.fromJson(
        serializer.fromJson<int?>(json['coinType']),
      ),
      coinSoot: serializer.fromJson<int?>(json['coinSoot']),
      name: serializer.fromJson<String>(json['name']),
      quantity: serializer.fromJson<double?>(json['quantity']),
      note: serializer.fromJson<String>(json['note']),
      description: serializer.fromJson<String?>(json['description']),
      enteredAt: serializer.fromJson<DateTime?>(json['enteredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'amount': serializer.toJson<int>(amount),
      'date': serializer.toJson<DateTime>(date),
      'kind': serializer.toJson<int>(
        $InvestmentsTable.$converterkind.toJson(kind),
      ),
      'coinType': serializer.toJson<int?>(
        $InvestmentsTable.$convertercoinTypen.toJson(coinType),
      ),
      'coinSoot': serializer.toJson<int?>(coinSoot),
      'name': serializer.toJson<String>(name),
      'quantity': serializer.toJson<double?>(quantity),
      'note': serializer.toJson<String>(note),
      'description': serializer.toJson<String?>(description),
      'enteredAt': serializer.toJson<DateTime?>(enteredAt),
    };
  }

  Investment copyWith({
    int? id,
    int? amount,
    DateTime? date,
    InvestmentKind? kind,
    Value<CoinType?> coinType = const Value.absent(),
    Value<int?> coinSoot = const Value.absent(),
    String? name,
    Value<double?> quantity = const Value.absent(),
    String? note,
    Value<String?> description = const Value.absent(),
    Value<DateTime?> enteredAt = const Value.absent(),
  }) => Investment(
    id: id ?? this.id,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    kind: kind ?? this.kind,
    coinType: coinType.present ? coinType.value : this.coinType,
    coinSoot: coinSoot.present ? coinSoot.value : this.coinSoot,
    name: name ?? this.name,
    quantity: quantity.present ? quantity.value : this.quantity,
    note: note ?? this.note,
    description: description.present ? description.value : this.description,
    enteredAt: enteredAt.present ? enteredAt.value : this.enteredAt,
  );
  Investment copyWithCompanion(InvestmentsCompanion data) {
    return Investment(
      id: data.id.present ? data.id.value : this.id,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
      kind: data.kind.present ? data.kind.value : this.kind,
      coinType: data.coinType.present ? data.coinType.value : this.coinType,
      coinSoot: data.coinSoot.present ? data.coinSoot.value : this.coinSoot,
      name: data.name.present ? data.name.value : this.name,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      note: data.note.present ? data.note.value : this.note,
      description: data.description.present
          ? data.description.value
          : this.description,
      enteredAt: data.enteredAt.present ? data.enteredAt.value : this.enteredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Investment(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('kind: $kind, ')
          ..write('coinType: $coinType, ')
          ..write('coinSoot: $coinSoot, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('note: $note, ')
          ..write('description: $description, ')
          ..write('enteredAt: $enteredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    amount,
    date,
    kind,
    coinType,
    coinSoot,
    name,
    quantity,
    note,
    description,
    enteredAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Investment &&
          other.id == this.id &&
          other.amount == this.amount &&
          other.date == this.date &&
          other.kind == this.kind &&
          other.coinType == this.coinType &&
          other.coinSoot == this.coinSoot &&
          other.name == this.name &&
          other.quantity == this.quantity &&
          other.note == this.note &&
          other.description == this.description &&
          other.enteredAt == this.enteredAt);
}

class InvestmentsCompanion extends UpdateCompanion<Investment> {
  final Value<int> id;
  final Value<int> amount;
  final Value<DateTime> date;
  final Value<InvestmentKind> kind;
  final Value<CoinType?> coinType;
  final Value<int?> coinSoot;
  final Value<String> name;
  final Value<double?> quantity;
  final Value<String> note;
  final Value<String?> description;
  final Value<DateTime?> enteredAt;
  const InvestmentsCompanion({
    this.id = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
    this.kind = const Value.absent(),
    this.coinType = const Value.absent(),
    this.coinSoot = const Value.absent(),
    this.name = const Value.absent(),
    this.quantity = const Value.absent(),
    this.note = const Value.absent(),
    this.description = const Value.absent(),
    this.enteredAt = const Value.absent(),
  });
  InvestmentsCompanion.insert({
    this.id = const Value.absent(),
    required int amount,
    required DateTime date,
    required InvestmentKind kind,
    this.coinType = const Value.absent(),
    this.coinSoot = const Value.absent(),
    this.name = const Value.absent(),
    this.quantity = const Value.absent(),
    this.note = const Value.absent(),
    this.description = const Value.absent(),
    this.enteredAt = const Value.absent(),
  }) : amount = Value(amount),
       date = Value(date),
       kind = Value(kind);
  static Insertable<Investment> custom({
    Expression<int>? id,
    Expression<int>? amount,
    Expression<DateTime>? date,
    Expression<int>? kind,
    Expression<int>? coinType,
    Expression<int>? coinSoot,
    Expression<String>? name,
    Expression<double>? quantity,
    Expression<String>? note,
    Expression<String>? description,
    Expression<DateTime>? enteredAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
      if (kind != null) 'kind': kind,
      if (coinType != null) 'coin_type': coinType,
      if (coinSoot != null) 'coin_soot': coinSoot,
      if (name != null) 'name': name,
      if (quantity != null) 'quantity': quantity,
      if (note != null) 'note': note,
      if (description != null) 'description': description,
      if (enteredAt != null) 'entered_at': enteredAt,
    });
  }

  InvestmentsCompanion copyWith({
    Value<int>? id,
    Value<int>? amount,
    Value<DateTime>? date,
    Value<InvestmentKind>? kind,
    Value<CoinType?>? coinType,
    Value<int?>? coinSoot,
    Value<String>? name,
    Value<double?>? quantity,
    Value<String>? note,
    Value<String?>? description,
    Value<DateTime?>? enteredAt,
  }) {
    return InvestmentsCompanion(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      kind: kind ?? this.kind,
      coinType: coinType ?? this.coinType,
      coinSoot: coinSoot ?? this.coinSoot,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      note: note ?? this.note,
      description: description ?? this.description,
      enteredAt: enteredAt ?? this.enteredAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (kind.present) {
      map['kind'] = Variable<int>(
        $InvestmentsTable.$converterkind.toSql(kind.value),
      );
    }
    if (coinType.present) {
      map['coin_type'] = Variable<int>(
        $InvestmentsTable.$convertercoinTypen.toSql(coinType.value),
      );
    }
    if (coinSoot.present) {
      map['coin_soot'] = Variable<int>(coinSoot.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (enteredAt.present) {
      map['entered_at'] = Variable<DateTime>(enteredAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentsCompanion(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('kind: $kind, ')
          ..write('coinType: $coinType, ')
          ..write('coinSoot: $coinSoot, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('note: $note, ')
          ..write('description: $description, ')
          ..write('enteredAt: $enteredAt')
          ..write(')'))
        .toString();
  }
}

class $CreditServicesTable extends CreditServices
    with TableInfo<$CreditServicesTable, CreditService> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CreditServicesTable(this.attachedDatabase, [this._alias]);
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creditLimitMeta = const VerificationMeta(
    'creditLimit',
  );
  @override
  late final GeneratedColumn<int> creditLimit = GeneratedColumn<int>(
    'credit_limit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, creditLimit];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'credit_services';
  @override
  VerificationContext validateIntegrity(
    Insertable<CreditService> instance, {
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
    if (data.containsKey('credit_limit')) {
      context.handle(
        _creditLimitMeta,
        creditLimit.isAcceptableOrUnknown(
          data['credit_limit']!,
          _creditLimitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_creditLimitMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CreditService map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CreditService(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      creditLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}credit_limit'],
      )!,
    );
  }

  @override
  $CreditServicesTable createAlias(String alias) {
    return $CreditServicesTable(attachedDatabase, alias);
  }
}

class CreditService extends DataClass implements Insertable<CreditService> {
  final int id;
  final String name;
  final int creditLimit;
  const CreditService({
    required this.id,
    required this.name,
    required this.creditLimit,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['credit_limit'] = Variable<int>(creditLimit);
    return map;
  }

  CreditServicesCompanion toCompanion(bool nullToAbsent) {
    return CreditServicesCompanion(
      id: Value(id),
      name: Value(name),
      creditLimit: Value(creditLimit),
    );
  }

  factory CreditService.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CreditService(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      creditLimit: serializer.fromJson<int>(json['creditLimit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'creditLimit': serializer.toJson<int>(creditLimit),
    };
  }

  CreditService copyWith({int? id, String? name, int? creditLimit}) =>
      CreditService(
        id: id ?? this.id,
        name: name ?? this.name,
        creditLimit: creditLimit ?? this.creditLimit,
      );
  CreditService copyWithCompanion(CreditServicesCompanion data) {
    return CreditService(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      creditLimit: data.creditLimit.present
          ? data.creditLimit.value
          : this.creditLimit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CreditService(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('creditLimit: $creditLimit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, creditLimit);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CreditService &&
          other.id == this.id &&
          other.name == this.name &&
          other.creditLimit == this.creditLimit);
}

class CreditServicesCompanion extends UpdateCompanion<CreditService> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> creditLimit;
  const CreditServicesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.creditLimit = const Value.absent(),
  });
  CreditServicesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int creditLimit,
  }) : name = Value(name),
       creditLimit = Value(creditLimit);
  static Insertable<CreditService> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? creditLimit,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (creditLimit != null) 'credit_limit': creditLimit,
    });
  }

  CreditServicesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? creditLimit,
  }) {
    return CreditServicesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      creditLimit: creditLimit ?? this.creditLimit,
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
    if (creditLimit.present) {
      map['credit_limit'] = Variable<int>(creditLimit.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CreditServicesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('creditLimit: $creditLimit')
          ..write(')'))
        .toString();
  }
}

class $DebtsTable extends Debts with TableInfo<$DebtsTable, Debt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DebtsTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<DebtKind, int> kind =
      GeneratedColumn<int>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DebtKind>($DebtsTable.$converterkind);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _totalMeta = const VerificationMeta('total');
  @override
  late final GeneratedColumn<int> total = GeneratedColumn<int>(
    'total',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paidBeforeMeta = const VerificationMeta(
    'paidBefore',
  );
  @override
  late final GeneratedColumn<int> paidBefore = GeneratedColumn<int>(
    'paid_before',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _monthlyMeta = const VerificationMeta(
    'monthly',
  );
  @override
  late final GeneratedColumn<int> monthly = GeneratedColumn<int>(
    'monthly',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _firstDueMeta = const VerificationMeta(
    'firstDue',
  );
  @override
  late final GeneratedColumn<DateTime> firstDue = GeneratedColumn<DateTime>(
    'first_due',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _installmentsMeta = const VerificationMeta(
    'installments',
  );
  @override
  late final GeneratedColumn<String> installments = GeneratedColumn<String>(
    'installments',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _investmentIdMeta = const VerificationMeta(
    'investmentId',
  );
  @override
  late final GeneratedColumn<int> investmentId = GeneratedColumn<int>(
    'investment_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES investments (id)',
    ),
  );
  static const VerificationMeta _serviceIdMeta = const VerificationMeta(
    'serviceId',
  );
  @override
  late final GeneratedColumn<int> serviceId = GeneratedColumn<int>(
    'service_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES credit_services (id)',
    ),
  );
  static const VerificationMeta _cashPartMeta = const VerificationMeta(
    'cashPart',
  );
  @override
  late final GeneratedColumn<int> cashPart = GeneratedColumn<int>(
    'cash_part',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    name,
    total,
    date,
    paidBefore,
    monthly,
    firstDue,
    installments,
    investmentId,
    serviceId,
    cashPart,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'debts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Debt> instance, {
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
    }
    if (data.containsKey('total')) {
      context.handle(
        _totalMeta,
        total.isAcceptableOrUnknown(data['total']!, _totalMeta),
      );
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('paid_before')) {
      context.handle(
        _paidBeforeMeta,
        paidBefore.isAcceptableOrUnknown(data['paid_before']!, _paidBeforeMeta),
      );
    }
    if (data.containsKey('monthly')) {
      context.handle(
        _monthlyMeta,
        monthly.isAcceptableOrUnknown(data['monthly']!, _monthlyMeta),
      );
    }
    if (data.containsKey('first_due')) {
      context.handle(
        _firstDueMeta,
        firstDue.isAcceptableOrUnknown(data['first_due']!, _firstDueMeta),
      );
    }
    if (data.containsKey('installments')) {
      context.handle(
        _installmentsMeta,
        installments.isAcceptableOrUnknown(
          data['installments']!,
          _installmentsMeta,
        ),
      );
    }
    if (data.containsKey('investment_id')) {
      context.handle(
        _investmentIdMeta,
        investmentId.isAcceptableOrUnknown(
          data['investment_id']!,
          _investmentIdMeta,
        ),
      );
    }
    if (data.containsKey('service_id')) {
      context.handle(
        _serviceIdMeta,
        serviceId.isAcceptableOrUnknown(data['service_id']!, _serviceIdMeta),
      );
    }
    if (data.containsKey('cash_part')) {
      context.handle(
        _cashPartMeta,
        cashPart.isAcceptableOrUnknown(data['cash_part']!, _cashPartMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Debt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Debt(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: $DebtsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}kind'],
        )!,
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      total: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total'],
      ),
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      ),
      paidBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paid_before'],
      )!,
      monthly: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly'],
      ),
      firstDue: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_due'],
      ),
      installments: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}installments'],
      ),
      investmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}investment_id'],
      ),
      serviceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}service_id'],
      ),
      cashPart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cash_part'],
      )!,
    );
  }

  @override
  $DebtsTable createAlias(String alias) {
    return $DebtsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DebtKind, int, int> $converterkind =
      const EnumIndexConverter<DebtKind>(DebtKind.values);
}

class Debt extends DataClass implements Insertable<Debt> {
  final int id;
  final DebtKind kind;

  /// For an investment debt, the name, total and date are the investment's.
  final String name;
  final int? total;
  final DateTime? date;

  /// Paid before it was recorded here.
  final int paidBefore;
  final int? monthly;
  final DateTime? firstDue;

  /// Installments that differ from month to month (`installment_plan.dart`),
  /// in place of [monthly] and [firstDue].
  final String? installments;
  final int? investmentId;

  /// The credit service a purchase was made with.
  final int? serviceId;

  /// The part of such a purchase paid in cash, which takes no credit.
  final int cashPart;
  const Debt({
    required this.id,
    required this.kind,
    required this.name,
    this.total,
    this.date,
    required this.paidBefore,
    this.monthly,
    this.firstDue,
    this.installments,
    this.investmentId,
    this.serviceId,
    required this.cashPart,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['kind'] = Variable<int>($DebtsTable.$converterkind.toSql(kind));
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || total != null) {
      map['total'] = Variable<int>(total);
    }
    if (!nullToAbsent || date != null) {
      map['date'] = Variable<DateTime>(date);
    }
    map['paid_before'] = Variable<int>(paidBefore);
    if (!nullToAbsent || monthly != null) {
      map['monthly'] = Variable<int>(monthly);
    }
    if (!nullToAbsent || firstDue != null) {
      map['first_due'] = Variable<DateTime>(firstDue);
    }
    if (!nullToAbsent || installments != null) {
      map['installments'] = Variable<String>(installments);
    }
    if (!nullToAbsent || investmentId != null) {
      map['investment_id'] = Variable<int>(investmentId);
    }
    if (!nullToAbsent || serviceId != null) {
      map['service_id'] = Variable<int>(serviceId);
    }
    map['cash_part'] = Variable<int>(cashPart);
    return map;
  }

  DebtsCompanion toCompanion(bool nullToAbsent) {
    return DebtsCompanion(
      id: Value(id),
      kind: Value(kind),
      name: Value(name),
      total: total == null && nullToAbsent
          ? const Value.absent()
          : Value(total),
      date: date == null && nullToAbsent ? const Value.absent() : Value(date),
      paidBefore: Value(paidBefore),
      monthly: monthly == null && nullToAbsent
          ? const Value.absent()
          : Value(monthly),
      firstDue: firstDue == null && nullToAbsent
          ? const Value.absent()
          : Value(firstDue),
      installments: installments == null && nullToAbsent
          ? const Value.absent()
          : Value(installments),
      investmentId: investmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(investmentId),
      serviceId: serviceId == null && nullToAbsent
          ? const Value.absent()
          : Value(serviceId),
      cashPart: Value(cashPart),
    );
  }

  factory Debt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Debt(
      id: serializer.fromJson<int>(json['id']),
      kind: $DebtsTable.$converterkind.fromJson(
        serializer.fromJson<int>(json['kind']),
      ),
      name: serializer.fromJson<String>(json['name']),
      total: serializer.fromJson<int?>(json['total']),
      date: serializer.fromJson<DateTime?>(json['date']),
      paidBefore: serializer.fromJson<int>(json['paidBefore']),
      monthly: serializer.fromJson<int?>(json['monthly']),
      firstDue: serializer.fromJson<DateTime?>(json['firstDue']),
      installments: serializer.fromJson<String?>(json['installments']),
      investmentId: serializer.fromJson<int?>(json['investmentId']),
      serviceId: serializer.fromJson<int?>(json['serviceId']),
      cashPart: serializer.fromJson<int>(json['cashPart']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<int>($DebtsTable.$converterkind.toJson(kind)),
      'name': serializer.toJson<String>(name),
      'total': serializer.toJson<int?>(total),
      'date': serializer.toJson<DateTime?>(date),
      'paidBefore': serializer.toJson<int>(paidBefore),
      'monthly': serializer.toJson<int?>(monthly),
      'firstDue': serializer.toJson<DateTime?>(firstDue),
      'installments': serializer.toJson<String?>(installments),
      'investmentId': serializer.toJson<int?>(investmentId),
      'serviceId': serializer.toJson<int?>(serviceId),
      'cashPart': serializer.toJson<int>(cashPart),
    };
  }

  Debt copyWith({
    int? id,
    DebtKind? kind,
    String? name,
    Value<int?> total = const Value.absent(),
    Value<DateTime?> date = const Value.absent(),
    int? paidBefore,
    Value<int?> monthly = const Value.absent(),
    Value<DateTime?> firstDue = const Value.absent(),
    Value<String?> installments = const Value.absent(),
    Value<int?> investmentId = const Value.absent(),
    Value<int?> serviceId = const Value.absent(),
    int? cashPart,
  }) => Debt(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    total: total.present ? total.value : this.total,
    date: date.present ? date.value : this.date,
    paidBefore: paidBefore ?? this.paidBefore,
    monthly: monthly.present ? monthly.value : this.monthly,
    firstDue: firstDue.present ? firstDue.value : this.firstDue,
    installments: installments.present ? installments.value : this.installments,
    investmentId: investmentId.present ? investmentId.value : this.investmentId,
    serviceId: serviceId.present ? serviceId.value : this.serviceId,
    cashPart: cashPart ?? this.cashPart,
  );
  Debt copyWithCompanion(DebtsCompanion data) {
    return Debt(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      total: data.total.present ? data.total.value : this.total,
      date: data.date.present ? data.date.value : this.date,
      paidBefore: data.paidBefore.present
          ? data.paidBefore.value
          : this.paidBefore,
      monthly: data.monthly.present ? data.monthly.value : this.monthly,
      firstDue: data.firstDue.present ? data.firstDue.value : this.firstDue,
      installments: data.installments.present
          ? data.installments.value
          : this.installments,
      investmentId: data.investmentId.present
          ? data.investmentId.value
          : this.investmentId,
      serviceId: data.serviceId.present ? data.serviceId.value : this.serviceId,
      cashPart: data.cashPart.present ? data.cashPart.value : this.cashPart,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Debt(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('total: $total, ')
          ..write('date: $date, ')
          ..write('paidBefore: $paidBefore, ')
          ..write('monthly: $monthly, ')
          ..write('firstDue: $firstDue, ')
          ..write('installments: $installments, ')
          ..write('investmentId: $investmentId, ')
          ..write('serviceId: $serviceId, ')
          ..write('cashPart: $cashPart')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    kind,
    name,
    total,
    date,
    paidBefore,
    monthly,
    firstDue,
    installments,
    investmentId,
    serviceId,
    cashPart,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Debt &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.total == this.total &&
          other.date == this.date &&
          other.paidBefore == this.paidBefore &&
          other.monthly == this.monthly &&
          other.firstDue == this.firstDue &&
          other.installments == this.installments &&
          other.investmentId == this.investmentId &&
          other.serviceId == this.serviceId &&
          other.cashPart == this.cashPart);
}

class DebtsCompanion extends UpdateCompanion<Debt> {
  final Value<int> id;
  final Value<DebtKind> kind;
  final Value<String> name;
  final Value<int?> total;
  final Value<DateTime?> date;
  final Value<int> paidBefore;
  final Value<int?> monthly;
  final Value<DateTime?> firstDue;
  final Value<String?> installments;
  final Value<int?> investmentId;
  final Value<int?> serviceId;
  final Value<int> cashPart;
  const DebtsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.total = const Value.absent(),
    this.date = const Value.absent(),
    this.paidBefore = const Value.absent(),
    this.monthly = const Value.absent(),
    this.firstDue = const Value.absent(),
    this.installments = const Value.absent(),
    this.investmentId = const Value.absent(),
    this.serviceId = const Value.absent(),
    this.cashPart = const Value.absent(),
  });
  DebtsCompanion.insert({
    this.id = const Value.absent(),
    required DebtKind kind,
    this.name = const Value.absent(),
    this.total = const Value.absent(),
    this.date = const Value.absent(),
    this.paidBefore = const Value.absent(),
    this.monthly = const Value.absent(),
    this.firstDue = const Value.absent(),
    this.installments = const Value.absent(),
    this.investmentId = const Value.absent(),
    this.serviceId = const Value.absent(),
    this.cashPart = const Value.absent(),
  }) : kind = Value(kind);
  static Insertable<Debt> custom({
    Expression<int>? id,
    Expression<int>? kind,
    Expression<String>? name,
    Expression<int>? total,
    Expression<DateTime>? date,
    Expression<int>? paidBefore,
    Expression<int>? monthly,
    Expression<DateTime>? firstDue,
    Expression<String>? installments,
    Expression<int>? investmentId,
    Expression<int>? serviceId,
    Expression<int>? cashPart,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (total != null) 'total': total,
      if (date != null) 'date': date,
      if (paidBefore != null) 'paid_before': paidBefore,
      if (monthly != null) 'monthly': monthly,
      if (firstDue != null) 'first_due': firstDue,
      if (installments != null) 'installments': installments,
      if (investmentId != null) 'investment_id': investmentId,
      if (serviceId != null) 'service_id': serviceId,
      if (cashPart != null) 'cash_part': cashPart,
    });
  }

  DebtsCompanion copyWith({
    Value<int>? id,
    Value<DebtKind>? kind,
    Value<String>? name,
    Value<int?>? total,
    Value<DateTime?>? date,
    Value<int>? paidBefore,
    Value<int?>? monthly,
    Value<DateTime?>? firstDue,
    Value<String?>? installments,
    Value<int?>? investmentId,
    Value<int?>? serviceId,
    Value<int>? cashPart,
  }) {
    return DebtsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      total: total ?? this.total,
      date: date ?? this.date,
      paidBefore: paidBefore ?? this.paidBefore,
      monthly: monthly ?? this.monthly,
      firstDue: firstDue ?? this.firstDue,
      installments: installments ?? this.installments,
      investmentId: investmentId ?? this.investmentId,
      serviceId: serviceId ?? this.serviceId,
      cashPart: cashPart ?? this.cashPart,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<int>($DebtsTable.$converterkind.toSql(kind.value));
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (total.present) {
      map['total'] = Variable<int>(total.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (paidBefore.present) {
      map['paid_before'] = Variable<int>(paidBefore.value);
    }
    if (monthly.present) {
      map['monthly'] = Variable<int>(monthly.value);
    }
    if (firstDue.present) {
      map['first_due'] = Variable<DateTime>(firstDue.value);
    }
    if (installments.present) {
      map['installments'] = Variable<String>(installments.value);
    }
    if (investmentId.present) {
      map['investment_id'] = Variable<int>(investmentId.value);
    }
    if (serviceId.present) {
      map['service_id'] = Variable<int>(serviceId.value);
    }
    if (cashPart.present) {
      map['cash_part'] = Variable<int>(cashPart.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DebtsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('total: $total, ')
          ..write('date: $date, ')
          ..write('paidBefore: $paidBefore, ')
          ..write('monthly: $monthly, ')
          ..write('firstDue: $firstDue, ')
          ..write('installments: $installments, ')
          ..write('investmentId: $investmentId, ')
          ..write('serviceId: $serviceId, ')
          ..write('cashPart: $cashPart')
          ..write(')'))
        .toString();
  }
}

class $GoalsTable extends Goals with TableInfo<$GoalsTable, Goal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalsTable(this.attachedDatabase, [this._alias]);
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
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetAmountMeta = const VerificationMeta(
    'targetAmount',
  );
  @override
  late final GeneratedColumn<int> targetAmount = GeneratedColumn<int>(
    'target_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedAmountMeta = const VerificationMeta(
    'savedAmount',
  );
  @override
  late final GeneratedColumn<int> savedAmount = GeneratedColumn<int>(
    'saved_amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _targetDateMeta = const VerificationMeta(
    'targetDate',
  );
  @override
  late final GeneratedColumn<DateTime> targetDate = GeneratedColumn<DateTime>(
    'target_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countsInvestmentsMeta = const VerificationMeta(
    'countsInvestments',
  );
  @override
  late final GeneratedColumn<bool> countsInvestments = GeneratedColumn<bool>(
    'counts_investments',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("counts_investments" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _doneAtMeta = const VerificationMeta('doneAt');
  @override
  late final GeneratedColumn<DateTime> doneAt = GeneratedColumn<DateTime>(
    'done_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _salePendingMeta = const VerificationMeta(
    'salePending',
  );
  @override
  late final GeneratedColumn<bool> salePending = GeneratedColumn<bool>(
    'sale_pending',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sale_pending" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isBigMeta = const VerificationMeta('isBig');
  @override
  late final GeneratedColumn<bool> isBig = GeneratedColumn<bool>(
    'is_big',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_big" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _starsMeta = const VerificationMeta('stars');
  @override
  late final GeneratedColumn<int> stars = GeneratedColumn<int>(
    'stars',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    targetAmount,
    savedAmount,
    targetDate,
    countsInvestments,
    doneAt,
    salePending,
    isBig,
    stars,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<Goal> instance, {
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
    if (data.containsKey('target_amount')) {
      context.handle(
        _targetAmountMeta,
        targetAmount.isAcceptableOrUnknown(
          data['target_amount']!,
          _targetAmountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetAmountMeta);
    }
    if (data.containsKey('saved_amount')) {
      context.handle(
        _savedAmountMeta,
        savedAmount.isAcceptableOrUnknown(
          data['saved_amount']!,
          _savedAmountMeta,
        ),
      );
    }
    if (data.containsKey('target_date')) {
      context.handle(
        _targetDateMeta,
        targetDate.isAcceptableOrUnknown(data['target_date']!, _targetDateMeta),
      );
    } else if (isInserting) {
      context.missing(_targetDateMeta);
    }
    if (data.containsKey('counts_investments')) {
      context.handle(
        _countsInvestmentsMeta,
        countsInvestments.isAcceptableOrUnknown(
          data['counts_investments']!,
          _countsInvestmentsMeta,
        ),
      );
    }
    if (data.containsKey('done_at')) {
      context.handle(
        _doneAtMeta,
        doneAt.isAcceptableOrUnknown(data['done_at']!, _doneAtMeta),
      );
    }
    if (data.containsKey('sale_pending')) {
      context.handle(
        _salePendingMeta,
        salePending.isAcceptableOrUnknown(
          data['sale_pending']!,
          _salePendingMeta,
        ),
      );
    }
    if (data.containsKey('is_big')) {
      context.handle(
        _isBigMeta,
        isBig.isAcceptableOrUnknown(data['is_big']!, _isBigMeta),
      );
    }
    if (data.containsKey('stars')) {
      context.handle(
        _starsMeta,
        stars.isAcceptableOrUnknown(data['stars']!, _starsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Goal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Goal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      targetAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_amount'],
      )!,
      savedAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}saved_amount'],
      )!,
      targetDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}target_date'],
      )!,
      countsInvestments: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}counts_investments'],
      )!,
      doneAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}done_at'],
      ),
      salePending: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sale_pending'],
      )!,
      isBig: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_big'],
      )!,
      stars: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stars'],
      )!,
    );
  }

  @override
  $GoalsTable createAlias(String alias) {
    return $GoalsTable(attachedDatabase, alias);
  }
}

class Goal extends DataClass implements Insertable<Goal> {
  final int id;
  final String name;
  final int targetAmount;
  final int savedAmount;
  final DateTime targetDate;

  /// Whether the money in investments is part of what is saved for this goal.
  final bool countsInvestments;

  /// When it was bought; null while it is still being saved for.
  final DateTime? doneAt;

  /// Investments are to be sold for it and no sale is recorded yet.
  final bool salePending;

  /// A house or a car, apart from the everyday things.
  final bool isBig;

  /// 1 to 3: how much it is wanted. It orders the goals, nothing else.
  final int stars;
  const Goal({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.savedAmount,
    required this.targetDate,
    required this.countsInvestments,
    this.doneAt,
    required this.salePending,
    required this.isBig,
    required this.stars,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['target_amount'] = Variable<int>(targetAmount);
    map['saved_amount'] = Variable<int>(savedAmount);
    map['target_date'] = Variable<DateTime>(targetDate);
    map['counts_investments'] = Variable<bool>(countsInvestments);
    if (!nullToAbsent || doneAt != null) {
      map['done_at'] = Variable<DateTime>(doneAt);
    }
    map['sale_pending'] = Variable<bool>(salePending);
    map['is_big'] = Variable<bool>(isBig);
    map['stars'] = Variable<int>(stars);
    return map;
  }

  GoalsCompanion toCompanion(bool nullToAbsent) {
    return GoalsCompanion(
      id: Value(id),
      name: Value(name),
      targetAmount: Value(targetAmount),
      savedAmount: Value(savedAmount),
      targetDate: Value(targetDate),
      countsInvestments: Value(countsInvestments),
      doneAt: doneAt == null && nullToAbsent
          ? const Value.absent()
          : Value(doneAt),
      salePending: Value(salePending),
      isBig: Value(isBig),
      stars: Value(stars),
    );
  }

  factory Goal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Goal(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      targetAmount: serializer.fromJson<int>(json['targetAmount']),
      savedAmount: serializer.fromJson<int>(json['savedAmount']),
      targetDate: serializer.fromJson<DateTime>(json['targetDate']),
      countsInvestments: serializer.fromJson<bool>(json['countsInvestments']),
      doneAt: serializer.fromJson<DateTime?>(json['doneAt']),
      salePending: serializer.fromJson<bool>(json['salePending']),
      isBig: serializer.fromJson<bool>(json['isBig']),
      stars: serializer.fromJson<int>(json['stars']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'targetAmount': serializer.toJson<int>(targetAmount),
      'savedAmount': serializer.toJson<int>(savedAmount),
      'targetDate': serializer.toJson<DateTime>(targetDate),
      'countsInvestments': serializer.toJson<bool>(countsInvestments),
      'doneAt': serializer.toJson<DateTime?>(doneAt),
      'salePending': serializer.toJson<bool>(salePending),
      'isBig': serializer.toJson<bool>(isBig),
      'stars': serializer.toJson<int>(stars),
    };
  }

  Goal copyWith({
    int? id,
    String? name,
    int? targetAmount,
    int? savedAmount,
    DateTime? targetDate,
    bool? countsInvestments,
    Value<DateTime?> doneAt = const Value.absent(),
    bool? salePending,
    bool? isBig,
    int? stars,
  }) => Goal(
    id: id ?? this.id,
    name: name ?? this.name,
    targetAmount: targetAmount ?? this.targetAmount,
    savedAmount: savedAmount ?? this.savedAmount,
    targetDate: targetDate ?? this.targetDate,
    countsInvestments: countsInvestments ?? this.countsInvestments,
    doneAt: doneAt.present ? doneAt.value : this.doneAt,
    salePending: salePending ?? this.salePending,
    isBig: isBig ?? this.isBig,
    stars: stars ?? this.stars,
  );
  Goal copyWithCompanion(GoalsCompanion data) {
    return Goal(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      targetAmount: data.targetAmount.present
          ? data.targetAmount.value
          : this.targetAmount,
      savedAmount: data.savedAmount.present
          ? data.savedAmount.value
          : this.savedAmount,
      targetDate: data.targetDate.present
          ? data.targetDate.value
          : this.targetDate,
      countsInvestments: data.countsInvestments.present
          ? data.countsInvestments.value
          : this.countsInvestments,
      doneAt: data.doneAt.present ? data.doneAt.value : this.doneAt,
      salePending: data.salePending.present
          ? data.salePending.value
          : this.salePending,
      isBig: data.isBig.present ? data.isBig.value : this.isBig,
      stars: data.stars.present ? data.stars.value : this.stars,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Goal(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('savedAmount: $savedAmount, ')
          ..write('targetDate: $targetDate, ')
          ..write('countsInvestments: $countsInvestments, ')
          ..write('doneAt: $doneAt, ')
          ..write('salePending: $salePending, ')
          ..write('isBig: $isBig, ')
          ..write('stars: $stars')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    targetAmount,
    savedAmount,
    targetDate,
    countsInvestments,
    doneAt,
    salePending,
    isBig,
    stars,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Goal &&
          other.id == this.id &&
          other.name == this.name &&
          other.targetAmount == this.targetAmount &&
          other.savedAmount == this.savedAmount &&
          other.targetDate == this.targetDate &&
          other.countsInvestments == this.countsInvestments &&
          other.doneAt == this.doneAt &&
          other.salePending == this.salePending &&
          other.isBig == this.isBig &&
          other.stars == this.stars);
}

class GoalsCompanion extends UpdateCompanion<Goal> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> targetAmount;
  final Value<int> savedAmount;
  final Value<DateTime> targetDate;
  final Value<bool> countsInvestments;
  final Value<DateTime?> doneAt;
  final Value<bool> salePending;
  final Value<bool> isBig;
  final Value<int> stars;
  const GoalsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.targetAmount = const Value.absent(),
    this.savedAmount = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.countsInvestments = const Value.absent(),
    this.doneAt = const Value.absent(),
    this.salePending = const Value.absent(),
    this.isBig = const Value.absent(),
    this.stars = const Value.absent(),
  });
  GoalsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int targetAmount,
    this.savedAmount = const Value.absent(),
    required DateTime targetDate,
    this.countsInvestments = const Value.absent(),
    this.doneAt = const Value.absent(),
    this.salePending = const Value.absent(),
    this.isBig = const Value.absent(),
    this.stars = const Value.absent(),
  }) : name = Value(name),
       targetAmount = Value(targetAmount),
       targetDate = Value(targetDate);
  static Insertable<Goal> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? targetAmount,
    Expression<int>? savedAmount,
    Expression<DateTime>? targetDate,
    Expression<bool>? countsInvestments,
    Expression<DateTime>? doneAt,
    Expression<bool>? salePending,
    Expression<bool>? isBig,
    Expression<int>? stars,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (targetAmount != null) 'target_amount': targetAmount,
      if (savedAmount != null) 'saved_amount': savedAmount,
      if (targetDate != null) 'target_date': targetDate,
      if (countsInvestments != null) 'counts_investments': countsInvestments,
      if (doneAt != null) 'done_at': doneAt,
      if (salePending != null) 'sale_pending': salePending,
      if (isBig != null) 'is_big': isBig,
      if (stars != null) 'stars': stars,
    });
  }

  GoalsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? targetAmount,
    Value<int>? savedAmount,
    Value<DateTime>? targetDate,
    Value<bool>? countsInvestments,
    Value<DateTime?>? doneAt,
    Value<bool>? salePending,
    Value<bool>? isBig,
    Value<int>? stars,
  }) {
    return GoalsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      savedAmount: savedAmount ?? this.savedAmount,
      targetDate: targetDate ?? this.targetDate,
      countsInvestments: countsInvestments ?? this.countsInvestments,
      doneAt: doneAt ?? this.doneAt,
      salePending: salePending ?? this.salePending,
      isBig: isBig ?? this.isBig,
      stars: stars ?? this.stars,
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
    if (targetAmount.present) {
      map['target_amount'] = Variable<int>(targetAmount.value);
    }
    if (savedAmount.present) {
      map['saved_amount'] = Variable<int>(savedAmount.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<DateTime>(targetDate.value);
    }
    if (countsInvestments.present) {
      map['counts_investments'] = Variable<bool>(countsInvestments.value);
    }
    if (doneAt.present) {
      map['done_at'] = Variable<DateTime>(doneAt.value);
    }
    if (salePending.present) {
      map['sale_pending'] = Variable<bool>(salePending.value);
    }
    if (isBig.present) {
      map['is_big'] = Variable<bool>(isBig.value);
    }
    if (stars.present) {
      map['stars'] = Variable<int>(stars.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('targetAmount: $targetAmount, ')
          ..write('savedAmount: $savedAmount, ')
          ..write('targetDate: $targetDate, ')
          ..write('countsInvestments: $countsInvestments, ')
          ..write('doneAt: $doneAt, ')
          ..write('salePending: $salePending, ')
          ..write('isBig: $isBig, ')
          ..write('stars: $stars')
          ..write(')'))
        .toString();
  }
}

class $RecurringTransactionsTable extends RecurringTransactions
    with TableInfo<$RecurringTransactionsTable, RecurringTransaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecurringTransactionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<int> accountId = GeneratedColumn<int>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id)',
    ),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id)',
    ),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TransactionType, int> type =
      GeneratedColumn<int>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<TransactionType>(
        $RecurringTransactionsTable.$convertertype,
      );
  @override
  late final GeneratedColumnWithTypeConverter<RecurrenceFrequency, int>
  frequency =
      GeneratedColumn<int>(
        'frequency',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<RecurrenceFrequency>(
        $RecurringTransactionsTable.$converterfrequency,
      );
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
  static const VerificationMeta _lastGeneratedDateMeta = const VerificationMeta(
    'lastGeneratedDate',
  );
  @override
  late final GeneratedColumn<DateTime> lastGeneratedDate =
      GeneratedColumn<DateTime>(
        'last_generated_date',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _startIsDueMeta = const VerificationMeta(
    'startIsDue',
  );
  @override
  late final GeneratedColumn<bool> startIsDue = GeneratedColumn<bool>(
    'start_is_due',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("start_is_due" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    amount,
    accountId,
    categoryId,
    note,
    type,
    frequency,
    startDate,
    lastGeneratedDate,
    startIsDue,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recurring_transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecurringTransaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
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
    if (data.containsKey('last_generated_date')) {
      context.handle(
        _lastGeneratedDateMeta,
        lastGeneratedDate.isAcceptableOrUnknown(
          data['last_generated_date']!,
          _lastGeneratedDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastGeneratedDateMeta);
    }
    if (data.containsKey('start_is_due')) {
      context.handle(
        _startIsDueMeta,
        startIsDue.isAcceptableOrUnknown(
          data['start_is_due']!,
          _startIsDueMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RecurringTransaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecurringTransaction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}account_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      type: $RecurringTransactionsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}type'],
        )!,
      ),
      frequency: $RecurringTransactionsTable.$converterfrequency.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}frequency'],
        )!,
      ),
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      lastGeneratedDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_generated_date'],
      )!,
      startIsDue: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}start_is_due'],
      )!,
    );
  }

  @override
  $RecurringTransactionsTable createAlias(String alias) {
    return $RecurringTransactionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TransactionType, int, int> $convertertype =
      const EnumIndexConverter<TransactionType>(TransactionType.values);
  static JsonTypeConverter2<RecurrenceFrequency, int, int> $converterfrequency =
      const EnumIndexConverter<RecurrenceFrequency>(RecurrenceFrequency.values);
}

class RecurringTransaction extends DataClass
    implements Insertable<RecurringTransaction> {
  final int id;
  final int amount;
  final int accountId;
  final int? categoryId;
  final String note;
  final TransactionType type;
  final RecurrenceFrequency frequency;
  final DateTime startDate;
  final DateTime lastGeneratedDate;

  /// The start date is itself the first time due, not one period before it.
  final bool startIsDue;
  const RecurringTransaction({
    required this.id,
    required this.amount,
    required this.accountId,
    this.categoryId,
    required this.note,
    required this.type,
    required this.frequency,
    required this.startDate,
    required this.lastGeneratedDate,
    required this.startIsDue,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['amount'] = Variable<int>(amount);
    map['account_id'] = Variable<int>(accountId);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<int>(categoryId);
    }
    map['note'] = Variable<String>(note);
    {
      map['type'] = Variable<int>(
        $RecurringTransactionsTable.$convertertype.toSql(type),
      );
    }
    {
      map['frequency'] = Variable<int>(
        $RecurringTransactionsTable.$converterfrequency.toSql(frequency),
      );
    }
    map['start_date'] = Variable<DateTime>(startDate);
    map['last_generated_date'] = Variable<DateTime>(lastGeneratedDate);
    map['start_is_due'] = Variable<bool>(startIsDue);
    return map;
  }

  RecurringTransactionsCompanion toCompanion(bool nullToAbsent) {
    return RecurringTransactionsCompanion(
      id: Value(id),
      amount: Value(amount),
      accountId: Value(accountId),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      note: Value(note),
      type: Value(type),
      frequency: Value(frequency),
      startDate: Value(startDate),
      lastGeneratedDate: Value(lastGeneratedDate),
      startIsDue: Value(startIsDue),
    );
  }

  factory RecurringTransaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecurringTransaction(
      id: serializer.fromJson<int>(json['id']),
      amount: serializer.fromJson<int>(json['amount']),
      accountId: serializer.fromJson<int>(json['accountId']),
      categoryId: serializer.fromJson<int?>(json['categoryId']),
      note: serializer.fromJson<String>(json['note']),
      type: $RecurringTransactionsTable.$convertertype.fromJson(
        serializer.fromJson<int>(json['type']),
      ),
      frequency: $RecurringTransactionsTable.$converterfrequency.fromJson(
        serializer.fromJson<int>(json['frequency']),
      ),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      lastGeneratedDate: serializer.fromJson<DateTime>(
        json['lastGeneratedDate'],
      ),
      startIsDue: serializer.fromJson<bool>(json['startIsDue']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'amount': serializer.toJson<int>(amount),
      'accountId': serializer.toJson<int>(accountId),
      'categoryId': serializer.toJson<int?>(categoryId),
      'note': serializer.toJson<String>(note),
      'type': serializer.toJson<int>(
        $RecurringTransactionsTable.$convertertype.toJson(type),
      ),
      'frequency': serializer.toJson<int>(
        $RecurringTransactionsTable.$converterfrequency.toJson(frequency),
      ),
      'startDate': serializer.toJson<DateTime>(startDate),
      'lastGeneratedDate': serializer.toJson<DateTime>(lastGeneratedDate),
      'startIsDue': serializer.toJson<bool>(startIsDue),
    };
  }

  RecurringTransaction copyWith({
    int? id,
    int? amount,
    int? accountId,
    Value<int?> categoryId = const Value.absent(),
    String? note,
    TransactionType? type,
    RecurrenceFrequency? frequency,
    DateTime? startDate,
    DateTime? lastGeneratedDate,
    bool? startIsDue,
  }) => RecurringTransaction(
    id: id ?? this.id,
    amount: amount ?? this.amount,
    accountId: accountId ?? this.accountId,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    note: note ?? this.note,
    type: type ?? this.type,
    frequency: frequency ?? this.frequency,
    startDate: startDate ?? this.startDate,
    lastGeneratedDate: lastGeneratedDate ?? this.lastGeneratedDate,
    startIsDue: startIsDue ?? this.startIsDue,
  );
  RecurringTransaction copyWithCompanion(RecurringTransactionsCompanion data) {
    return RecurringTransaction(
      id: data.id.present ? data.id.value : this.id,
      amount: data.amount.present ? data.amount.value : this.amount,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      note: data.note.present ? data.note.value : this.note,
      type: data.type.present ? data.type.value : this.type,
      frequency: data.frequency.present ? data.frequency.value : this.frequency,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      lastGeneratedDate: data.lastGeneratedDate.present
          ? data.lastGeneratedDate.value
          : this.lastGeneratedDate,
      startIsDue: data.startIsDue.present
          ? data.startIsDue.value
          : this.startIsDue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecurringTransaction(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('accountId: $accountId, ')
          ..write('categoryId: $categoryId, ')
          ..write('note: $note, ')
          ..write('type: $type, ')
          ..write('frequency: $frequency, ')
          ..write('startDate: $startDate, ')
          ..write('lastGeneratedDate: $lastGeneratedDate, ')
          ..write('startIsDue: $startIsDue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    amount,
    accountId,
    categoryId,
    note,
    type,
    frequency,
    startDate,
    lastGeneratedDate,
    startIsDue,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecurringTransaction &&
          other.id == this.id &&
          other.amount == this.amount &&
          other.accountId == this.accountId &&
          other.categoryId == this.categoryId &&
          other.note == this.note &&
          other.type == this.type &&
          other.frequency == this.frequency &&
          other.startDate == this.startDate &&
          other.lastGeneratedDate == this.lastGeneratedDate &&
          other.startIsDue == this.startIsDue);
}

class RecurringTransactionsCompanion
    extends UpdateCompanion<RecurringTransaction> {
  final Value<int> id;
  final Value<int> amount;
  final Value<int> accountId;
  final Value<int?> categoryId;
  final Value<String> note;
  final Value<TransactionType> type;
  final Value<RecurrenceFrequency> frequency;
  final Value<DateTime> startDate;
  final Value<DateTime> lastGeneratedDate;
  final Value<bool> startIsDue;
  const RecurringTransactionsCompanion({
    this.id = const Value.absent(),
    this.amount = const Value.absent(),
    this.accountId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.note = const Value.absent(),
    this.type = const Value.absent(),
    this.frequency = const Value.absent(),
    this.startDate = const Value.absent(),
    this.lastGeneratedDate = const Value.absent(),
    this.startIsDue = const Value.absent(),
  });
  RecurringTransactionsCompanion.insert({
    this.id = const Value.absent(),
    required int amount,
    required int accountId,
    this.categoryId = const Value.absent(),
    this.note = const Value.absent(),
    required TransactionType type,
    required RecurrenceFrequency frequency,
    required DateTime startDate,
    required DateTime lastGeneratedDate,
    this.startIsDue = const Value.absent(),
  }) : amount = Value(amount),
       accountId = Value(accountId),
       type = Value(type),
       frequency = Value(frequency),
       startDate = Value(startDate),
       lastGeneratedDate = Value(lastGeneratedDate);
  static Insertable<RecurringTransaction> custom({
    Expression<int>? id,
    Expression<int>? amount,
    Expression<int>? accountId,
    Expression<int>? categoryId,
    Expression<String>? note,
    Expression<int>? type,
    Expression<int>? frequency,
    Expression<DateTime>? startDate,
    Expression<DateTime>? lastGeneratedDate,
    Expression<bool>? startIsDue,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (amount != null) 'amount': amount,
      if (accountId != null) 'account_id': accountId,
      if (categoryId != null) 'category_id': categoryId,
      if (note != null) 'note': note,
      if (type != null) 'type': type,
      if (frequency != null) 'frequency': frequency,
      if (startDate != null) 'start_date': startDate,
      if (lastGeneratedDate != null) 'last_generated_date': lastGeneratedDate,
      if (startIsDue != null) 'start_is_due': startIsDue,
    });
  }

  RecurringTransactionsCompanion copyWith({
    Value<int>? id,
    Value<int>? amount,
    Value<int>? accountId,
    Value<int?>? categoryId,
    Value<String>? note,
    Value<TransactionType>? type,
    Value<RecurrenceFrequency>? frequency,
    Value<DateTime>? startDate,
    Value<DateTime>? lastGeneratedDate,
    Value<bool>? startIsDue,
  }) {
    return RecurringTransactionsCompanion(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      accountId: accountId ?? this.accountId,
      categoryId: categoryId ?? this.categoryId,
      note: note ?? this.note,
      type: type ?? this.type,
      frequency: frequency ?? this.frequency,
      startDate: startDate ?? this.startDate,
      lastGeneratedDate: lastGeneratedDate ?? this.lastGeneratedDate,
      startIsDue: startIsDue ?? this.startIsDue,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<int>(accountId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(
        $RecurringTransactionsTable.$convertertype.toSql(type.value),
      );
    }
    if (frequency.present) {
      map['frequency'] = Variable<int>(
        $RecurringTransactionsTable.$converterfrequency.toSql(frequency.value),
      );
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (lastGeneratedDate.present) {
      map['last_generated_date'] = Variable<DateTime>(lastGeneratedDate.value);
    }
    if (startIsDue.present) {
      map['start_is_due'] = Variable<bool>(startIsDue.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecurringTransactionsCompanion(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('accountId: $accountId, ')
          ..write('categoryId: $categoryId, ')
          ..write('note: $note, ')
          ..write('type: $type, ')
          ..write('frequency: $frequency, ')
          ..write('startDate: $startDate, ')
          ..write('lastGeneratedDate: $lastGeneratedDate, ')
          ..write('startIsDue: $startIsDue')
          ..write(')'))
        .toString();
  }
}

class $RecurringDuesTable extends RecurringDues
    with TableInfo<$RecurringDuesTable, RecurringDue> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecurringDuesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _recurringIdMeta = const VerificationMeta(
    'recurringId',
  );
  @override
  late final GeneratedColumn<int> recurringId = GeneratedColumn<int>(
    'recurring_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recurring_transactions (id)',
    ),
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _skippedMeta = const VerificationMeta(
    'skipped',
  );
  @override
  late final GeneratedColumn<bool> skipped = GeneratedColumn<bool>(
    'skipped',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("skipped" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, recurringId, day, amount, skipped];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recurring_dues';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecurringDue> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('recurring_id')) {
      context.handle(
        _recurringIdMeta,
        recurringId.isAcceptableOrUnknown(
          data['recurring_id']!,
          _recurringIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_recurringIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('skipped')) {
      context.handle(
        _skippedMeta,
        skipped.isAcceptableOrUnknown(data['skipped']!, _skippedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {recurringId, day},
  ];
  @override
  RecurringDue map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecurringDue(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      recurringId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recurring_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      skipped: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}skipped'],
      )!,
    );
  }

  @override
  $RecurringDuesTable createAlias(String alias) {
    return $RecurringDuesTable(attachedDatabase, alias);
  }
}

class RecurringDue extends DataClass implements Insertable<RecurringDue> {
  final int id;
  final int recurringId;

  /// The calendar day as yyyymmdd, so that no time zone can move it.
  final int day;
  final int amount;

  /// Set aside without an expense.
  final bool skipped;
  const RecurringDue({
    required this.id,
    required this.recurringId,
    required this.day,
    required this.amount,
    required this.skipped,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['recurring_id'] = Variable<int>(recurringId);
    map['day'] = Variable<int>(day);
    map['amount'] = Variable<int>(amount);
    map['skipped'] = Variable<bool>(skipped);
    return map;
  }

  RecurringDuesCompanion toCompanion(bool nullToAbsent) {
    return RecurringDuesCompanion(
      id: Value(id),
      recurringId: Value(recurringId),
      day: Value(day),
      amount: Value(amount),
      skipped: Value(skipped),
    );
  }

  factory RecurringDue.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecurringDue(
      id: serializer.fromJson<int>(json['id']),
      recurringId: serializer.fromJson<int>(json['recurringId']),
      day: serializer.fromJson<int>(json['day']),
      amount: serializer.fromJson<int>(json['amount']),
      skipped: serializer.fromJson<bool>(json['skipped']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'recurringId': serializer.toJson<int>(recurringId),
      'day': serializer.toJson<int>(day),
      'amount': serializer.toJson<int>(amount),
      'skipped': serializer.toJson<bool>(skipped),
    };
  }

  RecurringDue copyWith({
    int? id,
    int? recurringId,
    int? day,
    int? amount,
    bool? skipped,
  }) => RecurringDue(
    id: id ?? this.id,
    recurringId: recurringId ?? this.recurringId,
    day: day ?? this.day,
    amount: amount ?? this.amount,
    skipped: skipped ?? this.skipped,
  );
  RecurringDue copyWithCompanion(RecurringDuesCompanion data) {
    return RecurringDue(
      id: data.id.present ? data.id.value : this.id,
      recurringId: data.recurringId.present
          ? data.recurringId.value
          : this.recurringId,
      day: data.day.present ? data.day.value : this.day,
      amount: data.amount.present ? data.amount.value : this.amount,
      skipped: data.skipped.present ? data.skipped.value : this.skipped,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecurringDue(')
          ..write('id: $id, ')
          ..write('recurringId: $recurringId, ')
          ..write('day: $day, ')
          ..write('amount: $amount, ')
          ..write('skipped: $skipped')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, recurringId, day, amount, skipped);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecurringDue &&
          other.id == this.id &&
          other.recurringId == this.recurringId &&
          other.day == this.day &&
          other.amount == this.amount &&
          other.skipped == this.skipped);
}

class RecurringDuesCompanion extends UpdateCompanion<RecurringDue> {
  final Value<int> id;
  final Value<int> recurringId;
  final Value<int> day;
  final Value<int> amount;
  final Value<bool> skipped;
  const RecurringDuesCompanion({
    this.id = const Value.absent(),
    this.recurringId = const Value.absent(),
    this.day = const Value.absent(),
    this.amount = const Value.absent(),
    this.skipped = const Value.absent(),
  });
  RecurringDuesCompanion.insert({
    this.id = const Value.absent(),
    required int recurringId,
    required int day,
    required int amount,
    this.skipped = const Value.absent(),
  }) : recurringId = Value(recurringId),
       day = Value(day),
       amount = Value(amount);
  static Insertable<RecurringDue> custom({
    Expression<int>? id,
    Expression<int>? recurringId,
    Expression<int>? day,
    Expression<int>? amount,
    Expression<bool>? skipped,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (recurringId != null) 'recurring_id': recurringId,
      if (day != null) 'day': day,
      if (amount != null) 'amount': amount,
      if (skipped != null) 'skipped': skipped,
    });
  }

  RecurringDuesCompanion copyWith({
    Value<int>? id,
    Value<int>? recurringId,
    Value<int>? day,
    Value<int>? amount,
    Value<bool>? skipped,
  }) {
    return RecurringDuesCompanion(
      id: id ?? this.id,
      recurringId: recurringId ?? this.recurringId,
      day: day ?? this.day,
      amount: amount ?? this.amount,
      skipped: skipped ?? this.skipped,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (recurringId.present) {
      map['recurring_id'] = Variable<int>(recurringId.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (skipped.present) {
      map['skipped'] = Variable<bool>(skipped.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecurringDuesCompanion(')
          ..write('id: $id, ')
          ..write('recurringId: $recurringId, ')
          ..write('day: $day, ')
          ..write('amount: $amount, ')
          ..write('skipped: $skipped')
          ..write(')'))
        .toString();
  }
}

class $TransactionEntriesTable extends TransactionEntries
    with TableInfo<$TransactionEntriesTable, TransactionEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionEntriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<int> accountId = GeneratedColumn<int>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id)',
    ),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id)',
    ),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TransactionType, int> type =
      GeneratedColumn<int>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<TransactionType>($TransactionEntriesTable.$convertertype);
  static const VerificationMeta _toAccountIdMeta = const VerificationMeta(
    'toAccountId',
  );
  @override
  late final GeneratedColumn<int> toAccountId = GeneratedColumn<int>(
    'to_account_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id)',
    ),
  );
  static const VerificationMeta _outingIdMeta = const VerificationMeta(
    'outingId',
  );
  @override
  late final GeneratedColumn<int> outingId = GeneratedColumn<int>(
    'outing_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES outings (id)',
    ),
  );
  static const VerificationMeta _giftIdMeta = const VerificationMeta('giftId');
  @override
  late final GeneratedColumn<int> giftId = GeneratedColumn<int>(
    'gift_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES gifts (id)',
    ),
  );
  static const VerificationMeta _debtIdMeta = const VerificationMeta('debtId');
  @override
  late final GeneratedColumn<int> debtId = GeneratedColumn<int>(
    'debt_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES debts (id)',
    ),
  );
  static const VerificationMeta _beforeScheduleMeta = const VerificationMeta(
    'beforeSchedule',
  );
  @override
  late final GeneratedColumn<bool> beforeSchedule = GeneratedColumn<bool>(
    'before_schedule',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("before_schedule" IN (0, 1))',
    ),
  );
  static const VerificationMeta _goalIdMeta = const VerificationMeta('goalId');
  @override
  late final GeneratedColumn<int> goalId = GeneratedColumn<int>(
    'goal_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES goals (id)',
    ),
  );
  static const VerificationMeta _dueIdMeta = const VerificationMeta('dueId');
  @override
  late final GeneratedColumn<int> dueId = GeneratedColumn<int>(
    'due_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recurring_dues (id)',
    ),
  );
  static const VerificationMeta _enteredAtMeta = const VerificationMeta(
    'enteredAt',
  );
  @override
  late final GeneratedColumn<DateTime> enteredAt = GeneratedColumn<DateTime>(
    'entered_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    amount,
    date,
    accountId,
    categoryId,
    note,
    type,
    toAccountId,
    outingId,
    giftId,
    debtId,
    beforeSchedule,
    goalId,
    dueId,
    enteredAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transaction_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<TransactionEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('to_account_id')) {
      context.handle(
        _toAccountIdMeta,
        toAccountId.isAcceptableOrUnknown(
          data['to_account_id']!,
          _toAccountIdMeta,
        ),
      );
    }
    if (data.containsKey('outing_id')) {
      context.handle(
        _outingIdMeta,
        outingId.isAcceptableOrUnknown(data['outing_id']!, _outingIdMeta),
      );
    }
    if (data.containsKey('gift_id')) {
      context.handle(
        _giftIdMeta,
        giftId.isAcceptableOrUnknown(data['gift_id']!, _giftIdMeta),
      );
    }
    if (data.containsKey('debt_id')) {
      context.handle(
        _debtIdMeta,
        debtId.isAcceptableOrUnknown(data['debt_id']!, _debtIdMeta),
      );
    }
    if (data.containsKey('before_schedule')) {
      context.handle(
        _beforeScheduleMeta,
        beforeSchedule.isAcceptableOrUnknown(
          data['before_schedule']!,
          _beforeScheduleMeta,
        ),
      );
    }
    if (data.containsKey('goal_id')) {
      context.handle(
        _goalIdMeta,
        goalId.isAcceptableOrUnknown(data['goal_id']!, _goalIdMeta),
      );
    }
    if (data.containsKey('due_id')) {
      context.handle(
        _dueIdMeta,
        dueId.isAcceptableOrUnknown(data['due_id']!, _dueIdMeta),
      );
    }
    if (data.containsKey('entered_at')) {
      context.handle(
        _enteredAtMeta,
        enteredAt.isAcceptableOrUnknown(data['entered_at']!, _enteredAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}account_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      type: $TransactionEntriesTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}type'],
        )!,
      ),
      toAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}to_account_id'],
      ),
      outingId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}outing_id'],
      ),
      giftId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gift_id'],
      ),
      debtId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}debt_id'],
      ),
      beforeSchedule: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}before_schedule'],
      ),
      goalId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}goal_id'],
      ),
      dueId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_id'],
      ),
      enteredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}entered_at'],
      ),
    );
  }

  @override
  $TransactionEntriesTable createAlias(String alias) {
    return $TransactionEntriesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TransactionType, int, int> $convertertype =
      const EnumIndexConverter<TransactionType>(TransactionType.values);
}

class TransactionEntry extends DataClass
    implements Insertable<TransactionEntry> {
  final int id;
  final int amount;
  final DateTime date;
  final int accountId;
  final int? categoryId;
  final String note;
  final TransactionType type;
  final int? toAccountId;

  /// My share of an outing. It changes only through the outing.
  final int? outingId;

  /// The gift this expense is. A bought gift's expense changes only through
  /// the gift; a [GiftSource.picked] one stays the user's own.
  final int? giftId;

  /// The loan or installment purchase this expense pays off.
  final int? debtId;

  /// Paid before the current schedule was set, so it covers no installment.
  final bool? beforeSchedule;

  /// The goal this expense bought. It counts in reports, not in limits.
  final int? goalId;

  /// The recurring cost this expense pays. One expense at most for each,
  /// held by the index `one_payment_per_due`.
  final int? dueId;

  /// When it was typed in, which orders the rows of one day. Null for rows
  /// from before version 17.
  final DateTime? enteredAt;
  const TransactionEntry({
    required this.id,
    required this.amount,
    required this.date,
    required this.accountId,
    this.categoryId,
    required this.note,
    required this.type,
    this.toAccountId,
    this.outingId,
    this.giftId,
    this.debtId,
    this.beforeSchedule,
    this.goalId,
    this.dueId,
    this.enteredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['amount'] = Variable<int>(amount);
    map['date'] = Variable<DateTime>(date);
    map['account_id'] = Variable<int>(accountId);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<int>(categoryId);
    }
    map['note'] = Variable<String>(note);
    {
      map['type'] = Variable<int>(
        $TransactionEntriesTable.$convertertype.toSql(type),
      );
    }
    if (!nullToAbsent || toAccountId != null) {
      map['to_account_id'] = Variable<int>(toAccountId);
    }
    if (!nullToAbsent || outingId != null) {
      map['outing_id'] = Variable<int>(outingId);
    }
    if (!nullToAbsent || giftId != null) {
      map['gift_id'] = Variable<int>(giftId);
    }
    if (!nullToAbsent || debtId != null) {
      map['debt_id'] = Variable<int>(debtId);
    }
    if (!nullToAbsent || beforeSchedule != null) {
      map['before_schedule'] = Variable<bool>(beforeSchedule);
    }
    if (!nullToAbsent || goalId != null) {
      map['goal_id'] = Variable<int>(goalId);
    }
    if (!nullToAbsent || dueId != null) {
      map['due_id'] = Variable<int>(dueId);
    }
    if (!nullToAbsent || enteredAt != null) {
      map['entered_at'] = Variable<DateTime>(enteredAt);
    }
    return map;
  }

  TransactionEntriesCompanion toCompanion(bool nullToAbsent) {
    return TransactionEntriesCompanion(
      id: Value(id),
      amount: Value(amount),
      date: Value(date),
      accountId: Value(accountId),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      note: Value(note),
      type: Value(type),
      toAccountId: toAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(toAccountId),
      outingId: outingId == null && nullToAbsent
          ? const Value.absent()
          : Value(outingId),
      giftId: giftId == null && nullToAbsent
          ? const Value.absent()
          : Value(giftId),
      debtId: debtId == null && nullToAbsent
          ? const Value.absent()
          : Value(debtId),
      beforeSchedule: beforeSchedule == null && nullToAbsent
          ? const Value.absent()
          : Value(beforeSchedule),
      goalId: goalId == null && nullToAbsent
          ? const Value.absent()
          : Value(goalId),
      dueId: dueId == null && nullToAbsent
          ? const Value.absent()
          : Value(dueId),
      enteredAt: enteredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(enteredAt),
    );
  }

  factory TransactionEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionEntry(
      id: serializer.fromJson<int>(json['id']),
      amount: serializer.fromJson<int>(json['amount']),
      date: serializer.fromJson<DateTime>(json['date']),
      accountId: serializer.fromJson<int>(json['accountId']),
      categoryId: serializer.fromJson<int?>(json['categoryId']),
      note: serializer.fromJson<String>(json['note']),
      type: $TransactionEntriesTable.$convertertype.fromJson(
        serializer.fromJson<int>(json['type']),
      ),
      toAccountId: serializer.fromJson<int?>(json['toAccountId']),
      outingId: serializer.fromJson<int?>(json['outingId']),
      giftId: serializer.fromJson<int?>(json['giftId']),
      debtId: serializer.fromJson<int?>(json['debtId']),
      beforeSchedule: serializer.fromJson<bool?>(json['beforeSchedule']),
      goalId: serializer.fromJson<int?>(json['goalId']),
      dueId: serializer.fromJson<int?>(json['dueId']),
      enteredAt: serializer.fromJson<DateTime?>(json['enteredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'amount': serializer.toJson<int>(amount),
      'date': serializer.toJson<DateTime>(date),
      'accountId': serializer.toJson<int>(accountId),
      'categoryId': serializer.toJson<int?>(categoryId),
      'note': serializer.toJson<String>(note),
      'type': serializer.toJson<int>(
        $TransactionEntriesTable.$convertertype.toJson(type),
      ),
      'toAccountId': serializer.toJson<int?>(toAccountId),
      'outingId': serializer.toJson<int?>(outingId),
      'giftId': serializer.toJson<int?>(giftId),
      'debtId': serializer.toJson<int?>(debtId),
      'beforeSchedule': serializer.toJson<bool?>(beforeSchedule),
      'goalId': serializer.toJson<int?>(goalId),
      'dueId': serializer.toJson<int?>(dueId),
      'enteredAt': serializer.toJson<DateTime?>(enteredAt),
    };
  }

  TransactionEntry copyWith({
    int? id,
    int? amount,
    DateTime? date,
    int? accountId,
    Value<int?> categoryId = const Value.absent(),
    String? note,
    TransactionType? type,
    Value<int?> toAccountId = const Value.absent(),
    Value<int?> outingId = const Value.absent(),
    Value<int?> giftId = const Value.absent(),
    Value<int?> debtId = const Value.absent(),
    Value<bool?> beforeSchedule = const Value.absent(),
    Value<int?> goalId = const Value.absent(),
    Value<int?> dueId = const Value.absent(),
    Value<DateTime?> enteredAt = const Value.absent(),
  }) => TransactionEntry(
    id: id ?? this.id,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    accountId: accountId ?? this.accountId,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    note: note ?? this.note,
    type: type ?? this.type,
    toAccountId: toAccountId.present ? toAccountId.value : this.toAccountId,
    outingId: outingId.present ? outingId.value : this.outingId,
    giftId: giftId.present ? giftId.value : this.giftId,
    debtId: debtId.present ? debtId.value : this.debtId,
    beforeSchedule: beforeSchedule.present
        ? beforeSchedule.value
        : this.beforeSchedule,
    goalId: goalId.present ? goalId.value : this.goalId,
    dueId: dueId.present ? dueId.value : this.dueId,
    enteredAt: enteredAt.present ? enteredAt.value : this.enteredAt,
  );
  TransactionEntry copyWithCompanion(TransactionEntriesCompanion data) {
    return TransactionEntry(
      id: data.id.present ? data.id.value : this.id,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      note: data.note.present ? data.note.value : this.note,
      type: data.type.present ? data.type.value : this.type,
      toAccountId: data.toAccountId.present
          ? data.toAccountId.value
          : this.toAccountId,
      outingId: data.outingId.present ? data.outingId.value : this.outingId,
      giftId: data.giftId.present ? data.giftId.value : this.giftId,
      debtId: data.debtId.present ? data.debtId.value : this.debtId,
      beforeSchedule: data.beforeSchedule.present
          ? data.beforeSchedule.value
          : this.beforeSchedule,
      goalId: data.goalId.present ? data.goalId.value : this.goalId,
      dueId: data.dueId.present ? data.dueId.value : this.dueId,
      enteredAt: data.enteredAt.present ? data.enteredAt.value : this.enteredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionEntry(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('accountId: $accountId, ')
          ..write('categoryId: $categoryId, ')
          ..write('note: $note, ')
          ..write('type: $type, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('outingId: $outingId, ')
          ..write('giftId: $giftId, ')
          ..write('debtId: $debtId, ')
          ..write('beforeSchedule: $beforeSchedule, ')
          ..write('goalId: $goalId, ')
          ..write('dueId: $dueId, ')
          ..write('enteredAt: $enteredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    amount,
    date,
    accountId,
    categoryId,
    note,
    type,
    toAccountId,
    outingId,
    giftId,
    debtId,
    beforeSchedule,
    goalId,
    dueId,
    enteredAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionEntry &&
          other.id == this.id &&
          other.amount == this.amount &&
          other.date == this.date &&
          other.accountId == this.accountId &&
          other.categoryId == this.categoryId &&
          other.note == this.note &&
          other.type == this.type &&
          other.toAccountId == this.toAccountId &&
          other.outingId == this.outingId &&
          other.giftId == this.giftId &&
          other.debtId == this.debtId &&
          other.beforeSchedule == this.beforeSchedule &&
          other.goalId == this.goalId &&
          other.dueId == this.dueId &&
          other.enteredAt == this.enteredAt);
}

class TransactionEntriesCompanion extends UpdateCompanion<TransactionEntry> {
  final Value<int> id;
  final Value<int> amount;
  final Value<DateTime> date;
  final Value<int> accountId;
  final Value<int?> categoryId;
  final Value<String> note;
  final Value<TransactionType> type;
  final Value<int?> toAccountId;
  final Value<int?> outingId;
  final Value<int?> giftId;
  final Value<int?> debtId;
  final Value<bool?> beforeSchedule;
  final Value<int?> goalId;
  final Value<int?> dueId;
  final Value<DateTime?> enteredAt;
  const TransactionEntriesCompanion({
    this.id = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
    this.accountId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.note = const Value.absent(),
    this.type = const Value.absent(),
    this.toAccountId = const Value.absent(),
    this.outingId = const Value.absent(),
    this.giftId = const Value.absent(),
    this.debtId = const Value.absent(),
    this.beforeSchedule = const Value.absent(),
    this.goalId = const Value.absent(),
    this.dueId = const Value.absent(),
    this.enteredAt = const Value.absent(),
  });
  TransactionEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int amount,
    required DateTime date,
    required int accountId,
    this.categoryId = const Value.absent(),
    this.note = const Value.absent(),
    required TransactionType type,
    this.toAccountId = const Value.absent(),
    this.outingId = const Value.absent(),
    this.giftId = const Value.absent(),
    this.debtId = const Value.absent(),
    this.beforeSchedule = const Value.absent(),
    this.goalId = const Value.absent(),
    this.dueId = const Value.absent(),
    this.enteredAt = const Value.absent(),
  }) : amount = Value(amount),
       date = Value(date),
       accountId = Value(accountId),
       type = Value(type);
  static Insertable<TransactionEntry> custom({
    Expression<int>? id,
    Expression<int>? amount,
    Expression<DateTime>? date,
    Expression<int>? accountId,
    Expression<int>? categoryId,
    Expression<String>? note,
    Expression<int>? type,
    Expression<int>? toAccountId,
    Expression<int>? outingId,
    Expression<int>? giftId,
    Expression<int>? debtId,
    Expression<bool>? beforeSchedule,
    Expression<int>? goalId,
    Expression<int>? dueId,
    Expression<DateTime>? enteredAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
      if (accountId != null) 'account_id': accountId,
      if (categoryId != null) 'category_id': categoryId,
      if (note != null) 'note': note,
      if (type != null) 'type': type,
      if (toAccountId != null) 'to_account_id': toAccountId,
      if (outingId != null) 'outing_id': outingId,
      if (giftId != null) 'gift_id': giftId,
      if (debtId != null) 'debt_id': debtId,
      if (beforeSchedule != null) 'before_schedule': beforeSchedule,
      if (goalId != null) 'goal_id': goalId,
      if (dueId != null) 'due_id': dueId,
      if (enteredAt != null) 'entered_at': enteredAt,
    });
  }

  TransactionEntriesCompanion copyWith({
    Value<int>? id,
    Value<int>? amount,
    Value<DateTime>? date,
    Value<int>? accountId,
    Value<int?>? categoryId,
    Value<String>? note,
    Value<TransactionType>? type,
    Value<int?>? toAccountId,
    Value<int?>? outingId,
    Value<int?>? giftId,
    Value<int?>? debtId,
    Value<bool?>? beforeSchedule,
    Value<int?>? goalId,
    Value<int?>? dueId,
    Value<DateTime?>? enteredAt,
  }) {
    return TransactionEntriesCompanion(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      accountId: accountId ?? this.accountId,
      categoryId: categoryId ?? this.categoryId,
      note: note ?? this.note,
      type: type ?? this.type,
      toAccountId: toAccountId ?? this.toAccountId,
      outingId: outingId ?? this.outingId,
      giftId: giftId ?? this.giftId,
      debtId: debtId ?? this.debtId,
      beforeSchedule: beforeSchedule ?? this.beforeSchedule,
      goalId: goalId ?? this.goalId,
      dueId: dueId ?? this.dueId,
      enteredAt: enteredAt ?? this.enteredAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<int>(accountId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (type.present) {
      map['type'] = Variable<int>(
        $TransactionEntriesTable.$convertertype.toSql(type.value),
      );
    }
    if (toAccountId.present) {
      map['to_account_id'] = Variable<int>(toAccountId.value);
    }
    if (outingId.present) {
      map['outing_id'] = Variable<int>(outingId.value);
    }
    if (giftId.present) {
      map['gift_id'] = Variable<int>(giftId.value);
    }
    if (debtId.present) {
      map['debt_id'] = Variable<int>(debtId.value);
    }
    if (beforeSchedule.present) {
      map['before_schedule'] = Variable<bool>(beforeSchedule.value);
    }
    if (goalId.present) {
      map['goal_id'] = Variable<int>(goalId.value);
    }
    if (dueId.present) {
      map['due_id'] = Variable<int>(dueId.value);
    }
    if (enteredAt.present) {
      map['entered_at'] = Variable<DateTime>(enteredAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionEntriesCompanion(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('accountId: $accountId, ')
          ..write('categoryId: $categoryId, ')
          ..write('note: $note, ')
          ..write('type: $type, ')
          ..write('toAccountId: $toAccountId, ')
          ..write('outingId: $outingId, ')
          ..write('giftId: $giftId, ')
          ..write('debtId: $debtId, ')
          ..write('beforeSchedule: $beforeSchedule, ')
          ..write('goalId: $goalId, ')
          ..write('dueId: $dueId, ')
          ..write('enteredAt: $enteredAt')
          ..write(')'))
        .toString();
  }
}

class $BudgetsTable extends Budgets with TableInfo<$BudgetsTable, Budget> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES categories (id)',
    ),
  );
  static const VerificationMeta _monthlyLimitMeta = const VerificationMeta(
    'monthlyLimit',
  );
  @override
  late final GeneratedColumn<int> monthlyLimit = GeneratedColumn<int>(
    'monthly_limit',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isFixedMeta = const VerificationMeta(
    'isFixed',
  );
  @override
  late final GeneratedColumn<bool> isFixed = GeneratedColumn<bool>(
    'is_fixed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_fixed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [categoryId, monthlyLimit, isFixed];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budgets';
  @override
  VerificationContext validateIntegrity(
    Insertable<Budget> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('monthly_limit')) {
      context.handle(
        _monthlyLimitMeta,
        monthlyLimit.isAcceptableOrUnknown(
          data['monthly_limit']!,
          _monthlyLimitMeta,
        ),
      );
    }
    if (data.containsKey('is_fixed')) {
      context.handle(
        _isFixedMeta,
        isFixed.isAcceptableOrUnknown(data['is_fixed']!, _isFixedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {categoryId};
  @override
  Budget map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Budget(
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      monthlyLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_limit'],
      ),
      isFixed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_fixed'],
      )!,
    );
  }

  @override
  $BudgetsTable createAlias(String alias) {
    return $BudgetsTable(attachedDatabase, alias);
  }
}

class Budget extends DataClass implements Insertable<Budget> {
  final int categoryId;
  final int? monthlyLimit;

  /// A cost such as rent: no early notice, and never cut by a suggestion.
  final bool isFixed;
  const Budget({
    required this.categoryId,
    this.monthlyLimit,
    required this.isFixed,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['category_id'] = Variable<int>(categoryId);
    if (!nullToAbsent || monthlyLimit != null) {
      map['monthly_limit'] = Variable<int>(monthlyLimit);
    }
    map['is_fixed'] = Variable<bool>(isFixed);
    return map;
  }

  BudgetsCompanion toCompanion(bool nullToAbsent) {
    return BudgetsCompanion(
      categoryId: Value(categoryId),
      monthlyLimit: monthlyLimit == null && nullToAbsent
          ? const Value.absent()
          : Value(monthlyLimit),
      isFixed: Value(isFixed),
    );
  }

  factory Budget.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Budget(
      categoryId: serializer.fromJson<int>(json['categoryId']),
      monthlyLimit: serializer.fromJson<int?>(json['monthlyLimit']),
      isFixed: serializer.fromJson<bool>(json['isFixed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'categoryId': serializer.toJson<int>(categoryId),
      'monthlyLimit': serializer.toJson<int?>(monthlyLimit),
      'isFixed': serializer.toJson<bool>(isFixed),
    };
  }

  Budget copyWith({
    int? categoryId,
    Value<int?> monthlyLimit = const Value.absent(),
    bool? isFixed,
  }) => Budget(
    categoryId: categoryId ?? this.categoryId,
    monthlyLimit: monthlyLimit.present ? monthlyLimit.value : this.monthlyLimit,
    isFixed: isFixed ?? this.isFixed,
  );
  Budget copyWithCompanion(BudgetsCompanion data) {
    return Budget(
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      monthlyLimit: data.monthlyLimit.present
          ? data.monthlyLimit.value
          : this.monthlyLimit,
      isFixed: data.isFixed.present ? data.isFixed.value : this.isFixed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Budget(')
          ..write('categoryId: $categoryId, ')
          ..write('monthlyLimit: $monthlyLimit, ')
          ..write('isFixed: $isFixed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(categoryId, monthlyLimit, isFixed);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Budget &&
          other.categoryId == this.categoryId &&
          other.monthlyLimit == this.monthlyLimit &&
          other.isFixed == this.isFixed);
}

class BudgetsCompanion extends UpdateCompanion<Budget> {
  final Value<int> categoryId;
  final Value<int?> monthlyLimit;
  final Value<bool> isFixed;
  const BudgetsCompanion({
    this.categoryId = const Value.absent(),
    this.monthlyLimit = const Value.absent(),
    this.isFixed = const Value.absent(),
  });
  BudgetsCompanion.insert({
    this.categoryId = const Value.absent(),
    this.monthlyLimit = const Value.absent(),
    this.isFixed = const Value.absent(),
  });
  static Insertable<Budget> custom({
    Expression<int>? categoryId,
    Expression<int>? monthlyLimit,
    Expression<bool>? isFixed,
  }) {
    return RawValuesInsertable({
      if (categoryId != null) 'category_id': categoryId,
      if (monthlyLimit != null) 'monthly_limit': monthlyLimit,
      if (isFixed != null) 'is_fixed': isFixed,
    });
  }

  BudgetsCompanion copyWith({
    Value<int>? categoryId,
    Value<int?>? monthlyLimit,
    Value<bool>? isFixed,
  }) {
    return BudgetsCompanion(
      categoryId: categoryId ?? this.categoryId,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      isFixed: isFixed ?? this.isFixed,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (monthlyLimit.present) {
      map['monthly_limit'] = Variable<int>(monthlyLimit.value);
    }
    if (isFixed.present) {
      map['is_fixed'] = Variable<bool>(isFixed.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetsCompanion(')
          ..write('categoryId: $categoryId, ')
          ..write('monthlyLimit: $monthlyLimit, ')
          ..write('isFixed: $isFixed')
          ..write(')'))
        .toString();
  }
}

class $ItemPricesTable extends ItemPrices
    with TableInfo<$ItemPricesTable, ItemPrice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemPricesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<int> price = GeneratedColumn<int>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, price, date];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'item_prices';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemPrice> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  ItemPrice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemPrice(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
    );
  }

  @override
  $ItemPricesTable createAlias(String alias) {
    return $ItemPricesTable(attachedDatabase, alias);
  }
}

class ItemPrice extends DataClass implements Insertable<ItemPrice> {
  final String key;
  final int price;
  final DateTime date;
  const ItemPrice({required this.key, required this.price, required this.date});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['price'] = Variable<int>(price);
    map['date'] = Variable<DateTime>(date);
    return map;
  }

  ItemPricesCompanion toCompanion(bool nullToAbsent) {
    return ItemPricesCompanion(
      key: Value(key),
      price: Value(price),
      date: Value(date),
    );
  }

  factory ItemPrice.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemPrice(
      key: serializer.fromJson<String>(json['key']),
      price: serializer.fromJson<int>(json['price']),
      date: serializer.fromJson<DateTime>(json['date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'price': serializer.toJson<int>(price),
      'date': serializer.toJson<DateTime>(date),
    };
  }

  ItemPrice copyWith({String? key, int? price, DateTime? date}) => ItemPrice(
    key: key ?? this.key,
    price: price ?? this.price,
    date: date ?? this.date,
  );
  ItemPrice copyWithCompanion(ItemPricesCompanion data) {
    return ItemPrice(
      key: data.key.present ? data.key.value : this.key,
      price: data.price.present ? data.price.value : this.price,
      date: data.date.present ? data.date.value : this.date,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemPrice(')
          ..write('key: $key, ')
          ..write('price: $price, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, price, date);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemPrice &&
          other.key == this.key &&
          other.price == this.price &&
          other.date == this.date);
}

class ItemPricesCompanion extends UpdateCompanion<ItemPrice> {
  final Value<String> key;
  final Value<int> price;
  final Value<DateTime> date;
  final Value<int> rowid;
  const ItemPricesCompanion({
    this.key = const Value.absent(),
    this.price = const Value.absent(),
    this.date = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemPricesCompanion.insert({
    required String key,
    required int price,
    required DateTime date,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       price = Value(price),
       date = Value(date);
  static Insertable<ItemPrice> custom({
    Expression<String>? key,
    Expression<int>? price,
    Expression<DateTime>? date,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (price != null) 'price': price,
      if (date != null) 'date': date,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemPricesCompanion copyWith({
    Value<String>? key,
    Value<int>? price,
    Value<DateTime>? date,
    Value<int>? rowid,
  }) {
    return ItemPricesCompanion(
      key: key ?? this.key,
      price: price ?? this.price,
      date: date ?? this.date,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (price.present) {
      map['price'] = Variable<int>(price.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemPricesCompanion(')
          ..write('key: $key, ')
          ..write('price: $price, ')
          ..write('date: $date, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavingPlansTable extends SavingPlans
    with TableInfo<$SavingPlansTable, SavingPlan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavingPlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _monthlyMeta = const VerificationMeta(
    'monthly',
  );
  @override
  late final GeneratedColumn<int> monthly = GeneratedColumn<int>(
    'monthly',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, monthly];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saving_plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavingPlan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('monthly')) {
      context.handle(
        _monthlyMeta,
        monthly.isAcceptableOrUnknown(data['monthly']!, _monthlyMeta),
      );
    } else if (isInserting) {
      context.missing(_monthlyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavingPlan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavingPlan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      monthly: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly'],
      )!,
    );
  }

  @override
  $SavingPlansTable createAlias(String alias) {
    return $SavingPlansTable(attachedDatabase, alias);
  }
}

class SavingPlan extends DataClass implements Insertable<SavingPlan> {
  final int id;
  final int monthly;
  const SavingPlan({required this.id, required this.monthly});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['monthly'] = Variable<int>(monthly);
    return map;
  }

  SavingPlansCompanion toCompanion(bool nullToAbsent) {
    return SavingPlansCompanion(id: Value(id), monthly: Value(monthly));
  }

  factory SavingPlan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavingPlan(
      id: serializer.fromJson<int>(json['id']),
      monthly: serializer.fromJson<int>(json['monthly']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'monthly': serializer.toJson<int>(monthly),
    };
  }

  SavingPlan copyWith({int? id, int? monthly}) =>
      SavingPlan(id: id ?? this.id, monthly: monthly ?? this.monthly);
  SavingPlan copyWithCompanion(SavingPlansCompanion data) {
    return SavingPlan(
      id: data.id.present ? data.id.value : this.id,
      monthly: data.monthly.present ? data.monthly.value : this.monthly,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavingPlan(')
          ..write('id: $id, ')
          ..write('monthly: $monthly')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, monthly);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavingPlan &&
          other.id == this.id &&
          other.monthly == this.monthly);
}

class SavingPlansCompanion extends UpdateCompanion<SavingPlan> {
  final Value<int> id;
  final Value<int> monthly;
  const SavingPlansCompanion({
    this.id = const Value.absent(),
    this.monthly = const Value.absent(),
  });
  SavingPlansCompanion.insert({
    this.id = const Value.absent(),
    required int monthly,
  }) : monthly = Value(monthly);
  static Insertable<SavingPlan> custom({
    Expression<int>? id,
    Expression<int>? monthly,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (monthly != null) 'monthly': monthly,
    });
  }

  SavingPlansCompanion copyWith({Value<int>? id, Value<int>? monthly}) {
    return SavingPlansCompanion(
      id: id ?? this.id,
      monthly: monthly ?? this.monthly,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (monthly.present) {
      map['monthly'] = Variable<int>(monthly.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavingPlansCompanion(')
          ..write('id: $id, ')
          ..write('monthly: $monthly')
          ..write(')'))
        .toString();
  }
}

class $InvestmentSalesTable extends InvestmentSales
    with TableInfo<$InvestmentSalesTable, InvestmentSale> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvestmentSalesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<InvestmentKind, int> kind =
      GeneratedColumn<int>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<InvestmentKind>($InvestmentSalesTable.$converterkind);
  @override
  late final GeneratedColumnWithTypeConverter<CoinType?, int> coinType =
      GeneratedColumn<int>(
        'coin_type',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<CoinType?>($InvestmentSalesTable.$convertercoinTypen);
  static const VerificationMeta _coinSootMeta = const VerificationMeta(
    'coinSoot',
  );
  @override
  late final GeneratedColumn<int> coinSoot = GeneratedColumn<int>(
    'coin_soot',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _enteredAtMeta = const VerificationMeta(
    'enteredAt',
  );
  @override
  late final GeneratedColumn<DateTime> enteredAt = GeneratedColumn<DateTime>(
    'entered_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    amount,
    date,
    kind,
    coinType,
    coinSoot,
    name,
    quantity,
    note,
    description,
    enteredAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'investment_sales';
  @override
  VerificationContext validateIntegrity(
    Insertable<InvestmentSale> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('coin_soot')) {
      context.handle(
        _coinSootMeta,
        coinSoot.isAcceptableOrUnknown(data['coin_soot']!, _coinSootMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('entered_at')) {
      context.handle(
        _enteredAtMeta,
        enteredAt.isAcceptableOrUnknown(data['entered_at']!, _enteredAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InvestmentSale map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvestmentSale(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      kind: $InvestmentSalesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}kind'],
        )!,
      ),
      coinType: $InvestmentSalesTable.$convertercoinTypen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}coin_type'],
        ),
      ),
      coinSoot: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}coin_soot'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      enteredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}entered_at'],
      ),
    );
  }

  @override
  $InvestmentSalesTable createAlias(String alias) {
    return $InvestmentSalesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<InvestmentKind, int, int> $converterkind =
      const EnumIndexConverter<InvestmentKind>(InvestmentKind.values);
  static JsonTypeConverter2<CoinType, int, int> $convertercoinType =
      const EnumIndexConverter<CoinType>(CoinType.values);
  static JsonTypeConverter2<CoinType?, int?, int?> $convertercoinTypen =
      JsonTypeConverter2.asNullable($convertercoinType);
}

class InvestmentSale extends DataClass implements Insertable<InvestmentSale> {
  final int id;
  final int amount;
  final DateTime date;
  final InvestmentKind kind;
  final CoinType? coinType;
  final int? coinSoot;
  final String name;
  final double quantity;
  final String note;
  final String? description;

  /// When it was typed in, which orders the rows of one day. Null for rows
  /// from before version 17.
  final DateTime? enteredAt;
  const InvestmentSale({
    required this.id,
    required this.amount,
    required this.date,
    required this.kind,
    this.coinType,
    this.coinSoot,
    required this.name,
    required this.quantity,
    required this.note,
    this.description,
    this.enteredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['amount'] = Variable<int>(amount);
    map['date'] = Variable<DateTime>(date);
    {
      map['kind'] = Variable<int>(
        $InvestmentSalesTable.$converterkind.toSql(kind),
      );
    }
    if (!nullToAbsent || coinType != null) {
      map['coin_type'] = Variable<int>(
        $InvestmentSalesTable.$convertercoinTypen.toSql(coinType),
      );
    }
    if (!nullToAbsent || coinSoot != null) {
      map['coin_soot'] = Variable<int>(coinSoot);
    }
    map['name'] = Variable<String>(name);
    map['quantity'] = Variable<double>(quantity);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || enteredAt != null) {
      map['entered_at'] = Variable<DateTime>(enteredAt);
    }
    return map;
  }

  InvestmentSalesCompanion toCompanion(bool nullToAbsent) {
    return InvestmentSalesCompanion(
      id: Value(id),
      amount: Value(amount),
      date: Value(date),
      kind: Value(kind),
      coinType: coinType == null && nullToAbsent
          ? const Value.absent()
          : Value(coinType),
      coinSoot: coinSoot == null && nullToAbsent
          ? const Value.absent()
          : Value(coinSoot),
      name: Value(name),
      quantity: Value(quantity),
      note: Value(note),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      enteredAt: enteredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(enteredAt),
    );
  }

  factory InvestmentSale.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvestmentSale(
      id: serializer.fromJson<int>(json['id']),
      amount: serializer.fromJson<int>(json['amount']),
      date: serializer.fromJson<DateTime>(json['date']),
      kind: $InvestmentSalesTable.$converterkind.fromJson(
        serializer.fromJson<int>(json['kind']),
      ),
      coinType: $InvestmentSalesTable.$convertercoinTypen.fromJson(
        serializer.fromJson<int?>(json['coinType']),
      ),
      coinSoot: serializer.fromJson<int?>(json['coinSoot']),
      name: serializer.fromJson<String>(json['name']),
      quantity: serializer.fromJson<double>(json['quantity']),
      note: serializer.fromJson<String>(json['note']),
      description: serializer.fromJson<String?>(json['description']),
      enteredAt: serializer.fromJson<DateTime?>(json['enteredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'amount': serializer.toJson<int>(amount),
      'date': serializer.toJson<DateTime>(date),
      'kind': serializer.toJson<int>(
        $InvestmentSalesTable.$converterkind.toJson(kind),
      ),
      'coinType': serializer.toJson<int?>(
        $InvestmentSalesTable.$convertercoinTypen.toJson(coinType),
      ),
      'coinSoot': serializer.toJson<int?>(coinSoot),
      'name': serializer.toJson<String>(name),
      'quantity': serializer.toJson<double>(quantity),
      'note': serializer.toJson<String>(note),
      'description': serializer.toJson<String?>(description),
      'enteredAt': serializer.toJson<DateTime?>(enteredAt),
    };
  }

  InvestmentSale copyWith({
    int? id,
    int? amount,
    DateTime? date,
    InvestmentKind? kind,
    Value<CoinType?> coinType = const Value.absent(),
    Value<int?> coinSoot = const Value.absent(),
    String? name,
    double? quantity,
    String? note,
    Value<String?> description = const Value.absent(),
    Value<DateTime?> enteredAt = const Value.absent(),
  }) => InvestmentSale(
    id: id ?? this.id,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    kind: kind ?? this.kind,
    coinType: coinType.present ? coinType.value : this.coinType,
    coinSoot: coinSoot.present ? coinSoot.value : this.coinSoot,
    name: name ?? this.name,
    quantity: quantity ?? this.quantity,
    note: note ?? this.note,
    description: description.present ? description.value : this.description,
    enteredAt: enteredAt.present ? enteredAt.value : this.enteredAt,
  );
  InvestmentSale copyWithCompanion(InvestmentSalesCompanion data) {
    return InvestmentSale(
      id: data.id.present ? data.id.value : this.id,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
      kind: data.kind.present ? data.kind.value : this.kind,
      coinType: data.coinType.present ? data.coinType.value : this.coinType,
      coinSoot: data.coinSoot.present ? data.coinSoot.value : this.coinSoot,
      name: data.name.present ? data.name.value : this.name,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      note: data.note.present ? data.note.value : this.note,
      description: data.description.present
          ? data.description.value
          : this.description,
      enteredAt: data.enteredAt.present ? data.enteredAt.value : this.enteredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentSale(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('kind: $kind, ')
          ..write('coinType: $coinType, ')
          ..write('coinSoot: $coinSoot, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('note: $note, ')
          ..write('description: $description, ')
          ..write('enteredAt: $enteredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    amount,
    date,
    kind,
    coinType,
    coinSoot,
    name,
    quantity,
    note,
    description,
    enteredAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvestmentSale &&
          other.id == this.id &&
          other.amount == this.amount &&
          other.date == this.date &&
          other.kind == this.kind &&
          other.coinType == this.coinType &&
          other.coinSoot == this.coinSoot &&
          other.name == this.name &&
          other.quantity == this.quantity &&
          other.note == this.note &&
          other.description == this.description &&
          other.enteredAt == this.enteredAt);
}

class InvestmentSalesCompanion extends UpdateCompanion<InvestmentSale> {
  final Value<int> id;
  final Value<int> amount;
  final Value<DateTime> date;
  final Value<InvestmentKind> kind;
  final Value<CoinType?> coinType;
  final Value<int?> coinSoot;
  final Value<String> name;
  final Value<double> quantity;
  final Value<String> note;
  final Value<String?> description;
  final Value<DateTime?> enteredAt;
  const InvestmentSalesCompanion({
    this.id = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
    this.kind = const Value.absent(),
    this.coinType = const Value.absent(),
    this.coinSoot = const Value.absent(),
    this.name = const Value.absent(),
    this.quantity = const Value.absent(),
    this.note = const Value.absent(),
    this.description = const Value.absent(),
    this.enteredAt = const Value.absent(),
  });
  InvestmentSalesCompanion.insert({
    this.id = const Value.absent(),
    required int amount,
    required DateTime date,
    required InvestmentKind kind,
    this.coinType = const Value.absent(),
    this.coinSoot = const Value.absent(),
    this.name = const Value.absent(),
    required double quantity,
    this.note = const Value.absent(),
    this.description = const Value.absent(),
    this.enteredAt = const Value.absent(),
  }) : amount = Value(amount),
       date = Value(date),
       kind = Value(kind),
       quantity = Value(quantity);
  static Insertable<InvestmentSale> custom({
    Expression<int>? id,
    Expression<int>? amount,
    Expression<DateTime>? date,
    Expression<int>? kind,
    Expression<int>? coinType,
    Expression<int>? coinSoot,
    Expression<String>? name,
    Expression<double>? quantity,
    Expression<String>? note,
    Expression<String>? description,
    Expression<DateTime>? enteredAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
      if (kind != null) 'kind': kind,
      if (coinType != null) 'coin_type': coinType,
      if (coinSoot != null) 'coin_soot': coinSoot,
      if (name != null) 'name': name,
      if (quantity != null) 'quantity': quantity,
      if (note != null) 'note': note,
      if (description != null) 'description': description,
      if (enteredAt != null) 'entered_at': enteredAt,
    });
  }

  InvestmentSalesCompanion copyWith({
    Value<int>? id,
    Value<int>? amount,
    Value<DateTime>? date,
    Value<InvestmentKind>? kind,
    Value<CoinType?>? coinType,
    Value<int?>? coinSoot,
    Value<String>? name,
    Value<double>? quantity,
    Value<String>? note,
    Value<String?>? description,
    Value<DateTime?>? enteredAt,
  }) {
    return InvestmentSalesCompanion(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      kind: kind ?? this.kind,
      coinType: coinType ?? this.coinType,
      coinSoot: coinSoot ?? this.coinSoot,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      note: note ?? this.note,
      description: description ?? this.description,
      enteredAt: enteredAt ?? this.enteredAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (kind.present) {
      map['kind'] = Variable<int>(
        $InvestmentSalesTable.$converterkind.toSql(kind.value),
      );
    }
    if (coinType.present) {
      map['coin_type'] = Variable<int>(
        $InvestmentSalesTable.$convertercoinTypen.toSql(coinType.value),
      );
    }
    if (coinSoot.present) {
      map['coin_soot'] = Variable<int>(coinSoot.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (enteredAt.present) {
      map['entered_at'] = Variable<DateTime>(enteredAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentSalesCompanion(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('kind: $kind, ')
          ..write('coinType: $coinType, ')
          ..write('coinSoot: $coinSoot, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('note: $note, ')
          ..write('description: $description, ')
          ..write('enteredAt: $enteredAt')
          ..write(')'))
        .toString();
  }
}

class $InvestmentTopUpsTable extends InvestmentTopUps
    with TableInfo<$InvestmentTopUpsTable, InvestmentTopUp> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvestmentTopUpsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _investmentIdMeta = const VerificationMeta(
    'investmentId',
  );
  @override
  late final GeneratedColumn<int> investmentId = GeneratedColumn<int>(
    'investment_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES investments (id)',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _enteredAtMeta = const VerificationMeta(
    'enteredAt',
  );
  @override
  late final GeneratedColumn<DateTime> enteredAt = GeneratedColumn<DateTime>(
    'entered_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    investmentId,
    amount,
    date,
    quantity,
    enteredAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'investment_top_ups';
  @override
  VerificationContext validateIntegrity(
    Insertable<InvestmentTopUp> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('investment_id')) {
      context.handle(
        _investmentIdMeta,
        investmentId.isAcceptableOrUnknown(
          data['investment_id']!,
          _investmentIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_investmentIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    }
    if (data.containsKey('entered_at')) {
      context.handle(
        _enteredAtMeta,
        enteredAt.isAcceptableOrUnknown(data['entered_at']!, _enteredAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InvestmentTopUp map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvestmentTopUp(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      investmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}investment_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      ),
      enteredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}entered_at'],
      ),
    );
  }

  @override
  $InvestmentTopUpsTable createAlias(String alias) {
    return $InvestmentTopUpsTable(attachedDatabase, alias);
  }
}

class InvestmentTopUp extends DataClass implements Insertable<InvestmentTopUp> {
  final int id;
  final int investmentId;
  final int amount;
  final DateTime date;

  /// Added to the purchase's quantity, in the same unit.
  final double? quantity;

  /// When it was typed in, which orders the rows of one day. Null for rows
  /// from before version 17.
  final DateTime? enteredAt;
  const InvestmentTopUp({
    required this.id,
    required this.investmentId,
    required this.amount,
    required this.date,
    this.quantity,
    this.enteredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['investment_id'] = Variable<int>(investmentId);
    map['amount'] = Variable<int>(amount);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || quantity != null) {
      map['quantity'] = Variable<double>(quantity);
    }
    if (!nullToAbsent || enteredAt != null) {
      map['entered_at'] = Variable<DateTime>(enteredAt);
    }
    return map;
  }

  InvestmentTopUpsCompanion toCompanion(bool nullToAbsent) {
    return InvestmentTopUpsCompanion(
      id: Value(id),
      investmentId: Value(investmentId),
      amount: Value(amount),
      date: Value(date),
      quantity: quantity == null && nullToAbsent
          ? const Value.absent()
          : Value(quantity),
      enteredAt: enteredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(enteredAt),
    );
  }

  factory InvestmentTopUp.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvestmentTopUp(
      id: serializer.fromJson<int>(json['id']),
      investmentId: serializer.fromJson<int>(json['investmentId']),
      amount: serializer.fromJson<int>(json['amount']),
      date: serializer.fromJson<DateTime>(json['date']),
      quantity: serializer.fromJson<double?>(json['quantity']),
      enteredAt: serializer.fromJson<DateTime?>(json['enteredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'investmentId': serializer.toJson<int>(investmentId),
      'amount': serializer.toJson<int>(amount),
      'date': serializer.toJson<DateTime>(date),
      'quantity': serializer.toJson<double?>(quantity),
      'enteredAt': serializer.toJson<DateTime?>(enteredAt),
    };
  }

  InvestmentTopUp copyWith({
    int? id,
    int? investmentId,
    int? amount,
    DateTime? date,
    Value<double?> quantity = const Value.absent(),
    Value<DateTime?> enteredAt = const Value.absent(),
  }) => InvestmentTopUp(
    id: id ?? this.id,
    investmentId: investmentId ?? this.investmentId,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    quantity: quantity.present ? quantity.value : this.quantity,
    enteredAt: enteredAt.present ? enteredAt.value : this.enteredAt,
  );
  InvestmentTopUp copyWithCompanion(InvestmentTopUpsCompanion data) {
    return InvestmentTopUp(
      id: data.id.present ? data.id.value : this.id,
      investmentId: data.investmentId.present
          ? data.investmentId.value
          : this.investmentId,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      enteredAt: data.enteredAt.present ? data.enteredAt.value : this.enteredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentTopUp(')
          ..write('id: $id, ')
          ..write('investmentId: $investmentId, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('quantity: $quantity, ')
          ..write('enteredAt: $enteredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, investmentId, amount, date, quantity, enteredAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvestmentTopUp &&
          other.id == this.id &&
          other.investmentId == this.investmentId &&
          other.amount == this.amount &&
          other.date == this.date &&
          other.quantity == this.quantity &&
          other.enteredAt == this.enteredAt);
}

class InvestmentTopUpsCompanion extends UpdateCompanion<InvestmentTopUp> {
  final Value<int> id;
  final Value<int> investmentId;
  final Value<int> amount;
  final Value<DateTime> date;
  final Value<double?> quantity;
  final Value<DateTime?> enteredAt;
  const InvestmentTopUpsCompanion({
    this.id = const Value.absent(),
    this.investmentId = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
    this.quantity = const Value.absent(),
    this.enteredAt = const Value.absent(),
  });
  InvestmentTopUpsCompanion.insert({
    this.id = const Value.absent(),
    required int investmentId,
    required int amount,
    required DateTime date,
    this.quantity = const Value.absent(),
    this.enteredAt = const Value.absent(),
  }) : investmentId = Value(investmentId),
       amount = Value(amount),
       date = Value(date);
  static Insertable<InvestmentTopUp> custom({
    Expression<int>? id,
    Expression<int>? investmentId,
    Expression<int>? amount,
    Expression<DateTime>? date,
    Expression<double>? quantity,
    Expression<DateTime>? enteredAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (investmentId != null) 'investment_id': investmentId,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
      if (quantity != null) 'quantity': quantity,
      if (enteredAt != null) 'entered_at': enteredAt,
    });
  }

  InvestmentTopUpsCompanion copyWith({
    Value<int>? id,
    Value<int>? investmentId,
    Value<int>? amount,
    Value<DateTime>? date,
    Value<double?>? quantity,
    Value<DateTime?>? enteredAt,
  }) {
    return InvestmentTopUpsCompanion(
      id: id ?? this.id,
      investmentId: investmentId ?? this.investmentId,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      quantity: quantity ?? this.quantity,
      enteredAt: enteredAt ?? this.enteredAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (investmentId.present) {
      map['investment_id'] = Variable<int>(investmentId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (enteredAt.present) {
      map['entered_at'] = Variable<DateTime>(enteredAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentTopUpsCompanion(')
          ..write('id: $id, ')
          ..write('investmentId: $investmentId, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('quantity: $quantity, ')
          ..write('enteredAt: $enteredAt')
          ..write(')'))
        .toString();
  }
}

class $NoticesTable extends Notices with TableInfo<$NoticesTable, Notice> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NoticesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notices';
  @override
  VerificationContext validateIntegrity(
    Insertable<Notice> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Notice map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Notice(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
    );
  }

  @override
  $NoticesTable createAlias(String alias) {
    return $NoticesTable(attachedDatabase, alias);
  }
}

class Notice extends DataClass implements Insertable<Notice> {
  final String key;
  const Notice({required this.key});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    return map;
  }

  NoticesCompanion toCompanion(bool nullToAbsent) {
    return NoticesCompanion(key: Value(key));
  }

  factory Notice.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Notice(key: serializer.fromJson<String>(json['key']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'key': serializer.toJson<String>(key)};
  }

  Notice copyWith({String? key}) => Notice(key: key ?? this.key);
  Notice copyWithCompanion(NoticesCompanion data) {
    return Notice(key: data.key.present ? data.key.value : this.key);
  }

  @override
  String toString() {
    return (StringBuffer('Notice(')
          ..write('key: $key')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => key.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is Notice && other.key == this.key);
}

class NoticesCompanion extends UpdateCompanion<Notice> {
  final Value<String> key;
  final Value<int> rowid;
  const NoticesCompanion({
    this.key = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NoticesCompanion.insert({
    required String key,
    this.rowid = const Value.absent(),
  }) : key = Value(key);
  static Insertable<Notice> custom({
    Expression<String>? key,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NoticesCompanion copyWith({Value<String>? key, Value<int>? rowid}) {
    return NoticesCompanion(key: key ?? this.key, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NoticesCompanion(')
          ..write('key: $key, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InvestmentPaymentsTable extends InvestmentPayments
    with TableInfo<$InvestmentPaymentsTable, InvestmentPayment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvestmentPaymentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _debtIdMeta = const VerificationMeta('debtId');
  @override
  late final GeneratedColumn<int> debtId = GeneratedColumn<int>(
    'debt_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES debts (id)',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _beforeScheduleMeta = const VerificationMeta(
    'beforeSchedule',
  );
  @override
  late final GeneratedColumn<bool> beforeSchedule = GeneratedColumn<bool>(
    'before_schedule',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("before_schedule" IN (0, 1))',
    ),
  );
  static const VerificationMeta _enteredAtMeta = const VerificationMeta(
    'enteredAt',
  );
  @override
  late final GeneratedColumn<DateTime> enteredAt = GeneratedColumn<DateTime>(
    'entered_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    debtId,
    amount,
    date,
    note,
    beforeSchedule,
    enteredAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'investment_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<InvestmentPayment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('debt_id')) {
      context.handle(
        _debtIdMeta,
        debtId.isAcceptableOrUnknown(data['debt_id']!, _debtIdMeta),
      );
    } else if (isInserting) {
      context.missing(_debtIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('before_schedule')) {
      context.handle(
        _beforeScheduleMeta,
        beforeSchedule.isAcceptableOrUnknown(
          data['before_schedule']!,
          _beforeScheduleMeta,
        ),
      );
    }
    if (data.containsKey('entered_at')) {
      context.handle(
        _enteredAtMeta,
        enteredAt.isAcceptableOrUnknown(data['entered_at']!, _enteredAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InvestmentPayment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvestmentPayment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      debtId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}debt_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      beforeSchedule: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}before_schedule'],
      ),
      enteredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}entered_at'],
      ),
    );
  }

  @override
  $InvestmentPaymentsTable createAlias(String alias) {
    return $InvestmentPaymentsTable(attachedDatabase, alias);
  }
}

class InvestmentPayment extends DataClass
    implements Insertable<InvestmentPayment> {
  final int id;
  final int debtId;
  final int amount;
  final DateTime date;
  final String note;
  final bool? beforeSchedule;

  /// When it was typed in, which orders the rows of one day. Null for rows
  /// from before version 17.
  final DateTime? enteredAt;
  const InvestmentPayment({
    required this.id,
    required this.debtId,
    required this.amount,
    required this.date,
    required this.note,
    this.beforeSchedule,
    this.enteredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['debt_id'] = Variable<int>(debtId);
    map['amount'] = Variable<int>(amount);
    map['date'] = Variable<DateTime>(date);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || beforeSchedule != null) {
      map['before_schedule'] = Variable<bool>(beforeSchedule);
    }
    if (!nullToAbsent || enteredAt != null) {
      map['entered_at'] = Variable<DateTime>(enteredAt);
    }
    return map;
  }

  InvestmentPaymentsCompanion toCompanion(bool nullToAbsent) {
    return InvestmentPaymentsCompanion(
      id: Value(id),
      debtId: Value(debtId),
      amount: Value(amount),
      date: Value(date),
      note: Value(note),
      beforeSchedule: beforeSchedule == null && nullToAbsent
          ? const Value.absent()
          : Value(beforeSchedule),
      enteredAt: enteredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(enteredAt),
    );
  }

  factory InvestmentPayment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvestmentPayment(
      id: serializer.fromJson<int>(json['id']),
      debtId: serializer.fromJson<int>(json['debtId']),
      amount: serializer.fromJson<int>(json['amount']),
      date: serializer.fromJson<DateTime>(json['date']),
      note: serializer.fromJson<String>(json['note']),
      beforeSchedule: serializer.fromJson<bool?>(json['beforeSchedule']),
      enteredAt: serializer.fromJson<DateTime?>(json['enteredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'debtId': serializer.toJson<int>(debtId),
      'amount': serializer.toJson<int>(amount),
      'date': serializer.toJson<DateTime>(date),
      'note': serializer.toJson<String>(note),
      'beforeSchedule': serializer.toJson<bool?>(beforeSchedule),
      'enteredAt': serializer.toJson<DateTime?>(enteredAt),
    };
  }

  InvestmentPayment copyWith({
    int? id,
    int? debtId,
    int? amount,
    DateTime? date,
    String? note,
    Value<bool?> beforeSchedule = const Value.absent(),
    Value<DateTime?> enteredAt = const Value.absent(),
  }) => InvestmentPayment(
    id: id ?? this.id,
    debtId: debtId ?? this.debtId,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    note: note ?? this.note,
    beforeSchedule: beforeSchedule.present
        ? beforeSchedule.value
        : this.beforeSchedule,
    enteredAt: enteredAt.present ? enteredAt.value : this.enteredAt,
  );
  InvestmentPayment copyWithCompanion(InvestmentPaymentsCompanion data) {
    return InvestmentPayment(
      id: data.id.present ? data.id.value : this.id,
      debtId: data.debtId.present ? data.debtId.value : this.debtId,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
      note: data.note.present ? data.note.value : this.note,
      beforeSchedule: data.beforeSchedule.present
          ? data.beforeSchedule.value
          : this.beforeSchedule,
      enteredAt: data.enteredAt.present ? data.enteredAt.value : this.enteredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentPayment(')
          ..write('id: $id, ')
          ..write('debtId: $debtId, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('note: $note, ')
          ..write('beforeSchedule: $beforeSchedule, ')
          ..write('enteredAt: $enteredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, debtId, amount, date, note, beforeSchedule, enteredAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvestmentPayment &&
          other.id == this.id &&
          other.debtId == this.debtId &&
          other.amount == this.amount &&
          other.date == this.date &&
          other.note == this.note &&
          other.beforeSchedule == this.beforeSchedule &&
          other.enteredAt == this.enteredAt);
}

class InvestmentPaymentsCompanion extends UpdateCompanion<InvestmentPayment> {
  final Value<int> id;
  final Value<int> debtId;
  final Value<int> amount;
  final Value<DateTime> date;
  final Value<String> note;
  final Value<bool?> beforeSchedule;
  final Value<DateTime?> enteredAt;
  const InvestmentPaymentsCompanion({
    this.id = const Value.absent(),
    this.debtId = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
    this.note = const Value.absent(),
    this.beforeSchedule = const Value.absent(),
    this.enteredAt = const Value.absent(),
  });
  InvestmentPaymentsCompanion.insert({
    this.id = const Value.absent(),
    required int debtId,
    required int amount,
    required DateTime date,
    this.note = const Value.absent(),
    this.beforeSchedule = const Value.absent(),
    this.enteredAt = const Value.absent(),
  }) : debtId = Value(debtId),
       amount = Value(amount),
       date = Value(date);
  static Insertable<InvestmentPayment> custom({
    Expression<int>? id,
    Expression<int>? debtId,
    Expression<int>? amount,
    Expression<DateTime>? date,
    Expression<String>? note,
    Expression<bool>? beforeSchedule,
    Expression<DateTime>? enteredAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (debtId != null) 'debt_id': debtId,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
      if (note != null) 'note': note,
      if (beforeSchedule != null) 'before_schedule': beforeSchedule,
      if (enteredAt != null) 'entered_at': enteredAt,
    });
  }

  InvestmentPaymentsCompanion copyWith({
    Value<int>? id,
    Value<int>? debtId,
    Value<int>? amount,
    Value<DateTime>? date,
    Value<String>? note,
    Value<bool?>? beforeSchedule,
    Value<DateTime?>? enteredAt,
  }) {
    return InvestmentPaymentsCompanion(
      id: id ?? this.id,
      debtId: debtId ?? this.debtId,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      note: note ?? this.note,
      beforeSchedule: beforeSchedule ?? this.beforeSchedule,
      enteredAt: enteredAt ?? this.enteredAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (debtId.present) {
      map['debt_id'] = Variable<int>(debtId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (beforeSchedule.present) {
      map['before_schedule'] = Variable<bool>(beforeSchedule.value);
    }
    if (enteredAt.present) {
      map['entered_at'] = Variable<DateTime>(enteredAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentPaymentsCompanion(')
          ..write('id: $id, ')
          ..write('debtId: $debtId, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('note: $note, ')
          ..write('beforeSchedule: $beforeSchedule, ')
          ..write('enteredAt: $enteredAt')
          ..write(')'))
        .toString();
  }
}

class $OutingPeopleTable extends OutingPeople
    with TableInfo<$OutingPeopleTable, OutingPerson> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutingPeopleTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _outingIdMeta = const VerificationMeta(
    'outingId',
  );
  @override
  late final GeneratedColumn<int> outingId = GeneratedColumn<int>(
    'outing_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES outings (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isMeMeta = const VerificationMeta('isMe');
  @override
  late final GeneratedColumn<bool> isMe = GeneratedColumn<bool>(
    'is_me',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_me" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, outingId, name, isMe];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outing_people';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutingPerson> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('outing_id')) {
      context.handle(
        _outingIdMeta,
        outingId.isAcceptableOrUnknown(data['outing_id']!, _outingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_outingIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_me')) {
      context.handle(
        _isMeMeta,
        isMe.isAcceptableOrUnknown(data['is_me']!, _isMeMeta),
      );
    } else if (isInserting) {
      context.missing(_isMeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutingPerson map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutingPerson(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      outingId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}outing_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isMe: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_me'],
      )!,
    );
  }

  @override
  $OutingPeopleTable createAlias(String alias) {
    return $OutingPeopleTable(attachedDatabase, alias);
  }
}

class OutingPerson extends DataClass implements Insertable<OutingPerson> {
  final int id;
  final int outingId;
  final String name;
  final bool isMe;
  const OutingPerson({
    required this.id,
    required this.outingId,
    required this.name,
    required this.isMe,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['outing_id'] = Variable<int>(outingId);
    map['name'] = Variable<String>(name);
    map['is_me'] = Variable<bool>(isMe);
    return map;
  }

  OutingPeopleCompanion toCompanion(bool nullToAbsent) {
    return OutingPeopleCompanion(
      id: Value(id),
      outingId: Value(outingId),
      name: Value(name),
      isMe: Value(isMe),
    );
  }

  factory OutingPerson.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutingPerson(
      id: serializer.fromJson<int>(json['id']),
      outingId: serializer.fromJson<int>(json['outingId']),
      name: serializer.fromJson<String>(json['name']),
      isMe: serializer.fromJson<bool>(json['isMe']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'outingId': serializer.toJson<int>(outingId),
      'name': serializer.toJson<String>(name),
      'isMe': serializer.toJson<bool>(isMe),
    };
  }

  OutingPerson copyWith({int? id, int? outingId, String? name, bool? isMe}) =>
      OutingPerson(
        id: id ?? this.id,
        outingId: outingId ?? this.outingId,
        name: name ?? this.name,
        isMe: isMe ?? this.isMe,
      );
  OutingPerson copyWithCompanion(OutingPeopleCompanion data) {
    return OutingPerson(
      id: data.id.present ? data.id.value : this.id,
      outingId: data.outingId.present ? data.outingId.value : this.outingId,
      name: data.name.present ? data.name.value : this.name,
      isMe: data.isMe.present ? data.isMe.value : this.isMe,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutingPerson(')
          ..write('id: $id, ')
          ..write('outingId: $outingId, ')
          ..write('name: $name, ')
          ..write('isMe: $isMe')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, outingId, name, isMe);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutingPerson &&
          other.id == this.id &&
          other.outingId == this.outingId &&
          other.name == this.name &&
          other.isMe == this.isMe);
}

class OutingPeopleCompanion extends UpdateCompanion<OutingPerson> {
  final Value<int> id;
  final Value<int> outingId;
  final Value<String> name;
  final Value<bool> isMe;
  const OutingPeopleCompanion({
    this.id = const Value.absent(),
    this.outingId = const Value.absent(),
    this.name = const Value.absent(),
    this.isMe = const Value.absent(),
  });
  OutingPeopleCompanion.insert({
    this.id = const Value.absent(),
    required int outingId,
    required String name,
    required bool isMe,
  }) : outingId = Value(outingId),
       name = Value(name),
       isMe = Value(isMe);
  static Insertable<OutingPerson> custom({
    Expression<int>? id,
    Expression<int>? outingId,
    Expression<String>? name,
    Expression<bool>? isMe,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (outingId != null) 'outing_id': outingId,
      if (name != null) 'name': name,
      if (isMe != null) 'is_me': isMe,
    });
  }

  OutingPeopleCompanion copyWith({
    Value<int>? id,
    Value<int>? outingId,
    Value<String>? name,
    Value<bool>? isMe,
  }) {
    return OutingPeopleCompanion(
      id: id ?? this.id,
      outingId: outingId ?? this.outingId,
      name: name ?? this.name,
      isMe: isMe ?? this.isMe,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (outingId.present) {
      map['outing_id'] = Variable<int>(outingId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isMe.present) {
      map['is_me'] = Variable<bool>(isMe.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutingPeopleCompanion(')
          ..write('id: $id, ')
          ..write('outingId: $outingId, ')
          ..write('name: $name, ')
          ..write('isMe: $isMe')
          ..write(')'))
        .toString();
  }
}

class $ClaimsTable extends Claims with TableInfo<$ClaimsTable, Claim> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClaimsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _personMeta = const VerificationMeta('person');
  @override
  late final GeneratedColumn<String> person = GeneratedColumn<String>(
    'person',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ClaimDirection, int> direction =
      GeneratedColumn<int>(
        'direction',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<ClaimDirection>($ClaimsTable.$converterdirection);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _outingPersonIdMeta = const VerificationMeta(
    'outingPersonId',
  );
  @override
  late final GeneratedColumn<int> outingPersonId = GeneratedColumn<int>(
    'outing_person_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES outing_people (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    person,
    direction,
    amount,
    date,
    note,
    outingPersonId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'claims';
  @override
  VerificationContext validateIntegrity(
    Insertable<Claim> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('person')) {
      context.handle(
        _personMeta,
        person.isAcceptableOrUnknown(data['person']!, _personMeta),
      );
    } else if (isInserting) {
      context.missing(_personMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('outing_person_id')) {
      context.handle(
        _outingPersonIdMeta,
        outingPersonId.isAcceptableOrUnknown(
          data['outing_person_id']!,
          _outingPersonIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Claim map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Claim(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      person: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}person'],
      )!,
      direction: $ClaimsTable.$converterdirection.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}direction'],
        )!,
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      outingPersonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}outing_person_id'],
      ),
    );
  }

  @override
  $ClaimsTable createAlias(String alias) {
    return $ClaimsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ClaimDirection, int, int> $converterdirection =
      const EnumIndexConverter<ClaimDirection>(ClaimDirection.values);
}

class Claim extends DataClass implements Insertable<Claim> {
  final int id;
  final String person;
  final ClaimDirection direction;
  final int amount;
  final DateTime date;
  final String note;

  /// The friend of an outing this claim is with. It changes only through the
  /// outing, settling excepted.
  final int? outingPersonId;
  const Claim({
    required this.id,
    required this.person,
    required this.direction,
    required this.amount,
    required this.date,
    required this.note,
    this.outingPersonId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['person'] = Variable<String>(person);
    {
      map['direction'] = Variable<int>(
        $ClaimsTable.$converterdirection.toSql(direction),
      );
    }
    map['amount'] = Variable<int>(amount);
    map['date'] = Variable<DateTime>(date);
    map['note'] = Variable<String>(note);
    if (!nullToAbsent || outingPersonId != null) {
      map['outing_person_id'] = Variable<int>(outingPersonId);
    }
    return map;
  }

  ClaimsCompanion toCompanion(bool nullToAbsent) {
    return ClaimsCompanion(
      id: Value(id),
      person: Value(person),
      direction: Value(direction),
      amount: Value(amount),
      date: Value(date),
      note: Value(note),
      outingPersonId: outingPersonId == null && nullToAbsent
          ? const Value.absent()
          : Value(outingPersonId),
    );
  }

  factory Claim.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Claim(
      id: serializer.fromJson<int>(json['id']),
      person: serializer.fromJson<String>(json['person']),
      direction: $ClaimsTable.$converterdirection.fromJson(
        serializer.fromJson<int>(json['direction']),
      ),
      amount: serializer.fromJson<int>(json['amount']),
      date: serializer.fromJson<DateTime>(json['date']),
      note: serializer.fromJson<String>(json['note']),
      outingPersonId: serializer.fromJson<int?>(json['outingPersonId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'person': serializer.toJson<String>(person),
      'direction': serializer.toJson<int>(
        $ClaimsTable.$converterdirection.toJson(direction),
      ),
      'amount': serializer.toJson<int>(amount),
      'date': serializer.toJson<DateTime>(date),
      'note': serializer.toJson<String>(note),
      'outingPersonId': serializer.toJson<int?>(outingPersonId),
    };
  }

  Claim copyWith({
    int? id,
    String? person,
    ClaimDirection? direction,
    int? amount,
    DateTime? date,
    String? note,
    Value<int?> outingPersonId = const Value.absent(),
  }) => Claim(
    id: id ?? this.id,
    person: person ?? this.person,
    direction: direction ?? this.direction,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    note: note ?? this.note,
    outingPersonId: outingPersonId.present
        ? outingPersonId.value
        : this.outingPersonId,
  );
  Claim copyWithCompanion(ClaimsCompanion data) {
    return Claim(
      id: data.id.present ? data.id.value : this.id,
      person: data.person.present ? data.person.value : this.person,
      direction: data.direction.present ? data.direction.value : this.direction,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
      note: data.note.present ? data.note.value : this.note,
      outingPersonId: data.outingPersonId.present
          ? data.outingPersonId.value
          : this.outingPersonId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Claim(')
          ..write('id: $id, ')
          ..write('person: $person, ')
          ..write('direction: $direction, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('note: $note, ')
          ..write('outingPersonId: $outingPersonId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, person, direction, amount, date, note, outingPersonId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Claim &&
          other.id == this.id &&
          other.person == this.person &&
          other.direction == this.direction &&
          other.amount == this.amount &&
          other.date == this.date &&
          other.note == this.note &&
          other.outingPersonId == this.outingPersonId);
}

class ClaimsCompanion extends UpdateCompanion<Claim> {
  final Value<int> id;
  final Value<String> person;
  final Value<ClaimDirection> direction;
  final Value<int> amount;
  final Value<DateTime> date;
  final Value<String> note;
  final Value<int?> outingPersonId;
  const ClaimsCompanion({
    this.id = const Value.absent(),
    this.person = const Value.absent(),
    this.direction = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
    this.note = const Value.absent(),
    this.outingPersonId = const Value.absent(),
  });
  ClaimsCompanion.insert({
    this.id = const Value.absent(),
    required String person,
    required ClaimDirection direction,
    required int amount,
    required DateTime date,
    this.note = const Value.absent(),
    this.outingPersonId = const Value.absent(),
  }) : person = Value(person),
       direction = Value(direction),
       amount = Value(amount),
       date = Value(date);
  static Insertable<Claim> custom({
    Expression<int>? id,
    Expression<String>? person,
    Expression<int>? direction,
    Expression<int>? amount,
    Expression<DateTime>? date,
    Expression<String>? note,
    Expression<int>? outingPersonId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (person != null) 'person': person,
      if (direction != null) 'direction': direction,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
      if (note != null) 'note': note,
      if (outingPersonId != null) 'outing_person_id': outingPersonId,
    });
  }

  ClaimsCompanion copyWith({
    Value<int>? id,
    Value<String>? person,
    Value<ClaimDirection>? direction,
    Value<int>? amount,
    Value<DateTime>? date,
    Value<String>? note,
    Value<int?>? outingPersonId,
  }) {
    return ClaimsCompanion(
      id: id ?? this.id,
      person: person ?? this.person,
      direction: direction ?? this.direction,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      note: note ?? this.note,
      outingPersonId: outingPersonId ?? this.outingPersonId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (person.present) {
      map['person'] = Variable<String>(person.value);
    }
    if (direction.present) {
      map['direction'] = Variable<int>(
        $ClaimsTable.$converterdirection.toSql(direction.value),
      );
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (outingPersonId.present) {
      map['outing_person_id'] = Variable<int>(outingPersonId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClaimsCompanion(')
          ..write('id: $id, ')
          ..write('person: $person, ')
          ..write('direction: $direction, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('note: $note, ')
          ..write('outingPersonId: $outingPersonId')
          ..write(')'))
        .toString();
  }
}

class $ClaimPaymentsTable extends ClaimPayments
    with TableInfo<$ClaimPaymentsTable, ClaimPayment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ClaimPaymentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _claimIdMeta = const VerificationMeta(
    'claimId',
  );
  @override
  late final GeneratedColumn<int> claimId = GeneratedColumn<int>(
    'claim_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES claims (id)',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, claimId, amount, date];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'claim_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<ClaimPayment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('claim_id')) {
      context.handle(
        _claimIdMeta,
        claimId.isAcceptableOrUnknown(data['claim_id']!, _claimIdMeta),
      );
    } else if (isInserting) {
      context.missing(_claimIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ClaimPayment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ClaimPayment(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      claimId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}claim_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
    );
  }

  @override
  $ClaimPaymentsTable createAlias(String alias) {
    return $ClaimPaymentsTable(attachedDatabase, alias);
  }
}

class ClaimPayment extends DataClass implements Insertable<ClaimPayment> {
  final int id;
  final int claimId;
  final int amount;
  final DateTime date;
  const ClaimPayment({
    required this.id,
    required this.claimId,
    required this.amount,
    required this.date,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['claim_id'] = Variable<int>(claimId);
    map['amount'] = Variable<int>(amount);
    map['date'] = Variable<DateTime>(date);
    return map;
  }

  ClaimPaymentsCompanion toCompanion(bool nullToAbsent) {
    return ClaimPaymentsCompanion(
      id: Value(id),
      claimId: Value(claimId),
      amount: Value(amount),
      date: Value(date),
    );
  }

  factory ClaimPayment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ClaimPayment(
      id: serializer.fromJson<int>(json['id']),
      claimId: serializer.fromJson<int>(json['claimId']),
      amount: serializer.fromJson<int>(json['amount']),
      date: serializer.fromJson<DateTime>(json['date']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'claimId': serializer.toJson<int>(claimId),
      'amount': serializer.toJson<int>(amount),
      'date': serializer.toJson<DateTime>(date),
    };
  }

  ClaimPayment copyWith({int? id, int? claimId, int? amount, DateTime? date}) =>
      ClaimPayment(
        id: id ?? this.id,
        claimId: claimId ?? this.claimId,
        amount: amount ?? this.amount,
        date: date ?? this.date,
      );
  ClaimPayment copyWithCompanion(ClaimPaymentsCompanion data) {
    return ClaimPayment(
      id: data.id.present ? data.id.value : this.id,
      claimId: data.claimId.present ? data.claimId.value : this.claimId,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ClaimPayment(')
          ..write('id: $id, ')
          ..write('claimId: $claimId, ')
          ..write('amount: $amount, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, claimId, amount, date);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ClaimPayment &&
          other.id == this.id &&
          other.claimId == this.claimId &&
          other.amount == this.amount &&
          other.date == this.date);
}

class ClaimPaymentsCompanion extends UpdateCompanion<ClaimPayment> {
  final Value<int> id;
  final Value<int> claimId;
  final Value<int> amount;
  final Value<DateTime> date;
  const ClaimPaymentsCompanion({
    this.id = const Value.absent(),
    this.claimId = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
  });
  ClaimPaymentsCompanion.insert({
    this.id = const Value.absent(),
    required int claimId,
    required int amount,
    required DateTime date,
  }) : claimId = Value(claimId),
       amount = Value(amount),
       date = Value(date);
  static Insertable<ClaimPayment> custom({
    Expression<int>? id,
    Expression<int>? claimId,
    Expression<int>? amount,
    Expression<DateTime>? date,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (claimId != null) 'claim_id': claimId,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
    });
  }

  ClaimPaymentsCompanion copyWith({
    Value<int>? id,
    Value<int>? claimId,
    Value<int>? amount,
    Value<DateTime>? date,
  }) {
    return ClaimPaymentsCompanion(
      id: id ?? this.id,
      claimId: claimId ?? this.claimId,
      amount: amount ?? this.amount,
      date: date ?? this.date,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (claimId.present) {
      map['claim_id'] = Variable<int>(claimId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ClaimPaymentsCompanion(')
          ..write('id: $id, ')
          ..write('claimId: $claimId, ')
          ..write('amount: $amount, ')
          ..write('date: $date')
          ..write(')'))
        .toString();
  }
}

class $OutingCostsTable extends OutingCosts
    with TableInfo<$OutingCostsTable, OutingCost> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutingCostsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _outingIdMeta = const VerificationMeta(
    'outingId',
  );
  @override
  late final GeneratedColumn<int> outingId = GeneratedColumn<int>(
    'outing_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES outings (id)',
    ),
  );
  static const VerificationMeta _payerIdMeta = const VerificationMeta(
    'payerId',
  );
  @override
  late final GeneratedColumn<int> payerId = GeneratedColumn<int>(
    'payer_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES outing_people (id)',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [id, outingId, payerId, amount, note];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outing_costs';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutingCost> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('outing_id')) {
      context.handle(
        _outingIdMeta,
        outingId.isAcceptableOrUnknown(data['outing_id']!, _outingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_outingIdMeta);
    }
    if (data.containsKey('payer_id')) {
      context.handle(
        _payerIdMeta,
        payerId.isAcceptableOrUnknown(data['payer_id']!, _payerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_payerIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutingCost map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutingCost(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      outingId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}outing_id'],
      )!,
      payerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}payer_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
    );
  }

  @override
  $OutingCostsTable createAlias(String alias) {
    return $OutingCostsTable(attachedDatabase, alias);
  }
}

class OutingCost extends DataClass implements Insertable<OutingCost> {
  final int id;
  final int outingId;
  final int payerId;
  final int amount;
  final String note;
  const OutingCost({
    required this.id,
    required this.outingId,
    required this.payerId,
    required this.amount,
    required this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['outing_id'] = Variable<int>(outingId);
    map['payer_id'] = Variable<int>(payerId);
    map['amount'] = Variable<int>(amount);
    map['note'] = Variable<String>(note);
    return map;
  }

  OutingCostsCompanion toCompanion(bool nullToAbsent) {
    return OutingCostsCompanion(
      id: Value(id),
      outingId: Value(outingId),
      payerId: Value(payerId),
      amount: Value(amount),
      note: Value(note),
    );
  }

  factory OutingCost.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutingCost(
      id: serializer.fromJson<int>(json['id']),
      outingId: serializer.fromJson<int>(json['outingId']),
      payerId: serializer.fromJson<int>(json['payerId']),
      amount: serializer.fromJson<int>(json['amount']),
      note: serializer.fromJson<String>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'outingId': serializer.toJson<int>(outingId),
      'payerId': serializer.toJson<int>(payerId),
      'amount': serializer.toJson<int>(amount),
      'note': serializer.toJson<String>(note),
    };
  }

  OutingCost copyWith({
    int? id,
    int? outingId,
    int? payerId,
    int? amount,
    String? note,
  }) => OutingCost(
    id: id ?? this.id,
    outingId: outingId ?? this.outingId,
    payerId: payerId ?? this.payerId,
    amount: amount ?? this.amount,
    note: note ?? this.note,
  );
  OutingCost copyWithCompanion(OutingCostsCompanion data) {
    return OutingCost(
      id: data.id.present ? data.id.value : this.id,
      outingId: data.outingId.present ? data.outingId.value : this.outingId,
      payerId: data.payerId.present ? data.payerId.value : this.payerId,
      amount: data.amount.present ? data.amount.value : this.amount,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutingCost(')
          ..write('id: $id, ')
          ..write('outingId: $outingId, ')
          ..write('payerId: $payerId, ')
          ..write('amount: $amount, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, outingId, payerId, amount, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutingCost &&
          other.id == this.id &&
          other.outingId == this.outingId &&
          other.payerId == this.payerId &&
          other.amount == this.amount &&
          other.note == this.note);
}

class OutingCostsCompanion extends UpdateCompanion<OutingCost> {
  final Value<int> id;
  final Value<int> outingId;
  final Value<int> payerId;
  final Value<int> amount;
  final Value<String> note;
  const OutingCostsCompanion({
    this.id = const Value.absent(),
    this.outingId = const Value.absent(),
    this.payerId = const Value.absent(),
    this.amount = const Value.absent(),
    this.note = const Value.absent(),
  });
  OutingCostsCompanion.insert({
    this.id = const Value.absent(),
    required int outingId,
    required int payerId,
    required int amount,
    this.note = const Value.absent(),
  }) : outingId = Value(outingId),
       payerId = Value(payerId),
       amount = Value(amount);
  static Insertable<OutingCost> custom({
    Expression<int>? id,
    Expression<int>? outingId,
    Expression<int>? payerId,
    Expression<int>? amount,
    Expression<String>? note,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (outingId != null) 'outing_id': outingId,
      if (payerId != null) 'payer_id': payerId,
      if (amount != null) 'amount': amount,
      if (note != null) 'note': note,
    });
  }

  OutingCostsCompanion copyWith({
    Value<int>? id,
    Value<int>? outingId,
    Value<int>? payerId,
    Value<int>? amount,
    Value<String>? note,
  }) {
    return OutingCostsCompanion(
      id: id ?? this.id,
      outingId: outingId ?? this.outingId,
      payerId: payerId ?? this.payerId,
      amount: amount ?? this.amount,
      note: note ?? this.note,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (outingId.present) {
      map['outing_id'] = Variable<int>(outingId.value);
    }
    if (payerId.present) {
      map['payer_id'] = Variable<int>(payerId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutingCostsCompanion(')
          ..write('id: $id, ')
          ..write('outingId: $outingId, ')
          ..write('payerId: $payerId, ')
          ..write('amount: $amount, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }
}

class $OutingSharesTable extends OutingShares
    with TableInfo<$OutingSharesTable, OutingShare> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutingSharesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _costIdMeta = const VerificationMeta('costId');
  @override
  late final GeneratedColumn<int> costId = GeneratedColumn<int>(
    'cost_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES outing_costs (id)',
    ),
  );
  static const VerificationMeta _personIdMeta = const VerificationMeta(
    'personId',
  );
  @override
  late final GeneratedColumn<int> personId = GeneratedColumn<int>(
    'person_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES outing_people (id)',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, costId, personId, amount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outing_shares';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutingShare> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('cost_id')) {
      context.handle(
        _costIdMeta,
        costId.isAcceptableOrUnknown(data['cost_id']!, _costIdMeta),
      );
    } else if (isInserting) {
      context.missing(_costIdMeta);
    }
    if (data.containsKey('person_id')) {
      context.handle(
        _personIdMeta,
        personId.isAcceptableOrUnknown(data['person_id']!, _personIdMeta),
      );
    } else if (isInserting) {
      context.missing(_personIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutingShare map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutingShare(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      costId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_id'],
      )!,
      personId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}person_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      ),
    );
  }

  @override
  $OutingSharesTable createAlias(String alias) {
    return $OutingSharesTable(attachedDatabase, alias);
  }
}

class OutingShare extends DataClass implements Insertable<OutingShare> {
  final int id;
  final int costId;
  final int personId;
  final int? amount;
  const OutingShare({
    required this.id,
    required this.costId,
    required this.personId,
    this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['cost_id'] = Variable<int>(costId);
    map['person_id'] = Variable<int>(personId);
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<int>(amount);
    }
    return map;
  }

  OutingSharesCompanion toCompanion(bool nullToAbsent) {
    return OutingSharesCompanion(
      id: Value(id),
      costId: Value(costId),
      personId: Value(personId),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
    );
  }

  factory OutingShare.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutingShare(
      id: serializer.fromJson<int>(json['id']),
      costId: serializer.fromJson<int>(json['costId']),
      personId: serializer.fromJson<int>(json['personId']),
      amount: serializer.fromJson<int?>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'costId': serializer.toJson<int>(costId),
      'personId': serializer.toJson<int>(personId),
      'amount': serializer.toJson<int?>(amount),
    };
  }

  OutingShare copyWith({
    int? id,
    int? costId,
    int? personId,
    Value<int?> amount = const Value.absent(),
  }) => OutingShare(
    id: id ?? this.id,
    costId: costId ?? this.costId,
    personId: personId ?? this.personId,
    amount: amount.present ? amount.value : this.amount,
  );
  OutingShare copyWithCompanion(OutingSharesCompanion data) {
    return OutingShare(
      id: data.id.present ? data.id.value : this.id,
      costId: data.costId.present ? data.costId.value : this.costId,
      personId: data.personId.present ? data.personId.value : this.personId,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutingShare(')
          ..write('id: $id, ')
          ..write('costId: $costId, ')
          ..write('personId: $personId, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, costId, personId, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutingShare &&
          other.id == this.id &&
          other.costId == this.costId &&
          other.personId == this.personId &&
          other.amount == this.amount);
}

class OutingSharesCompanion extends UpdateCompanion<OutingShare> {
  final Value<int> id;
  final Value<int> costId;
  final Value<int> personId;
  final Value<int?> amount;
  const OutingSharesCompanion({
    this.id = const Value.absent(),
    this.costId = const Value.absent(),
    this.personId = const Value.absent(),
    this.amount = const Value.absent(),
  });
  OutingSharesCompanion.insert({
    this.id = const Value.absent(),
    required int costId,
    required int personId,
    this.amount = const Value.absent(),
  }) : costId = Value(costId),
       personId = Value(personId);
  static Insertable<OutingShare> custom({
    Expression<int>? id,
    Expression<int>? costId,
    Expression<int>? personId,
    Expression<int>? amount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (costId != null) 'cost_id': costId,
      if (personId != null) 'person_id': personId,
      if (amount != null) 'amount': amount,
    });
  }

  OutingSharesCompanion copyWith({
    Value<int>? id,
    Value<int>? costId,
    Value<int>? personId,
    Value<int?>? amount,
  }) {
    return OutingSharesCompanion(
      id: id ?? this.id,
      costId: costId ?? this.costId,
      personId: personId ?? this.personId,
      amount: amount ?? this.amount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (costId.present) {
      map['cost_id'] = Variable<int>(costId.value);
    }
    if (personId.present) {
      map['person_id'] = Variable<int>(personId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutingSharesCompanion(')
          ..write('id: $id, ')
          ..write('costId: $costId, ')
          ..write('personId: $personId, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $CategoriesTable categories = $CategoriesTable(this);
  late final $OutingsTable outings = $OutingsTable(this);
  late final $GiftsTable gifts = $GiftsTable(this);
  late final $InvestmentsTable investments = $InvestmentsTable(this);
  late final $CreditServicesTable creditServices = $CreditServicesTable(this);
  late final $DebtsTable debts = $DebtsTable(this);
  late final $GoalsTable goals = $GoalsTable(this);
  late final $RecurringTransactionsTable recurringTransactions =
      $RecurringTransactionsTable(this);
  late final $RecurringDuesTable recurringDues = $RecurringDuesTable(this);
  late final $TransactionEntriesTable transactionEntries =
      $TransactionEntriesTable(this);
  late final $BudgetsTable budgets = $BudgetsTable(this);
  late final $ItemPricesTable itemPrices = $ItemPricesTable(this);
  late final $SavingPlansTable savingPlans = $SavingPlansTable(this);
  late final $InvestmentSalesTable investmentSales = $InvestmentSalesTable(
    this,
  );
  late final $InvestmentTopUpsTable investmentTopUps = $InvestmentTopUpsTable(
    this,
  );
  late final $NoticesTable notices = $NoticesTable(this);
  late final $InvestmentPaymentsTable investmentPayments =
      $InvestmentPaymentsTable(this);
  late final $OutingPeopleTable outingPeople = $OutingPeopleTable(this);
  late final $ClaimsTable claims = $ClaimsTable(this);
  late final $ClaimPaymentsTable claimPayments = $ClaimPaymentsTable(this);
  late final $OutingCostsTable outingCosts = $OutingCostsTable(this);
  late final $OutingSharesTable outingShares = $OutingSharesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    accounts,
    categories,
    outings,
    gifts,
    investments,
    creditServices,
    debts,
    goals,
    recurringTransactions,
    recurringDues,
    transactionEntries,
    budgets,
    itemPrices,
    savingPlans,
    investmentSales,
    investmentTopUps,
    notices,
    investmentPayments,
    outingPeople,
    claims,
    claimPayments,
    outingCosts,
    outingShares,
  ];
}

typedef $$AccountsTableCreateCompanionBuilder = AccountsCompanion Function({
  Value<int> id,
  required String name,
  required AccountType type,
  Value<int> openingBalance,
});
typedef $$AccountsTableUpdateCompanionBuilder = AccountsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<AccountType> type,
  Value<int> openingBalance,
});

final class $$AccountsTableReferences
    extends BaseReferences<_$AppDatabase, $AccountsTable, Account> {
  $$AccountsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $RecurringTransactionsTable,
    List<RecurringTransaction>
  >
  _recurringTransactionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.recurringTransactions,
        aliasName: 'accounts__id__recurring_transactions__account_id',
      );

  $$RecurringTransactionsTableProcessedTableManager
  get recurringTransactionsRefs {
    final manager = $$RecurringTransactionsTableTableManager(
      $_db,
      $_db.recurringTransactions,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _recurringTransactionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AccountsTableFilterComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<AccountType, AccountType, int> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get openingBalance => $composableBuilder(
    column: $table.openingBalance,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> recurringTransactionsRefs(
    Expression<bool> Function($$RecurringTransactionsTableFilterComposer f) f,
  ) {
    final $$RecurringTransactionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.recurringTransactions,
          getReferencedColumn: (t) => t.accountId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecurringTransactionsTableFilterComposer(
                $db: $db,
                $table: $db.recurringTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$AccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableOrderingComposer({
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

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openingBalance => $composableBuilder(
    column: $table.openingBalance,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<AccountType, int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get openingBalance => $composableBuilder(
    column: $table.openingBalance,
    builder: (column) => column,
  );

  Expression<T> recurringTransactionsRefs<T extends Object>(
    Expression<T> Function($$RecurringTransactionsTableAnnotationComposer a) f,
  ) {
    final $$RecurringTransactionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.recurringTransactions,
          getReferencedColumn: (t) => t.accountId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecurringTransactionsTableAnnotationComposer(
                $db: $db,
                $table: $db.recurringTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountsTable,
          Account,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (Account, $$AccountsTableReferences),
          Account,
          PrefetchHooks Function({bool recurringTransactionsRefs})
        > {
  $$AccountsTableTableManager(_$AppDatabase db, $AccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<AccountType> type = const Value.absent(),
                Value<int> openingBalance = const Value.absent(),
              }) => AccountsCompanion(
                id: id,
                name: name,
                type: type,
                openingBalance: openingBalance,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required AccountType type,
                Value<int> openingBalance = const Value.absent(),
              }) => AccountsCompanion.insert(
                id: id,
                name: name,
                type: type,
                openingBalance: openingBalance,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountsTable, Account>(table),
                  $$AccountsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recurringTransactionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (recurringTransactionsRefs) db.recurringTransactions,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (recurringTransactionsRefs)
                    await $_getPrefetchedData<
                      Account,
                      $AccountsTable,
                      RecurringTransaction
                    >(
                      currentTable: table,
                      referencedTable: $$AccountsTableReferences
                          ._recurringTransactionsRefsTable(db),
                      managerFromTypedResult: (p0) => $$AccountsTableReferences(
                        db,
                        table,
                        p0,
                      ).recurringTransactionsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.accountId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountsTable,
      Account,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (Account, $$AccountsTableReferences),
      Account,
      PrefetchHooks Function({bool recurringTransactionsRefs})
    >;
typedef $$CategoriesTableCreateCompanionBuilder = CategoriesCompanion Function({
  Value<int> id,
  required String name,
  required String icon,
  required CategoryKind kind,
  Value<bool> isDefault,
});
typedef $$CategoriesTableUpdateCompanionBuilder = CategoriesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> icon,
  Value<CategoryKind> kind,
  Value<bool> isDefault,
});

final class $$CategoriesTableReferences
    extends BaseReferences<_$AppDatabase, $CategoriesTable, Category> {
  $$CategoriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$OutingsTable, List<Outing>> _outingsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.outings,
    aliasName: 'categories__id__outings__category_id',
  );

  $$OutingsTableProcessedTableManager get outingsRefs {
    final manager = $$OutingsTableTableManager(
      $_db,
      $_db.outings,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_outingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $RecurringTransactionsTable,
    List<RecurringTransaction>
  >
  _recurringTransactionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.recurringTransactions,
        aliasName: 'categories__id__recurring_transactions__category_id',
      );

  $$RecurringTransactionsTableProcessedTableManager
  get recurringTransactionsRefs {
    final manager = $$RecurringTransactionsTableTableManager(
      $_db,
      $_db.recurringTransactions,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _recurringTransactionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TransactionEntriesTable, List<TransactionEntry>>
  _transactionEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.transactionEntries,
        aliasName: 'categories__id__transaction_entries__category_id',
      );

  $$TransactionEntriesTableProcessedTableManager get transactionEntriesRefs {
    final manager = $$TransactionEntriesTableTableManager(
      $_db,
      $_db.transactionEntries,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _transactionEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BudgetsTable, List<Budget>> _budgetsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.budgets,
    aliasName: 'categories__id__budgets__category_id',
  );

  $$BudgetsTableProcessedTableManager get budgetsRefs {
    final manager = $$BudgetsTableTableManager(
      $_db,
      $_db.budgets,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_budgetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableFilterComposer({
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

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CategoryKind, CategoryKind, int> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> outingsRefs(
    Expression<bool> Function($$OutingsTableFilterComposer f) f,
  ) {
    final $$OutingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outings,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingsTableFilterComposer(
            $db: $db,
            $table: $db.outings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recurringTransactionsRefs(
    Expression<bool> Function($$RecurringTransactionsTableFilterComposer f) f,
  ) {
    final $$RecurringTransactionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.recurringTransactions,
          getReferencedColumn: (t) => t.categoryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecurringTransactionsTableFilterComposer(
                $db: $db,
                $table: $db.recurringTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> transactionEntriesRefs(
    Expression<bool> Function($$TransactionEntriesTableFilterComposer f) f,
  ) {
    final $$TransactionEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactionEntries,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionEntriesTableFilterComposer(
            $db: $db,
            $table: $db.transactionEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> budgetsRefs(
    Expression<bool> Function($$BudgetsTableFilterComposer f) f,
  ) {
    final $$BudgetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.budgets,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetsTableFilterComposer(
            $db: $db,
            $table: $db.budgets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableOrderingComposer({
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

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDefault => $composableBuilder(
    column: $table.isDefault,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoriesTable> {
  $$CategoriesTableAnnotationComposer({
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

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CategoryKind, int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<bool> get isDefault =>
      $composableBuilder(column: $table.isDefault, builder: (column) => column);

  Expression<T> outingsRefs<T extends Object>(
    Expression<T> Function($$OutingsTableAnnotationComposer a) f,
  ) {
    final $$OutingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outings,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingsTableAnnotationComposer(
            $db: $db,
            $table: $db.outings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recurringTransactionsRefs<T extends Object>(
    Expression<T> Function($$RecurringTransactionsTableAnnotationComposer a) f,
  ) {
    final $$RecurringTransactionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.recurringTransactions,
          getReferencedColumn: (t) => t.categoryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecurringTransactionsTableAnnotationComposer(
                $db: $db,
                $table: $db.recurringTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> transactionEntriesRefs<T extends Object>(
    Expression<T> Function($$TransactionEntriesTableAnnotationComposer a) f,
  ) {
    final $$TransactionEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.transactionEntries,
          getReferencedColumn: (t) => t.categoryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TransactionEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.transactionEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> budgetsRefs<T extends Object>(
    Expression<T> Function($$BudgetsTableAnnotationComposer a) f,
  ) {
    final $$BudgetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.budgets,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetsTableAnnotationComposer(
            $db: $db,
            $table: $db.budgets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoriesTable,
          Category,
          $$CategoriesTableFilterComposer,
          $$CategoriesTableOrderingComposer,
          $$CategoriesTableAnnotationComposer,
          $$CategoriesTableCreateCompanionBuilder,
          $$CategoriesTableUpdateCompanionBuilder,
          (Category, $$CategoriesTableReferences),
          Category,
          PrefetchHooks Function({
            bool outingsRefs,
            bool recurringTransactionsRefs,
            bool transactionEntriesRefs,
            bool budgetsRefs,
          })
        > {
  $$CategoriesTableTableManager(_$AppDatabase db, $CategoriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<CategoryKind> kind = const Value.absent(),
                Value<bool> isDefault = const Value.absent(),
              }) => CategoriesCompanion(
                id: id,
                name: name,
                icon: icon,
                kind: kind,
                isDefault: isDefault,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required String icon,
                required CategoryKind kind,
                Value<bool> isDefault = const Value.absent(),
              }) => CategoriesCompanion.insert(
                id: id,
                name: name,
                icon: icon,
                kind: kind,
                isDefault: isDefault,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoriesTable, Category>(table),
                  $$CategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                outingsRefs = false,
                recurringTransactionsRefs = false,
                transactionEntriesRefs = false,
                budgetsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (outingsRefs) db.outings,
                    if (recurringTransactionsRefs) db.recurringTransactions,
                    if (transactionEntriesRefs) db.transactionEntries,
                    if (budgetsRefs) db.budgets,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (outingsRefs)
                        await $_getPrefetchedData<
                          Category,
                          $CategoriesTable,
                          Outing
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._outingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).outingsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.categoryId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (recurringTransactionsRefs)
                        await $_getPrefetchedData<
                          Category,
                          $CategoriesTable,
                          RecurringTransaction
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._recurringTransactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).recurringTransactionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.categoryId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (transactionEntriesRefs)
                        await $_getPrefetchedData<
                          Category,
                          $CategoriesTable,
                          TransactionEntry
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._transactionEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).transactionEntriesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.categoryId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (budgetsRefs)
                        await $_getPrefetchedData<
                          Category,
                          $CategoriesTable,
                          Budget
                        >(
                          currentTable: table,
                          referencedTable: $$CategoriesTableReferences
                              ._budgetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).budgetsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.categoryId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoriesTable,
      Category,
      $$CategoriesTableFilterComposer,
      $$CategoriesTableOrderingComposer,
      $$CategoriesTableAnnotationComposer,
      $$CategoriesTableCreateCompanionBuilder,
      $$CategoriesTableUpdateCompanionBuilder,
      (Category, $$CategoriesTableReferences),
      Category,
      PrefetchHooks Function({
        bool outingsRefs,
        bool recurringTransactionsRefs,
        bool transactionEntriesRefs,
        bool budgetsRefs,
      })
    >;
typedef $$OutingsTableCreateCompanionBuilder = OutingsCompanion Function({
  Value<int> id,
  required String title,
  required DateTime date,
  required int categoryId,
});
typedef $$OutingsTableUpdateCompanionBuilder = OutingsCompanion Function({
  Value<int> id,
  Value<String> title,
  Value<DateTime> date,
  Value<int> categoryId,
});

final class $$OutingsTableReferences
    extends BaseReferences<_$AppDatabase, $OutingsTable, Outing> {
  $$OutingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias('outings__category_id__categories__id');

  $$CategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<int>('category_id')!;

    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$TransactionEntriesTable, List<TransactionEntry>>
  _transactionEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.transactionEntries,
        aliasName: 'outings__id__transaction_entries__outing_id',
      );

  $$TransactionEntriesTableProcessedTableManager get transactionEntriesRefs {
    final manager = $$TransactionEntriesTableTableManager(
      $_db,
      $_db.transactionEntries,
    ).filter((f) => f.outingId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _transactionEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$OutingPeopleTable, List<OutingPerson>>
  _outingPeopleRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.outingPeople,
    aliasName: 'outings__id__outing_people__outing_id',
  );

  $$OutingPeopleTableProcessedTableManager get outingPeopleRefs {
    final manager = $$OutingPeopleTableTableManager(
      $_db,
      $_db.outingPeople,
    ).filter((f) => f.outingId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_outingPeopleRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$OutingCostsTable, List<OutingCost>>
  _outingCostsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.outingCosts,
    aliasName: 'outings__id__outing_costs__outing_id',
  );

  $$OutingCostsTableProcessedTableManager get outingCostsRefs {
    final manager = $$OutingCostsTableTableManager(
      $_db,
      $_db.outingCosts,
    ).filter((f) => f.outingId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_outingCostsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OutingsTableFilterComposer
    extends Composer<_$AppDatabase, $OutingsTable> {
  $$OutingsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> transactionEntriesRefs(
    Expression<bool> Function($$TransactionEntriesTableFilterComposer f) f,
  ) {
    final $$TransactionEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactionEntries,
      getReferencedColumn: (t) => t.outingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionEntriesTableFilterComposer(
            $db: $db,
            $table: $db.transactionEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> outingPeopleRefs(
    Expression<bool> Function($$OutingPeopleTableFilterComposer f) f,
  ) {
    final $$OutingPeopleTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outingPeople,
      getReferencedColumn: (t) => t.outingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingPeopleTableFilterComposer(
            $db: $db,
            $table: $db.outingPeople,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> outingCostsRefs(
    Expression<bool> Function($$OutingCostsTableFilterComposer f) f,
  ) {
    final $$OutingCostsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outingCosts,
      getReferencedColumn: (t) => t.outingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingCostsTableFilterComposer(
            $db: $db,
            $table: $db.outingCosts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OutingsTableOrderingComposer
    extends Composer<_$AppDatabase, $OutingsTable> {
  $$OutingsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutingsTable> {
  $$OutingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> transactionEntriesRefs<T extends Object>(
    Expression<T> Function($$TransactionEntriesTableAnnotationComposer a) f,
  ) {
    final $$TransactionEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.transactionEntries,
          getReferencedColumn: (t) => t.outingId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TransactionEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.transactionEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> outingPeopleRefs<T extends Object>(
    Expression<T> Function($$OutingPeopleTableAnnotationComposer a) f,
  ) {
    final $$OutingPeopleTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outingPeople,
      getReferencedColumn: (t) => t.outingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingPeopleTableAnnotationComposer(
            $db: $db,
            $table: $db.outingPeople,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> outingCostsRefs<T extends Object>(
    Expression<T> Function($$OutingCostsTableAnnotationComposer a) f,
  ) {
    final $$OutingCostsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outingCosts,
      getReferencedColumn: (t) => t.outingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingCostsTableAnnotationComposer(
            $db: $db,
            $table: $db.outingCosts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OutingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutingsTable,
          Outing,
          $$OutingsTableFilterComposer,
          $$OutingsTableOrderingComposer,
          $$OutingsTableAnnotationComposer,
          $$OutingsTableCreateCompanionBuilder,
          $$OutingsTableUpdateCompanionBuilder,
          (Outing, $$OutingsTableReferences),
          Outing,
          PrefetchHooks Function({
            bool categoryId,
            bool transactionEntriesRefs,
            bool outingPeopleRefs,
            bool outingCostsRefs,
          })
        > {
  $$OutingsTableTableManager(_$AppDatabase db, $OutingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
              }) => OutingsCompanion(
                id: id,
                title: title,
                date: date,
                categoryId: categoryId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required DateTime date,
                required int categoryId,
              }) => OutingsCompanion.insert(
                id: id,
                title: title,
                date: date,
                categoryId: categoryId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutingsTable, Outing>(table),
                  $$OutingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoryId = false,
                transactionEntriesRefs = false,
                outingPeopleRefs = false,
                outingCostsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (transactionEntriesRefs) db.transactionEntries,
                    if (outingPeopleRefs) db.outingPeople,
                    if (outingCostsRefs) db.outingCosts,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (categoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoryId,
                            referencedTable: $$OutingsTableReferences
                                ._categoryIdTable(db),
                            referencedColumn: $$OutingsTableReferences
                                ._categoryIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (transactionEntriesRefs)
                        await $_getPrefetchedData<
                          Outing,
                          $OutingsTable,
                          TransactionEntry
                        >(
                          currentTable: table,
                          referencedTable: $$OutingsTableReferences
                              ._transactionEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OutingsTableReferences(
                                db,
                                table,
                                p0,
                              ).transactionEntriesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.outingId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (outingPeopleRefs)
                        await $_getPrefetchedData<
                          Outing,
                          $OutingsTable,
                          OutingPerson
                        >(
                          currentTable: table,
                          referencedTable: $$OutingsTableReferences
                              ._outingPeopleRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OutingsTableReferences(
                                db,
                                table,
                                p0,
                              ).outingPeopleRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.outingId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (outingCostsRefs)
                        await $_getPrefetchedData<
                          Outing,
                          $OutingsTable,
                          OutingCost
                        >(
                          currentTable: table,
                          referencedTable: $$OutingsTableReferences
                              ._outingCostsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OutingsTableReferences(
                                db,
                                table,
                                p0,
                              ).outingCostsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.outingId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$OutingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutingsTable,
      Outing,
      $$OutingsTableFilterComposer,
      $$OutingsTableOrderingComposer,
      $$OutingsTableAnnotationComposer,
      $$OutingsTableCreateCompanionBuilder,
      $$OutingsTableUpdateCompanionBuilder,
      (Outing, $$OutingsTableReferences),
      Outing,
      PrefetchHooks Function({
        bool categoryId,
        bool transactionEntriesRefs,
        bool outingPeopleRefs,
        bool outingCostsRefs,
      })
    >;
typedef $$GiftsTableCreateCompanionBuilder = GiftsCompanion Function({
  Value<int> id,
  required String person,
  required String title,
  required GiftSource source,
  Value<DateTime?> date,
  Value<int?> amount,
  Value<InvestmentKind?> kind,
  Value<CoinType?> coinType,
  Value<int?> coinSoot,
  Value<String> name,
  Value<double?> quantity,
  Value<String> occasion,
  Value<bool> toInvestments,
});
typedef $$GiftsTableUpdateCompanionBuilder = GiftsCompanion Function({
  Value<int> id,
  Value<String> person,
  Value<String> title,
  Value<GiftSource> source,
  Value<DateTime?> date,
  Value<int?> amount,
  Value<InvestmentKind?> kind,
  Value<CoinType?> coinType,
  Value<int?> coinSoot,
  Value<String> name,
  Value<double?> quantity,
  Value<String> occasion,
  Value<bool> toInvestments,
});

final class $$GiftsTableReferences
    extends BaseReferences<_$AppDatabase, $GiftsTable, Gift> {
  $$GiftsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TransactionEntriesTable, List<TransactionEntry>>
  _transactionEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.transactionEntries,
        aliasName: 'gifts__id__transaction_entries__gift_id',
      );

  $$TransactionEntriesTableProcessedTableManager get transactionEntriesRefs {
    final manager = $$TransactionEntriesTableTableManager(
      $_db,
      $_db.transactionEntries,
    ).filter((f) => f.giftId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _transactionEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GiftsTableFilterComposer extends Composer<_$AppDatabase, $GiftsTable> {
  $$GiftsTableFilterComposer({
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

  ColumnFilters<String> get person => $composableBuilder(
    column: $table.person,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<GiftSource, GiftSource, int> get source =>
      $composableBuilder(
        column: $table.source,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<InvestmentKind?, InvestmentKind, int>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<CoinType?, CoinType, int> get coinType =>
      $composableBuilder(
        column: $table.coinType,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get coinSoot => $composableBuilder(
    column: $table.coinSoot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occasion => $composableBuilder(
    column: $table.occasion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get toInvestments => $composableBuilder(
    column: $table.toInvestments,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> transactionEntriesRefs(
    Expression<bool> Function($$TransactionEntriesTableFilterComposer f) f,
  ) {
    final $$TransactionEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactionEntries,
      getReferencedColumn: (t) => t.giftId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionEntriesTableFilterComposer(
            $db: $db,
            $table: $db.transactionEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GiftsTableOrderingComposer
    extends Composer<_$AppDatabase, $GiftsTable> {
  $$GiftsTableOrderingComposer({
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

  ColumnOrderings<String> get person => $composableBuilder(
    column: $table.person,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get coinType => $composableBuilder(
    column: $table.coinType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get coinSoot => $composableBuilder(
    column: $table.coinSoot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occasion => $composableBuilder(
    column: $table.occasion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get toInvestments => $composableBuilder(
    column: $table.toInvestments,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GiftsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GiftsTable> {
  $$GiftsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get person =>
      $composableBuilder(column: $table.person, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumnWithTypeConverter<GiftSource, int> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<InvestmentKind?, int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CoinType?, int> get coinType =>
      $composableBuilder(column: $table.coinType, builder: (column) => column);

  GeneratedColumn<int> get coinSoot =>
      $composableBuilder(column: $table.coinSoot, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get occasion =>
      $composableBuilder(column: $table.occasion, builder: (column) => column);

  GeneratedColumn<bool> get toInvestments => $composableBuilder(
    column: $table.toInvestments,
    builder: (column) => column,
  );

  Expression<T> transactionEntriesRefs<T extends Object>(
    Expression<T> Function($$TransactionEntriesTableAnnotationComposer a) f,
  ) {
    final $$TransactionEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.transactionEntries,
          getReferencedColumn: (t) => t.giftId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TransactionEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.transactionEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$GiftsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GiftsTable,
          Gift,
          $$GiftsTableFilterComposer,
          $$GiftsTableOrderingComposer,
          $$GiftsTableAnnotationComposer,
          $$GiftsTableCreateCompanionBuilder,
          $$GiftsTableUpdateCompanionBuilder,
          (Gift, $$GiftsTableReferences),
          Gift,
          PrefetchHooks Function({bool transactionEntriesRefs})
        > {
  $$GiftsTableTableManager(_$AppDatabase db, $GiftsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GiftsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GiftsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GiftsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> person = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<GiftSource> source = const Value.absent(),
                Value<DateTime?> date = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<InvestmentKind?> kind = const Value.absent(),
                Value<CoinType?> coinType = const Value.absent(),
                Value<int?> coinSoot = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double?> quantity = const Value.absent(),
                Value<String> occasion = const Value.absent(),
                Value<bool> toInvestments = const Value.absent(),
              }) => GiftsCompanion(
                id: id,
                person: person,
                title: title,
                source: source,
                date: date,
                amount: amount,
                kind: kind,
                coinType: coinType,
                coinSoot: coinSoot,
                name: name,
                quantity: quantity,
                occasion: occasion,
                toInvestments: toInvestments,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String person,
                required String title,
                required GiftSource source,
                Value<DateTime?> date = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<InvestmentKind?> kind = const Value.absent(),
                Value<CoinType?> coinType = const Value.absent(),
                Value<int?> coinSoot = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double?> quantity = const Value.absent(),
                Value<String> occasion = const Value.absent(),
                Value<bool> toInvestments = const Value.absent(),
              }) => GiftsCompanion.insert(
                id: id,
                person: person,
                title: title,
                source: source,
                date: date,
                amount: amount,
                kind: kind,
                coinType: coinType,
                coinSoot: coinSoot,
                name: name,
                quantity: quantity,
                occasion: occasion,
                toInvestments: toInvestments,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GiftsTable, Gift>(table),
                  $$GiftsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({transactionEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (transactionEntriesRefs) db.transactionEntries,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (transactionEntriesRefs)
                    await $_getPrefetchedData<
                      Gift,
                      $GiftsTable,
                      TransactionEntry
                    >(
                      currentTable: table,
                      referencedTable: $$GiftsTableReferences
                          ._transactionEntriesRefsTable(db),
                      managerFromTypedResult: (p0) => $$GiftsTableReferences(
                        db,
                        table,
                        p0,
                      ).transactionEntriesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.giftId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$GiftsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GiftsTable,
      Gift,
      $$GiftsTableFilterComposer,
      $$GiftsTableOrderingComposer,
      $$GiftsTableAnnotationComposer,
      $$GiftsTableCreateCompanionBuilder,
      $$GiftsTableUpdateCompanionBuilder,
      (Gift, $$GiftsTableReferences),
      Gift,
      PrefetchHooks Function({bool transactionEntriesRefs})
    >;
typedef $$InvestmentsTableCreateCompanionBuilder =
    InvestmentsCompanion Function({
      Value<int> id,
      required int amount,
      required DateTime date,
      required InvestmentKind kind,
      Value<CoinType?> coinType,
      Value<int?> coinSoot,
      Value<String> name,
      Value<double?> quantity,
      Value<String> note,
      Value<String?> description,
      Value<DateTime?> enteredAt,
    });
typedef $$InvestmentsTableUpdateCompanionBuilder =
    InvestmentsCompanion Function({
      Value<int> id,
      Value<int> amount,
      Value<DateTime> date,
      Value<InvestmentKind> kind,
      Value<CoinType?> coinType,
      Value<int?> coinSoot,
      Value<String> name,
      Value<double?> quantity,
      Value<String> note,
      Value<String?> description,
      Value<DateTime?> enteredAt,
    });

final class $$InvestmentsTableReferences
    extends BaseReferences<_$AppDatabase, $InvestmentsTable, Investment> {
  $$InvestmentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DebtsTable, List<Debt>> _debtsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.debts,
    aliasName: 'investments__id__debts__investment_id',
  );

  $$DebtsTableProcessedTableManager get debtsRefs {
    final manager = $$DebtsTableTableManager(
      $_db,
      $_db.debts,
    ).filter((f) => f.investmentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_debtsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$InvestmentTopUpsTable, List<InvestmentTopUp>>
  _investmentTopUpsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.investmentTopUps,
    aliasName: 'investments__id__investment_top_ups__investment_id',
  );

  $$InvestmentTopUpsTableProcessedTableManager get investmentTopUpsRefs {
    final manager = $$InvestmentTopUpsTableTableManager(
      $_db,
      $_db.investmentTopUps,
    ).filter((f) => f.investmentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _investmentTopUpsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$InvestmentsTableFilterComposer
    extends Composer<_$AppDatabase, $InvestmentsTable> {
  $$InvestmentsTableFilterComposer({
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

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<InvestmentKind, InvestmentKind, int>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<CoinType?, CoinType, int> get coinType =>
      $composableBuilder(
        column: $table.coinType,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get coinSoot => $composableBuilder(
    column: $table.coinSoot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get enteredAt => $composableBuilder(
    column: $table.enteredAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> debtsRefs(
    Expression<bool> Function($$DebtsTableFilterComposer f) f,
  ) {
    final $$DebtsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.debts,
      getReferencedColumn: (t) => t.investmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DebtsTableFilterComposer(
            $db: $db,
            $table: $db.debts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> investmentTopUpsRefs(
    Expression<bool> Function($$InvestmentTopUpsTableFilterComposer f) f,
  ) {
    final $$InvestmentTopUpsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.investmentTopUps,
      getReferencedColumn: (t) => t.investmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvestmentTopUpsTableFilterComposer(
            $db: $db,
            $table: $db.investmentTopUps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$InvestmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $InvestmentsTable> {
  $$InvestmentsTableOrderingComposer({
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

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get coinType => $composableBuilder(
    column: $table.coinType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get coinSoot => $composableBuilder(
    column: $table.coinSoot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get enteredAt => $composableBuilder(
    column: $table.enteredAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InvestmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvestmentsTable> {
  $$InvestmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<InvestmentKind, int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CoinType?, int> get coinType =>
      $composableBuilder(column: $table.coinType, builder: (column) => column);

  GeneratedColumn<int> get coinSoot =>
      $composableBuilder(column: $table.coinSoot, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get enteredAt =>
      $composableBuilder(column: $table.enteredAt, builder: (column) => column);

  Expression<T> debtsRefs<T extends Object>(
    Expression<T> Function($$DebtsTableAnnotationComposer a) f,
  ) {
    final $$DebtsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.debts,
      getReferencedColumn: (t) => t.investmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DebtsTableAnnotationComposer(
            $db: $db,
            $table: $db.debts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> investmentTopUpsRefs<T extends Object>(
    Expression<T> Function($$InvestmentTopUpsTableAnnotationComposer a) f,
  ) {
    final $$InvestmentTopUpsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.investmentTopUps,
      getReferencedColumn: (t) => t.investmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvestmentTopUpsTableAnnotationComposer(
            $db: $db,
            $table: $db.investmentTopUps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$InvestmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InvestmentsTable,
          Investment,
          $$InvestmentsTableFilterComposer,
          $$InvestmentsTableOrderingComposer,
          $$InvestmentsTableAnnotationComposer,
          $$InvestmentsTableCreateCompanionBuilder,
          $$InvestmentsTableUpdateCompanionBuilder,
          (Investment, $$InvestmentsTableReferences),
          Investment,
          PrefetchHooks Function({bool debtsRefs, bool investmentTopUpsRefs})
        > {
  $$InvestmentsTableTableManager(_$AppDatabase db, $InvestmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvestmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvestmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvestmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<InvestmentKind> kind = const Value.absent(),
                Value<CoinType?> coinType = const Value.absent(),
                Value<int?> coinSoot = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double?> quantity = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<DateTime?> enteredAt = const Value.absent(),
              }) => InvestmentsCompanion(
                id: id,
                amount: amount,
                date: date,
                kind: kind,
                coinType: coinType,
                coinSoot: coinSoot,
                name: name,
                quantity: quantity,
                note: note,
                description: description,
                enteredAt: enteredAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int amount,
                required DateTime date,
                required InvestmentKind kind,
                Value<CoinType?> coinType = const Value.absent(),
                Value<int?> coinSoot = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double?> quantity = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<DateTime?> enteredAt = const Value.absent(),
              }) => InvestmentsCompanion.insert(
                id: id,
                amount: amount,
                date: date,
                kind: kind,
                coinType: coinType,
                coinSoot: coinSoot,
                name: name,
                quantity: quantity,
                note: note,
                description: description,
                enteredAt: enteredAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InvestmentsTable, Investment>(table),
                  $$InvestmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({debtsRefs = false, investmentTopUpsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (debtsRefs) db.debts,
                    if (investmentTopUpsRefs) db.investmentTopUps,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (debtsRefs)
                        await $_getPrefetchedData<
                          Investment,
                          $InvestmentsTable,
                          Debt
                        >(
                          currentTable: table,
                          referencedTable: $$InvestmentsTableReferences
                              ._debtsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InvestmentsTableReferences(
                                db,
                                table,
                                p0,
                              ).debtsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.investmentId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (investmentTopUpsRefs)
                        await $_getPrefetchedData<
                          Investment,
                          $InvestmentsTable,
                          InvestmentTopUp
                        >(
                          currentTable: table,
                          referencedTable: $$InvestmentsTableReferences
                              ._investmentTopUpsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$InvestmentsTableReferences(
                                db,
                                table,
                                p0,
                              ).investmentTopUpsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.investmentId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$InvestmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InvestmentsTable,
      Investment,
      $$InvestmentsTableFilterComposer,
      $$InvestmentsTableOrderingComposer,
      $$InvestmentsTableAnnotationComposer,
      $$InvestmentsTableCreateCompanionBuilder,
      $$InvestmentsTableUpdateCompanionBuilder,
      (Investment, $$InvestmentsTableReferences),
      Investment,
      PrefetchHooks Function({bool debtsRefs, bool investmentTopUpsRefs})
    >;
typedef $$CreditServicesTableCreateCompanionBuilder =
    CreditServicesCompanion Function({
      Value<int> id,
      required String name,
      required int creditLimit,
    });
typedef $$CreditServicesTableUpdateCompanionBuilder =
    CreditServicesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> creditLimit,
    });

final class $$CreditServicesTableReferences
    extends BaseReferences<_$AppDatabase, $CreditServicesTable, CreditService> {
  $$CreditServicesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$DebtsTable, List<Debt>> _debtsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.debts,
    aliasName: 'credit_services__id__debts__service_id',
  );

  $$DebtsTableProcessedTableManager get debtsRefs {
    final manager = $$DebtsTableTableManager(
      $_db,
      $_db.debts,
    ).filter((f) => f.serviceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_debtsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CreditServicesTableFilterComposer
    extends Composer<_$AppDatabase, $CreditServicesTable> {
  $$CreditServicesTableFilterComposer({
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

  ColumnFilters<int> get creditLimit => $composableBuilder(
    column: $table.creditLimit,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> debtsRefs(
    Expression<bool> Function($$DebtsTableFilterComposer f) f,
  ) {
    final $$DebtsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.debts,
      getReferencedColumn: (t) => t.serviceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DebtsTableFilterComposer(
            $db: $db,
            $table: $db.debts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CreditServicesTableOrderingComposer
    extends Composer<_$AppDatabase, $CreditServicesTable> {
  $$CreditServicesTableOrderingComposer({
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

  ColumnOrderings<int> get creditLimit => $composableBuilder(
    column: $table.creditLimit,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CreditServicesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CreditServicesTable> {
  $$CreditServicesTableAnnotationComposer({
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

  GeneratedColumn<int> get creditLimit => $composableBuilder(
    column: $table.creditLimit,
    builder: (column) => column,
  );

  Expression<T> debtsRefs<T extends Object>(
    Expression<T> Function($$DebtsTableAnnotationComposer a) f,
  ) {
    final $$DebtsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.debts,
      getReferencedColumn: (t) => t.serviceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DebtsTableAnnotationComposer(
            $db: $db,
            $table: $db.debts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CreditServicesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CreditServicesTable,
          CreditService,
          $$CreditServicesTableFilterComposer,
          $$CreditServicesTableOrderingComposer,
          $$CreditServicesTableAnnotationComposer,
          $$CreditServicesTableCreateCompanionBuilder,
          $$CreditServicesTableUpdateCompanionBuilder,
          (CreditService, $$CreditServicesTableReferences),
          CreditService,
          PrefetchHooks Function({bool debtsRefs})
        > {
  $$CreditServicesTableTableManager(
    _$AppDatabase db,
    $CreditServicesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CreditServicesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CreditServicesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CreditServicesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> creditLimit = const Value.absent(),
              }) => CreditServicesCompanion(
                id: id,
                name: name,
                creditLimit: creditLimit,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int creditLimit,
              }) => CreditServicesCompanion.insert(
                id: id,
                name: name,
                creditLimit: creditLimit,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CreditServicesTable, CreditService>(table),
                  $$CreditServicesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({debtsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (debtsRefs) db.debts],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (debtsRefs)
                    await $_getPrefetchedData<
                      CreditService,
                      $CreditServicesTable,
                      Debt
                    >(
                      currentTable: table,
                      referencedTable: $$CreditServicesTableReferences
                          ._debtsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CreditServicesTableReferences(
                            db,
                            table,
                            p0,
                          ).debtsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.serviceId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CreditServicesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CreditServicesTable,
      CreditService,
      $$CreditServicesTableFilterComposer,
      $$CreditServicesTableOrderingComposer,
      $$CreditServicesTableAnnotationComposer,
      $$CreditServicesTableCreateCompanionBuilder,
      $$CreditServicesTableUpdateCompanionBuilder,
      (CreditService, $$CreditServicesTableReferences),
      CreditService,
      PrefetchHooks Function({bool debtsRefs})
    >;
typedef $$DebtsTableCreateCompanionBuilder = DebtsCompanion Function({
  Value<int> id,
  required DebtKind kind,
  Value<String> name,
  Value<int?> total,
  Value<DateTime?> date,
  Value<int> paidBefore,
  Value<int?> monthly,
  Value<DateTime?> firstDue,
  Value<String?> installments,
  Value<int?> investmentId,
  Value<int?> serviceId,
  Value<int> cashPart,
});
typedef $$DebtsTableUpdateCompanionBuilder = DebtsCompanion Function({
  Value<int> id,
  Value<DebtKind> kind,
  Value<String> name,
  Value<int?> total,
  Value<DateTime?> date,
  Value<int> paidBefore,
  Value<int?> monthly,
  Value<DateTime?> firstDue,
  Value<String?> installments,
  Value<int?> investmentId,
  Value<int?> serviceId,
  Value<int> cashPart,
});

final class $$DebtsTableReferences
    extends BaseReferences<_$AppDatabase, $DebtsTable, Debt> {
  $$DebtsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $InvestmentsTable _investmentIdTable(_$AppDatabase db) =>
      db.investments.createAlias('debts__investment_id__investments__id');

  $$InvestmentsTableProcessedTableManager? get investmentId {
    final $_column = $_itemColumn<int>('investment_id');
    if ($_column == null) return null;
    final manager = $$InvestmentsTableTableManager(
      $_db,
      $_db.investments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_investmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CreditServicesTable _serviceIdTable(_$AppDatabase db) =>
      db.creditServices.createAlias('debts__service_id__credit_services__id');

  $$CreditServicesTableProcessedTableManager? get serviceId {
    final $_column = $_itemColumn<int>('service_id');
    if ($_column == null) return null;
    final manager = $$CreditServicesTableTableManager(
      $_db,
      $_db.creditServices,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_serviceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$TransactionEntriesTable, List<TransactionEntry>>
  _transactionEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.transactionEntries,
        aliasName: 'debts__id__transaction_entries__debt_id',
      );

  $$TransactionEntriesTableProcessedTableManager get transactionEntriesRefs {
    final manager = $$TransactionEntriesTableTableManager(
      $_db,
      $_db.transactionEntries,
    ).filter((f) => f.debtId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _transactionEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$InvestmentPaymentsTable, List<InvestmentPayment>>
  _investmentPaymentsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.investmentPayments,
        aliasName: 'debts__id__investment_payments__debt_id',
      );

  $$InvestmentPaymentsTableProcessedTableManager get investmentPaymentsRefs {
    final manager = $$InvestmentPaymentsTableTableManager(
      $_db,
      $_db.investmentPayments,
    ).filter((f) => f.debtId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _investmentPaymentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DebtsTableFilterComposer extends Composer<_$AppDatabase, $DebtsTable> {
  $$DebtsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DebtKind, DebtKind, int> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get paidBefore => $composableBuilder(
    column: $table.paidBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthly => $composableBuilder(
    column: $table.monthly,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get firstDue => $composableBuilder(
    column: $table.firstDue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get installments => $composableBuilder(
    column: $table.installments,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cashPart => $composableBuilder(
    column: $table.cashPart,
    builder: (column) => ColumnFilters(column),
  );

  $$InvestmentsTableFilterComposer get investmentId {
    final $$InvestmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.investmentId,
      referencedTable: $db.investments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvestmentsTableFilterComposer(
            $db: $db,
            $table: $db.investments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CreditServicesTableFilterComposer get serviceId {
    final $$CreditServicesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serviceId,
      referencedTable: $db.creditServices,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditServicesTableFilterComposer(
            $db: $db,
            $table: $db.creditServices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> transactionEntriesRefs(
    Expression<bool> Function($$TransactionEntriesTableFilterComposer f) f,
  ) {
    final $$TransactionEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactionEntries,
      getReferencedColumn: (t) => t.debtId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionEntriesTableFilterComposer(
            $db: $db,
            $table: $db.transactionEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> investmentPaymentsRefs(
    Expression<bool> Function($$InvestmentPaymentsTableFilterComposer f) f,
  ) {
    final $$InvestmentPaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.investmentPayments,
      getReferencedColumn: (t) => t.debtId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvestmentPaymentsTableFilterComposer(
            $db: $db,
            $table: $db.investmentPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DebtsTableOrderingComposer
    extends Composer<_$AppDatabase, $DebtsTable> {
  $$DebtsTableOrderingComposer({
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

  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get total => $composableBuilder(
    column: $table.total,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paidBefore => $composableBuilder(
    column: $table.paidBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthly => $composableBuilder(
    column: $table.monthly,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firstDue => $composableBuilder(
    column: $table.firstDue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get installments => $composableBuilder(
    column: $table.installments,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cashPart => $composableBuilder(
    column: $table.cashPart,
    builder: (column) => ColumnOrderings(column),
  );

  $$InvestmentsTableOrderingComposer get investmentId {
    final $$InvestmentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.investmentId,
      referencedTable: $db.investments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvestmentsTableOrderingComposer(
            $db: $db,
            $table: $db.investments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CreditServicesTableOrderingComposer get serviceId {
    final $$CreditServicesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serviceId,
      referencedTable: $db.creditServices,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditServicesTableOrderingComposer(
            $db: $db,
            $table: $db.creditServices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DebtsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DebtsTable> {
  $$DebtsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DebtKind, int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get total =>
      $composableBuilder(column: $table.total, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get paidBefore => $composableBuilder(
    column: $table.paidBefore,
    builder: (column) => column,
  );

  GeneratedColumn<int> get monthly =>
      $composableBuilder(column: $table.monthly, builder: (column) => column);

  GeneratedColumn<DateTime> get firstDue =>
      $composableBuilder(column: $table.firstDue, builder: (column) => column);

  GeneratedColumn<String> get installments => $composableBuilder(
    column: $table.installments,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cashPart =>
      $composableBuilder(column: $table.cashPart, builder: (column) => column);

  $$InvestmentsTableAnnotationComposer get investmentId {
    final $$InvestmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.investmentId,
      referencedTable: $db.investments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvestmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.investments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CreditServicesTableAnnotationComposer get serviceId {
    final $$CreditServicesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.serviceId,
      referencedTable: $db.creditServices,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditServicesTableAnnotationComposer(
            $db: $db,
            $table: $db.creditServices,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> transactionEntriesRefs<T extends Object>(
    Expression<T> Function($$TransactionEntriesTableAnnotationComposer a) f,
  ) {
    final $$TransactionEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.transactionEntries,
          getReferencedColumn: (t) => t.debtId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TransactionEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.transactionEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> investmentPaymentsRefs<T extends Object>(
    Expression<T> Function($$InvestmentPaymentsTableAnnotationComposer a) f,
  ) {
    final $$InvestmentPaymentsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.investmentPayments,
          getReferencedColumn: (t) => t.debtId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InvestmentPaymentsTableAnnotationComposer(
                $db: $db,
                $table: $db.investmentPayments,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$DebtsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DebtsTable,
          Debt,
          $$DebtsTableFilterComposer,
          $$DebtsTableOrderingComposer,
          $$DebtsTableAnnotationComposer,
          $$DebtsTableCreateCompanionBuilder,
          $$DebtsTableUpdateCompanionBuilder,
          (Debt, $$DebtsTableReferences),
          Debt,
          PrefetchHooks Function({
            bool investmentId,
            bool serviceId,
            bool transactionEntriesRefs,
            bool investmentPaymentsRefs,
          })
        > {
  $$DebtsTableTableManager(_$AppDatabase db, $DebtsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DebtsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DebtsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DebtsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DebtKind> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int?> total = const Value.absent(),
                Value<DateTime?> date = const Value.absent(),
                Value<int> paidBefore = const Value.absent(),
                Value<int?> monthly = const Value.absent(),
                Value<DateTime?> firstDue = const Value.absent(),
                Value<String?> installments = const Value.absent(),
                Value<int?> investmentId = const Value.absent(),
                Value<int?> serviceId = const Value.absent(),
                Value<int> cashPart = const Value.absent(),
              }) => DebtsCompanion(
                id: id,
                kind: kind,
                name: name,
                total: total,
                date: date,
                paidBefore: paidBefore,
                monthly: monthly,
                firstDue: firstDue,
                installments: installments,
                investmentId: investmentId,
                serviceId: serviceId,
                cashPart: cashPart,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DebtKind kind,
                Value<String> name = const Value.absent(),
                Value<int?> total = const Value.absent(),
                Value<DateTime?> date = const Value.absent(),
                Value<int> paidBefore = const Value.absent(),
                Value<int?> monthly = const Value.absent(),
                Value<DateTime?> firstDue = const Value.absent(),
                Value<String?> installments = const Value.absent(),
                Value<int?> investmentId = const Value.absent(),
                Value<int?> serviceId = const Value.absent(),
                Value<int> cashPart = const Value.absent(),
              }) => DebtsCompanion.insert(
                id: id,
                kind: kind,
                name: name,
                total: total,
                date: date,
                paidBefore: paidBefore,
                monthly: monthly,
                firstDue: firstDue,
                installments: installments,
                investmentId: investmentId,
                serviceId: serviceId,
                cashPart: cashPart,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DebtsTable, Debt>(table),
                  $$DebtsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                investmentId = false,
                serviceId = false,
                transactionEntriesRefs = false,
                investmentPaymentsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (transactionEntriesRefs) db.transactionEntries,
                    if (investmentPaymentsRefs) db.investmentPayments,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (investmentId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.investmentId,
                            referencedTable: $$DebtsTableReferences
                                ._investmentIdTable(db),
                            referencedColumn: $$DebtsTableReferences
                                ._investmentIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (serviceId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.serviceId,
                            referencedTable: $$DebtsTableReferences
                                ._serviceIdTable(db),
                            referencedColumn: $$DebtsTableReferences
                                ._serviceIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (transactionEntriesRefs)
                        await $_getPrefetchedData<
                          Debt,
                          $DebtsTable,
                          TransactionEntry
                        >(
                          currentTable: table,
                          referencedTable: $$DebtsTableReferences
                              ._transactionEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DebtsTableReferences(
                                db,
                                table,
                                p0,
                              ).transactionEntriesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.debtId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (investmentPaymentsRefs)
                        await $_getPrefetchedData<
                          Debt,
                          $DebtsTable,
                          InvestmentPayment
                        >(
                          currentTable: table,
                          referencedTable: $$DebtsTableReferences
                              ._investmentPaymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DebtsTableReferences(
                                db,
                                table,
                                p0,
                              ).investmentPaymentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.debtId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DebtsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DebtsTable,
      Debt,
      $$DebtsTableFilterComposer,
      $$DebtsTableOrderingComposer,
      $$DebtsTableAnnotationComposer,
      $$DebtsTableCreateCompanionBuilder,
      $$DebtsTableUpdateCompanionBuilder,
      (Debt, $$DebtsTableReferences),
      Debt,
      PrefetchHooks Function({
        bool investmentId,
        bool serviceId,
        bool transactionEntriesRefs,
        bool investmentPaymentsRefs,
      })
    >;
typedef $$GoalsTableCreateCompanionBuilder = GoalsCompanion Function({
  Value<int> id,
  required String name,
  required int targetAmount,
  Value<int> savedAmount,
  required DateTime targetDate,
  Value<bool> countsInvestments,
  Value<DateTime?> doneAt,
  Value<bool> salePending,
  Value<bool> isBig,
  Value<int> stars,
});
typedef $$GoalsTableUpdateCompanionBuilder = GoalsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<int> targetAmount,
  Value<int> savedAmount,
  Value<DateTime> targetDate,
  Value<bool> countsInvestments,
  Value<DateTime?> doneAt,
  Value<bool> salePending,
  Value<bool> isBig,
  Value<int> stars,
});

final class $$GoalsTableReferences
    extends BaseReferences<_$AppDatabase, $GoalsTable, Goal> {
  $$GoalsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TransactionEntriesTable, List<TransactionEntry>>
  _transactionEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.transactionEntries,
        aliasName: 'goals__id__transaction_entries__goal_id',
      );

  $$TransactionEntriesTableProcessedTableManager get transactionEntriesRefs {
    final manager = $$TransactionEntriesTableTableManager(
      $_db,
      $_db.transactionEntries,
    ).filter((f) => f.goalId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _transactionEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GoalsTableFilterComposer extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableFilterComposer({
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

  ColumnFilters<int> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get savedAmount => $composableBuilder(
    column: $table.savedAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get countsInvestments => $composableBuilder(
    column: $table.countsInvestments,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get doneAt => $composableBuilder(
    column: $table.doneAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get salePending => $composableBuilder(
    column: $table.salePending,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isBig => $composableBuilder(
    column: $table.isBig,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stars => $composableBuilder(
    column: $table.stars,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> transactionEntriesRefs(
    Expression<bool> Function($$TransactionEntriesTableFilterComposer f) f,
  ) {
    final $$TransactionEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactionEntries,
      getReferencedColumn: (t) => t.goalId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionEntriesTableFilterComposer(
            $db: $db,
            $table: $db.transactionEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableOrderingComposer({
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

  ColumnOrderings<int> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get savedAmount => $composableBuilder(
    column: $table.savedAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get countsInvestments => $composableBuilder(
    column: $table.countsInvestments,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get doneAt => $composableBuilder(
    column: $table.doneAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get salePending => $composableBuilder(
    column: $table.salePending,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isBig => $composableBuilder(
    column: $table.isBig,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stars => $composableBuilder(
    column: $table.stars,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableAnnotationComposer({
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

  GeneratedColumn<int> get targetAmount => $composableBuilder(
    column: $table.targetAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get savedAmount => $composableBuilder(
    column: $table.savedAmount,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get countsInvestments => $composableBuilder(
    column: $table.countsInvestments,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get doneAt =>
      $composableBuilder(column: $table.doneAt, builder: (column) => column);

  GeneratedColumn<bool> get salePending => $composableBuilder(
    column: $table.salePending,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isBig =>
      $composableBuilder(column: $table.isBig, builder: (column) => column);

  GeneratedColumn<int> get stars =>
      $composableBuilder(column: $table.stars, builder: (column) => column);

  Expression<T> transactionEntriesRefs<T extends Object>(
    Expression<T> Function($$TransactionEntriesTableAnnotationComposer a) f,
  ) {
    final $$TransactionEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.transactionEntries,
          getReferencedColumn: (t) => t.goalId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TransactionEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.transactionEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$GoalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GoalsTable,
          Goal,
          $$GoalsTableFilterComposer,
          $$GoalsTableOrderingComposer,
          $$GoalsTableAnnotationComposer,
          $$GoalsTableCreateCompanionBuilder,
          $$GoalsTableUpdateCompanionBuilder,
          (Goal, $$GoalsTableReferences),
          Goal,
          PrefetchHooks Function({bool transactionEntriesRefs})
        > {
  $$GoalsTableTableManager(_$AppDatabase db, $GoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> targetAmount = const Value.absent(),
                Value<int> savedAmount = const Value.absent(),
                Value<DateTime> targetDate = const Value.absent(),
                Value<bool> countsInvestments = const Value.absent(),
                Value<DateTime?> doneAt = const Value.absent(),
                Value<bool> salePending = const Value.absent(),
                Value<bool> isBig = const Value.absent(),
                Value<int> stars = const Value.absent(),
              }) => GoalsCompanion(
                id: id,
                name: name,
                targetAmount: targetAmount,
                savedAmount: savedAmount,
                targetDate: targetDate,
                countsInvestments: countsInvestments,
                doneAt: doneAt,
                salePending: salePending,
                isBig: isBig,
                stars: stars,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int targetAmount,
                Value<int> savedAmount = const Value.absent(),
                required DateTime targetDate,
                Value<bool> countsInvestments = const Value.absent(),
                Value<DateTime?> doneAt = const Value.absent(),
                Value<bool> salePending = const Value.absent(),
                Value<bool> isBig = const Value.absent(),
                Value<int> stars = const Value.absent(),
              }) => GoalsCompanion.insert(
                id: id,
                name: name,
                targetAmount: targetAmount,
                savedAmount: savedAmount,
                targetDate: targetDate,
                countsInvestments: countsInvestments,
                doneAt: doneAt,
                salePending: salePending,
                isBig: isBig,
                stars: stars,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GoalsTable, Goal>(table),
                  $$GoalsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({transactionEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (transactionEntriesRefs) db.transactionEntries,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (transactionEntriesRefs)
                    await $_getPrefetchedData<
                      Goal,
                      $GoalsTable,
                      TransactionEntry
                    >(
                      currentTable: table,
                      referencedTable: $$GoalsTableReferences
                          ._transactionEntriesRefsTable(db),
                      managerFromTypedResult: (p0) => $$GoalsTableReferences(
                        db,
                        table,
                        p0,
                      ).transactionEntriesRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.goalId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$GoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GoalsTable,
      Goal,
      $$GoalsTableFilterComposer,
      $$GoalsTableOrderingComposer,
      $$GoalsTableAnnotationComposer,
      $$GoalsTableCreateCompanionBuilder,
      $$GoalsTableUpdateCompanionBuilder,
      (Goal, $$GoalsTableReferences),
      Goal,
      PrefetchHooks Function({bool transactionEntriesRefs})
    >;
typedef $$RecurringTransactionsTableCreateCompanionBuilder =
    RecurringTransactionsCompanion Function({
      Value<int> id,
      required int amount,
      required int accountId,
      Value<int?> categoryId,
      Value<String> note,
      required TransactionType type,
      required RecurrenceFrequency frequency,
      required DateTime startDate,
      required DateTime lastGeneratedDate,
      Value<bool> startIsDue,
    });
typedef $$RecurringTransactionsTableUpdateCompanionBuilder =
    RecurringTransactionsCompanion Function({
      Value<int> id,
      Value<int> amount,
      Value<int> accountId,
      Value<int?> categoryId,
      Value<String> note,
      Value<TransactionType> type,
      Value<RecurrenceFrequency> frequency,
      Value<DateTime> startDate,
      Value<DateTime> lastGeneratedDate,
      Value<bool> startIsDue,
    });

final class $$RecurringTransactionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $RecurringTransactionsTable,
          RecurringTransaction
        > {
  $$RecurringTransactionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AccountsTable _accountIdTable(_$AppDatabase db) => db.accounts
      .createAlias('recurring_transactions__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<int>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) => db.categories
      .createAlias('recurring_transactions__category_id__categories__id');

  $$CategoriesTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<int>('category_id');
    if ($_column == null) return null;
    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$RecurringDuesTable, List<RecurringDue>>
  _recurringDuesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.recurringDues,
    aliasName: 'recurring_transactions__id__recurring_dues__recurring_id',
  );

  $$RecurringDuesTableProcessedTableManager get recurringDuesRefs {
    final manager = $$RecurringDuesTableTableManager(
      $_db,
      $_db.recurringDues,
    ).filter((f) => f.recurringId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_recurringDuesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RecurringTransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $RecurringTransactionsTable> {
  $$RecurringTransactionsTableFilterComposer({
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

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TransactionType, TransactionType, int>
  get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<RecurrenceFrequency, RecurrenceFrequency, int>
  get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastGeneratedDate => $composableBuilder(
    column: $table.lastGeneratedDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get startIsDue => $composableBuilder(
    column: $table.startIsDue,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> recurringDuesRefs(
    Expression<bool> Function($$RecurringDuesTableFilterComposer f) f,
  ) {
    final $$RecurringDuesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurringDues,
      getReferencedColumn: (t) => t.recurringId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringDuesTableFilterComposer(
            $db: $db,
            $table: $db.recurringDues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecurringTransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $RecurringTransactionsTable> {
  $$RecurringTransactionsTableOrderingComposer({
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

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastGeneratedDate => $composableBuilder(
    column: $table.lastGeneratedDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get startIsDue => $composableBuilder(
    column: $table.startIsDue,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecurringTransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecurringTransactionsTable> {
  $$RecurringTransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TransactionType, int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RecurrenceFrequency, int> get frequency =>
      $composableBuilder(column: $table.frequency, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get lastGeneratedDate => $composableBuilder(
    column: $table.lastGeneratedDate,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get startIsDue => $composableBuilder(
    column: $table.startIsDue,
    builder: (column) => column,
  );

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> recurringDuesRefs<T extends Object>(
    Expression<T> Function($$RecurringDuesTableAnnotationComposer a) f,
  ) {
    final $$RecurringDuesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurringDues,
      getReferencedColumn: (t) => t.recurringId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringDuesTableAnnotationComposer(
            $db: $db,
            $table: $db.recurringDues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecurringTransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecurringTransactionsTable,
          RecurringTransaction,
          $$RecurringTransactionsTableFilterComposer,
          $$RecurringTransactionsTableOrderingComposer,
          $$RecurringTransactionsTableAnnotationComposer,
          $$RecurringTransactionsTableCreateCompanionBuilder,
          $$RecurringTransactionsTableUpdateCompanionBuilder,
          (RecurringTransaction, $$RecurringTransactionsTableReferences),
          RecurringTransaction,
          PrefetchHooks Function({
            bool accountId,
            bool categoryId,
            bool recurringDuesRefs,
          })
        > {
  $$RecurringTransactionsTableTableManager(
    _$AppDatabase db,
    $RecurringTransactionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecurringTransactionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$RecurringTransactionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$RecurringTransactionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> accountId = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<TransactionType> type = const Value.absent(),
                Value<RecurrenceFrequency> frequency = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime> lastGeneratedDate = const Value.absent(),
                Value<bool> startIsDue = const Value.absent(),
              }) => RecurringTransactionsCompanion(
                id: id,
                amount: amount,
                accountId: accountId,
                categoryId: categoryId,
                note: note,
                type: type,
                frequency: frequency,
                startDate: startDate,
                lastGeneratedDate: lastGeneratedDate,
                startIsDue: startIsDue,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int amount,
                required int accountId,
                Value<int?> categoryId = const Value.absent(),
                Value<String> note = const Value.absent(),
                required TransactionType type,
                required RecurrenceFrequency frequency,
                required DateTime startDate,
                required DateTime lastGeneratedDate,
                Value<bool> startIsDue = const Value.absent(),
              }) => RecurringTransactionsCompanion.insert(
                id: id,
                amount: amount,
                accountId: accountId,
                categoryId: categoryId,
                note: note,
                type: type,
                frequency: frequency,
                startDate: startDate,
                lastGeneratedDate: lastGeneratedDate,
                startIsDue: startIsDue,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $RecurringTransactionsTable,
                    RecurringTransaction
                  >(table),
                  $$RecurringTransactionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                accountId = false,
                categoryId = false,
                recurringDuesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (recurringDuesRefs) db.recurringDues,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (accountId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.accountId,
                            referencedTable:
                                $$RecurringTransactionsTableReferences
                                    ._accountIdTable(db),
                            referencedColumn:
                                $$RecurringTransactionsTableReferences
                                    ._accountIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (categoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoryId,
                            referencedTable:
                                $$RecurringTransactionsTableReferences
                                    ._categoryIdTable(db),
                            referencedColumn:
                                $$RecurringTransactionsTableReferences
                                    ._categoryIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (recurringDuesRefs)
                        await $_getPrefetchedData<
                          RecurringTransaction,
                          $RecurringTransactionsTable,
                          RecurringDue
                        >(
                          currentTable: table,
                          referencedTable:
                              $$RecurringTransactionsTableReferences
                                  ._recurringDuesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecurringTransactionsTableReferences(
                                db,
                                table,
                                p0,
                              ).recurringDuesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.recurringId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RecurringTransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecurringTransactionsTable,
      RecurringTransaction,
      $$RecurringTransactionsTableFilterComposer,
      $$RecurringTransactionsTableOrderingComposer,
      $$RecurringTransactionsTableAnnotationComposer,
      $$RecurringTransactionsTableCreateCompanionBuilder,
      $$RecurringTransactionsTableUpdateCompanionBuilder,
      (RecurringTransaction, $$RecurringTransactionsTableReferences),
      RecurringTransaction,
      PrefetchHooks Function({
        bool accountId,
        bool categoryId,
        bool recurringDuesRefs,
      })
    >;
typedef $$RecurringDuesTableCreateCompanionBuilder =
    RecurringDuesCompanion Function({
      Value<int> id,
      required int recurringId,
      required int day,
      required int amount,
      Value<bool> skipped,
    });
typedef $$RecurringDuesTableUpdateCompanionBuilder =
    RecurringDuesCompanion Function({
      Value<int> id,
      Value<int> recurringId,
      Value<int> day,
      Value<int> amount,
      Value<bool> skipped,
    });

final class $$RecurringDuesTableReferences
    extends BaseReferences<_$AppDatabase, $RecurringDuesTable, RecurringDue> {
  $$RecurringDuesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RecurringTransactionsTable _recurringIdTable(_$AppDatabase db) => db
      .recurringTransactions
      .createAlias('recurring_dues__recurring_id__recurring_transactions__id');

  $$RecurringTransactionsTableProcessedTableManager get recurringId {
    final $_column = $_itemColumn<int>('recurring_id')!;

    final manager = $$RecurringTransactionsTableTableManager(
      $_db,
      $_db.recurringTransactions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_recurringIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$TransactionEntriesTable, List<TransactionEntry>>
  _transactionEntriesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.transactionEntries,
        aliasName: 'recurring_dues__id__transaction_entries__due_id',
      );

  $$TransactionEntriesTableProcessedTableManager get transactionEntriesRefs {
    final manager = $$TransactionEntriesTableTableManager(
      $_db,
      $_db.transactionEntries,
    ).filter((f) => f.dueId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _transactionEntriesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RecurringDuesTableFilterComposer
    extends Composer<_$AppDatabase, $RecurringDuesTable> {
  $$RecurringDuesTableFilterComposer({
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

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get skipped => $composableBuilder(
    column: $table.skipped,
    builder: (column) => ColumnFilters(column),
  );

  $$RecurringTransactionsTableFilterComposer get recurringId {
    final $$RecurringTransactionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.recurringId,
          referencedTable: $db.recurringTransactions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecurringTransactionsTableFilterComposer(
                $db: $db,
                $table: $db.recurringTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<bool> transactionEntriesRefs(
    Expression<bool> Function($$TransactionEntriesTableFilterComposer f) f,
  ) {
    final $$TransactionEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactionEntries,
      getReferencedColumn: (t) => t.dueId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionEntriesTableFilterComposer(
            $db: $db,
            $table: $db.transactionEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RecurringDuesTableOrderingComposer
    extends Composer<_$AppDatabase, $RecurringDuesTable> {
  $$RecurringDuesTableOrderingComposer({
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

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get skipped => $composableBuilder(
    column: $table.skipped,
    builder: (column) => ColumnOrderings(column),
  );

  $$RecurringTransactionsTableOrderingComposer get recurringId {
    final $$RecurringTransactionsTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.recurringId,
          referencedTable: $db.recurringTransactions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecurringTransactionsTableOrderingComposer(
                $db: $db,
                $table: $db.recurringTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$RecurringDuesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecurringDuesTable> {
  $$RecurringDuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<bool> get skipped =>
      $composableBuilder(column: $table.skipped, builder: (column) => column);

  $$RecurringTransactionsTableAnnotationComposer get recurringId {
    final $$RecurringTransactionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.recurringId,
          referencedTable: $db.recurringTransactions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecurringTransactionsTableAnnotationComposer(
                $db: $db,
                $table: $db.recurringTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> transactionEntriesRefs<T extends Object>(
    Expression<T> Function($$TransactionEntriesTableAnnotationComposer a) f,
  ) {
    final $$TransactionEntriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.transactionEntries,
          getReferencedColumn: (t) => t.dueId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$TransactionEntriesTableAnnotationComposer(
                $db: $db,
                $table: $db.transactionEntries,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$RecurringDuesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecurringDuesTable,
          RecurringDue,
          $$RecurringDuesTableFilterComposer,
          $$RecurringDuesTableOrderingComposer,
          $$RecurringDuesTableAnnotationComposer,
          $$RecurringDuesTableCreateCompanionBuilder,
          $$RecurringDuesTableUpdateCompanionBuilder,
          (RecurringDue, $$RecurringDuesTableReferences),
          RecurringDue,
          PrefetchHooks Function({
            bool recurringId,
            bool transactionEntriesRefs,
          })
        > {
  $$RecurringDuesTableTableManager(_$AppDatabase db, $RecurringDuesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecurringDuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecurringDuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecurringDuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> recurringId = const Value.absent(),
                Value<int> day = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<bool> skipped = const Value.absent(),
              }) => RecurringDuesCompanion(
                id: id,
                recurringId: recurringId,
                day: day,
                amount: amount,
                skipped: skipped,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int recurringId,
                required int day,
                required int amount,
                Value<bool> skipped = const Value.absent(),
              }) => RecurringDuesCompanion.insert(
                id: id,
                recurringId: recurringId,
                day: day,
                amount: amount,
                skipped: skipped,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecurringDuesTable, RecurringDue>(table),
                  $$RecurringDuesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({recurringId = false, transactionEntriesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (transactionEntriesRefs) db.transactionEntries,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (recurringId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.recurringId,
                            referencedTable: $$RecurringDuesTableReferences
                                ._recurringIdTable(db),
                            referencedColumn: $$RecurringDuesTableReferences
                                ._recurringIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (transactionEntriesRefs)
                        await $_getPrefetchedData<
                          RecurringDue,
                          $RecurringDuesTable,
                          TransactionEntry
                        >(
                          currentTable: table,
                          referencedTable: $$RecurringDuesTableReferences
                              ._transactionEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecurringDuesTableReferences(
                                db,
                                table,
                                p0,
                              ).transactionEntriesRefs,
                          referencedItemsForCurrentItem: (
                            item,
                            referencedItems,
                          ) => referencedItems.where((e) => e.dueId == item.id),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RecurringDuesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecurringDuesTable,
      RecurringDue,
      $$RecurringDuesTableFilterComposer,
      $$RecurringDuesTableOrderingComposer,
      $$RecurringDuesTableAnnotationComposer,
      $$RecurringDuesTableCreateCompanionBuilder,
      $$RecurringDuesTableUpdateCompanionBuilder,
      (RecurringDue, $$RecurringDuesTableReferences),
      RecurringDue,
      PrefetchHooks Function({bool recurringId, bool transactionEntriesRefs})
    >;
typedef $$TransactionEntriesTableCreateCompanionBuilder =
    TransactionEntriesCompanion Function({
      Value<int> id,
      required int amount,
      required DateTime date,
      required int accountId,
      Value<int?> categoryId,
      Value<String> note,
      required TransactionType type,
      Value<int?> toAccountId,
      Value<int?> outingId,
      Value<int?> giftId,
      Value<int?> debtId,
      Value<bool?> beforeSchedule,
      Value<int?> goalId,
      Value<int?> dueId,
      Value<DateTime?> enteredAt,
    });
typedef $$TransactionEntriesTableUpdateCompanionBuilder =
    TransactionEntriesCompanion Function({
      Value<int> id,
      Value<int> amount,
      Value<DateTime> date,
      Value<int> accountId,
      Value<int?> categoryId,
      Value<String> note,
      Value<TransactionType> type,
      Value<int?> toAccountId,
      Value<int?> outingId,
      Value<int?> giftId,
      Value<int?> debtId,
      Value<bool?> beforeSchedule,
      Value<int?> goalId,
      Value<int?> dueId,
      Value<DateTime?> enteredAt,
    });

final class $$TransactionEntriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $TransactionEntriesTable,
          TransactionEntry
        > {
  $$TransactionEntriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AccountsTable _accountIdTable(_$AppDatabase db) =>
      db.accounts.createAlias('transaction_entries__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<int>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) => db.categories
      .createAlias('transaction_entries__category_id__categories__id');

  $$CategoriesTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<int>('category_id');
    if ($_column == null) return null;
    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AccountsTable _toAccountIdTable(_$AppDatabase db) => db.accounts
      .createAlias('transaction_entries__to_account_id__accounts__id');

  $$AccountsTableProcessedTableManager? get toAccountId {
    final $_column = $_itemColumn<int>('to_account_id');
    if ($_column == null) return null;
    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_toAccountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $OutingsTable _outingIdTable(_$AppDatabase db) =>
      db.outings.createAlias('transaction_entries__outing_id__outings__id');

  $$OutingsTableProcessedTableManager? get outingId {
    final $_column = $_itemColumn<int>('outing_id');
    if ($_column == null) return null;
    final manager = $$OutingsTableTableManager(
      $_db,
      $_db.outings,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_outingIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $GiftsTable _giftIdTable(_$AppDatabase db) =>
      db.gifts.createAlias('transaction_entries__gift_id__gifts__id');

  $$GiftsTableProcessedTableManager? get giftId {
    final $_column = $_itemColumn<int>('gift_id');
    if ($_column == null) return null;
    final manager = $$GiftsTableTableManager(
      $_db,
      $_db.gifts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_giftIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DebtsTable _debtIdTable(_$AppDatabase db) =>
      db.debts.createAlias('transaction_entries__debt_id__debts__id');

  $$DebtsTableProcessedTableManager? get debtId {
    final $_column = $_itemColumn<int>('debt_id');
    if ($_column == null) return null;
    final manager = $$DebtsTableTableManager(
      $_db,
      $_db.debts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_debtIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $GoalsTable _goalIdTable(_$AppDatabase db) =>
      db.goals.createAlias('transaction_entries__goal_id__goals__id');

  $$GoalsTableProcessedTableManager? get goalId {
    final $_column = $_itemColumn<int>('goal_id');
    if ($_column == null) return null;
    final manager = $$GoalsTableTableManager(
      $_db,
      $_db.goals,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_goalIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $RecurringDuesTable _dueIdTable(_$AppDatabase db) => db.recurringDues
      .createAlias('transaction_entries__due_id__recurring_dues__id');

  $$RecurringDuesTableProcessedTableManager? get dueId {
    final $_column = $_itemColumn<int>('due_id');
    if ($_column == null) return null;
    final manager = $$RecurringDuesTableTableManager(
      $_db,
      $_db.recurringDues,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_dueIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TransactionEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionEntriesTable> {
  $$TransactionEntriesTableFilterComposer({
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

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TransactionType, TransactionType, int>
  get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get beforeSchedule => $composableBuilder(
    column: $table.beforeSchedule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get enteredAt => $composableBuilder(
    column: $table.enteredAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableFilterComposer get toAccountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toAccountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OutingsTableFilterComposer get outingId {
    final $$OutingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outingId,
      referencedTable: $db.outings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingsTableFilterComposer(
            $db: $db,
            $table: $db.outings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GiftsTableFilterComposer get giftId {
    final $$GiftsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.giftId,
      referencedTable: $db.gifts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GiftsTableFilterComposer(
            $db: $db,
            $table: $db.gifts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DebtsTableFilterComposer get debtId {
    final $$DebtsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.debtId,
      referencedTable: $db.debts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DebtsTableFilterComposer(
            $db: $db,
            $table: $db.debts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GoalsTableFilterComposer get goalId {
    final $$GoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableFilterComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecurringDuesTableFilterComposer get dueId {
    final $$RecurringDuesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dueId,
      referencedTable: $db.recurringDues,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringDuesTableFilterComposer(
            $db: $db,
            $table: $db.recurringDues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransactionEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionEntriesTable> {
  $$TransactionEntriesTableOrderingComposer({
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

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get beforeSchedule => $composableBuilder(
    column: $table.beforeSchedule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get enteredAt => $composableBuilder(
    column: $table.enteredAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableOrderingComposer get toAccountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toAccountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OutingsTableOrderingComposer get outingId {
    final $$OutingsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outingId,
      referencedTable: $db.outings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingsTableOrderingComposer(
            $db: $db,
            $table: $db.outings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GiftsTableOrderingComposer get giftId {
    final $$GiftsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.giftId,
      referencedTable: $db.gifts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GiftsTableOrderingComposer(
            $db: $db,
            $table: $db.gifts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DebtsTableOrderingComposer get debtId {
    final $$DebtsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.debtId,
      referencedTable: $db.debts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DebtsTableOrderingComposer(
            $db: $db,
            $table: $db.debts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GoalsTableOrderingComposer get goalId {
    final $$GoalsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableOrderingComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecurringDuesTableOrderingComposer get dueId {
    final $$RecurringDuesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dueId,
      referencedTable: $db.recurringDues,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringDuesTableOrderingComposer(
            $db: $db,
            $table: $db.recurringDues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransactionEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionEntriesTable> {
  $$TransactionEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TransactionType, int> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<bool> get beforeSchedule => $composableBuilder(
    column: $table.beforeSchedule,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get enteredAt =>
      $composableBuilder(column: $table.enteredAt, builder: (column) => column);

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableAnnotationComposer get toAccountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.toAccountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OutingsTableAnnotationComposer get outingId {
    final $$OutingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outingId,
      referencedTable: $db.outings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingsTableAnnotationComposer(
            $db: $db,
            $table: $db.outings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GiftsTableAnnotationComposer get giftId {
    final $$GiftsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.giftId,
      referencedTable: $db.gifts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GiftsTableAnnotationComposer(
            $db: $db,
            $table: $db.gifts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DebtsTableAnnotationComposer get debtId {
    final $$DebtsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.debtId,
      referencedTable: $db.debts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DebtsTableAnnotationComposer(
            $db: $db,
            $table: $db.debts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GoalsTableAnnotationComposer get goalId {
    final $$GoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.goalId,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RecurringDuesTableAnnotationComposer get dueId {
    final $$RecurringDuesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.dueId,
      referencedTable: $db.recurringDues,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringDuesTableAnnotationComposer(
            $db: $db,
            $table: $db.recurringDues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransactionEntriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransactionEntriesTable,
          TransactionEntry,
          $$TransactionEntriesTableFilterComposer,
          $$TransactionEntriesTableOrderingComposer,
          $$TransactionEntriesTableAnnotationComposer,
          $$TransactionEntriesTableCreateCompanionBuilder,
          $$TransactionEntriesTableUpdateCompanionBuilder,
          (TransactionEntry, $$TransactionEntriesTableReferences),
          TransactionEntry,
          PrefetchHooks Function({
            bool accountId,
            bool categoryId,
            bool toAccountId,
            bool outingId,
            bool giftId,
            bool debtId,
            bool goalId,
            bool dueId,
          })
        > {
  $$TransactionEntriesTableTableManager(
    _$AppDatabase db,
    $TransactionEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionEntriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> accountId = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<TransactionType> type = const Value.absent(),
                Value<int?> toAccountId = const Value.absent(),
                Value<int?> outingId = const Value.absent(),
                Value<int?> giftId = const Value.absent(),
                Value<int?> debtId = const Value.absent(),
                Value<bool?> beforeSchedule = const Value.absent(),
                Value<int?> goalId = const Value.absent(),
                Value<int?> dueId = const Value.absent(),
                Value<DateTime?> enteredAt = const Value.absent(),
              }) => TransactionEntriesCompanion(
                id: id,
                amount: amount,
                date: date,
                accountId: accountId,
                categoryId: categoryId,
                note: note,
                type: type,
                toAccountId: toAccountId,
                outingId: outingId,
                giftId: giftId,
                debtId: debtId,
                beforeSchedule: beforeSchedule,
                goalId: goalId,
                dueId: dueId,
                enteredAt: enteredAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int amount,
                required DateTime date,
                required int accountId,
                Value<int?> categoryId = const Value.absent(),
                Value<String> note = const Value.absent(),
                required TransactionType type,
                Value<int?> toAccountId = const Value.absent(),
                Value<int?> outingId = const Value.absent(),
                Value<int?> giftId = const Value.absent(),
                Value<int?> debtId = const Value.absent(),
                Value<bool?> beforeSchedule = const Value.absent(),
                Value<int?> goalId = const Value.absent(),
                Value<int?> dueId = const Value.absent(),
                Value<DateTime?> enteredAt = const Value.absent(),
              }) => TransactionEntriesCompanion.insert(
                id: id,
                amount: amount,
                date: date,
                accountId: accountId,
                categoryId: categoryId,
                note: note,
                type: type,
                toAccountId: toAccountId,
                outingId: outingId,
                giftId: giftId,
                debtId: debtId,
                beforeSchedule: beforeSchedule,
                goalId: goalId,
                dueId: dueId,
                enteredAt: enteredAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransactionEntriesTable, TransactionEntry>(
                    table,
                  ),
                  $$TransactionEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                accountId = false,
                categoryId = false,
                toAccountId = false,
                outingId = false,
                giftId = false,
                debtId = false,
                goalId = false,
                dueId = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (accountId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.accountId,
                            referencedTable: $$TransactionEntriesTableReferences
                                ._accountIdTable(db),
                            referencedColumn:
                                $$TransactionEntriesTableReferences
                                    ._accountIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (categoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoryId,
                            referencedTable: $$TransactionEntriesTableReferences
                                ._categoryIdTable(db),
                            referencedColumn:
                                $$TransactionEntriesTableReferences
                                    ._categoryIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (toAccountId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.toAccountId,
                            referencedTable: $$TransactionEntriesTableReferences
                                ._toAccountIdTable(db),
                            referencedColumn:
                                $$TransactionEntriesTableReferences
                                    ._toAccountIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (outingId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.outingId,
                            referencedTable: $$TransactionEntriesTableReferences
                                ._outingIdTable(db),
                            referencedColumn:
                                $$TransactionEntriesTableReferences
                                    ._outingIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (giftId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.giftId,
                            referencedTable: $$TransactionEntriesTableReferences
                                ._giftIdTable(db),
                            referencedColumn:
                                $$TransactionEntriesTableReferences
                                    ._giftIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (debtId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.debtId,
                            referencedTable: $$TransactionEntriesTableReferences
                                ._debtIdTable(db),
                            referencedColumn:
                                $$TransactionEntriesTableReferences
                                    ._debtIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (goalId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.goalId,
                            referencedTable: $$TransactionEntriesTableReferences
                                ._goalIdTable(db),
                            referencedColumn:
                                $$TransactionEntriesTableReferences
                                    ._goalIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (dueId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.dueId,
                            referencedTable: $$TransactionEntriesTableReferences
                                ._dueIdTable(db),
                            referencedColumn:
                                $$TransactionEntriesTableReferences
                                    ._dueIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$TransactionEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransactionEntriesTable,
      TransactionEntry,
      $$TransactionEntriesTableFilterComposer,
      $$TransactionEntriesTableOrderingComposer,
      $$TransactionEntriesTableAnnotationComposer,
      $$TransactionEntriesTableCreateCompanionBuilder,
      $$TransactionEntriesTableUpdateCompanionBuilder,
      (TransactionEntry, $$TransactionEntriesTableReferences),
      TransactionEntry,
      PrefetchHooks Function({
        bool accountId,
        bool categoryId,
        bool toAccountId,
        bool outingId,
        bool giftId,
        bool debtId,
        bool goalId,
        bool dueId,
      })
    >;
typedef $$BudgetsTableCreateCompanionBuilder = BudgetsCompanion Function({
  Value<int> categoryId,
  Value<int?> monthlyLimit,
  Value<bool> isFixed,
});
typedef $$BudgetsTableUpdateCompanionBuilder = BudgetsCompanion Function({
  Value<int> categoryId,
  Value<int?> monthlyLimit,
  Value<bool> isFixed,
});

final class $$BudgetsTableReferences
    extends BaseReferences<_$AppDatabase, $BudgetsTable, Budget> {
  $$BudgetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CategoriesTable _categoryIdTable(_$AppDatabase db) =>
      db.categories.createAlias('budgets__category_id__categories__id');

  $$CategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<int>('category_id')!;

    final manager = $$CategoriesTableTableManager(
      $_db,
      $_db.categories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BudgetsTableFilterComposer
    extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get monthlyLimit => $composableBuilder(
    column: $table.monthlyLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFixed => $composableBuilder(
    column: $table.isFixed,
    builder: (column) => ColumnFilters(column),
  );

  $$CategoriesTableFilterComposer get categoryId {
    final $$CategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableFilterComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BudgetsTableOrderingComposer
    extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get monthlyLimit => $composableBuilder(
    column: $table.monthlyLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFixed => $composableBuilder(
    column: $table.isFixed,
    builder: (column) => ColumnOrderings(column),
  );

  $$CategoriesTableOrderingComposer get categoryId {
    final $$CategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BudgetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BudgetsTable> {
  $$BudgetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get monthlyLimit => $composableBuilder(
    column: $table.monthlyLimit,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isFixed =>
      $composableBuilder(column: $table.isFixed, builder: (column) => column);

  $$CategoriesTableAnnotationComposer get categoryId {
    final $$CategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.categories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.categories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BudgetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BudgetsTable,
          Budget,
          $$BudgetsTableFilterComposer,
          $$BudgetsTableOrderingComposer,
          $$BudgetsTableAnnotationComposer,
          $$BudgetsTableCreateCompanionBuilder,
          $$BudgetsTableUpdateCompanionBuilder,
          (Budget, $$BudgetsTableReferences),
          Budget,
          PrefetchHooks Function({bool categoryId})
        > {
  $$BudgetsTableTableManager(_$AppDatabase db, $BudgetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BudgetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BudgetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> categoryId = const Value.absent(),
                Value<int?> monthlyLimit = const Value.absent(),
                Value<bool> isFixed = const Value.absent(),
              }) => BudgetsCompanion(
                categoryId: categoryId,
                monthlyLimit: monthlyLimit,
                isFixed: isFixed,
              ),
          createCompanionCallback:
              ({
                Value<int> categoryId = const Value.absent(),
                Value<int?> monthlyLimit = const Value.absent(),
                Value<bool> isFixed = const Value.absent(),
              }) => BudgetsCompanion.insert(
                categoryId: categoryId,
                monthlyLimit: monthlyLimit,
                isFixed: isFixed,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BudgetsTable, Budget>(table),
                  $$BudgetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({categoryId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (categoryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.categoryId,
                        referencedTable: $$BudgetsTableReferences
                            ._categoryIdTable(db),
                        referencedColumn: $$BudgetsTableReferences
                            ._categoryIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$BudgetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BudgetsTable,
      Budget,
      $$BudgetsTableFilterComposer,
      $$BudgetsTableOrderingComposer,
      $$BudgetsTableAnnotationComposer,
      $$BudgetsTableCreateCompanionBuilder,
      $$BudgetsTableUpdateCompanionBuilder,
      (Budget, $$BudgetsTableReferences),
      Budget,
      PrefetchHooks Function({bool categoryId})
    >;
typedef $$ItemPricesTableCreateCompanionBuilder = ItemPricesCompanion Function({
  required String key,
  required int price,
  required DateTime date,
  Value<int> rowid,
});
typedef $$ItemPricesTableUpdateCompanionBuilder = ItemPricesCompanion Function({
  Value<String> key,
  Value<int> price,
  Value<DateTime> date,
  Value<int> rowid,
});

class $$ItemPricesTableFilterComposer
    extends Composer<_$AppDatabase, $ItemPricesTable> {
  $$ItemPricesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ItemPricesTableOrderingComposer
    extends Composer<_$AppDatabase, $ItemPricesTable> {
  $$ItemPricesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ItemPricesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemPricesTable> {
  $$ItemPricesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<int> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);
}

class $$ItemPricesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemPricesTable,
          ItemPrice,
          $$ItemPricesTableFilterComposer,
          $$ItemPricesTableOrderingComposer,
          $$ItemPricesTableAnnotationComposer,
          $$ItemPricesTableCreateCompanionBuilder,
          $$ItemPricesTableUpdateCompanionBuilder,
          (
            ItemPrice,
            BaseReferences<_$AppDatabase, $ItemPricesTable, ItemPrice>,
          ),
          ItemPrice,
          PrefetchHooks Function()
        > {
  $$ItemPricesTableTableManager(_$AppDatabase db, $ItemPricesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemPricesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemPricesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemPricesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<int> price = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemPricesCompanion(
                key: key,
                price: price,
                date: date,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required int price,
                required DateTime date,
                Value<int> rowid = const Value.absent(),
              }) => ItemPricesCompanion.insert(
                key: key,
                price: price,
                date: date,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItemPricesTable, ItemPrice>(table),
                  BaseReferences<_$AppDatabase, $ItemPricesTable, ItemPrice>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ItemPricesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemPricesTable,
      ItemPrice,
      $$ItemPricesTableFilterComposer,
      $$ItemPricesTableOrderingComposer,
      $$ItemPricesTableAnnotationComposer,
      $$ItemPricesTableCreateCompanionBuilder,
      $$ItemPricesTableUpdateCompanionBuilder,
      (ItemPrice, BaseReferences<_$AppDatabase, $ItemPricesTable, ItemPrice>),
      ItemPrice,
      PrefetchHooks Function()
    >;
typedef $$SavingPlansTableCreateCompanionBuilder =
    SavingPlansCompanion Function({Value<int> id, required int monthly});
typedef $$SavingPlansTableUpdateCompanionBuilder =
    SavingPlansCompanion Function({Value<int> id, Value<int> monthly});

class $$SavingPlansTableFilterComposer
    extends Composer<_$AppDatabase, $SavingPlansTable> {
  $$SavingPlansTableFilterComposer({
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

  ColumnFilters<int> get monthly => $composableBuilder(
    column: $table.monthly,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SavingPlansTableOrderingComposer
    extends Composer<_$AppDatabase, $SavingPlansTable> {
  $$SavingPlansTableOrderingComposer({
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

  ColumnOrderings<int> get monthly => $composableBuilder(
    column: $table.monthly,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavingPlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavingPlansTable> {
  $$SavingPlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get monthly =>
      $composableBuilder(column: $table.monthly, builder: (column) => column);
}

class $$SavingPlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavingPlansTable,
          SavingPlan,
          $$SavingPlansTableFilterComposer,
          $$SavingPlansTableOrderingComposer,
          $$SavingPlansTableAnnotationComposer,
          $$SavingPlansTableCreateCompanionBuilder,
          $$SavingPlansTableUpdateCompanionBuilder,
          (
            SavingPlan,
            BaseReferences<_$AppDatabase, $SavingPlansTable, SavingPlan>,
          ),
          SavingPlan,
          PrefetchHooks Function()
        > {
  $$SavingPlansTableTableManager(_$AppDatabase db, $SavingPlansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavingPlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavingPlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavingPlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> monthly = const Value.absent(),
          }) => SavingPlansCompanion(id: id, monthly: monthly),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int monthly,
          }) => SavingPlansCompanion.insert(id: id, monthly: monthly),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavingPlansTable, SavingPlan>(table),
                  BaseReferences<_$AppDatabase, $SavingPlansTable, SavingPlan>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavingPlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavingPlansTable,
      SavingPlan,
      $$SavingPlansTableFilterComposer,
      $$SavingPlansTableOrderingComposer,
      $$SavingPlansTableAnnotationComposer,
      $$SavingPlansTableCreateCompanionBuilder,
      $$SavingPlansTableUpdateCompanionBuilder,
      (
        SavingPlan,
        BaseReferences<_$AppDatabase, $SavingPlansTable, SavingPlan>,
      ),
      SavingPlan,
      PrefetchHooks Function()
    >;
typedef $$InvestmentSalesTableCreateCompanionBuilder =
    InvestmentSalesCompanion Function({
      Value<int> id,
      required int amount,
      required DateTime date,
      required InvestmentKind kind,
      Value<CoinType?> coinType,
      Value<int?> coinSoot,
      Value<String> name,
      required double quantity,
      Value<String> note,
      Value<String?> description,
      Value<DateTime?> enteredAt,
    });
typedef $$InvestmentSalesTableUpdateCompanionBuilder =
    InvestmentSalesCompanion Function({
      Value<int> id,
      Value<int> amount,
      Value<DateTime> date,
      Value<InvestmentKind> kind,
      Value<CoinType?> coinType,
      Value<int?> coinSoot,
      Value<String> name,
      Value<double> quantity,
      Value<String> note,
      Value<String?> description,
      Value<DateTime?> enteredAt,
    });

class $$InvestmentSalesTableFilterComposer
    extends Composer<_$AppDatabase, $InvestmentSalesTable> {
  $$InvestmentSalesTableFilterComposer({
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

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<InvestmentKind, InvestmentKind, int>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<CoinType?, CoinType, int> get coinType =>
      $composableBuilder(
        column: $table.coinType,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get coinSoot => $composableBuilder(
    column: $table.coinSoot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get enteredAt => $composableBuilder(
    column: $table.enteredAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InvestmentSalesTableOrderingComposer
    extends Composer<_$AppDatabase, $InvestmentSalesTable> {
  $$InvestmentSalesTableOrderingComposer({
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

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get coinType => $composableBuilder(
    column: $table.coinType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get coinSoot => $composableBuilder(
    column: $table.coinSoot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get enteredAt => $composableBuilder(
    column: $table.enteredAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InvestmentSalesTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvestmentSalesTable> {
  $$InvestmentSalesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumnWithTypeConverter<InvestmentKind, int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CoinType?, int> get coinType =>
      $composableBuilder(column: $table.coinType, builder: (column) => column);

  GeneratedColumn<int> get coinSoot =>
      $composableBuilder(column: $table.coinSoot, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get enteredAt =>
      $composableBuilder(column: $table.enteredAt, builder: (column) => column);
}

class $$InvestmentSalesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InvestmentSalesTable,
          InvestmentSale,
          $$InvestmentSalesTableFilterComposer,
          $$InvestmentSalesTableOrderingComposer,
          $$InvestmentSalesTableAnnotationComposer,
          $$InvestmentSalesTableCreateCompanionBuilder,
          $$InvestmentSalesTableUpdateCompanionBuilder,
          (
            InvestmentSale,
            BaseReferences<
              _$AppDatabase,
              $InvestmentSalesTable,
              InvestmentSale
            >,
          ),
          InvestmentSale,
          PrefetchHooks Function()
        > {
  $$InvestmentSalesTableTableManager(
    _$AppDatabase db,
    $InvestmentSalesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvestmentSalesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvestmentSalesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvestmentSalesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<InvestmentKind> kind = const Value.absent(),
                Value<CoinType?> coinType = const Value.absent(),
                Value<int?> coinSoot = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<DateTime?> enteredAt = const Value.absent(),
              }) => InvestmentSalesCompanion(
                id: id,
                amount: amount,
                date: date,
                kind: kind,
                coinType: coinType,
                coinSoot: coinSoot,
                name: name,
                quantity: quantity,
                note: note,
                description: description,
                enteredAt: enteredAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int amount,
                required DateTime date,
                required InvestmentKind kind,
                Value<CoinType?> coinType = const Value.absent(),
                Value<int?> coinSoot = const Value.absent(),
                Value<String> name = const Value.absent(),
                required double quantity,
                Value<String> note = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<DateTime?> enteredAt = const Value.absent(),
              }) => InvestmentSalesCompanion.insert(
                id: id,
                amount: amount,
                date: date,
                kind: kind,
                coinType: coinType,
                coinSoot: coinSoot,
                name: name,
                quantity: quantity,
                note: note,
                description: description,
                enteredAt: enteredAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InvestmentSalesTable, InvestmentSale>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $InvestmentSalesTable,
                    InvestmentSale
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InvestmentSalesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InvestmentSalesTable,
      InvestmentSale,
      $$InvestmentSalesTableFilterComposer,
      $$InvestmentSalesTableOrderingComposer,
      $$InvestmentSalesTableAnnotationComposer,
      $$InvestmentSalesTableCreateCompanionBuilder,
      $$InvestmentSalesTableUpdateCompanionBuilder,
      (
        InvestmentSale,
        BaseReferences<_$AppDatabase, $InvestmentSalesTable, InvestmentSale>,
      ),
      InvestmentSale,
      PrefetchHooks Function()
    >;
typedef $$InvestmentTopUpsTableCreateCompanionBuilder =
    InvestmentTopUpsCompanion Function({
      Value<int> id,
      required int investmentId,
      required int amount,
      required DateTime date,
      Value<double?> quantity,
      Value<DateTime?> enteredAt,
    });
typedef $$InvestmentTopUpsTableUpdateCompanionBuilder =
    InvestmentTopUpsCompanion Function({
      Value<int> id,
      Value<int> investmentId,
      Value<int> amount,
      Value<DateTime> date,
      Value<double?> quantity,
      Value<DateTime?> enteredAt,
    });

final class $$InvestmentTopUpsTableReferences
    extends
        BaseReferences<_$AppDatabase, $InvestmentTopUpsTable, InvestmentTopUp> {
  $$InvestmentTopUpsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $InvestmentsTable _investmentIdTable(_$AppDatabase db) => db
      .investments
      .createAlias('investment_top_ups__investment_id__investments__id');

  $$InvestmentsTableProcessedTableManager get investmentId {
    final $_column = $_itemColumn<int>('investment_id')!;

    final manager = $$InvestmentsTableTableManager(
      $_db,
      $_db.investments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_investmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InvestmentTopUpsTableFilterComposer
    extends Composer<_$AppDatabase, $InvestmentTopUpsTable> {
  $$InvestmentTopUpsTableFilterComposer({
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

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get enteredAt => $composableBuilder(
    column: $table.enteredAt,
    builder: (column) => ColumnFilters(column),
  );

  $$InvestmentsTableFilterComposer get investmentId {
    final $$InvestmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.investmentId,
      referencedTable: $db.investments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvestmentsTableFilterComposer(
            $db: $db,
            $table: $db.investments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvestmentTopUpsTableOrderingComposer
    extends Composer<_$AppDatabase, $InvestmentTopUpsTable> {
  $$InvestmentTopUpsTableOrderingComposer({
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

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get enteredAt => $composableBuilder(
    column: $table.enteredAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$InvestmentsTableOrderingComposer get investmentId {
    final $$InvestmentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.investmentId,
      referencedTable: $db.investments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvestmentsTableOrderingComposer(
            $db: $db,
            $table: $db.investments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvestmentTopUpsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvestmentTopUpsTable> {
  $$InvestmentTopUpsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<DateTime> get enteredAt =>
      $composableBuilder(column: $table.enteredAt, builder: (column) => column);

  $$InvestmentsTableAnnotationComposer get investmentId {
    final $$InvestmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.investmentId,
      referencedTable: $db.investments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvestmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.investments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvestmentTopUpsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InvestmentTopUpsTable,
          InvestmentTopUp,
          $$InvestmentTopUpsTableFilterComposer,
          $$InvestmentTopUpsTableOrderingComposer,
          $$InvestmentTopUpsTableAnnotationComposer,
          $$InvestmentTopUpsTableCreateCompanionBuilder,
          $$InvestmentTopUpsTableUpdateCompanionBuilder,
          (InvestmentTopUp, $$InvestmentTopUpsTableReferences),
          InvestmentTopUp,
          PrefetchHooks Function({bool investmentId})
        > {
  $$InvestmentTopUpsTableTableManager(
    _$AppDatabase db,
    $InvestmentTopUpsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvestmentTopUpsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvestmentTopUpsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvestmentTopUpsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> investmentId = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<double?> quantity = const Value.absent(),
                Value<DateTime?> enteredAt = const Value.absent(),
              }) => InvestmentTopUpsCompanion(
                id: id,
                investmentId: investmentId,
                amount: amount,
                date: date,
                quantity: quantity,
                enteredAt: enteredAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int investmentId,
                required int amount,
                required DateTime date,
                Value<double?> quantity = const Value.absent(),
                Value<DateTime?> enteredAt = const Value.absent(),
              }) => InvestmentTopUpsCompanion.insert(
                id: id,
                investmentId: investmentId,
                amount: amount,
                date: date,
                quantity: quantity,
                enteredAt: enteredAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InvestmentTopUpsTable, InvestmentTopUp>(table),
                  $$InvestmentTopUpsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({investmentId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (investmentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.investmentId,
                        referencedTable: $$InvestmentTopUpsTableReferences
                            ._investmentIdTable(db),
                        referencedColumn: $$InvestmentTopUpsTableReferences
                            ._investmentIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$InvestmentTopUpsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InvestmentTopUpsTable,
      InvestmentTopUp,
      $$InvestmentTopUpsTableFilterComposer,
      $$InvestmentTopUpsTableOrderingComposer,
      $$InvestmentTopUpsTableAnnotationComposer,
      $$InvestmentTopUpsTableCreateCompanionBuilder,
      $$InvestmentTopUpsTableUpdateCompanionBuilder,
      (InvestmentTopUp, $$InvestmentTopUpsTableReferences),
      InvestmentTopUp,
      PrefetchHooks Function({bool investmentId})
    >;
typedef $$NoticesTableCreateCompanionBuilder = NoticesCompanion Function({
  required String key,
  Value<int> rowid,
});
typedef $$NoticesTableUpdateCompanionBuilder = NoticesCompanion Function({
  Value<String> key,
  Value<int> rowid,
});

class $$NoticesTableFilterComposer
    extends Composer<_$AppDatabase, $NoticesTable> {
  $$NoticesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NoticesTableOrderingComposer
    extends Composer<_$AppDatabase, $NoticesTable> {
  $$NoticesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NoticesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NoticesTable> {
  $$NoticesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);
}

class $$NoticesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NoticesTable,
          Notice,
          $$NoticesTableFilterComposer,
          $$NoticesTableOrderingComposer,
          $$NoticesTableAnnotationComposer,
          $$NoticesTableCreateCompanionBuilder,
          $$NoticesTableUpdateCompanionBuilder,
          (Notice, BaseReferences<_$AppDatabase, $NoticesTable, Notice>),
          Notice,
          PrefetchHooks Function()
        > {
  $$NoticesTableTableManager(_$AppDatabase db, $NoticesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NoticesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NoticesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NoticesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => NoticesCompanion(key: key, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            Value<int> rowid = const Value.absent(),
          }) => NoticesCompanion.insert(key: key, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NoticesTable, Notice>(table),
                  BaseReferences<_$AppDatabase, $NoticesTable, Notice>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NoticesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NoticesTable,
      Notice,
      $$NoticesTableFilterComposer,
      $$NoticesTableOrderingComposer,
      $$NoticesTableAnnotationComposer,
      $$NoticesTableCreateCompanionBuilder,
      $$NoticesTableUpdateCompanionBuilder,
      (Notice, BaseReferences<_$AppDatabase, $NoticesTable, Notice>),
      Notice,
      PrefetchHooks Function()
    >;
typedef $$InvestmentPaymentsTableCreateCompanionBuilder =
    InvestmentPaymentsCompanion Function({
      Value<int> id,
      required int debtId,
      required int amount,
      required DateTime date,
      Value<String> note,
      Value<bool?> beforeSchedule,
      Value<DateTime?> enteredAt,
    });
typedef $$InvestmentPaymentsTableUpdateCompanionBuilder =
    InvestmentPaymentsCompanion Function({
      Value<int> id,
      Value<int> debtId,
      Value<int> amount,
      Value<DateTime> date,
      Value<String> note,
      Value<bool?> beforeSchedule,
      Value<DateTime?> enteredAt,
    });

final class $$InvestmentPaymentsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $InvestmentPaymentsTable,
          InvestmentPayment
        > {
  $$InvestmentPaymentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DebtsTable _debtIdTable(_$AppDatabase db) =>
      db.debts.createAlias('investment_payments__debt_id__debts__id');

  $$DebtsTableProcessedTableManager get debtId {
    final $_column = $_itemColumn<int>('debt_id')!;

    final manager = $$DebtsTableTableManager(
      $_db,
      $_db.debts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_debtIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InvestmentPaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $InvestmentPaymentsTable> {
  $$InvestmentPaymentsTableFilterComposer({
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

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get beforeSchedule => $composableBuilder(
    column: $table.beforeSchedule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get enteredAt => $composableBuilder(
    column: $table.enteredAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DebtsTableFilterComposer get debtId {
    final $$DebtsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.debtId,
      referencedTable: $db.debts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DebtsTableFilterComposer(
            $db: $db,
            $table: $db.debts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvestmentPaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $InvestmentPaymentsTable> {
  $$InvestmentPaymentsTableOrderingComposer({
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

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get beforeSchedule => $composableBuilder(
    column: $table.beforeSchedule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get enteredAt => $composableBuilder(
    column: $table.enteredAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DebtsTableOrderingComposer get debtId {
    final $$DebtsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.debtId,
      referencedTable: $db.debts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DebtsTableOrderingComposer(
            $db: $db,
            $table: $db.debts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvestmentPaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvestmentPaymentsTable> {
  $$InvestmentPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<bool> get beforeSchedule => $composableBuilder(
    column: $table.beforeSchedule,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get enteredAt =>
      $composableBuilder(column: $table.enteredAt, builder: (column) => column);

  $$DebtsTableAnnotationComposer get debtId {
    final $$DebtsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.debtId,
      referencedTable: $db.debts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DebtsTableAnnotationComposer(
            $db: $db,
            $table: $db.debts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvestmentPaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InvestmentPaymentsTable,
          InvestmentPayment,
          $$InvestmentPaymentsTableFilterComposer,
          $$InvestmentPaymentsTableOrderingComposer,
          $$InvestmentPaymentsTableAnnotationComposer,
          $$InvestmentPaymentsTableCreateCompanionBuilder,
          $$InvestmentPaymentsTableUpdateCompanionBuilder,
          (InvestmentPayment, $$InvestmentPaymentsTableReferences),
          InvestmentPayment,
          PrefetchHooks Function({bool debtId})
        > {
  $$InvestmentPaymentsTableTableManager(
    _$AppDatabase db,
    $InvestmentPaymentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvestmentPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvestmentPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvestmentPaymentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> debtId = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<bool?> beforeSchedule = const Value.absent(),
                Value<DateTime?> enteredAt = const Value.absent(),
              }) => InvestmentPaymentsCompanion(
                id: id,
                debtId: debtId,
                amount: amount,
                date: date,
                note: note,
                beforeSchedule: beforeSchedule,
                enteredAt: enteredAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int debtId,
                required int amount,
                required DateTime date,
                Value<String> note = const Value.absent(),
                Value<bool?> beforeSchedule = const Value.absent(),
                Value<DateTime?> enteredAt = const Value.absent(),
              }) => InvestmentPaymentsCompanion.insert(
                id: id,
                debtId: debtId,
                amount: amount,
                date: date,
                note: note,
                beforeSchedule: beforeSchedule,
                enteredAt: enteredAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InvestmentPaymentsTable, InvestmentPayment>(
                    table,
                  ),
                  $$InvestmentPaymentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({debtId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (debtId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.debtId,
                        referencedTable: $$InvestmentPaymentsTableReferences
                            ._debtIdTable(db),
                        referencedColumn: $$InvestmentPaymentsTableReferences
                            ._debtIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$InvestmentPaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InvestmentPaymentsTable,
      InvestmentPayment,
      $$InvestmentPaymentsTableFilterComposer,
      $$InvestmentPaymentsTableOrderingComposer,
      $$InvestmentPaymentsTableAnnotationComposer,
      $$InvestmentPaymentsTableCreateCompanionBuilder,
      $$InvestmentPaymentsTableUpdateCompanionBuilder,
      (InvestmentPayment, $$InvestmentPaymentsTableReferences),
      InvestmentPayment,
      PrefetchHooks Function({bool debtId})
    >;
typedef $$OutingPeopleTableCreateCompanionBuilder =
    OutingPeopleCompanion Function({
      Value<int> id,
      required int outingId,
      required String name,
      required bool isMe,
    });
typedef $$OutingPeopleTableUpdateCompanionBuilder =
    OutingPeopleCompanion Function({
      Value<int> id,
      Value<int> outingId,
      Value<String> name,
      Value<bool> isMe,
    });

final class $$OutingPeopleTableReferences
    extends BaseReferences<_$AppDatabase, $OutingPeopleTable, OutingPerson> {
  $$OutingPeopleTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OutingsTable _outingIdTable(_$AppDatabase db) =>
      db.outings.createAlias('outing_people__outing_id__outings__id');

  $$OutingsTableProcessedTableManager get outingId {
    final $_column = $_itemColumn<int>('outing_id')!;

    final manager = $$OutingsTableTableManager(
      $_db,
      $_db.outings,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_outingIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ClaimsTable, List<Claim>> _claimsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.claims,
    aliasName: 'outing_people__id__claims__outing_person_id',
  );

  $$ClaimsTableProcessedTableManager get claimsRefs {
    final manager = $$ClaimsTableTableManager(
      $_db,
      $_db.claims,
    ).filter((f) => f.outingPersonId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_claimsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$OutingCostsTable, List<OutingCost>>
  _outingCostsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.outingCosts,
    aliasName: 'outing_people__id__outing_costs__payer_id',
  );

  $$OutingCostsTableProcessedTableManager get outingCostsRefs {
    final manager = $$OutingCostsTableTableManager(
      $_db,
      $_db.outingCosts,
    ).filter((f) => f.payerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_outingCostsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$OutingSharesTable, List<OutingShare>>
  _outingSharesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.outingShares,
    aliasName: 'outing_people__id__outing_shares__person_id',
  );

  $$OutingSharesTableProcessedTableManager get outingSharesRefs {
    final manager = $$OutingSharesTableTableManager(
      $_db,
      $_db.outingShares,
    ).filter((f) => f.personId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_outingSharesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OutingPeopleTableFilterComposer
    extends Composer<_$AppDatabase, $OutingPeopleTable> {
  $$OutingPeopleTableFilterComposer({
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

  ColumnFilters<bool> get isMe => $composableBuilder(
    column: $table.isMe,
    builder: (column) => ColumnFilters(column),
  );

  $$OutingsTableFilterComposer get outingId {
    final $$OutingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outingId,
      referencedTable: $db.outings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingsTableFilterComposer(
            $db: $db,
            $table: $db.outings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> claimsRefs(
    Expression<bool> Function($$ClaimsTableFilterComposer f) f,
  ) {
    final $$ClaimsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.claims,
      getReferencedColumn: (t) => t.outingPersonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClaimsTableFilterComposer(
            $db: $db,
            $table: $db.claims,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> outingCostsRefs(
    Expression<bool> Function($$OutingCostsTableFilterComposer f) f,
  ) {
    final $$OutingCostsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outingCosts,
      getReferencedColumn: (t) => t.payerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingCostsTableFilterComposer(
            $db: $db,
            $table: $db.outingCosts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> outingSharesRefs(
    Expression<bool> Function($$OutingSharesTableFilterComposer f) f,
  ) {
    final $$OutingSharesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outingShares,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingSharesTableFilterComposer(
            $db: $db,
            $table: $db.outingShares,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OutingPeopleTableOrderingComposer
    extends Composer<_$AppDatabase, $OutingPeopleTable> {
  $$OutingPeopleTableOrderingComposer({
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

  ColumnOrderings<bool> get isMe => $composableBuilder(
    column: $table.isMe,
    builder: (column) => ColumnOrderings(column),
  );

  $$OutingsTableOrderingComposer get outingId {
    final $$OutingsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outingId,
      referencedTable: $db.outings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingsTableOrderingComposer(
            $db: $db,
            $table: $db.outings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutingPeopleTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutingPeopleTable> {
  $$OutingPeopleTableAnnotationComposer({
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

  GeneratedColumn<bool> get isMe =>
      $composableBuilder(column: $table.isMe, builder: (column) => column);

  $$OutingsTableAnnotationComposer get outingId {
    final $$OutingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outingId,
      referencedTable: $db.outings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingsTableAnnotationComposer(
            $db: $db,
            $table: $db.outings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> claimsRefs<T extends Object>(
    Expression<T> Function($$ClaimsTableAnnotationComposer a) f,
  ) {
    final $$ClaimsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.claims,
      getReferencedColumn: (t) => t.outingPersonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClaimsTableAnnotationComposer(
            $db: $db,
            $table: $db.claims,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> outingCostsRefs<T extends Object>(
    Expression<T> Function($$OutingCostsTableAnnotationComposer a) f,
  ) {
    final $$OutingCostsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outingCosts,
      getReferencedColumn: (t) => t.payerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingCostsTableAnnotationComposer(
            $db: $db,
            $table: $db.outingCosts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> outingSharesRefs<T extends Object>(
    Expression<T> Function($$OutingSharesTableAnnotationComposer a) f,
  ) {
    final $$OutingSharesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outingShares,
      getReferencedColumn: (t) => t.personId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingSharesTableAnnotationComposer(
            $db: $db,
            $table: $db.outingShares,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OutingPeopleTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutingPeopleTable,
          OutingPerson,
          $$OutingPeopleTableFilterComposer,
          $$OutingPeopleTableOrderingComposer,
          $$OutingPeopleTableAnnotationComposer,
          $$OutingPeopleTableCreateCompanionBuilder,
          $$OutingPeopleTableUpdateCompanionBuilder,
          (OutingPerson, $$OutingPeopleTableReferences),
          OutingPerson,
          PrefetchHooks Function({
            bool outingId,
            bool claimsRefs,
            bool outingCostsRefs,
            bool outingSharesRefs,
          })
        > {
  $$OutingPeopleTableTableManager(_$AppDatabase db, $OutingPeopleTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutingPeopleTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutingPeopleTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutingPeopleTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> outingId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isMe = const Value.absent(),
              }) => OutingPeopleCompanion(
                id: id,
                outingId: outingId,
                name: name,
                isMe: isMe,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int outingId,
                required String name,
                required bool isMe,
              }) => OutingPeopleCompanion.insert(
                id: id,
                outingId: outingId,
                name: name,
                isMe: isMe,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutingPeopleTable, OutingPerson>(table),
                  $$OutingPeopleTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                outingId = false,
                claimsRefs = false,
                outingCostsRefs = false,
                outingSharesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (claimsRefs) db.claims,
                    if (outingCostsRefs) db.outingCosts,
                    if (outingSharesRefs) db.outingShares,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (outingId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.outingId,
                            referencedTable: $$OutingPeopleTableReferences
                                ._outingIdTable(db),
                            referencedColumn: $$OutingPeopleTableReferences
                                ._outingIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (claimsRefs)
                        await $_getPrefetchedData<
                          OutingPerson,
                          $OutingPeopleTable,
                          Claim
                        >(
                          currentTable: table,
                          referencedTable: $$OutingPeopleTableReferences
                              ._claimsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OutingPeopleTableReferences(
                                db,
                                table,
                                p0,
                              ).claimsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.outingPersonId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (outingCostsRefs)
                        await $_getPrefetchedData<
                          OutingPerson,
                          $OutingPeopleTable,
                          OutingCost
                        >(
                          currentTable: table,
                          referencedTable: $$OutingPeopleTableReferences
                              ._outingCostsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OutingPeopleTableReferences(
                                db,
                                table,
                                p0,
                              ).outingCostsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.payerId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (outingSharesRefs)
                        await $_getPrefetchedData<
                          OutingPerson,
                          $OutingPeopleTable,
                          OutingShare
                        >(
                          currentTable: table,
                          referencedTable: $$OutingPeopleTableReferences
                              ._outingSharesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OutingPeopleTableReferences(
                                db,
                                table,
                                p0,
                              ).outingSharesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.personId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$OutingPeopleTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutingPeopleTable,
      OutingPerson,
      $$OutingPeopleTableFilterComposer,
      $$OutingPeopleTableOrderingComposer,
      $$OutingPeopleTableAnnotationComposer,
      $$OutingPeopleTableCreateCompanionBuilder,
      $$OutingPeopleTableUpdateCompanionBuilder,
      (OutingPerson, $$OutingPeopleTableReferences),
      OutingPerson,
      PrefetchHooks Function({
        bool outingId,
        bool claimsRefs,
        bool outingCostsRefs,
        bool outingSharesRefs,
      })
    >;
typedef $$ClaimsTableCreateCompanionBuilder = ClaimsCompanion Function({
  Value<int> id,
  required String person,
  required ClaimDirection direction,
  required int amount,
  required DateTime date,
  Value<String> note,
  Value<int?> outingPersonId,
});
typedef $$ClaimsTableUpdateCompanionBuilder = ClaimsCompanion Function({
  Value<int> id,
  Value<String> person,
  Value<ClaimDirection> direction,
  Value<int> amount,
  Value<DateTime> date,
  Value<String> note,
  Value<int?> outingPersonId,
});

final class $$ClaimsTableReferences
    extends BaseReferences<_$AppDatabase, $ClaimsTable, Claim> {
  $$ClaimsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OutingPeopleTable _outingPersonIdTable(_$AppDatabase db) => db
      .outingPeople
      .createAlias('claims__outing_person_id__outing_people__id');

  $$OutingPeopleTableProcessedTableManager? get outingPersonId {
    final $_column = $_itemColumn<int>('outing_person_id');
    if ($_column == null) return null;
    final manager = $$OutingPeopleTableTableManager(
      $_db,
      $_db.outingPeople,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_outingPersonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ClaimPaymentsTable, List<ClaimPayment>>
  _claimPaymentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.claimPayments,
    aliasName: 'claims__id__claim_payments__claim_id',
  );

  $$ClaimPaymentsTableProcessedTableManager get claimPaymentsRefs {
    final manager = $$ClaimPaymentsTableTableManager(
      $_db,
      $_db.claimPayments,
    ).filter((f) => f.claimId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_claimPaymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ClaimsTableFilterComposer
    extends Composer<_$AppDatabase, $ClaimsTable> {
  $$ClaimsTableFilterComposer({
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

  ColumnFilters<String> get person => $composableBuilder(
    column: $table.person,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ClaimDirection, ClaimDirection, int>
  get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$OutingPeopleTableFilterComposer get outingPersonId {
    final $$OutingPeopleTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outingPersonId,
      referencedTable: $db.outingPeople,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingPeopleTableFilterComposer(
            $db: $db,
            $table: $db.outingPeople,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> claimPaymentsRefs(
    Expression<bool> Function($$ClaimPaymentsTableFilterComposer f) f,
  ) {
    final $$ClaimPaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.claimPayments,
      getReferencedColumn: (t) => t.claimId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClaimPaymentsTableFilterComposer(
            $db: $db,
            $table: $db.claimPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ClaimsTableOrderingComposer
    extends Composer<_$AppDatabase, $ClaimsTable> {
  $$ClaimsTableOrderingComposer({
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

  ColumnOrderings<String> get person => $composableBuilder(
    column: $table.person,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get direction => $composableBuilder(
    column: $table.direction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$OutingPeopleTableOrderingComposer get outingPersonId {
    final $$OutingPeopleTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outingPersonId,
      referencedTable: $db.outingPeople,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingPeopleTableOrderingComposer(
            $db: $db,
            $table: $db.outingPeople,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ClaimsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClaimsTable> {
  $$ClaimsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get person =>
      $composableBuilder(column: $table.person, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ClaimDirection, int> get direction =>
      $composableBuilder(column: $table.direction, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$OutingPeopleTableAnnotationComposer get outingPersonId {
    final $$OutingPeopleTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outingPersonId,
      referencedTable: $db.outingPeople,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingPeopleTableAnnotationComposer(
            $db: $db,
            $table: $db.outingPeople,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> claimPaymentsRefs<T extends Object>(
    Expression<T> Function($$ClaimPaymentsTableAnnotationComposer a) f,
  ) {
    final $$ClaimPaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.claimPayments,
      getReferencedColumn: (t) => t.claimId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClaimPaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.claimPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ClaimsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClaimsTable,
          Claim,
          $$ClaimsTableFilterComposer,
          $$ClaimsTableOrderingComposer,
          $$ClaimsTableAnnotationComposer,
          $$ClaimsTableCreateCompanionBuilder,
          $$ClaimsTableUpdateCompanionBuilder,
          (Claim, $$ClaimsTableReferences),
          Claim,
          PrefetchHooks Function({bool outingPersonId, bool claimPaymentsRefs})
        > {
  $$ClaimsTableTableManager(_$AppDatabase db, $ClaimsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClaimsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClaimsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClaimsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> person = const Value.absent(),
                Value<ClaimDirection> direction = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int?> outingPersonId = const Value.absent(),
              }) => ClaimsCompanion(
                id: id,
                person: person,
                direction: direction,
                amount: amount,
                date: date,
                note: note,
                outingPersonId: outingPersonId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String person,
                required ClaimDirection direction,
                required int amount,
                required DateTime date,
                Value<String> note = const Value.absent(),
                Value<int?> outingPersonId = const Value.absent(),
              }) => ClaimsCompanion.insert(
                id: id,
                person: person,
                direction: direction,
                amount: amount,
                date: date,
                note: note,
                outingPersonId: outingPersonId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClaimsTable, Claim>(table),
                  $$ClaimsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({outingPersonId = false, claimPaymentsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (claimPaymentsRefs) db.claimPayments,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (outingPersonId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.outingPersonId,
                            referencedTable: $$ClaimsTableReferences
                                ._outingPersonIdTable(db),
                            referencedColumn: $$ClaimsTableReferences
                                ._outingPersonIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (claimPaymentsRefs)
                        await $_getPrefetchedData<
                          Claim,
                          $ClaimsTable,
                          ClaimPayment
                        >(
                          currentTable: table,
                          referencedTable: $$ClaimsTableReferences
                              ._claimPaymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ClaimsTableReferences(
                                db,
                                table,
                                p0,
                              ).claimPaymentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.claimId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ClaimsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClaimsTable,
      Claim,
      $$ClaimsTableFilterComposer,
      $$ClaimsTableOrderingComposer,
      $$ClaimsTableAnnotationComposer,
      $$ClaimsTableCreateCompanionBuilder,
      $$ClaimsTableUpdateCompanionBuilder,
      (Claim, $$ClaimsTableReferences),
      Claim,
      PrefetchHooks Function({bool outingPersonId, bool claimPaymentsRefs})
    >;
typedef $$ClaimPaymentsTableCreateCompanionBuilder =
    ClaimPaymentsCompanion Function({
      Value<int> id,
      required int claimId,
      required int amount,
      required DateTime date,
    });
typedef $$ClaimPaymentsTableUpdateCompanionBuilder =
    ClaimPaymentsCompanion Function({
      Value<int> id,
      Value<int> claimId,
      Value<int> amount,
      Value<DateTime> date,
    });

final class $$ClaimPaymentsTableReferences
    extends BaseReferences<_$AppDatabase, $ClaimPaymentsTable, ClaimPayment> {
  $$ClaimPaymentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ClaimsTable _claimIdTable(_$AppDatabase db) =>
      db.claims.createAlias('claim_payments__claim_id__claims__id');

  $$ClaimsTableProcessedTableManager get claimId {
    final $_column = $_itemColumn<int>('claim_id')!;

    final manager = $$ClaimsTableTableManager(
      $_db,
      $_db.claims,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_claimIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ClaimPaymentsTableFilterComposer
    extends Composer<_$AppDatabase, $ClaimPaymentsTable> {
  $$ClaimPaymentsTableFilterComposer({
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

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  $$ClaimsTableFilterComposer get claimId {
    final $$ClaimsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.claimId,
      referencedTable: $db.claims,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClaimsTableFilterComposer(
            $db: $db,
            $table: $db.claims,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ClaimPaymentsTableOrderingComposer
    extends Composer<_$AppDatabase, $ClaimPaymentsTable> {
  $$ClaimPaymentsTableOrderingComposer({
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

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  $$ClaimsTableOrderingComposer get claimId {
    final $$ClaimsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.claimId,
      referencedTable: $db.claims,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClaimsTableOrderingComposer(
            $db: $db,
            $table: $db.claims,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ClaimPaymentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ClaimPaymentsTable> {
  $$ClaimPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  $$ClaimsTableAnnotationComposer get claimId {
    final $$ClaimsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.claimId,
      referencedTable: $db.claims,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ClaimsTableAnnotationComposer(
            $db: $db,
            $table: $db.claims,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ClaimPaymentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ClaimPaymentsTable,
          ClaimPayment,
          $$ClaimPaymentsTableFilterComposer,
          $$ClaimPaymentsTableOrderingComposer,
          $$ClaimPaymentsTableAnnotationComposer,
          $$ClaimPaymentsTableCreateCompanionBuilder,
          $$ClaimPaymentsTableUpdateCompanionBuilder,
          (ClaimPayment, $$ClaimPaymentsTableReferences),
          ClaimPayment,
          PrefetchHooks Function({bool claimId})
        > {
  $$ClaimPaymentsTableTableManager(_$AppDatabase db, $ClaimPaymentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ClaimPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ClaimPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ClaimPaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> claimId = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
              }) => ClaimPaymentsCompanion(
                id: id,
                claimId: claimId,
                amount: amount,
                date: date,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int claimId,
                required int amount,
                required DateTime date,
              }) => ClaimPaymentsCompanion.insert(
                id: id,
                claimId: claimId,
                amount: amount,
                date: date,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ClaimPaymentsTable, ClaimPayment>(table),
                  $$ClaimPaymentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({claimId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (claimId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.claimId,
                        referencedTable: $$ClaimPaymentsTableReferences
                            ._claimIdTable(db),
                        referencedColumn: $$ClaimPaymentsTableReferences
                            ._claimIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ClaimPaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ClaimPaymentsTable,
      ClaimPayment,
      $$ClaimPaymentsTableFilterComposer,
      $$ClaimPaymentsTableOrderingComposer,
      $$ClaimPaymentsTableAnnotationComposer,
      $$ClaimPaymentsTableCreateCompanionBuilder,
      $$ClaimPaymentsTableUpdateCompanionBuilder,
      (ClaimPayment, $$ClaimPaymentsTableReferences),
      ClaimPayment,
      PrefetchHooks Function({bool claimId})
    >;
typedef $$OutingCostsTableCreateCompanionBuilder =
    OutingCostsCompanion Function({
      Value<int> id,
      required int outingId,
      required int payerId,
      required int amount,
      Value<String> note,
    });
typedef $$OutingCostsTableUpdateCompanionBuilder =
    OutingCostsCompanion Function({
      Value<int> id,
      Value<int> outingId,
      Value<int> payerId,
      Value<int> amount,
      Value<String> note,
    });

final class $$OutingCostsTableReferences
    extends BaseReferences<_$AppDatabase, $OutingCostsTable, OutingCost> {
  $$OutingCostsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OutingsTable _outingIdTable(_$AppDatabase db) =>
      db.outings.createAlias('outing_costs__outing_id__outings__id');

  $$OutingsTableProcessedTableManager get outingId {
    final $_column = $_itemColumn<int>('outing_id')!;

    final manager = $$OutingsTableTableManager(
      $_db,
      $_db.outings,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_outingIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $OutingPeopleTable _payerIdTable(_$AppDatabase db) =>
      db.outingPeople.createAlias('outing_costs__payer_id__outing_people__id');

  $$OutingPeopleTableProcessedTableManager get payerId {
    final $_column = $_itemColumn<int>('payer_id')!;

    final manager = $$OutingPeopleTableTableManager(
      $_db,
      $_db.outingPeople,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_payerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$OutingSharesTable, List<OutingShare>>
  _outingSharesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.outingShares,
    aliasName: 'outing_costs__id__outing_shares__cost_id',
  );

  $$OutingSharesTableProcessedTableManager get outingSharesRefs {
    final manager = $$OutingSharesTableTableManager(
      $_db,
      $_db.outingShares,
    ).filter((f) => f.costId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_outingSharesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OutingCostsTableFilterComposer
    extends Composer<_$AppDatabase, $OutingCostsTable> {
  $$OutingCostsTableFilterComposer({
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

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$OutingsTableFilterComposer get outingId {
    final $$OutingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outingId,
      referencedTable: $db.outings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingsTableFilterComposer(
            $db: $db,
            $table: $db.outings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OutingPeopleTableFilterComposer get payerId {
    final $$OutingPeopleTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.payerId,
      referencedTable: $db.outingPeople,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingPeopleTableFilterComposer(
            $db: $db,
            $table: $db.outingPeople,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> outingSharesRefs(
    Expression<bool> Function($$OutingSharesTableFilterComposer f) f,
  ) {
    final $$OutingSharesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outingShares,
      getReferencedColumn: (t) => t.costId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingSharesTableFilterComposer(
            $db: $db,
            $table: $db.outingShares,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OutingCostsTableOrderingComposer
    extends Composer<_$AppDatabase, $OutingCostsTable> {
  $$OutingCostsTableOrderingComposer({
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

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$OutingsTableOrderingComposer get outingId {
    final $$OutingsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outingId,
      referencedTable: $db.outings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingsTableOrderingComposer(
            $db: $db,
            $table: $db.outings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OutingPeopleTableOrderingComposer get payerId {
    final $$OutingPeopleTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.payerId,
      referencedTable: $db.outingPeople,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingPeopleTableOrderingComposer(
            $db: $db,
            $table: $db.outingPeople,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutingCostsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutingCostsTable> {
  $$OutingCostsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$OutingsTableAnnotationComposer get outingId {
    final $$OutingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.outingId,
      referencedTable: $db.outings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingsTableAnnotationComposer(
            $db: $db,
            $table: $db.outings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OutingPeopleTableAnnotationComposer get payerId {
    final $$OutingPeopleTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.payerId,
      referencedTable: $db.outingPeople,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingPeopleTableAnnotationComposer(
            $db: $db,
            $table: $db.outingPeople,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> outingSharesRefs<T extends Object>(
    Expression<T> Function($$OutingSharesTableAnnotationComposer a) f,
  ) {
    final $$OutingSharesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outingShares,
      getReferencedColumn: (t) => t.costId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingSharesTableAnnotationComposer(
            $db: $db,
            $table: $db.outingShares,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OutingCostsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutingCostsTable,
          OutingCost,
          $$OutingCostsTableFilterComposer,
          $$OutingCostsTableOrderingComposer,
          $$OutingCostsTableAnnotationComposer,
          $$OutingCostsTableCreateCompanionBuilder,
          $$OutingCostsTableUpdateCompanionBuilder,
          (OutingCost, $$OutingCostsTableReferences),
          OutingCost,
          PrefetchHooks Function({
            bool outingId,
            bool payerId,
            bool outingSharesRefs,
          })
        > {
  $$OutingCostsTableTableManager(_$AppDatabase db, $OutingCostsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutingCostsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutingCostsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutingCostsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> outingId = const Value.absent(),
                Value<int> payerId = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String> note = const Value.absent(),
              }) => OutingCostsCompanion(
                id: id,
                outingId: outingId,
                payerId: payerId,
                amount: amount,
                note: note,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int outingId,
                required int payerId,
                required int amount,
                Value<String> note = const Value.absent(),
              }) => OutingCostsCompanion.insert(
                id: id,
                outingId: outingId,
                payerId: payerId,
                amount: amount,
                note: note,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutingCostsTable, OutingCost>(table),
                  $$OutingCostsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({outingId = false, payerId = false, outingSharesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (outingSharesRefs) db.outingShares,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (outingId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.outingId,
                            referencedTable: $$OutingCostsTableReferences
                                ._outingIdTable(db),
                            referencedColumn: $$OutingCostsTableReferences
                                ._outingIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (payerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.payerId,
                            referencedTable: $$OutingCostsTableReferences
                                ._payerIdTable(db),
                            referencedColumn: $$OutingCostsTableReferences
                                ._payerIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (outingSharesRefs)
                        await $_getPrefetchedData<
                          OutingCost,
                          $OutingCostsTable,
                          OutingShare
                        >(
                          currentTable: table,
                          referencedTable: $$OutingCostsTableReferences
                              ._outingSharesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$OutingCostsTableReferences(
                                db,
                                table,
                                p0,
                              ).outingSharesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.costId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$OutingCostsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutingCostsTable,
      OutingCost,
      $$OutingCostsTableFilterComposer,
      $$OutingCostsTableOrderingComposer,
      $$OutingCostsTableAnnotationComposer,
      $$OutingCostsTableCreateCompanionBuilder,
      $$OutingCostsTableUpdateCompanionBuilder,
      (OutingCost, $$OutingCostsTableReferences),
      OutingCost,
      PrefetchHooks Function({
        bool outingId,
        bool payerId,
        bool outingSharesRefs,
      })
    >;
typedef $$OutingSharesTableCreateCompanionBuilder =
    OutingSharesCompanion Function({
      Value<int> id,
      required int costId,
      required int personId,
      Value<int?> amount,
    });
typedef $$OutingSharesTableUpdateCompanionBuilder =
    OutingSharesCompanion Function({
      Value<int> id,
      Value<int> costId,
      Value<int> personId,
      Value<int?> amount,
    });

final class $$OutingSharesTableReferences
    extends BaseReferences<_$AppDatabase, $OutingSharesTable, OutingShare> {
  $$OutingSharesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OutingCostsTable _costIdTable(_$AppDatabase db) =>
      db.outingCosts.createAlias('outing_shares__cost_id__outing_costs__id');

  $$OutingCostsTableProcessedTableManager get costId {
    final $_column = $_itemColumn<int>('cost_id')!;

    final manager = $$OutingCostsTableTableManager(
      $_db,
      $_db.outingCosts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_costIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $OutingPeopleTable _personIdTable(_$AppDatabase db) => db.outingPeople
      .createAlias('outing_shares__person_id__outing_people__id');

  $$OutingPeopleTableProcessedTableManager get personId {
    final $_column = $_itemColumn<int>('person_id')!;

    final manager = $$OutingPeopleTableTableManager(
      $_db,
      $_db.outingPeople,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_personIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OutingSharesTableFilterComposer
    extends Composer<_$AppDatabase, $OutingSharesTable> {
  $$OutingSharesTableFilterComposer({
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

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  $$OutingCostsTableFilterComposer get costId {
    final $$OutingCostsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.costId,
      referencedTable: $db.outingCosts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingCostsTableFilterComposer(
            $db: $db,
            $table: $db.outingCosts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OutingPeopleTableFilterComposer get personId {
    final $$OutingPeopleTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.outingPeople,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingPeopleTableFilterComposer(
            $db: $db,
            $table: $db.outingPeople,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutingSharesTableOrderingComposer
    extends Composer<_$AppDatabase, $OutingSharesTable> {
  $$OutingSharesTableOrderingComposer({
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

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  $$OutingCostsTableOrderingComposer get costId {
    final $$OutingCostsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.costId,
      referencedTable: $db.outingCosts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingCostsTableOrderingComposer(
            $db: $db,
            $table: $db.outingCosts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OutingPeopleTableOrderingComposer get personId {
    final $$OutingPeopleTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.outingPeople,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingPeopleTableOrderingComposer(
            $db: $db,
            $table: $db.outingPeople,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutingSharesTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutingSharesTable> {
  $$OutingSharesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  $$OutingCostsTableAnnotationComposer get costId {
    final $$OutingCostsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.costId,
      referencedTable: $db.outingCosts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingCostsTableAnnotationComposer(
            $db: $db,
            $table: $db.outingCosts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$OutingPeopleTableAnnotationComposer get personId {
    final $$OutingPeopleTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.personId,
      referencedTable: $db.outingPeople,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutingPeopleTableAnnotationComposer(
            $db: $db,
            $table: $db.outingPeople,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutingSharesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutingSharesTable,
          OutingShare,
          $$OutingSharesTableFilterComposer,
          $$OutingSharesTableOrderingComposer,
          $$OutingSharesTableAnnotationComposer,
          $$OutingSharesTableCreateCompanionBuilder,
          $$OutingSharesTableUpdateCompanionBuilder,
          (OutingShare, $$OutingSharesTableReferences),
          OutingShare,
          PrefetchHooks Function({bool costId, bool personId})
        > {
  $$OutingSharesTableTableManager(_$AppDatabase db, $OutingSharesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutingSharesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutingSharesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutingSharesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> costId = const Value.absent(),
                Value<int> personId = const Value.absent(),
                Value<int?> amount = const Value.absent(),
              }) => OutingSharesCompanion(
                id: id,
                costId: costId,
                personId: personId,
                amount: amount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int costId,
                required int personId,
                Value<int?> amount = const Value.absent(),
              }) => OutingSharesCompanion.insert(
                id: id,
                costId: costId,
                personId: personId,
                amount: amount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutingSharesTable, OutingShare>(table),
                  $$OutingSharesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({costId = false, personId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (costId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.costId,
                        referencedTable: $$OutingSharesTableReferences
                            ._costIdTable(db),
                        referencedColumn: $$OutingSharesTableReferences
                            ._costIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (personId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.personId,
                        referencedTable: $$OutingSharesTableReferences
                            ._personIdTable(db),
                        referencedColumn: $$OutingSharesTableReferences
                            ._personIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$OutingSharesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutingSharesTable,
      OutingShare,
      $$OutingSharesTableFilterComposer,
      $$OutingSharesTableOrderingComposer,
      $$OutingSharesTableAnnotationComposer,
      $$OutingSharesTableCreateCompanionBuilder,
      $$OutingSharesTableUpdateCompanionBuilder,
      (OutingShare, $$OutingSharesTableReferences),
      OutingShare,
      PrefetchHooks Function({bool costId, bool personId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db, _db.categories);
  $$OutingsTableTableManager get outings =>
      $$OutingsTableTableManager(_db, _db.outings);
  $$GiftsTableTableManager get gifts =>
      $$GiftsTableTableManager(_db, _db.gifts);
  $$InvestmentsTableTableManager get investments =>
      $$InvestmentsTableTableManager(_db, _db.investments);
  $$CreditServicesTableTableManager get creditServices =>
      $$CreditServicesTableTableManager(_db, _db.creditServices);
  $$DebtsTableTableManager get debts =>
      $$DebtsTableTableManager(_db, _db.debts);
  $$GoalsTableTableManager get goals =>
      $$GoalsTableTableManager(_db, _db.goals);
  $$RecurringTransactionsTableTableManager get recurringTransactions =>
      $$RecurringTransactionsTableTableManager(_db, _db.recurringTransactions);
  $$RecurringDuesTableTableManager get recurringDues =>
      $$RecurringDuesTableTableManager(_db, _db.recurringDues);
  $$TransactionEntriesTableTableManager get transactionEntries =>
      $$TransactionEntriesTableTableManager(_db, _db.transactionEntries);
  $$BudgetsTableTableManager get budgets =>
      $$BudgetsTableTableManager(_db, _db.budgets);
  $$ItemPricesTableTableManager get itemPrices =>
      $$ItemPricesTableTableManager(_db, _db.itemPrices);
  $$SavingPlansTableTableManager get savingPlans =>
      $$SavingPlansTableTableManager(_db, _db.savingPlans);
  $$InvestmentSalesTableTableManager get investmentSales =>
      $$InvestmentSalesTableTableManager(_db, _db.investmentSales);
  $$InvestmentTopUpsTableTableManager get investmentTopUps =>
      $$InvestmentTopUpsTableTableManager(_db, _db.investmentTopUps);
  $$NoticesTableTableManager get notices =>
      $$NoticesTableTableManager(_db, _db.notices);
  $$InvestmentPaymentsTableTableManager get investmentPayments =>
      $$InvestmentPaymentsTableTableManager(_db, _db.investmentPayments);
  $$OutingPeopleTableTableManager get outingPeople =>
      $$OutingPeopleTableTableManager(_db, _db.outingPeople);
  $$ClaimsTableTableManager get claims =>
      $$ClaimsTableTableManager(_db, _db.claims);
  $$ClaimPaymentsTableTableManager get claimPayments =>
      $$ClaimPaymentsTableTableManager(_db, _db.claimPayments);
  $$OutingCostsTableTableManager get outingCosts =>
      $$OutingCostsTableTableManager(_db, _db.outingCosts);
  $$OutingSharesTableTableManager get outingShares =>
      $$OutingSharesTableTableManager(_db, _db.outingShares);
}
