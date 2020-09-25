// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// **************************************************************************
// MoorGenerator
// **************************************************************************

// ignore_for_file: unnecessary_brace_in_string_interps, unnecessary_this
class Deck extends DataClass implements Insertable<Deck> {
  final String id;
  final int modified;
  final bool deleted;
  final String title;
  final String languageRef;
  final String languagePsg;
  final String tag;
  final String description;
  final String website;
  final bool published;
  Deck(
      {@required this.id,
      @required this.modified,
      @required this.deleted,
      @required this.title,
      @required this.languageRef,
      @required this.languagePsg,
      this.tag,
      this.description,
      this.website,
      @required this.published});
  factory Deck.fromData(Map<String, dynamic> data, GeneratedDatabase db,
      {String prefix}) {
    final effectivePrefix = prefix ?? '';
    final stringType = db.typeSystem.forDartType<String>();
    final intType = db.typeSystem.forDartType<int>();
    final boolType = db.typeSystem.forDartType<bool>();
    return Deck(
      id: stringType.mapFromDatabaseResponse(data['${effectivePrefix}id']),
      modified:
          intType.mapFromDatabaseResponse(data['${effectivePrefix}modified']),
      deleted:
          boolType.mapFromDatabaseResponse(data['${effectivePrefix}deleted']),
      title:
          stringType.mapFromDatabaseResponse(data['${effectivePrefix}title']),
      languageRef: stringType
          .mapFromDatabaseResponse(data['${effectivePrefix}language_ref']),
      languagePsg: stringType
          .mapFromDatabaseResponse(data['${effectivePrefix}language_psg']),
      tag: stringType.mapFromDatabaseResponse(data['${effectivePrefix}tag']),
      description: stringType
          .mapFromDatabaseResponse(data['${effectivePrefix}description']),
      website:
          stringType.mapFromDatabaseResponse(data['${effectivePrefix}website']),
      published:
          boolType.mapFromDatabaseResponse(data['${effectivePrefix}published']),
    );
  }
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || id != null) {
      map['id'] = Variable<String>(id);
    }
    if (!nullToAbsent || modified != null) {
      map['modified'] = Variable<int>(modified);
    }
    if (!nullToAbsent || deleted != null) {
      map['deleted'] = Variable<bool>(deleted);
    }
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || languageRef != null) {
      map['language_ref'] = Variable<String>(languageRef);
    }
    if (!nullToAbsent || languagePsg != null) {
      map['language_psg'] = Variable<String>(languagePsg);
    }
    if (!nullToAbsent || tag != null) {
      map['tag'] = Variable<String>(tag);
    }
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || website != null) {
      map['website'] = Variable<String>(website);
    }
    if (!nullToAbsent || published != null) {
      map['published'] = Variable<bool>(published);
    }
    return map;
  }

  DecksCompanion toCompanion(bool nullToAbsent) {
    return DecksCompanion(
      id: id == null && nullToAbsent ? const Value.absent() : Value(id),
      modified: modified == null && nullToAbsent
          ? const Value.absent()
          : Value(modified),
      deleted: deleted == null && nullToAbsent
          ? const Value.absent()
          : Value(deleted),
      title:
          title == null && nullToAbsent ? const Value.absent() : Value(title),
      languageRef: languageRef == null && nullToAbsent
          ? const Value.absent()
          : Value(languageRef),
      languagePsg: languagePsg == null && nullToAbsent
          ? const Value.absent()
          : Value(languagePsg),
      tag: tag == null && nullToAbsent ? const Value.absent() : Value(tag),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      website: website == null && nullToAbsent
          ? const Value.absent()
          : Value(website),
      published: published == null && nullToAbsent
          ? const Value.absent()
          : Value(published),
    );
  }

  factory Deck.fromJson(Map<String, dynamic> json,
      {ValueSerializer serializer}) {
    serializer ??= moorRuntimeOptions.defaultSerializer;
    return Deck(
      id: serializer.fromJson<String>(json['id']),
      modified: serializer.fromJson<int>(json['modified']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      title: serializer.fromJson<String>(json['title']),
      languageRef: serializer.fromJson<String>(json['languageRef']),
      languagePsg: serializer.fromJson<String>(json['languagePsg']),
      tag: serializer.fromJson<String>(json['tag']),
      description: serializer.fromJson<String>(json['description']),
      website: serializer.fromJson<String>(json['website']),
      published: serializer.fromJson<bool>(json['published']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer serializer}) {
    serializer ??= moorRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'modified': serializer.toJson<int>(modified),
      'deleted': serializer.toJson<bool>(deleted),
      'title': serializer.toJson<String>(title),
      'languageRef': serializer.toJson<String>(languageRef),
      'languagePsg': serializer.toJson<String>(languagePsg),
      'tag': serializer.toJson<String>(tag),
      'description': serializer.toJson<String>(description),
      'website': serializer.toJson<String>(website),
      'published': serializer.toJson<bool>(published),
    };
  }

  Deck copyWith(
          {String id,
          int modified,
          bool deleted,
          String title,
          String languageRef,
          String languagePsg,
          String tag,
          String description,
          String website,
          bool published}) =>
      Deck(
        id: id ?? this.id,
        modified: modified ?? this.modified,
        deleted: deleted ?? this.deleted,
        title: title ?? this.title,
        languageRef: languageRef ?? this.languageRef,
        languagePsg: languagePsg ?? this.languagePsg,
        tag: tag ?? this.tag,
        description: description ?? this.description,
        website: website ?? this.website,
        published: published ?? this.published,
      );
  @override
  String toString() {
    return (StringBuffer('Deck(')
          ..write('id: $id, ')
          ..write('modified: $modified, ')
          ..write('deleted: $deleted, ')
          ..write('title: $title, ')
          ..write('languageRef: $languageRef, ')
          ..write('languagePsg: $languagePsg, ')
          ..write('tag: $tag, ')
          ..write('description: $description, ')
          ..write('website: $website, ')
          ..write('published: $published')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => $mrjf($mrjc(
      id.hashCode,
      $mrjc(
          modified.hashCode,
          $mrjc(
              deleted.hashCode,
              $mrjc(
                  title.hashCode,
                  $mrjc(
                      languageRef.hashCode,
                      $mrjc(
                          languagePsg.hashCode,
                          $mrjc(
                              tag.hashCode,
                              $mrjc(
                                  description.hashCode,
                                  $mrjc(website.hashCode,
                                      published.hashCode))))))))));
  @override
  bool operator ==(dynamic other) =>
      identical(this, other) ||
      (other is Deck &&
          other.id == this.id &&
          other.modified == this.modified &&
          other.deleted == this.deleted &&
          other.title == this.title &&
          other.languageRef == this.languageRef &&
          other.languagePsg == this.languagePsg &&
          other.tag == this.tag &&
          other.description == this.description &&
          other.website == this.website &&
          other.published == this.published);
}

class DecksCompanion extends UpdateCompanion<Deck> {
  final Value<String> id;
  final Value<int> modified;
  final Value<bool> deleted;
  final Value<String> title;
  final Value<String> languageRef;
  final Value<String> languagePsg;
  final Value<String> tag;
  final Value<String> description;
  final Value<String> website;
  final Value<bool> published;
  const DecksCompanion({
    this.id = const Value.absent(),
    this.modified = const Value.absent(),
    this.deleted = const Value.absent(),
    this.title = const Value.absent(),
    this.languageRef = const Value.absent(),
    this.languagePsg = const Value.absent(),
    this.tag = const Value.absent(),
    this.description = const Value.absent(),
    this.website = const Value.absent(),
    this.published = const Value.absent(),
  });
  DecksCompanion.insert({
    @required String id,
    @required int modified,
    this.deleted = const Value.absent(),
    @required String title,
    @required String languageRef,
    @required String languagePsg,
    this.tag = const Value.absent(),
    this.description = const Value.absent(),
    this.website = const Value.absent(),
    this.published = const Value.absent(),
  })  : id = Value(id),
        modified = Value(modified),
        title = Value(title),
        languageRef = Value(languageRef),
        languagePsg = Value(languagePsg);
  static Insertable<Deck> custom({
    Expression<String> id,
    Expression<int> modified,
    Expression<bool> deleted,
    Expression<String> title,
    Expression<String> languageRef,
    Expression<String> languagePsg,
    Expression<String> tag,
    Expression<String> description,
    Expression<String> website,
    Expression<bool> published,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (modified != null) 'modified': modified,
      if (deleted != null) 'deleted': deleted,
      if (title != null) 'title': title,
      if (languageRef != null) 'language_ref': languageRef,
      if (languagePsg != null) 'language_psg': languagePsg,
      if (tag != null) 'tag': tag,
      if (description != null) 'description': description,
      if (website != null) 'website': website,
      if (published != null) 'published': published,
    });
  }

  DecksCompanion copyWith(
      {Value<String> id,
      Value<int> modified,
      Value<bool> deleted,
      Value<String> title,
      Value<String> languageRef,
      Value<String> languagePsg,
      Value<String> tag,
      Value<String> description,
      Value<String> website,
      Value<bool> published}) {
    return DecksCompanion(
      id: id ?? this.id,
      modified: modified ?? this.modified,
      deleted: deleted ?? this.deleted,
      title: title ?? this.title,
      languageRef: languageRef ?? this.languageRef,
      languagePsg: languagePsg ?? this.languagePsg,
      tag: tag ?? this.tag,
      description: description ?? this.description,
      website: website ?? this.website,
      published: published ?? this.published,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (modified.present) {
      map['modified'] = Variable<int>(modified.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (languageRef.present) {
      map['language_ref'] = Variable<String>(languageRef.value);
    }
    if (languagePsg.present) {
      map['language_psg'] = Variable<String>(languagePsg.value);
    }
    if (tag.present) {
      map['tag'] = Variable<String>(tag.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (website.present) {
      map['website'] = Variable<String>(website.value);
    }
    if (published.present) {
      map['published'] = Variable<bool>(published.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DecksCompanion(')
          ..write('id: $id, ')
          ..write('modified: $modified, ')
          ..write('deleted: $deleted, ')
          ..write('title: $title, ')
          ..write('languageRef: $languageRef, ')
          ..write('languagePsg: $languagePsg, ')
          ..write('tag: $tag, ')
          ..write('description: $description, ')
          ..write('website: $website, ')
          ..write('published: $published')
          ..write(')'))
        .toString();
  }
}

class $DecksTable extends Decks with TableInfo<$DecksTable, Deck> {
  final GeneratedDatabase _db;
  final String _alias;
  $DecksTable(this._db, [this._alias]);
  final VerificationMeta _idMeta = const VerificationMeta('id');
  GeneratedTextColumn _id;
  @override
  GeneratedTextColumn get id => _id ??= _constructId();
  GeneratedTextColumn _constructId() {
    return GeneratedTextColumn(
      'id',
      $tableName,
      false,
    );
  }

  final VerificationMeta _modifiedMeta = const VerificationMeta('modified');
  GeneratedIntColumn _modified;
  @override
  GeneratedIntColumn get modified => _modified ??= _constructModified();
  GeneratedIntColumn _constructModified() {
    return GeneratedIntColumn(
      'modified',
      $tableName,
      false,
    );
  }

  final VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  GeneratedBoolColumn _deleted;
  @override
  GeneratedBoolColumn get deleted => _deleted ??= _constructDeleted();
  GeneratedBoolColumn _constructDeleted() {
    return GeneratedBoolColumn('deleted', $tableName, false,
        defaultValue: const Constant(false));
  }

  final VerificationMeta _titleMeta = const VerificationMeta('title');
  GeneratedTextColumn _title;
  @override
  GeneratedTextColumn get title => _title ??= _constructTitle();
  GeneratedTextColumn _constructTitle() {
    return GeneratedTextColumn(
      'title',
      $tableName,
      false,
    );
  }

  final VerificationMeta _languageRefMeta =
      const VerificationMeta('languageRef');
  GeneratedTextColumn _languageRef;
  @override
  GeneratedTextColumn get languageRef =>
      _languageRef ??= _constructLanguageRef();
  GeneratedTextColumn _constructLanguageRef() {
    return GeneratedTextColumn(
      'language_ref',
      $tableName,
      false,
    );
  }

  final VerificationMeta _languagePsgMeta =
      const VerificationMeta('languagePsg');
  GeneratedTextColumn _languagePsg;
  @override
  GeneratedTextColumn get languagePsg =>
      _languagePsg ??= _constructLanguagePsg();
  GeneratedTextColumn _constructLanguagePsg() {
    return GeneratedTextColumn(
      'language_psg',
      $tableName,
      false,
    );
  }

  final VerificationMeta _tagMeta = const VerificationMeta('tag');
  GeneratedTextColumn _tag;
  @override
  GeneratedTextColumn get tag => _tag ??= _constructTag();
  GeneratedTextColumn _constructTag() {
    return GeneratedTextColumn(
      'tag',
      $tableName,
      true,
    );
  }

  final VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  GeneratedTextColumn _description;
  @override
  GeneratedTextColumn get description =>
      _description ??= _constructDescription();
  GeneratedTextColumn _constructDescription() {
    return GeneratedTextColumn(
      'description',
      $tableName,
      true,
    );
  }

  final VerificationMeta _websiteMeta = const VerificationMeta('website');
  GeneratedTextColumn _website;
  @override
  GeneratedTextColumn get website => _website ??= _constructWebsite();
  GeneratedTextColumn _constructWebsite() {
    return GeneratedTextColumn(
      'website',
      $tableName,
      true,
    );
  }

  final VerificationMeta _publishedMeta = const VerificationMeta('published');
  GeneratedBoolColumn _published;
  @override
  GeneratedBoolColumn get published => _published ??= _constructPublished();
  GeneratedBoolColumn _constructPublished() {
    return GeneratedBoolColumn('published', $tableName, false,
        defaultValue: const Constant(false));
  }

  @override
  List<GeneratedColumn> get $columns => [
        id,
        modified,
        deleted,
        title,
        languageRef,
        languagePsg,
        tag,
        description,
        website,
        published
      ];
  @override
  $DecksTable get asDslTable => this;
  @override
  String get $tableName => _alias ?? 'decks';
  @override
  final String actualTableName = 'decks';
  @override
  VerificationContext validateIntegrity(Insertable<Deck> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id'], _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('modified')) {
      context.handle(_modifiedMeta,
          modified.isAcceptableOrUnknown(data['modified'], _modifiedMeta));
    } else if (isInserting) {
      context.missing(_modifiedMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta,
          deleted.isAcceptableOrUnknown(data['deleted'], _deletedMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title'], _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('language_ref')) {
      context.handle(
          _languageRefMeta,
          languageRef.isAcceptableOrUnknown(
              data['language_ref'], _languageRefMeta));
    } else if (isInserting) {
      context.missing(_languageRefMeta);
    }
    if (data.containsKey('language_psg')) {
      context.handle(
          _languagePsgMeta,
          languagePsg.isAcceptableOrUnknown(
              data['language_psg'], _languagePsgMeta));
    } else if (isInserting) {
      context.missing(_languagePsgMeta);
    }
    if (data.containsKey('tag')) {
      context.handle(
          _tagMeta, tag.isAcceptableOrUnknown(data['tag'], _tagMeta));
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description'], _descriptionMeta));
    }
    if (data.containsKey('website')) {
      context.handle(_websiteMeta,
          website.isAcceptableOrUnknown(data['website'], _websiteMeta));
    }
    if (data.containsKey('published')) {
      context.handle(_publishedMeta,
          published.isAcceptableOrUnknown(data['published'], _publishedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Deck map(Map<String, dynamic> data, {String tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : null;
    return Deck.fromData(data, _db, prefix: effectivePrefix);
  }

  @override
  $DecksTable createAlias(String alias) {
    return $DecksTable(_db, alias);
  }
}

class Verse extends DataClass implements Insertable<Verse> {
  final String id;
  final int modified;
  final bool deleted;
  final String reference;
  final String source;
  final String topic;
  final String image;
  final String passage;
  final String committedOn;
  final String recalledOn;
  final String dueOn;
  final int level;
  final String deckId;
  Verse(
      {@required this.id,
      @required this.modified,
      @required this.deleted,
      @required this.reference,
      this.source,
      this.topic,
      this.image,
      @required this.passage,
      this.committedOn,
      this.recalledOn,
      this.dueOn,
      this.level,
      @required this.deckId});
  factory Verse.fromData(Map<String, dynamic> data, GeneratedDatabase db,
      {String prefix}) {
    final effectivePrefix = prefix ?? '';
    final stringType = db.typeSystem.forDartType<String>();
    final intType = db.typeSystem.forDartType<int>();
    final boolType = db.typeSystem.forDartType<bool>();
    return Verse(
      id: stringType.mapFromDatabaseResponse(data['${effectivePrefix}id']),
      modified:
          intType.mapFromDatabaseResponse(data['${effectivePrefix}modified']),
      deleted:
          boolType.mapFromDatabaseResponse(data['${effectivePrefix}deleted']),
      reference: stringType
          .mapFromDatabaseResponse(data['${effectivePrefix}reference']),
      source:
          stringType.mapFromDatabaseResponse(data['${effectivePrefix}source']),
      topic:
          stringType.mapFromDatabaseResponse(data['${effectivePrefix}topic']),
      image:
          stringType.mapFromDatabaseResponse(data['${effectivePrefix}image']),
      passage:
          stringType.mapFromDatabaseResponse(data['${effectivePrefix}passage']),
      committedOn: stringType
          .mapFromDatabaseResponse(data['${effectivePrefix}committed_on']),
      recalledOn: stringType
          .mapFromDatabaseResponse(data['${effectivePrefix}recalled_on']),
      dueOn:
          stringType.mapFromDatabaseResponse(data['${effectivePrefix}due_on']),
      level: intType.mapFromDatabaseResponse(data['${effectivePrefix}level']),
      deckId:
          stringType.mapFromDatabaseResponse(data['${effectivePrefix}deck_id']),
    );
  }
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || id != null) {
      map['id'] = Variable<String>(id);
    }
    if (!nullToAbsent || modified != null) {
      map['modified'] = Variable<int>(modified);
    }
    if (!nullToAbsent || deleted != null) {
      map['deleted'] = Variable<bool>(deleted);
    }
    if (!nullToAbsent || reference != null) {
      map['reference'] = Variable<String>(reference);
    }
    if (!nullToAbsent || source != null) {
      map['source'] = Variable<String>(source);
    }
    if (!nullToAbsent || topic != null) {
      map['topic'] = Variable<String>(topic);
    }
    if (!nullToAbsent || image != null) {
      map['image'] = Variable<String>(image);
    }
    if (!nullToAbsent || passage != null) {
      map['passage'] = Variable<String>(passage);
    }
    if (!nullToAbsent || committedOn != null) {
      map['committed_on'] = Variable<String>(committedOn);
    }
    if (!nullToAbsent || recalledOn != null) {
      map['recalled_on'] = Variable<String>(recalledOn);
    }
    if (!nullToAbsent || dueOn != null) {
      map['due_on'] = Variable<String>(dueOn);
    }
    if (!nullToAbsent || level != null) {
      map['level'] = Variable<int>(level);
    }
    if (!nullToAbsent || deckId != null) {
      map['deck_id'] = Variable<String>(deckId);
    }
    return map;
  }

  VersesCompanion toCompanion(bool nullToAbsent) {
    return VersesCompanion(
      id: id == null && nullToAbsent ? const Value.absent() : Value(id),
      modified: modified == null && nullToAbsent
          ? const Value.absent()
          : Value(modified),
      deleted: deleted == null && nullToAbsent
          ? const Value.absent()
          : Value(deleted),
      reference: reference == null && nullToAbsent
          ? const Value.absent()
          : Value(reference),
      source:
          source == null && nullToAbsent ? const Value.absent() : Value(source),
      topic:
          topic == null && nullToAbsent ? const Value.absent() : Value(topic),
      image:
          image == null && nullToAbsent ? const Value.absent() : Value(image),
      passage: passage == null && nullToAbsent
          ? const Value.absent()
          : Value(passage),
      committedOn: committedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(committedOn),
      recalledOn: recalledOn == null && nullToAbsent
          ? const Value.absent()
          : Value(recalledOn),
      dueOn:
          dueOn == null && nullToAbsent ? const Value.absent() : Value(dueOn),
      level:
          level == null && nullToAbsent ? const Value.absent() : Value(level),
      deckId:
          deckId == null && nullToAbsent ? const Value.absent() : Value(deckId),
    );
  }

  factory Verse.fromJson(Map<String, dynamic> json,
      {ValueSerializer serializer}) {
    serializer ??= moorRuntimeOptions.defaultSerializer;
    return Verse(
      id: serializer.fromJson<String>(json['id']),
      modified: serializer.fromJson<int>(json['modified']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      reference: serializer.fromJson<String>(json['reference']),
      source: serializer.fromJson<String>(json['source']),
      topic: serializer.fromJson<String>(json['topic']),
      image: serializer.fromJson<String>(json['image']),
      passage: serializer.fromJson<String>(json['passage']),
      committedOn: serializer.fromJson<String>(json['committedOn']),
      recalledOn: serializer.fromJson<String>(json['recalledOn']),
      dueOn: serializer.fromJson<String>(json['dueOn']),
      level: serializer.fromJson<int>(json['level']),
      deckId: serializer.fromJson<String>(json['deckId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer serializer}) {
    serializer ??= moorRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'modified': serializer.toJson<int>(modified),
      'deleted': serializer.toJson<bool>(deleted),
      'reference': serializer.toJson<String>(reference),
      'source': serializer.toJson<String>(source),
      'topic': serializer.toJson<String>(topic),
      'image': serializer.toJson<String>(image),
      'passage': serializer.toJson<String>(passage),
      'committedOn': serializer.toJson<String>(committedOn),
      'recalledOn': serializer.toJson<String>(recalledOn),
      'dueOn': serializer.toJson<String>(dueOn),
      'level': serializer.toJson<int>(level),
      'deckId': serializer.toJson<String>(deckId),
    };
  }

  Verse copyWith(
          {String id,
          int modified,
          bool deleted,
          String reference,
          String source,
          String topic,
          String image,
          String passage,
          String committedOn,
          String recalledOn,
          String dueOn,
          int level,
          String deckId}) =>
      Verse(
        id: id ?? this.id,
        modified: modified ?? this.modified,
        deleted: deleted ?? this.deleted,
        reference: reference ?? this.reference,
        source: source ?? this.source,
        topic: topic ?? this.topic,
        image: image ?? this.image,
        passage: passage ?? this.passage,
        committedOn: committedOn ?? this.committedOn,
        recalledOn: recalledOn ?? this.recalledOn,
        dueOn: dueOn ?? this.dueOn,
        level: level ?? this.level,
        deckId: deckId ?? this.deckId,
      );
  @override
  String toString() {
    return (StringBuffer('Verse(')
          ..write('id: $id, ')
          ..write('modified: $modified, ')
          ..write('deleted: $deleted, ')
          ..write('reference: $reference, ')
          ..write('source: $source, ')
          ..write('topic: $topic, ')
          ..write('image: $image, ')
          ..write('passage: $passage, ')
          ..write('committedOn: $committedOn, ')
          ..write('recalledOn: $recalledOn, ')
          ..write('dueOn: $dueOn, ')
          ..write('level: $level, ')
          ..write('deckId: $deckId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => $mrjf($mrjc(
      id.hashCode,
      $mrjc(
          modified.hashCode,
          $mrjc(
              deleted.hashCode,
              $mrjc(
                  reference.hashCode,
                  $mrjc(
                      source.hashCode,
                      $mrjc(
                          topic.hashCode,
                          $mrjc(
                              image.hashCode,
                              $mrjc(
                                  passage.hashCode,
                                  $mrjc(
                                      committedOn.hashCode,
                                      $mrjc(
                                          recalledOn.hashCode,
                                          $mrjc(
                                              dueOn.hashCode,
                                              $mrjc(level.hashCode,
                                                  deckId.hashCode)))))))))))));
  @override
  bool operator ==(dynamic other) =>
      identical(this, other) ||
      (other is Verse &&
          other.id == this.id &&
          other.modified == this.modified &&
          other.deleted == this.deleted &&
          other.reference == this.reference &&
          other.source == this.source &&
          other.topic == this.topic &&
          other.image == this.image &&
          other.passage == this.passage &&
          other.committedOn == this.committedOn &&
          other.recalledOn == this.recalledOn &&
          other.dueOn == this.dueOn &&
          other.level == this.level &&
          other.deckId == this.deckId);
}

class VersesCompanion extends UpdateCompanion<Verse> {
  final Value<String> id;
  final Value<int> modified;
  final Value<bool> deleted;
  final Value<String> reference;
  final Value<String> source;
  final Value<String> topic;
  final Value<String> image;
  final Value<String> passage;
  final Value<String> committedOn;
  final Value<String> recalledOn;
  final Value<String> dueOn;
  final Value<int> level;
  final Value<String> deckId;
  const VersesCompanion({
    this.id = const Value.absent(),
    this.modified = const Value.absent(),
    this.deleted = const Value.absent(),
    this.reference = const Value.absent(),
    this.source = const Value.absent(),
    this.topic = const Value.absent(),
    this.image = const Value.absent(),
    this.passage = const Value.absent(),
    this.committedOn = const Value.absent(),
    this.recalledOn = const Value.absent(),
    this.dueOn = const Value.absent(),
    this.level = const Value.absent(),
    this.deckId = const Value.absent(),
  });
  VersesCompanion.insert({
    @required String id,
    @required int modified,
    this.deleted = const Value.absent(),
    @required String reference,
    this.source = const Value.absent(),
    this.topic = const Value.absent(),
    this.image = const Value.absent(),
    @required String passage,
    this.committedOn = const Value.absent(),
    this.recalledOn = const Value.absent(),
    this.dueOn = const Value.absent(),
    this.level = const Value.absent(),
    @required String deckId,
  })  : id = Value(id),
        modified = Value(modified),
        reference = Value(reference),
        passage = Value(passage),
        deckId = Value(deckId);
  static Insertable<Verse> custom({
    Expression<String> id,
    Expression<int> modified,
    Expression<bool> deleted,
    Expression<String> reference,
    Expression<String> source,
    Expression<String> topic,
    Expression<String> image,
    Expression<String> passage,
    Expression<String> committedOn,
    Expression<String> recalledOn,
    Expression<String> dueOn,
    Expression<int> level,
    Expression<String> deckId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (modified != null) 'modified': modified,
      if (deleted != null) 'deleted': deleted,
      if (reference != null) 'reference': reference,
      if (source != null) 'source': source,
      if (topic != null) 'topic': topic,
      if (image != null) 'image': image,
      if (passage != null) 'passage': passage,
      if (committedOn != null) 'committed_on': committedOn,
      if (recalledOn != null) 'recalled_on': recalledOn,
      if (dueOn != null) 'due_on': dueOn,
      if (level != null) 'level': level,
      if (deckId != null) 'deck_id': deckId,
    });
  }

  VersesCompanion copyWith(
      {Value<String> id,
      Value<int> modified,
      Value<bool> deleted,
      Value<String> reference,
      Value<String> source,
      Value<String> topic,
      Value<String> image,
      Value<String> passage,
      Value<String> committedOn,
      Value<String> recalledOn,
      Value<String> dueOn,
      Value<int> level,
      Value<String> deckId}) {
    return VersesCompanion(
      id: id ?? this.id,
      modified: modified ?? this.modified,
      deleted: deleted ?? this.deleted,
      reference: reference ?? this.reference,
      source: source ?? this.source,
      topic: topic ?? this.topic,
      image: image ?? this.image,
      passage: passage ?? this.passage,
      committedOn: committedOn ?? this.committedOn,
      recalledOn: recalledOn ?? this.recalledOn,
      dueOn: dueOn ?? this.dueOn,
      level: level ?? this.level,
      deckId: deckId ?? this.deckId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (modified.present) {
      map['modified'] = Variable<int>(modified.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (topic.present) {
      map['topic'] = Variable<String>(topic.value);
    }
    if (image.present) {
      map['image'] = Variable<String>(image.value);
    }
    if (passage.present) {
      map['passage'] = Variable<String>(passage.value);
    }
    if (committedOn.present) {
      map['committed_on'] = Variable<String>(committedOn.value);
    }
    if (recalledOn.present) {
      map['recalled_on'] = Variable<String>(recalledOn.value);
    }
    if (dueOn.present) {
      map['due_on'] = Variable<String>(dueOn.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (deckId.present) {
      map['deck_id'] = Variable<String>(deckId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VersesCompanion(')
          ..write('id: $id, ')
          ..write('modified: $modified, ')
          ..write('deleted: $deleted, ')
          ..write('reference: $reference, ')
          ..write('source: $source, ')
          ..write('topic: $topic, ')
          ..write('image: $image, ')
          ..write('passage: $passage, ')
          ..write('committedOn: $committedOn, ')
          ..write('recalledOn: $recalledOn, ')
          ..write('dueOn: $dueOn, ')
          ..write('level: $level, ')
          ..write('deckId: $deckId')
          ..write(')'))
        .toString();
  }
}

class $VersesTable extends Verses with TableInfo<$VersesTable, Verse> {
  final GeneratedDatabase _db;
  final String _alias;
  $VersesTable(this._db, [this._alias]);
  final VerificationMeta _idMeta = const VerificationMeta('id');
  GeneratedTextColumn _id;
  @override
  GeneratedTextColumn get id => _id ??= _constructId();
  GeneratedTextColumn _constructId() {
    return GeneratedTextColumn(
      'id',
      $tableName,
      false,
    );
  }

  final VerificationMeta _modifiedMeta = const VerificationMeta('modified');
  GeneratedIntColumn _modified;
  @override
  GeneratedIntColumn get modified => _modified ??= _constructModified();
  GeneratedIntColumn _constructModified() {
    return GeneratedIntColumn(
      'modified',
      $tableName,
      false,
    );
  }

  final VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  GeneratedBoolColumn _deleted;
  @override
  GeneratedBoolColumn get deleted => _deleted ??= _constructDeleted();
  GeneratedBoolColumn _constructDeleted() {
    return GeneratedBoolColumn('deleted', $tableName, false,
        defaultValue: const Constant(false));
  }

  final VerificationMeta _referenceMeta = const VerificationMeta('reference');
  GeneratedTextColumn _reference;
  @override
  GeneratedTextColumn get reference => _reference ??= _constructReference();
  GeneratedTextColumn _constructReference() {
    return GeneratedTextColumn(
      'reference',
      $tableName,
      false,
    );
  }

  final VerificationMeta _sourceMeta = const VerificationMeta('source');
  GeneratedTextColumn _source;
  @override
  GeneratedTextColumn get source => _source ??= _constructSource();
  GeneratedTextColumn _constructSource() {
    return GeneratedTextColumn(
      'source',
      $tableName,
      true,
    );
  }

  final VerificationMeta _topicMeta = const VerificationMeta('topic');
  GeneratedTextColumn _topic;
  @override
  GeneratedTextColumn get topic => _topic ??= _constructTopic();
  GeneratedTextColumn _constructTopic() {
    return GeneratedTextColumn(
      'topic',
      $tableName,
      true,
    );
  }

  final VerificationMeta _imageMeta = const VerificationMeta('image');
  GeneratedTextColumn _image;
  @override
  GeneratedTextColumn get image => _image ??= _constructImage();
  GeneratedTextColumn _constructImage() {
    return GeneratedTextColumn(
      'image',
      $tableName,
      true,
    );
  }

  final VerificationMeta _passageMeta = const VerificationMeta('passage');
  GeneratedTextColumn _passage;
  @override
  GeneratedTextColumn get passage => _passage ??= _constructPassage();
  GeneratedTextColumn _constructPassage() {
    return GeneratedTextColumn(
      'passage',
      $tableName,
      false,
    );
  }

  final VerificationMeta _committedOnMeta =
      const VerificationMeta('committedOn');
  GeneratedTextColumn _committedOn;
  @override
  GeneratedTextColumn get committedOn =>
      _committedOn ??= _constructCommittedOn();
  GeneratedTextColumn _constructCommittedOn() {
    return GeneratedTextColumn(
      'committed_on',
      $tableName,
      true,
    );
  }

  final VerificationMeta _recalledOnMeta = const VerificationMeta('recalledOn');
  GeneratedTextColumn _recalledOn;
  @override
  GeneratedTextColumn get recalledOn => _recalledOn ??= _constructRecalledOn();
  GeneratedTextColumn _constructRecalledOn() {
    return GeneratedTextColumn(
      'recalled_on',
      $tableName,
      true,
    );
  }

  final VerificationMeta _dueOnMeta = const VerificationMeta('dueOn');
  GeneratedTextColumn _dueOn;
  @override
  GeneratedTextColumn get dueOn => _dueOn ??= _constructDueOn();
  GeneratedTextColumn _constructDueOn() {
    return GeneratedTextColumn(
      'due_on',
      $tableName,
      true,
    );
  }

  final VerificationMeta _levelMeta = const VerificationMeta('level');
  GeneratedIntColumn _level;
  @override
  GeneratedIntColumn get level => _level ??= _constructLevel();
  GeneratedIntColumn _constructLevel() {
    return GeneratedIntColumn(
      'level',
      $tableName,
      true,
    );
  }

  final VerificationMeta _deckIdMeta = const VerificationMeta('deckId');
  GeneratedTextColumn _deckId;
  @override
  GeneratedTextColumn get deckId => _deckId ??= _constructDeckId();
  GeneratedTextColumn _constructDeckId() {
    return GeneratedTextColumn('deck_id', $tableName, false,
        $customConstraints: 'REFERENCES decks(id)');
  }

  @override
  List<GeneratedColumn> get $columns => [
        id,
        modified,
        deleted,
        reference,
        source,
        topic,
        image,
        passage,
        committedOn,
        recalledOn,
        dueOn,
        level,
        deckId
      ];
  @override
  $VersesTable get asDslTable => this;
  @override
  String get $tableName => _alias ?? 'verses';
  @override
  final String actualTableName = 'verses';
  @override
  VerificationContext validateIntegrity(Insertable<Verse> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id'], _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('modified')) {
      context.handle(_modifiedMeta,
          modified.isAcceptableOrUnknown(data['modified'], _modifiedMeta));
    } else if (isInserting) {
      context.missing(_modifiedMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta,
          deleted.isAcceptableOrUnknown(data['deleted'], _deletedMeta));
    }
    if (data.containsKey('reference')) {
      context.handle(_referenceMeta,
          reference.isAcceptableOrUnknown(data['reference'], _referenceMeta));
    } else if (isInserting) {
      context.missing(_referenceMeta);
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source'], _sourceMeta));
    }
    if (data.containsKey('topic')) {
      context.handle(
          _topicMeta, topic.isAcceptableOrUnknown(data['topic'], _topicMeta));
    }
    if (data.containsKey('image')) {
      context.handle(
          _imageMeta, image.isAcceptableOrUnknown(data['image'], _imageMeta));
    }
    if (data.containsKey('passage')) {
      context.handle(_passageMeta,
          passage.isAcceptableOrUnknown(data['passage'], _passageMeta));
    } else if (isInserting) {
      context.missing(_passageMeta);
    }
    if (data.containsKey('committed_on')) {
      context.handle(
          _committedOnMeta,
          committedOn.isAcceptableOrUnknown(
              data['committed_on'], _committedOnMeta));
    }
    if (data.containsKey('recalled_on')) {
      context.handle(
          _recalledOnMeta,
          recalledOn.isAcceptableOrUnknown(
              data['recalled_on'], _recalledOnMeta));
    }
    if (data.containsKey('due_on')) {
      context.handle(
          _dueOnMeta, dueOn.isAcceptableOrUnknown(data['due_on'], _dueOnMeta));
    }
    if (data.containsKey('level')) {
      context.handle(
          _levelMeta, level.isAcceptableOrUnknown(data['level'], _levelMeta));
    }
    if (data.containsKey('deck_id')) {
      context.handle(_deckIdMeta,
          deckId.isAcceptableOrUnknown(data['deck_id'], _deckIdMeta));
    } else if (isInserting) {
      context.missing(_deckIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Verse map(Map<String, dynamic> data, {String tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : null;
    return Verse.fromData(data, _db, prefix: effectivePrefix);
  }

  @override
  $VersesTable createAlias(String alias) {
    return $VersesTable(_db, alias);
  }
}

class Tag extends DataClass implements Insertable<Tag> {
  final String id;
  final int modified;
  final bool deleted;
  final String name;
  final String deckId;
  Tag(
      {@required this.id,
      @required this.modified,
      @required this.deleted,
      @required this.name,
      @required this.deckId});
  factory Tag.fromData(Map<String, dynamic> data, GeneratedDatabase db,
      {String prefix}) {
    final effectivePrefix = prefix ?? '';
    final stringType = db.typeSystem.forDartType<String>();
    final intType = db.typeSystem.forDartType<int>();
    final boolType = db.typeSystem.forDartType<bool>();
    return Tag(
      id: stringType.mapFromDatabaseResponse(data['${effectivePrefix}id']),
      modified:
          intType.mapFromDatabaseResponse(data['${effectivePrefix}modified']),
      deleted:
          boolType.mapFromDatabaseResponse(data['${effectivePrefix}deleted']),
      name: stringType.mapFromDatabaseResponse(data['${effectivePrefix}name']),
      deckId:
          stringType.mapFromDatabaseResponse(data['${effectivePrefix}deck_id']),
    );
  }
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || id != null) {
      map['id'] = Variable<String>(id);
    }
    if (!nullToAbsent || modified != null) {
      map['modified'] = Variable<int>(modified);
    }
    if (!nullToAbsent || deleted != null) {
      map['deleted'] = Variable<bool>(deleted);
    }
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || deckId != null) {
      map['deck_id'] = Variable<String>(deckId);
    }
    return map;
  }

  TagsCompanion toCompanion(bool nullToAbsent) {
    return TagsCompanion(
      id: id == null && nullToAbsent ? const Value.absent() : Value(id),
      modified: modified == null && nullToAbsent
          ? const Value.absent()
          : Value(modified),
      deleted: deleted == null && nullToAbsent
          ? const Value.absent()
          : Value(deleted),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      deckId:
          deckId == null && nullToAbsent ? const Value.absent() : Value(deckId),
    );
  }

  factory Tag.fromJson(Map<String, dynamic> json,
      {ValueSerializer serializer}) {
    serializer ??= moorRuntimeOptions.defaultSerializer;
    return Tag(
      id: serializer.fromJson<String>(json['id']),
      modified: serializer.fromJson<int>(json['modified']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      name: serializer.fromJson<String>(json['name']),
      deckId: serializer.fromJson<String>(json['deckId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer serializer}) {
    serializer ??= moorRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'modified': serializer.toJson<int>(modified),
      'deleted': serializer.toJson<bool>(deleted),
      'name': serializer.toJson<String>(name),
      'deckId': serializer.toJson<String>(deckId),
    };
  }

  Tag copyWith(
          {String id,
          int modified,
          bool deleted,
          String name,
          String deckId}) =>
      Tag(
        id: id ?? this.id,
        modified: modified ?? this.modified,
        deleted: deleted ?? this.deleted,
        name: name ?? this.name,
        deckId: deckId ?? this.deckId,
      );
  @override
  String toString() {
    return (StringBuffer('Tag(')
          ..write('id: $id, ')
          ..write('modified: $modified, ')
          ..write('deleted: $deleted, ')
          ..write('name: $name, ')
          ..write('deckId: $deckId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => $mrjf($mrjc(
      id.hashCode,
      $mrjc(modified.hashCode,
          $mrjc(deleted.hashCode, $mrjc(name.hashCode, deckId.hashCode)))));
  @override
  bool operator ==(dynamic other) =>
      identical(this, other) ||
      (other is Tag &&
          other.id == this.id &&
          other.modified == this.modified &&
          other.deleted == this.deleted &&
          other.name == this.name &&
          other.deckId == this.deckId);
}

class TagsCompanion extends UpdateCompanion<Tag> {
  final Value<String> id;
  final Value<int> modified;
  final Value<bool> deleted;
  final Value<String> name;
  final Value<String> deckId;
  const TagsCompanion({
    this.id = const Value.absent(),
    this.modified = const Value.absent(),
    this.deleted = const Value.absent(),
    this.name = const Value.absent(),
    this.deckId = const Value.absent(),
  });
  TagsCompanion.insert({
    @required String id,
    @required int modified,
    this.deleted = const Value.absent(),
    @required String name,
    @required String deckId,
  })  : id = Value(id),
        modified = Value(modified),
        name = Value(name),
        deckId = Value(deckId);
  static Insertable<Tag> custom({
    Expression<String> id,
    Expression<int> modified,
    Expression<bool> deleted,
    Expression<String> name,
    Expression<String> deckId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (modified != null) 'modified': modified,
      if (deleted != null) 'deleted': deleted,
      if (name != null) 'name': name,
      if (deckId != null) 'deck_id': deckId,
    });
  }

  TagsCompanion copyWith(
      {Value<String> id,
      Value<int> modified,
      Value<bool> deleted,
      Value<String> name,
      Value<String> deckId}) {
    return TagsCompanion(
      id: id ?? this.id,
      modified: modified ?? this.modified,
      deleted: deleted ?? this.deleted,
      name: name ?? this.name,
      deckId: deckId ?? this.deckId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (modified.present) {
      map['modified'] = Variable<int>(modified.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (deckId.present) {
      map['deck_id'] = Variable<String>(deckId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsCompanion(')
          ..write('id: $id, ')
          ..write('modified: $modified, ')
          ..write('deleted: $deleted, ')
          ..write('name: $name, ')
          ..write('deckId: $deckId')
          ..write(')'))
        .toString();
  }
}

class $TagsTable extends Tags with TableInfo<$TagsTable, Tag> {
  final GeneratedDatabase _db;
  final String _alias;
  $TagsTable(this._db, [this._alias]);
  final VerificationMeta _idMeta = const VerificationMeta('id');
  GeneratedTextColumn _id;
  @override
  GeneratedTextColumn get id => _id ??= _constructId();
  GeneratedTextColumn _constructId() {
    return GeneratedTextColumn(
      'id',
      $tableName,
      false,
    );
  }

  final VerificationMeta _modifiedMeta = const VerificationMeta('modified');
  GeneratedIntColumn _modified;
  @override
  GeneratedIntColumn get modified => _modified ??= _constructModified();
  GeneratedIntColumn _constructModified() {
    return GeneratedIntColumn(
      'modified',
      $tableName,
      false,
    );
  }

  final VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  GeneratedBoolColumn _deleted;
  @override
  GeneratedBoolColumn get deleted => _deleted ??= _constructDeleted();
  GeneratedBoolColumn _constructDeleted() {
    return GeneratedBoolColumn('deleted', $tableName, false,
        defaultValue: const Constant(false));
  }

  final VerificationMeta _nameMeta = const VerificationMeta('name');
  GeneratedTextColumn _name;
  @override
  GeneratedTextColumn get name => _name ??= _constructName();
  GeneratedTextColumn _constructName() {
    return GeneratedTextColumn(
      'name',
      $tableName,
      false,
    );
  }

  final VerificationMeta _deckIdMeta = const VerificationMeta('deckId');
  GeneratedTextColumn _deckId;
  @override
  GeneratedTextColumn get deckId => _deckId ??= _constructDeckId();
  GeneratedTextColumn _constructDeckId() {
    return GeneratedTextColumn('deck_id', $tableName, false,
        $customConstraints: 'REFERENCES decks(id)');
  }

  @override
  List<GeneratedColumn> get $columns => [id, modified, deleted, name, deckId];
  @override
  $TagsTable get asDslTable => this;
  @override
  String get $tableName => _alias ?? 'tags';
  @override
  final String actualTableName = 'tags';
  @override
  VerificationContext validateIntegrity(Insertable<Tag> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id'], _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('modified')) {
      context.handle(_modifiedMeta,
          modified.isAcceptableOrUnknown(data['modified'], _modifiedMeta));
    } else if (isInserting) {
      context.missing(_modifiedMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta,
          deleted.isAcceptableOrUnknown(data['deleted'], _deletedMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name'], _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('deck_id')) {
      context.handle(_deckIdMeta,
          deckId.isAcceptableOrUnknown(data['deck_id'], _deckIdMeta));
    } else if (isInserting) {
      context.missing(_deckIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Tag map(Map<String, dynamic> data, {String tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : null;
    return Tag.fromData(data, _db, prefix: effectivePrefix);
  }

  @override
  $TagsTable createAlias(String alias) {
    return $TagsTable(_db, alias);
  }
}

class VerseTagRelation extends DataClass
    implements Insertable<VerseTagRelation> {
  final String verseId;
  final String tagId;
  VerseTagRelation({@required this.verseId, @required this.tagId});
  factory VerseTagRelation.fromData(
      Map<String, dynamic> data, GeneratedDatabase db,
      {String prefix}) {
    final effectivePrefix = prefix ?? '';
    final stringType = db.typeSystem.forDartType<String>();
    return VerseTagRelation(
      verseId: stringType
          .mapFromDatabaseResponse(data['${effectivePrefix}verse_id']),
      tagId:
          stringType.mapFromDatabaseResponse(data['${effectivePrefix}tag_id']),
    );
  }
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || verseId != null) {
      map['verse_id'] = Variable<String>(verseId);
    }
    if (!nullToAbsent || tagId != null) {
      map['tag_id'] = Variable<String>(tagId);
    }
    return map;
  }

  VerseTagRelationsCompanion toCompanion(bool nullToAbsent) {
    return VerseTagRelationsCompanion(
      verseId: verseId == null && nullToAbsent
          ? const Value.absent()
          : Value(verseId),
      tagId:
          tagId == null && nullToAbsent ? const Value.absent() : Value(tagId),
    );
  }

  factory VerseTagRelation.fromJson(Map<String, dynamic> json,
      {ValueSerializer serializer}) {
    serializer ??= moorRuntimeOptions.defaultSerializer;
    return VerseTagRelation(
      verseId: serializer.fromJson<String>(json['verseId']),
      tagId: serializer.fromJson<String>(json['tagId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer serializer}) {
    serializer ??= moorRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'verseId': serializer.toJson<String>(verseId),
      'tagId': serializer.toJson<String>(tagId),
    };
  }

  VerseTagRelation copyWith({String verseId, String tagId}) => VerseTagRelation(
        verseId: verseId ?? this.verseId,
        tagId: tagId ?? this.tagId,
      );
  @override
  String toString() {
    return (StringBuffer('VerseTagRelation(')
          ..write('verseId: $verseId, ')
          ..write('tagId: $tagId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => $mrjf($mrjc(verseId.hashCode, tagId.hashCode));
  @override
  bool operator ==(dynamic other) =>
      identical(this, other) ||
      (other is VerseTagRelation &&
          other.verseId == this.verseId &&
          other.tagId == this.tagId);
}

class VerseTagRelationsCompanion extends UpdateCompanion<VerseTagRelation> {
  final Value<String> verseId;
  final Value<String> tagId;
  const VerseTagRelationsCompanion({
    this.verseId = const Value.absent(),
    this.tagId = const Value.absent(),
  });
  VerseTagRelationsCompanion.insert({
    @required String verseId,
    @required String tagId,
  })  : verseId = Value(verseId),
        tagId = Value(tagId);
  static Insertable<VerseTagRelation> custom({
    Expression<String> verseId,
    Expression<String> tagId,
  }) {
    return RawValuesInsertable({
      if (verseId != null) 'verse_id': verseId,
      if (tagId != null) 'tag_id': tagId,
    });
  }

  VerseTagRelationsCompanion copyWith(
      {Value<String> verseId, Value<String> tagId}) {
    return VerseTagRelationsCompanion(
      verseId: verseId ?? this.verseId,
      tagId: tagId ?? this.tagId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (verseId.present) {
      map['verse_id'] = Variable<String>(verseId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<String>(tagId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VerseTagRelationsCompanion(')
          ..write('verseId: $verseId, ')
          ..write('tagId: $tagId')
          ..write(')'))
        .toString();
  }
}

class $VerseTagRelationsTable extends VerseTagRelations
    with TableInfo<$VerseTagRelationsTable, VerseTagRelation> {
  final GeneratedDatabase _db;
  final String _alias;
  $VerseTagRelationsTable(this._db, [this._alias]);
  final VerificationMeta _verseIdMeta = const VerificationMeta('verseId');
  GeneratedTextColumn _verseId;
  @override
  GeneratedTextColumn get verseId => _verseId ??= _constructVerseId();
  GeneratedTextColumn _constructVerseId() {
    return GeneratedTextColumn('verse_id', $tableName, false,
        $customConstraints: 'REFERENCES verses(id)');
  }

  final VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  GeneratedTextColumn _tagId;
  @override
  GeneratedTextColumn get tagId => _tagId ??= _constructTagId();
  GeneratedTextColumn _constructTagId() {
    return GeneratedTextColumn('tag_id', $tableName, false,
        $customConstraints: 'REFERENCES tags(id)');
  }

  @override
  List<GeneratedColumn> get $columns => [verseId, tagId];
  @override
  $VerseTagRelationsTable get asDslTable => this;
  @override
  String get $tableName => _alias ?? 'verse_tag_relations';
  @override
  final String actualTableName = 'verse_tag_relations';
  @override
  VerificationContext validateIntegrity(Insertable<VerseTagRelation> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('verse_id')) {
      context.handle(_verseIdMeta,
          verseId.isAcceptableOrUnknown(data['verse_id'], _verseIdMeta));
    } else if (isInserting) {
      context.missing(_verseIdMeta);
    }
    if (data.containsKey('tag_id')) {
      context.handle(
          _tagIdMeta, tagId.isAcceptableOrUnknown(data['tag_id'], _tagIdMeta));
    } else if (isInserting) {
      context.missing(_tagIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {verseId, tagId};
  @override
  VerseTagRelation map(Map<String, dynamic> data, {String tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : null;
    return VerseTagRelation.fromData(data, _db, prefix: effectivePrefix);
  }

  @override
  $VerseTagRelationsTable createAlias(String alias) {
    return $VerseTagRelationsTable(_db, alias);
  }
}

class Preference extends DataClass implements Insertable<Preference> {
  final String id;
  final int modified;
  final bool deleted;
  final String key;
  final String type;
  final String value;
  final String deckId;
  final String parentId;
  Preference(
      {@required this.id,
      @required this.modified,
      @required this.deleted,
      @required this.key,
      @required this.type,
      @required this.value,
      this.deckId,
      this.parentId});
  factory Preference.fromData(Map<String, dynamic> data, GeneratedDatabase db,
      {String prefix}) {
    final effectivePrefix = prefix ?? '';
    final stringType = db.typeSystem.forDartType<String>();
    final intType = db.typeSystem.forDartType<int>();
    final boolType = db.typeSystem.forDartType<bool>();
    return Preference(
      id: stringType.mapFromDatabaseResponse(data['${effectivePrefix}id']),
      modified:
          intType.mapFromDatabaseResponse(data['${effectivePrefix}modified']),
      deleted:
          boolType.mapFromDatabaseResponse(data['${effectivePrefix}deleted']),
      key: stringType.mapFromDatabaseResponse(data['${effectivePrefix}key']),
      type: stringType.mapFromDatabaseResponse(data['${effectivePrefix}type']),
      value:
          stringType.mapFromDatabaseResponse(data['${effectivePrefix}value']),
      deckId:
          stringType.mapFromDatabaseResponse(data['${effectivePrefix}deck_id']),
      parentId: stringType
          .mapFromDatabaseResponse(data['${effectivePrefix}parent_id']),
    );
  }
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || id != null) {
      map['id'] = Variable<String>(id);
    }
    if (!nullToAbsent || modified != null) {
      map['modified'] = Variable<int>(modified);
    }
    if (!nullToAbsent || deleted != null) {
      map['deleted'] = Variable<bool>(deleted);
    }
    if (!nullToAbsent || key != null) {
      map['key'] = Variable<String>(key);
    }
    if (!nullToAbsent || type != null) {
      map['type'] = Variable<String>(type);
    }
    if (!nullToAbsent || value != null) {
      map['value'] = Variable<String>(value);
    }
    if (!nullToAbsent || deckId != null) {
      map['deck_id'] = Variable<String>(deckId);
    }
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    return map;
  }

  PreferencesCompanion toCompanion(bool nullToAbsent) {
    return PreferencesCompanion(
      id: id == null && nullToAbsent ? const Value.absent() : Value(id),
      modified: modified == null && nullToAbsent
          ? const Value.absent()
          : Value(modified),
      deleted: deleted == null && nullToAbsent
          ? const Value.absent()
          : Value(deleted),
      key: key == null && nullToAbsent ? const Value.absent() : Value(key),
      type: type == null && nullToAbsent ? const Value.absent() : Value(type),
      value:
          value == null && nullToAbsent ? const Value.absent() : Value(value),
      deckId:
          deckId == null && nullToAbsent ? const Value.absent() : Value(deckId),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
    );
  }

  factory Preference.fromJson(Map<String, dynamic> json,
      {ValueSerializer serializer}) {
    serializer ??= moorRuntimeOptions.defaultSerializer;
    return Preference(
      id: serializer.fromJson<String>(json['id']),
      modified: serializer.fromJson<int>(json['modified']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      key: serializer.fromJson<String>(json['key']),
      type: serializer.fromJson<String>(json['type']),
      value: serializer.fromJson<String>(json['value']),
      deckId: serializer.fromJson<String>(json['deckId']),
      parentId: serializer.fromJson<String>(json['parentId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer serializer}) {
    serializer ??= moorRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'modified': serializer.toJson<int>(modified),
      'deleted': serializer.toJson<bool>(deleted),
      'key': serializer.toJson<String>(key),
      'type': serializer.toJson<String>(type),
      'value': serializer.toJson<String>(value),
      'deckId': serializer.toJson<String>(deckId),
      'parentId': serializer.toJson<String>(parentId),
    };
  }

  Preference copyWith(
          {String id,
          int modified,
          bool deleted,
          String key,
          String type,
          String value,
          String deckId,
          String parentId}) =>
      Preference(
        id: id ?? this.id,
        modified: modified ?? this.modified,
        deleted: deleted ?? this.deleted,
        key: key ?? this.key,
        type: type ?? this.type,
        value: value ?? this.value,
        deckId: deckId ?? this.deckId,
        parentId: parentId ?? this.parentId,
      );
  @override
  String toString() {
    return (StringBuffer('Preference(')
          ..write('id: $id, ')
          ..write('modified: $modified, ')
          ..write('deleted: $deleted, ')
          ..write('key: $key, ')
          ..write('type: $type, ')
          ..write('value: $value, ')
          ..write('deckId: $deckId, ')
          ..write('parentId: $parentId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => $mrjf($mrjc(
      id.hashCode,
      $mrjc(
          modified.hashCode,
          $mrjc(
              deleted.hashCode,
              $mrjc(
                  key.hashCode,
                  $mrjc(
                      type.hashCode,
                      $mrjc(value.hashCode,
                          $mrjc(deckId.hashCode, parentId.hashCode))))))));
  @override
  bool operator ==(dynamic other) =>
      identical(this, other) ||
      (other is Preference &&
          other.id == this.id &&
          other.modified == this.modified &&
          other.deleted == this.deleted &&
          other.key == this.key &&
          other.type == this.type &&
          other.value == this.value &&
          other.deckId == this.deckId &&
          other.parentId == this.parentId);
}

class PreferencesCompanion extends UpdateCompanion<Preference> {
  final Value<String> id;
  final Value<int> modified;
  final Value<bool> deleted;
  final Value<String> key;
  final Value<String> type;
  final Value<String> value;
  final Value<String> deckId;
  final Value<String> parentId;
  const PreferencesCompanion({
    this.id = const Value.absent(),
    this.modified = const Value.absent(),
    this.deleted = const Value.absent(),
    this.key = const Value.absent(),
    this.type = const Value.absent(),
    this.value = const Value.absent(),
    this.deckId = const Value.absent(),
    this.parentId = const Value.absent(),
  });
  PreferencesCompanion.insert({
    @required String id,
    @required int modified,
    this.deleted = const Value.absent(),
    @required String key,
    @required String type,
    @required String value,
    this.deckId = const Value.absent(),
    this.parentId = const Value.absent(),
  })  : id = Value(id),
        modified = Value(modified),
        key = Value(key),
        type = Value(type),
        value = Value(value);
  static Insertable<Preference> custom({
    Expression<String> id,
    Expression<int> modified,
    Expression<bool> deleted,
    Expression<String> key,
    Expression<String> type,
    Expression<String> value,
    Expression<String> deckId,
    Expression<String> parentId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (modified != null) 'modified': modified,
      if (deleted != null) 'deleted': deleted,
      if (key != null) 'key': key,
      if (type != null) 'type': type,
      if (value != null) 'value': value,
      if (deckId != null) 'deck_id': deckId,
      if (parentId != null) 'parent_id': parentId,
    });
  }

  PreferencesCompanion copyWith(
      {Value<String> id,
      Value<int> modified,
      Value<bool> deleted,
      Value<String> key,
      Value<String> type,
      Value<String> value,
      Value<String> deckId,
      Value<String> parentId}) {
    return PreferencesCompanion(
      id: id ?? this.id,
      modified: modified ?? this.modified,
      deleted: deleted ?? this.deleted,
      key: key ?? this.key,
      type: type ?? this.type,
      value: value ?? this.value,
      deckId: deckId ?? this.deckId,
      parentId: parentId ?? this.parentId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (modified.present) {
      map['modified'] = Variable<int>(modified.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (deckId.present) {
      map['deck_id'] = Variable<String>(deckId.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PreferencesCompanion(')
          ..write('id: $id, ')
          ..write('modified: $modified, ')
          ..write('deleted: $deleted, ')
          ..write('key: $key, ')
          ..write('type: $type, ')
          ..write('value: $value, ')
          ..write('deckId: $deckId, ')
          ..write('parentId: $parentId')
          ..write(')'))
        .toString();
  }
}

class $PreferencesTable extends Preferences
    with TableInfo<$PreferencesTable, Preference> {
  final GeneratedDatabase _db;
  final String _alias;
  $PreferencesTable(this._db, [this._alias]);
  final VerificationMeta _idMeta = const VerificationMeta('id');
  GeneratedTextColumn _id;
  @override
  GeneratedTextColumn get id => _id ??= _constructId();
  GeneratedTextColumn _constructId() {
    return GeneratedTextColumn(
      'id',
      $tableName,
      false,
    );
  }

  final VerificationMeta _modifiedMeta = const VerificationMeta('modified');
  GeneratedIntColumn _modified;
  @override
  GeneratedIntColumn get modified => _modified ??= _constructModified();
  GeneratedIntColumn _constructModified() {
    return GeneratedIntColumn(
      'modified',
      $tableName,
      false,
    );
  }

  final VerificationMeta _deletedMeta = const VerificationMeta('deleted');
  GeneratedBoolColumn _deleted;
  @override
  GeneratedBoolColumn get deleted => _deleted ??= _constructDeleted();
  GeneratedBoolColumn _constructDeleted() {
    return GeneratedBoolColumn('deleted', $tableName, false,
        defaultValue: const Constant(false));
  }

  final VerificationMeta _keyMeta = const VerificationMeta('key');
  GeneratedTextColumn _key;
  @override
  GeneratedTextColumn get key => _key ??= _constructKey();
  GeneratedTextColumn _constructKey() {
    return GeneratedTextColumn(
      'key',
      $tableName,
      false,
    );
  }

  final VerificationMeta _typeMeta = const VerificationMeta('type');
  GeneratedTextColumn _type;
  @override
  GeneratedTextColumn get type => _type ??= _constructType();
  GeneratedTextColumn _constructType() {
    return GeneratedTextColumn(
      'type',
      $tableName,
      false,
    );
  }

  final VerificationMeta _valueMeta = const VerificationMeta('value');
  GeneratedTextColumn _value;
  @override
  GeneratedTextColumn get value => _value ??= _constructValue();
  GeneratedTextColumn _constructValue() {
    return GeneratedTextColumn(
      'value',
      $tableName,
      false,
    );
  }

  final VerificationMeta _deckIdMeta = const VerificationMeta('deckId');
  GeneratedTextColumn _deckId;
  @override
  GeneratedTextColumn get deckId => _deckId ??= _constructDeckId();
  GeneratedTextColumn _constructDeckId() {
    return GeneratedTextColumn('deck_id', $tableName, true,
        $customConstraints: 'REFERENCES decks(id)');
  }

  final VerificationMeta _parentIdMeta = const VerificationMeta('parentId');
  GeneratedTextColumn _parentId;
  @override
  GeneratedTextColumn get parentId => _parentId ??= _constructParentId();
  GeneratedTextColumn _constructParentId() {
    return GeneratedTextColumn('parent_id', $tableName, true,
        $customConstraints: 'NULL REFERENCES preferences(id)');
  }

  @override
  List<GeneratedColumn> get $columns =>
      [id, modified, deleted, key, type, value, deckId, parentId];
  @override
  $PreferencesTable get asDslTable => this;
  @override
  String get $tableName => _alias ?? 'preferences';
  @override
  final String actualTableName = 'preferences';
  @override
  VerificationContext validateIntegrity(Insertable<Preference> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id'], _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('modified')) {
      context.handle(_modifiedMeta,
          modified.isAcceptableOrUnknown(data['modified'], _modifiedMeta));
    } else if (isInserting) {
      context.missing(_modifiedMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(_deletedMeta,
          deleted.isAcceptableOrUnknown(data['deleted'], _deletedMeta));
    }
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key'], _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type'], _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value'], _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('deck_id')) {
      context.handle(_deckIdMeta,
          deckId.isAcceptableOrUnknown(data['deck_id'], _deckIdMeta));
    }
    if (data.containsKey('parent_id')) {
      context.handle(_parentIdMeta,
          parentId.isAcceptableOrUnknown(data['parent_id'], _parentIdMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Preference map(Map<String, dynamic> data, {String tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : null;
    return Preference.fromData(data, _db, prefix: effectivePrefix);
  }

  @override
  $PreferencesTable createAlias(String alias) {
    return $PreferencesTable(_db, alias);
  }
}

class Score extends DataClass implements Insertable<Score> {
  final String deckId;
  final int day;
  final int sum;
  final int modified;
  Score(
      {@required this.deckId,
      @required this.day,
      @required this.sum,
      @required this.modified});
  factory Score.fromData(Map<String, dynamic> data, GeneratedDatabase db,
      {String prefix}) {
    final effectivePrefix = prefix ?? '';
    final stringType = db.typeSystem.forDartType<String>();
    final intType = db.typeSystem.forDartType<int>();
    return Score(
      deckId:
          stringType.mapFromDatabaseResponse(data['${effectivePrefix}deck_id']),
      day: intType.mapFromDatabaseResponse(data['${effectivePrefix}day']),
      sum: intType.mapFromDatabaseResponse(data['${effectivePrefix}sum']),
      modified:
          intType.mapFromDatabaseResponse(data['${effectivePrefix}modified']),
    );
  }
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || deckId != null) {
      map['deck_id'] = Variable<String>(deckId);
    }
    if (!nullToAbsent || day != null) {
      map['day'] = Variable<int>(day);
    }
    if (!nullToAbsent || sum != null) {
      map['sum'] = Variable<int>(sum);
    }
    if (!nullToAbsent || modified != null) {
      map['modified'] = Variable<int>(modified);
    }
    return map;
  }

  ScoresCompanion toCompanion(bool nullToAbsent) {
    return ScoresCompanion(
      deckId:
          deckId == null && nullToAbsent ? const Value.absent() : Value(deckId),
      day: day == null && nullToAbsent ? const Value.absent() : Value(day),
      sum: sum == null && nullToAbsent ? const Value.absent() : Value(sum),
      modified: modified == null && nullToAbsent
          ? const Value.absent()
          : Value(modified),
    );
  }

  factory Score.fromJson(Map<String, dynamic> json,
      {ValueSerializer serializer}) {
    serializer ??= moorRuntimeOptions.defaultSerializer;
    return Score(
      deckId: serializer.fromJson<String>(json['deckId']),
      day: serializer.fromJson<int>(json['day']),
      sum: serializer.fromJson<int>(json['sum']),
      modified: serializer.fromJson<int>(json['modified']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer serializer}) {
    serializer ??= moorRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'deckId': serializer.toJson<String>(deckId),
      'day': serializer.toJson<int>(day),
      'sum': serializer.toJson<int>(sum),
      'modified': serializer.toJson<int>(modified),
    };
  }

  Score copyWith({String deckId, int day, int sum, int modified}) => Score(
        deckId: deckId ?? this.deckId,
        day: day ?? this.day,
        sum: sum ?? this.sum,
        modified: modified ?? this.modified,
      );
  @override
  String toString() {
    return (StringBuffer('Score(')
          ..write('deckId: $deckId, ')
          ..write('day: $day, ')
          ..write('sum: $sum, ')
          ..write('modified: $modified')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => $mrjf($mrjc(deckId.hashCode,
      $mrjc(day.hashCode, $mrjc(sum.hashCode, modified.hashCode))));
  @override
  bool operator ==(dynamic other) =>
      identical(this, other) ||
      (other is Score &&
          other.deckId == this.deckId &&
          other.day == this.day &&
          other.sum == this.sum &&
          other.modified == this.modified);
}

class ScoresCompanion extends UpdateCompanion<Score> {
  final Value<String> deckId;
  final Value<int> day;
  final Value<int> sum;
  final Value<int> modified;
  const ScoresCompanion({
    this.deckId = const Value.absent(),
    this.day = const Value.absent(),
    this.sum = const Value.absent(),
    this.modified = const Value.absent(),
  });
  ScoresCompanion.insert({
    @required String deckId,
    @required int day,
    @required int sum,
    @required int modified,
  })  : deckId = Value(deckId),
        day = Value(day),
        sum = Value(sum),
        modified = Value(modified);
  static Insertable<Score> custom({
    Expression<String> deckId,
    Expression<int> day,
    Expression<int> sum,
    Expression<int> modified,
  }) {
    return RawValuesInsertable({
      if (deckId != null) 'deck_id': deckId,
      if (day != null) 'day': day,
      if (sum != null) 'sum': sum,
      if (modified != null) 'modified': modified,
    });
  }

  ScoresCompanion copyWith(
      {Value<String> deckId,
      Value<int> day,
      Value<int> sum,
      Value<int> modified}) {
    return ScoresCompanion(
      deckId: deckId ?? this.deckId,
      day: day ?? this.day,
      sum: sum ?? this.sum,
      modified: modified ?? this.modified,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (deckId.present) {
      map['deck_id'] = Variable<String>(deckId.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (sum.present) {
      map['sum'] = Variable<int>(sum.value);
    }
    if (modified.present) {
      map['modified'] = Variable<int>(modified.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScoresCompanion(')
          ..write('deckId: $deckId, ')
          ..write('day: $day, ')
          ..write('sum: $sum, ')
          ..write('modified: $modified')
          ..write(')'))
        .toString();
  }
}

class $ScoresTable extends Scores with TableInfo<$ScoresTable, Score> {
  final GeneratedDatabase _db;
  final String _alias;
  $ScoresTable(this._db, [this._alias]);
  final VerificationMeta _deckIdMeta = const VerificationMeta('deckId');
  GeneratedTextColumn _deckId;
  @override
  GeneratedTextColumn get deckId => _deckId ??= _constructDeckId();
  GeneratedTextColumn _constructDeckId() {
    return GeneratedTextColumn('deck_id', $tableName, false,
        $customConstraints: 'REFERENCES decks(id)');
  }

  final VerificationMeta _dayMeta = const VerificationMeta('day');
  GeneratedIntColumn _day;
  @override
  GeneratedIntColumn get day => _day ??= _constructDay();
  GeneratedIntColumn _constructDay() {
    return GeneratedIntColumn(
      'day',
      $tableName,
      false,
    );
  }

  final VerificationMeta _sumMeta = const VerificationMeta('sum');
  GeneratedIntColumn _sum;
  @override
  GeneratedIntColumn get sum => _sum ??= _constructSum();
  GeneratedIntColumn _constructSum() {
    return GeneratedIntColumn(
      'sum',
      $tableName,
      false,
    );
  }

  final VerificationMeta _modifiedMeta = const VerificationMeta('modified');
  GeneratedIntColumn _modified;
  @override
  GeneratedIntColumn get modified => _modified ??= _constructModified();
  GeneratedIntColumn _constructModified() {
    return GeneratedIntColumn(
      'modified',
      $tableName,
      false,
    );
  }

  @override
  List<GeneratedColumn> get $columns => [deckId, day, sum, modified];
  @override
  $ScoresTable get asDslTable => this;
  @override
  String get $tableName => _alias ?? 'scores';
  @override
  final String actualTableName = 'scores';
  @override
  VerificationContext validateIntegrity(Insertable<Score> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('deck_id')) {
      context.handle(_deckIdMeta,
          deckId.isAcceptableOrUnknown(data['deck_id'], _deckIdMeta));
    } else if (isInserting) {
      context.missing(_deckIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
          _dayMeta, day.isAcceptableOrUnknown(data['day'], _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('sum')) {
      context.handle(
          _sumMeta, sum.isAcceptableOrUnknown(data['sum'], _sumMeta));
    } else if (isInserting) {
      context.missing(_sumMeta);
    }
    if (data.containsKey('modified')) {
      context.handle(_modifiedMeta,
          modified.isAcceptableOrUnknown(data['modified'], _modifiedMeta));
    } else if (isInserting) {
      context.missing(_modifiedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {deckId, day};
  @override
  Score map(Map<String, dynamic> data, {String tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : null;
    return Score.fromData(data, _db, prefix: effectivePrefix);
  }

  @override
  $ScoresTable createAlias(String alias) {
    return $ScoresTable(_db, alias);
  }
}

abstract class _$UserDatabase extends GeneratedDatabase {
  _$UserDatabase(QueryExecutor e) : super(SqlTypeSystem.defaultInstance, e);
  $DecksTable _decks;
  $DecksTable get decks => _decks ??= $DecksTable(this);
  $VersesTable _verses;
  $VersesTable get verses => _verses ??= $VersesTable(this);
  $TagsTable _tags;
  $TagsTable get tags => _tags ??= $TagsTable(this);
  $VerseTagRelationsTable _verseTagRelations;
  $VerseTagRelationsTable get verseTagRelations =>
      _verseTagRelations ??= $VerseTagRelationsTable(this);
  $PreferencesTable _preferences;
  $PreferencesTable get preferences => _preferences ??= $PreferencesTable(this);
  $ScoresTable _scores;
  $ScoresTable get scores => _scores ??= $ScoresTable(this);
  DecksDao _decksDao;
  DecksDao get decksDao => _decksDao ??= DecksDao(this as UserDatabase);
  VersesDao _versesDao;
  VersesDao get versesDao => _versesDao ??= VersesDao(this as UserDatabase);
  TagsDao _tagsDao;
  TagsDao get tagsDao => _tagsDao ??= TagsDao(this as UserDatabase);
  PreferencesDao _preferencesDao;
  PreferencesDao get preferencesDao =>
      _preferencesDao ??= PreferencesDao(this as UserDatabase);
  ScoresDao _scoresDao;
  ScoresDao get scoresDao => _scoresDao ??= ScoresDao(this as UserDatabase);
  @override
  Iterable<TableInfo> get allTables => allSchemaEntities.whereType<TableInfo>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [decks, verses, tags, verseTagRelations, preferences, scores];
}
