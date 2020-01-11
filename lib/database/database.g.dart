// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// **************************************************************************
// MoorGenerator
// **************************************************************************

// ignore_for_file: unnecessary_brace_in_string_interps, unnecessary_this
class Deck extends DataClass implements Insertable<Deck> {
  final String id;
  final int modified;
  final bool modifiedLocally;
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
      @required this.modifiedLocally,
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
      modifiedLocally: boolType
          .mapFromDatabaseResponse(data['${effectivePrefix}modified_locally']),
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
  factory Deck.fromJson(Map<String, dynamic> json,
      {ValueSerializer serializer = const ValueSerializer.defaults()}) {
    return Deck(
      id: serializer.fromJson<String>(json['id']),
      modified: serializer.fromJson<int>(json['modified']),
      modifiedLocally: serializer.fromJson<bool>(json['modifiedLocally']),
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
  Map<String, dynamic> toJson(
      {ValueSerializer serializer = const ValueSerializer.defaults()}) {
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'modified': serializer.toJson<int>(modified),
      'modifiedLocally': serializer.toJson<bool>(modifiedLocally),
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

  @override
  DecksCompanion createCompanion(bool nullToAbsent) {
    return DecksCompanion(
      id: id == null && nullToAbsent ? const Value.absent() : Value(id),
      modified: modified == null && nullToAbsent
          ? const Value.absent()
          : Value(modified),
      modifiedLocally: modifiedLocally == null && nullToAbsent
          ? const Value.absent()
          : Value(modifiedLocally),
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

  Deck copyWith(
          {String id,
          int modified,
          bool modifiedLocally,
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
        modifiedLocally: modifiedLocally ?? this.modifiedLocally,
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
          ..write('modifiedLocally: $modifiedLocally, ')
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
              modifiedLocally.hashCode,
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
                                          published.hashCode)))))))))));
  @override
  bool operator ==(dynamic other) =>
      identical(this, other) ||
      (other is Deck &&
          other.id == this.id &&
          other.modified == this.modified &&
          other.modifiedLocally == this.modifiedLocally &&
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
  final Value<bool> modifiedLocally;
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
    this.modifiedLocally = const Value.absent(),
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
    this.modifiedLocally = const Value.absent(),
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
  DecksCompanion copyWith(
      {Value<String> id,
      Value<int> modified,
      Value<bool> modifiedLocally,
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
      modifiedLocally: modifiedLocally ?? this.modifiedLocally,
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

  final VerificationMeta _modifiedLocallyMeta =
      const VerificationMeta('modifiedLocally');
  GeneratedBoolColumn _modifiedLocally;
  @override
  GeneratedBoolColumn get modifiedLocally =>
      _modifiedLocally ??= _constructModifiedLocally();
  GeneratedBoolColumn _constructModifiedLocally() {
    return GeneratedBoolColumn('modified_locally', $tableName, false,
        defaultValue: const Constant(false));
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
        modifiedLocally,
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
  VerificationContext validateIntegrity(DecksCompanion d,
      {bool isInserting = false}) {
    final context = VerificationContext();
    if (d.id.present) {
      context.handle(_idMeta, id.isAcceptableValue(d.id.value, _idMeta));
    } else if (id.isRequired && isInserting) {
      context.missing(_idMeta);
    }
    if (d.modified.present) {
      context.handle(_modifiedMeta,
          modified.isAcceptableValue(d.modified.value, _modifiedMeta));
    } else if (modified.isRequired && isInserting) {
      context.missing(_modifiedMeta);
    }
    if (d.modifiedLocally.present) {
      context.handle(
          _modifiedLocallyMeta,
          modifiedLocally.isAcceptableValue(
              d.modifiedLocally.value, _modifiedLocallyMeta));
    } else if (modifiedLocally.isRequired && isInserting) {
      context.missing(_modifiedLocallyMeta);
    }
    if (d.deleted.present) {
      context.handle(_deletedMeta,
          deleted.isAcceptableValue(d.deleted.value, _deletedMeta));
    } else if (deleted.isRequired && isInserting) {
      context.missing(_deletedMeta);
    }
    if (d.title.present) {
      context.handle(
          _titleMeta, title.isAcceptableValue(d.title.value, _titleMeta));
    } else if (title.isRequired && isInserting) {
      context.missing(_titleMeta);
    }
    if (d.languageRef.present) {
      context.handle(_languageRefMeta,
          languageRef.isAcceptableValue(d.languageRef.value, _languageRefMeta));
    } else if (languageRef.isRequired && isInserting) {
      context.missing(_languageRefMeta);
    }
    if (d.languagePsg.present) {
      context.handle(_languagePsgMeta,
          languagePsg.isAcceptableValue(d.languagePsg.value, _languagePsgMeta));
    } else if (languagePsg.isRequired && isInserting) {
      context.missing(_languagePsgMeta);
    }
    if (d.tag.present) {
      context.handle(_tagMeta, tag.isAcceptableValue(d.tag.value, _tagMeta));
    } else if (tag.isRequired && isInserting) {
      context.missing(_tagMeta);
    }
    if (d.description.present) {
      context.handle(_descriptionMeta,
          description.isAcceptableValue(d.description.value, _descriptionMeta));
    } else if (description.isRequired && isInserting) {
      context.missing(_descriptionMeta);
    }
    if (d.website.present) {
      context.handle(_websiteMeta,
          website.isAcceptableValue(d.website.value, _websiteMeta));
    } else if (website.isRequired && isInserting) {
      context.missing(_websiteMeta);
    }
    if (d.published.present) {
      context.handle(_publishedMeta,
          published.isAcceptableValue(d.published.value, _publishedMeta));
    } else if (published.isRequired && isInserting) {
      context.missing(_publishedMeta);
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
  Map<String, Variable> entityToSql(DecksCompanion d) {
    final map = <String, Variable>{};
    if (d.id.present) {
      map['id'] = Variable<String, StringType>(d.id.value);
    }
    if (d.modified.present) {
      map['modified'] = Variable<int, IntType>(d.modified.value);
    }
    if (d.modifiedLocally.present) {
      map['modified_locally'] =
          Variable<bool, BoolType>(d.modifiedLocally.value);
    }
    if (d.deleted.present) {
      map['deleted'] = Variable<bool, BoolType>(d.deleted.value);
    }
    if (d.title.present) {
      map['title'] = Variable<String, StringType>(d.title.value);
    }
    if (d.languageRef.present) {
      map['language_ref'] = Variable<String, StringType>(d.languageRef.value);
    }
    if (d.languagePsg.present) {
      map['language_psg'] = Variable<String, StringType>(d.languagePsg.value);
    }
    if (d.tag.present) {
      map['tag'] = Variable<String, StringType>(d.tag.value);
    }
    if (d.description.present) {
      map['description'] = Variable<String, StringType>(d.description.value);
    }
    if (d.website.present) {
      map['website'] = Variable<String, StringType>(d.website.value);
    }
    if (d.published.present) {
      map['published'] = Variable<bool, BoolType>(d.published.value);
    }
    return map;
  }

  @override
  $DecksTable createAlias(String alias) {
    return $DecksTable(_db, alias);
  }
}

class Verse extends DataClass implements Insertable<Verse> {
  final String id;
  final int modified;
  final bool modifiedLocally;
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
      @required this.modifiedLocally,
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
      modifiedLocally: boolType
          .mapFromDatabaseResponse(data['${effectivePrefix}modified_locally']),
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
  factory Verse.fromJson(Map<String, dynamic> json,
      {ValueSerializer serializer = const ValueSerializer.defaults()}) {
    return Verse(
      id: serializer.fromJson<String>(json['id']),
      modified: serializer.fromJson<int>(json['modified']),
      modifiedLocally: serializer.fromJson<bool>(json['modifiedLocally']),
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
  Map<String, dynamic> toJson(
      {ValueSerializer serializer = const ValueSerializer.defaults()}) {
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'modified': serializer.toJson<int>(modified),
      'modifiedLocally': serializer.toJson<bool>(modifiedLocally),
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

  @override
  VersesCompanion createCompanion(bool nullToAbsent) {
    return VersesCompanion(
      id: id == null && nullToAbsent ? const Value.absent() : Value(id),
      modified: modified == null && nullToAbsent
          ? const Value.absent()
          : Value(modified),
      modifiedLocally: modifiedLocally == null && nullToAbsent
          ? const Value.absent()
          : Value(modifiedLocally),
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

  Verse copyWith(
          {String id,
          int modified,
          bool modifiedLocally,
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
        modifiedLocally: modifiedLocally ?? this.modifiedLocally,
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
          ..write('modifiedLocally: $modifiedLocally, ')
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
              modifiedLocally.hashCode,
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
                                                  $mrjc(
                                                      level.hashCode,
                                                      deckId
                                                          .hashCode))))))))))))));
  @override
  bool operator ==(dynamic other) =>
      identical(this, other) ||
      (other is Verse &&
          other.id == this.id &&
          other.modified == this.modified &&
          other.modifiedLocally == this.modifiedLocally &&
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
  final Value<bool> modifiedLocally;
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
    this.modifiedLocally = const Value.absent(),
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
    this.modifiedLocally = const Value.absent(),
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
  VersesCompanion copyWith(
      {Value<String> id,
      Value<int> modified,
      Value<bool> modifiedLocally,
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
      modifiedLocally: modifiedLocally ?? this.modifiedLocally,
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

  final VerificationMeta _modifiedLocallyMeta =
      const VerificationMeta('modifiedLocally');
  GeneratedBoolColumn _modifiedLocally;
  @override
  GeneratedBoolColumn get modifiedLocally =>
      _modifiedLocally ??= _constructModifiedLocally();
  GeneratedBoolColumn _constructModifiedLocally() {
    return GeneratedBoolColumn('modified_locally', $tableName, false,
        defaultValue: const Constant(false));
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
        modifiedLocally,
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
  VerificationContext validateIntegrity(VersesCompanion d,
      {bool isInserting = false}) {
    final context = VerificationContext();
    if (d.id.present) {
      context.handle(_idMeta, id.isAcceptableValue(d.id.value, _idMeta));
    } else if (id.isRequired && isInserting) {
      context.missing(_idMeta);
    }
    if (d.modified.present) {
      context.handle(_modifiedMeta,
          modified.isAcceptableValue(d.modified.value, _modifiedMeta));
    } else if (modified.isRequired && isInserting) {
      context.missing(_modifiedMeta);
    }
    if (d.modifiedLocally.present) {
      context.handle(
          _modifiedLocallyMeta,
          modifiedLocally.isAcceptableValue(
              d.modifiedLocally.value, _modifiedLocallyMeta));
    } else if (modifiedLocally.isRequired && isInserting) {
      context.missing(_modifiedLocallyMeta);
    }
    if (d.deleted.present) {
      context.handle(_deletedMeta,
          deleted.isAcceptableValue(d.deleted.value, _deletedMeta));
    } else if (deleted.isRequired && isInserting) {
      context.missing(_deletedMeta);
    }
    if (d.reference.present) {
      context.handle(_referenceMeta,
          reference.isAcceptableValue(d.reference.value, _referenceMeta));
    } else if (reference.isRequired && isInserting) {
      context.missing(_referenceMeta);
    }
    if (d.source.present) {
      context.handle(
          _sourceMeta, source.isAcceptableValue(d.source.value, _sourceMeta));
    } else if (source.isRequired && isInserting) {
      context.missing(_sourceMeta);
    }
    if (d.topic.present) {
      context.handle(
          _topicMeta, topic.isAcceptableValue(d.topic.value, _topicMeta));
    } else if (topic.isRequired && isInserting) {
      context.missing(_topicMeta);
    }
    if (d.image.present) {
      context.handle(
          _imageMeta, image.isAcceptableValue(d.image.value, _imageMeta));
    } else if (image.isRequired && isInserting) {
      context.missing(_imageMeta);
    }
    if (d.passage.present) {
      context.handle(_passageMeta,
          passage.isAcceptableValue(d.passage.value, _passageMeta));
    } else if (passage.isRequired && isInserting) {
      context.missing(_passageMeta);
    }
    if (d.committedOn.present) {
      context.handle(_committedOnMeta,
          committedOn.isAcceptableValue(d.committedOn.value, _committedOnMeta));
    } else if (committedOn.isRequired && isInserting) {
      context.missing(_committedOnMeta);
    }
    if (d.recalledOn.present) {
      context.handle(_recalledOnMeta,
          recalledOn.isAcceptableValue(d.recalledOn.value, _recalledOnMeta));
    } else if (recalledOn.isRequired && isInserting) {
      context.missing(_recalledOnMeta);
    }
    if (d.dueOn.present) {
      context.handle(
          _dueOnMeta, dueOn.isAcceptableValue(d.dueOn.value, _dueOnMeta));
    } else if (dueOn.isRequired && isInserting) {
      context.missing(_dueOnMeta);
    }
    if (d.level.present) {
      context.handle(
          _levelMeta, level.isAcceptableValue(d.level.value, _levelMeta));
    } else if (level.isRequired && isInserting) {
      context.missing(_levelMeta);
    }
    if (d.deckId.present) {
      context.handle(
          _deckIdMeta, deckId.isAcceptableValue(d.deckId.value, _deckIdMeta));
    } else if (deckId.isRequired && isInserting) {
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
  Map<String, Variable> entityToSql(VersesCompanion d) {
    final map = <String, Variable>{};
    if (d.id.present) {
      map['id'] = Variable<String, StringType>(d.id.value);
    }
    if (d.modified.present) {
      map['modified'] = Variable<int, IntType>(d.modified.value);
    }
    if (d.modifiedLocally.present) {
      map['modified_locally'] =
          Variable<bool, BoolType>(d.modifiedLocally.value);
    }
    if (d.deleted.present) {
      map['deleted'] = Variable<bool, BoolType>(d.deleted.value);
    }
    if (d.reference.present) {
      map['reference'] = Variable<String, StringType>(d.reference.value);
    }
    if (d.source.present) {
      map['source'] = Variable<String, StringType>(d.source.value);
    }
    if (d.topic.present) {
      map['topic'] = Variable<String, StringType>(d.topic.value);
    }
    if (d.image.present) {
      map['image'] = Variable<String, StringType>(d.image.value);
    }
    if (d.passage.present) {
      map['passage'] = Variable<String, StringType>(d.passage.value);
    }
    if (d.committedOn.present) {
      map['committed_on'] = Variable<String, StringType>(d.committedOn.value);
    }
    if (d.recalledOn.present) {
      map['recalled_on'] = Variable<String, StringType>(d.recalledOn.value);
    }
    if (d.dueOn.present) {
      map['due_on'] = Variable<String, StringType>(d.dueOn.value);
    }
    if (d.level.present) {
      map['level'] = Variable<int, IntType>(d.level.value);
    }
    if (d.deckId.present) {
      map['deck_id'] = Variable<String, StringType>(d.deckId.value);
    }
    return map;
  }

  @override
  $VersesTable createAlias(String alias) {
    return $VersesTable(_db, alias);
  }
}

class Tag extends DataClass implements Insertable<Tag> {
  final String id;
  final int modified;
  final bool modifiedLocally;
  final bool deleted;
  final String name;
  final String deckId;
  Tag(
      {@required this.id,
      @required this.modified,
      @required this.modifiedLocally,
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
      modifiedLocally: boolType
          .mapFromDatabaseResponse(data['${effectivePrefix}modified_locally']),
      deleted:
          boolType.mapFromDatabaseResponse(data['${effectivePrefix}deleted']),
      name: stringType.mapFromDatabaseResponse(data['${effectivePrefix}name']),
      deckId:
          stringType.mapFromDatabaseResponse(data['${effectivePrefix}deck_id']),
    );
  }
  factory Tag.fromJson(Map<String, dynamic> json,
      {ValueSerializer serializer = const ValueSerializer.defaults()}) {
    return Tag(
      id: serializer.fromJson<String>(json['id']),
      modified: serializer.fromJson<int>(json['modified']),
      modifiedLocally: serializer.fromJson<bool>(json['modifiedLocally']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      name: serializer.fromJson<String>(json['name']),
      deckId: serializer.fromJson<String>(json['deckId']),
    );
  }
  @override
  Map<String, dynamic> toJson(
      {ValueSerializer serializer = const ValueSerializer.defaults()}) {
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'modified': serializer.toJson<int>(modified),
      'modifiedLocally': serializer.toJson<bool>(modifiedLocally),
      'deleted': serializer.toJson<bool>(deleted),
      'name': serializer.toJson<String>(name),
      'deckId': serializer.toJson<String>(deckId),
    };
  }

  @override
  TagsCompanion createCompanion(bool nullToAbsent) {
    return TagsCompanion(
      id: id == null && nullToAbsent ? const Value.absent() : Value(id),
      modified: modified == null && nullToAbsent
          ? const Value.absent()
          : Value(modified),
      modifiedLocally: modifiedLocally == null && nullToAbsent
          ? const Value.absent()
          : Value(modifiedLocally),
      deleted: deleted == null && nullToAbsent
          ? const Value.absent()
          : Value(deleted),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      deckId:
          deckId == null && nullToAbsent ? const Value.absent() : Value(deckId),
    );
  }

  Tag copyWith(
          {String id,
          int modified,
          bool modifiedLocally,
          bool deleted,
          String name,
          String deckId}) =>
      Tag(
        id: id ?? this.id,
        modified: modified ?? this.modified,
        modifiedLocally: modifiedLocally ?? this.modifiedLocally,
        deleted: deleted ?? this.deleted,
        name: name ?? this.name,
        deckId: deckId ?? this.deckId,
      );
  @override
  String toString() {
    return (StringBuffer('Tag(')
          ..write('id: $id, ')
          ..write('modified: $modified, ')
          ..write('modifiedLocally: $modifiedLocally, ')
          ..write('deleted: $deleted, ')
          ..write('name: $name, ')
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
              modifiedLocally.hashCode,
              $mrjc(
                  deleted.hashCode, $mrjc(name.hashCode, deckId.hashCode))))));
  @override
  bool operator ==(dynamic other) =>
      identical(this, other) ||
      (other is Tag &&
          other.id == this.id &&
          other.modified == this.modified &&
          other.modifiedLocally == this.modifiedLocally &&
          other.deleted == this.deleted &&
          other.name == this.name &&
          other.deckId == this.deckId);
}

class TagsCompanion extends UpdateCompanion<Tag> {
  final Value<String> id;
  final Value<int> modified;
  final Value<bool> modifiedLocally;
  final Value<bool> deleted;
  final Value<String> name;
  final Value<String> deckId;
  const TagsCompanion({
    this.id = const Value.absent(),
    this.modified = const Value.absent(),
    this.modifiedLocally = const Value.absent(),
    this.deleted = const Value.absent(),
    this.name = const Value.absent(),
    this.deckId = const Value.absent(),
  });
  TagsCompanion.insert({
    @required String id,
    @required int modified,
    this.modifiedLocally = const Value.absent(),
    this.deleted = const Value.absent(),
    @required String name,
    @required String deckId,
  })  : id = Value(id),
        modified = Value(modified),
        name = Value(name),
        deckId = Value(deckId);
  TagsCompanion copyWith(
      {Value<String> id,
      Value<int> modified,
      Value<bool> modifiedLocally,
      Value<bool> deleted,
      Value<String> name,
      Value<String> deckId}) {
    return TagsCompanion(
      id: id ?? this.id,
      modified: modified ?? this.modified,
      modifiedLocally: modifiedLocally ?? this.modifiedLocally,
      deleted: deleted ?? this.deleted,
      name: name ?? this.name,
      deckId: deckId ?? this.deckId,
    );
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

  final VerificationMeta _modifiedLocallyMeta =
      const VerificationMeta('modifiedLocally');
  GeneratedBoolColumn _modifiedLocally;
  @override
  GeneratedBoolColumn get modifiedLocally =>
      _modifiedLocally ??= _constructModifiedLocally();
  GeneratedBoolColumn _constructModifiedLocally() {
    return GeneratedBoolColumn('modified_locally', $tableName, false,
        defaultValue: const Constant(false));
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
  List<GeneratedColumn> get $columns =>
      [id, modified, modifiedLocally, deleted, name, deckId];
  @override
  $TagsTable get asDslTable => this;
  @override
  String get $tableName => _alias ?? 'tags';
  @override
  final String actualTableName = 'tags';
  @override
  VerificationContext validateIntegrity(TagsCompanion d,
      {bool isInserting = false}) {
    final context = VerificationContext();
    if (d.id.present) {
      context.handle(_idMeta, id.isAcceptableValue(d.id.value, _idMeta));
    } else if (id.isRequired && isInserting) {
      context.missing(_idMeta);
    }
    if (d.modified.present) {
      context.handle(_modifiedMeta,
          modified.isAcceptableValue(d.modified.value, _modifiedMeta));
    } else if (modified.isRequired && isInserting) {
      context.missing(_modifiedMeta);
    }
    if (d.modifiedLocally.present) {
      context.handle(
          _modifiedLocallyMeta,
          modifiedLocally.isAcceptableValue(
              d.modifiedLocally.value, _modifiedLocallyMeta));
    } else if (modifiedLocally.isRequired && isInserting) {
      context.missing(_modifiedLocallyMeta);
    }
    if (d.deleted.present) {
      context.handle(_deletedMeta,
          deleted.isAcceptableValue(d.deleted.value, _deletedMeta));
    } else if (deleted.isRequired && isInserting) {
      context.missing(_deletedMeta);
    }
    if (d.name.present) {
      context.handle(
          _nameMeta, name.isAcceptableValue(d.name.value, _nameMeta));
    } else if (name.isRequired && isInserting) {
      context.missing(_nameMeta);
    }
    if (d.deckId.present) {
      context.handle(
          _deckIdMeta, deckId.isAcceptableValue(d.deckId.value, _deckIdMeta));
    } else if (deckId.isRequired && isInserting) {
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
  Map<String, Variable> entityToSql(TagsCompanion d) {
    final map = <String, Variable>{};
    if (d.id.present) {
      map['id'] = Variable<String, StringType>(d.id.value);
    }
    if (d.modified.present) {
      map['modified'] = Variable<int, IntType>(d.modified.value);
    }
    if (d.modifiedLocally.present) {
      map['modified_locally'] =
          Variable<bool, BoolType>(d.modifiedLocally.value);
    }
    if (d.deleted.present) {
      map['deleted'] = Variable<bool, BoolType>(d.deleted.value);
    }
    if (d.name.present) {
      map['name'] = Variable<String, StringType>(d.name.value);
    }
    if (d.deckId.present) {
      map['deck_id'] = Variable<String, StringType>(d.deckId.value);
    }
    return map;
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
  factory VerseTagRelation.fromJson(Map<String, dynamic> json,
      {ValueSerializer serializer = const ValueSerializer.defaults()}) {
    return VerseTagRelation(
      verseId: serializer.fromJson<String>(json['verseId']),
      tagId: serializer.fromJson<String>(json['tagId']),
    );
  }
  @override
  Map<String, dynamic> toJson(
      {ValueSerializer serializer = const ValueSerializer.defaults()}) {
    return <String, dynamic>{
      'verseId': serializer.toJson<String>(verseId),
      'tagId': serializer.toJson<String>(tagId),
    };
  }

  @override
  VerseTagRelationsCompanion createCompanion(bool nullToAbsent) {
    return VerseTagRelationsCompanion(
      verseId: verseId == null && nullToAbsent
          ? const Value.absent()
          : Value(verseId),
      tagId:
          tagId == null && nullToAbsent ? const Value.absent() : Value(tagId),
    );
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
  VerseTagRelationsCompanion copyWith(
      {Value<String> verseId, Value<String> tagId}) {
    return VerseTagRelationsCompanion(
      verseId: verseId ?? this.verseId,
      tagId: tagId ?? this.tagId,
    );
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
  VerificationContext validateIntegrity(VerseTagRelationsCompanion d,
      {bool isInserting = false}) {
    final context = VerificationContext();
    if (d.verseId.present) {
      context.handle(_verseIdMeta,
          verseId.isAcceptableValue(d.verseId.value, _verseIdMeta));
    } else if (verseId.isRequired && isInserting) {
      context.missing(_verseIdMeta);
    }
    if (d.tagId.present) {
      context.handle(
          _tagIdMeta, tagId.isAcceptableValue(d.tagId.value, _tagIdMeta));
    } else if (tagId.isRequired && isInserting) {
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
  Map<String, Variable> entityToSql(VerseTagRelationsCompanion d) {
    final map = <String, Variable>{};
    if (d.verseId.present) {
      map['verse_id'] = Variable<String, StringType>(d.verseId.value);
    }
    if (d.tagId.present) {
      map['tag_id'] = Variable<String, StringType>(d.tagId.value);
    }
    return map;
  }

  @override
  $VerseTagRelationsTable createAlias(String alias) {
    return $VerseTagRelationsTable(_db, alias);
  }
}

class Preference extends DataClass implements Insertable<Preference> {
  final String id;
  final int modified;
  final bool modifiedLocally;
  final bool deleted;
  final String key;
  final String type;
  final String value;
  final String parentId;
  Preference(
      {@required this.id,
      @required this.modified,
      @required this.modifiedLocally,
      @required this.deleted,
      @required this.key,
      @required this.type,
      @required this.value,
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
      modifiedLocally: boolType
          .mapFromDatabaseResponse(data['${effectivePrefix}modified_locally']),
      deleted:
          boolType.mapFromDatabaseResponse(data['${effectivePrefix}deleted']),
      key: stringType.mapFromDatabaseResponse(data['${effectivePrefix}key']),
      type: stringType.mapFromDatabaseResponse(data['${effectivePrefix}type']),
      value:
          stringType.mapFromDatabaseResponse(data['${effectivePrefix}value']),
      parentId: stringType
          .mapFromDatabaseResponse(data['${effectivePrefix}parent_id']),
    );
  }
  factory Preference.fromJson(Map<String, dynamic> json,
      {ValueSerializer serializer = const ValueSerializer.defaults()}) {
    return Preference(
      id: serializer.fromJson<String>(json['id']),
      modified: serializer.fromJson<int>(json['modified']),
      modifiedLocally: serializer.fromJson<bool>(json['modifiedLocally']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      key: serializer.fromJson<String>(json['key']),
      type: serializer.fromJson<String>(json['type']),
      value: serializer.fromJson<String>(json['value']),
      parentId: serializer.fromJson<String>(json['parentId']),
    );
  }
  @override
  Map<String, dynamic> toJson(
      {ValueSerializer serializer = const ValueSerializer.defaults()}) {
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'modified': serializer.toJson<int>(modified),
      'modifiedLocally': serializer.toJson<bool>(modifiedLocally),
      'deleted': serializer.toJson<bool>(deleted),
      'key': serializer.toJson<String>(key),
      'type': serializer.toJson<String>(type),
      'value': serializer.toJson<String>(value),
      'parentId': serializer.toJson<String>(parentId),
    };
  }

  @override
  PreferencesCompanion createCompanion(bool nullToAbsent) {
    return PreferencesCompanion(
      id: id == null && nullToAbsent ? const Value.absent() : Value(id),
      modified: modified == null && nullToAbsent
          ? const Value.absent()
          : Value(modified),
      modifiedLocally: modifiedLocally == null && nullToAbsent
          ? const Value.absent()
          : Value(modifiedLocally),
      deleted: deleted == null && nullToAbsent
          ? const Value.absent()
          : Value(deleted),
      key: key == null && nullToAbsent ? const Value.absent() : Value(key),
      type: type == null && nullToAbsent ? const Value.absent() : Value(type),
      value:
          value == null && nullToAbsent ? const Value.absent() : Value(value),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
    );
  }

  Preference copyWith(
          {String id,
          int modified,
          bool modifiedLocally,
          bool deleted,
          String key,
          String type,
          String value,
          String parentId}) =>
      Preference(
        id: id ?? this.id,
        modified: modified ?? this.modified,
        modifiedLocally: modifiedLocally ?? this.modifiedLocally,
        deleted: deleted ?? this.deleted,
        key: key ?? this.key,
        type: type ?? this.type,
        value: value ?? this.value,
        parentId: parentId ?? this.parentId,
      );
  @override
  String toString() {
    return (StringBuffer('Preference(')
          ..write('id: $id, ')
          ..write('modified: $modified, ')
          ..write('modifiedLocally: $modifiedLocally, ')
          ..write('deleted: $deleted, ')
          ..write('key: $key, ')
          ..write('type: $type, ')
          ..write('value: $value, ')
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
              modifiedLocally.hashCode,
              $mrjc(
                  deleted.hashCode,
                  $mrjc(
                      key.hashCode,
                      $mrjc(type.hashCode,
                          $mrjc(value.hashCode, parentId.hashCode))))))));
  @override
  bool operator ==(dynamic other) =>
      identical(this, other) ||
      (other is Preference &&
          other.id == this.id &&
          other.modified == this.modified &&
          other.modifiedLocally == this.modifiedLocally &&
          other.deleted == this.deleted &&
          other.key == this.key &&
          other.type == this.type &&
          other.value == this.value &&
          other.parentId == this.parentId);
}

class PreferencesCompanion extends UpdateCompanion<Preference> {
  final Value<String> id;
  final Value<int> modified;
  final Value<bool> modifiedLocally;
  final Value<bool> deleted;
  final Value<String> key;
  final Value<String> type;
  final Value<String> value;
  final Value<String> parentId;
  const PreferencesCompanion({
    this.id = const Value.absent(),
    this.modified = const Value.absent(),
    this.modifiedLocally = const Value.absent(),
    this.deleted = const Value.absent(),
    this.key = const Value.absent(),
    this.type = const Value.absent(),
    this.value = const Value.absent(),
    this.parentId = const Value.absent(),
  });
  PreferencesCompanion.insert({
    @required String id,
    @required int modified,
    this.modifiedLocally = const Value.absent(),
    this.deleted = const Value.absent(),
    @required String key,
    @required String type,
    @required String value,
    this.parentId = const Value.absent(),
  })  : id = Value(id),
        modified = Value(modified),
        key = Value(key),
        type = Value(type),
        value = Value(value);
  PreferencesCompanion copyWith(
      {Value<String> id,
      Value<int> modified,
      Value<bool> modifiedLocally,
      Value<bool> deleted,
      Value<String> key,
      Value<String> type,
      Value<String> value,
      Value<String> parentId}) {
    return PreferencesCompanion(
      id: id ?? this.id,
      modified: modified ?? this.modified,
      modifiedLocally: modifiedLocally ?? this.modifiedLocally,
      deleted: deleted ?? this.deleted,
      key: key ?? this.key,
      type: type ?? this.type,
      value: value ?? this.value,
      parentId: parentId ?? this.parentId,
    );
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

  final VerificationMeta _modifiedLocallyMeta =
      const VerificationMeta('modifiedLocally');
  GeneratedBoolColumn _modifiedLocally;
  @override
  GeneratedBoolColumn get modifiedLocally =>
      _modifiedLocally ??= _constructModifiedLocally();
  GeneratedBoolColumn _constructModifiedLocally() {
    return GeneratedBoolColumn('modified_locally', $tableName, false,
        defaultValue: const Constant(false));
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
      [id, modified, modifiedLocally, deleted, key, type, value, parentId];
  @override
  $PreferencesTable get asDslTable => this;
  @override
  String get $tableName => _alias ?? 'preferences';
  @override
  final String actualTableName = 'preferences';
  @override
  VerificationContext validateIntegrity(PreferencesCompanion d,
      {bool isInserting = false}) {
    final context = VerificationContext();
    if (d.id.present) {
      context.handle(_idMeta, id.isAcceptableValue(d.id.value, _idMeta));
    } else if (id.isRequired && isInserting) {
      context.missing(_idMeta);
    }
    if (d.modified.present) {
      context.handle(_modifiedMeta,
          modified.isAcceptableValue(d.modified.value, _modifiedMeta));
    } else if (modified.isRequired && isInserting) {
      context.missing(_modifiedMeta);
    }
    if (d.modifiedLocally.present) {
      context.handle(
          _modifiedLocallyMeta,
          modifiedLocally.isAcceptableValue(
              d.modifiedLocally.value, _modifiedLocallyMeta));
    } else if (modifiedLocally.isRequired && isInserting) {
      context.missing(_modifiedLocallyMeta);
    }
    if (d.deleted.present) {
      context.handle(_deletedMeta,
          deleted.isAcceptableValue(d.deleted.value, _deletedMeta));
    } else if (deleted.isRequired && isInserting) {
      context.missing(_deletedMeta);
    }
    if (d.key.present) {
      context.handle(_keyMeta, key.isAcceptableValue(d.key.value, _keyMeta));
    } else if (key.isRequired && isInserting) {
      context.missing(_keyMeta);
    }
    if (d.type.present) {
      context.handle(
          _typeMeta, type.isAcceptableValue(d.type.value, _typeMeta));
    } else if (type.isRequired && isInserting) {
      context.missing(_typeMeta);
    }
    if (d.value.present) {
      context.handle(
          _valueMeta, value.isAcceptableValue(d.value.value, _valueMeta));
    } else if (value.isRequired && isInserting) {
      context.missing(_valueMeta);
    }
    if (d.parentId.present) {
      context.handle(_parentIdMeta,
          parentId.isAcceptableValue(d.parentId.value, _parentIdMeta));
    } else if (parentId.isRequired && isInserting) {
      context.missing(_parentIdMeta);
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
  Map<String, Variable> entityToSql(PreferencesCompanion d) {
    final map = <String, Variable>{};
    if (d.id.present) {
      map['id'] = Variable<String, StringType>(d.id.value);
    }
    if (d.modified.present) {
      map['modified'] = Variable<int, IntType>(d.modified.value);
    }
    if (d.modifiedLocally.present) {
      map['modified_locally'] =
          Variable<bool, BoolType>(d.modifiedLocally.value);
    }
    if (d.deleted.present) {
      map['deleted'] = Variable<bool, BoolType>(d.deleted.value);
    }
    if (d.key.present) {
      map['key'] = Variable<String, StringType>(d.key.value);
    }
    if (d.type.present) {
      map['type'] = Variable<String, StringType>(d.type.value);
    }
    if (d.value.present) {
      map['value'] = Variable<String, StringType>(d.value.value);
    }
    if (d.parentId.present) {
      map['parent_id'] = Variable<String, StringType>(d.parentId.value);
    }
    return map;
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
  factory Score.fromJson(Map<String, dynamic> json,
      {ValueSerializer serializer = const ValueSerializer.defaults()}) {
    return Score(
      deckId: serializer.fromJson<String>(json['deckId']),
      day: serializer.fromJson<int>(json['day']),
      sum: serializer.fromJson<int>(json['sum']),
      modified: serializer.fromJson<int>(json['modified']),
    );
  }
  @override
  Map<String, dynamic> toJson(
      {ValueSerializer serializer = const ValueSerializer.defaults()}) {
    return <String, dynamic>{
      'deckId': serializer.toJson<String>(deckId),
      'day': serializer.toJson<int>(day),
      'sum': serializer.toJson<int>(sum),
      'modified': serializer.toJson<int>(modified),
    };
  }

  @override
  ScoresCompanion createCompanion(bool nullToAbsent) {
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
  VerificationContext validateIntegrity(ScoresCompanion d,
      {bool isInserting = false}) {
    final context = VerificationContext();
    if (d.deckId.present) {
      context.handle(
          _deckIdMeta, deckId.isAcceptableValue(d.deckId.value, _deckIdMeta));
    } else if (deckId.isRequired && isInserting) {
      context.missing(_deckIdMeta);
    }
    if (d.day.present) {
      context.handle(_dayMeta, day.isAcceptableValue(d.day.value, _dayMeta));
    } else if (day.isRequired && isInserting) {
      context.missing(_dayMeta);
    }
    if (d.sum.present) {
      context.handle(_sumMeta, sum.isAcceptableValue(d.sum.value, _sumMeta));
    } else if (sum.isRequired && isInserting) {
      context.missing(_sumMeta);
    }
    if (d.modified.present) {
      context.handle(_modifiedMeta,
          modified.isAcceptableValue(d.modified.value, _modifiedMeta));
    } else if (modified.isRequired && isInserting) {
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
  Map<String, Variable> entityToSql(ScoresCompanion d) {
    final map = <String, Variable>{};
    if (d.deckId.present) {
      map['deck_id'] = Variable<String, StringType>(d.deckId.value);
    }
    if (d.day.present) {
      map['day'] = Variable<int, IntType>(d.day.value);
    }
    if (d.sum.present) {
      map['sum'] = Variable<int, IntType>(d.sum.value);
    }
    if (d.modified.present) {
      map['modified'] = Variable<int, IntType>(d.modified.value);
    }
    return map;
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
  List<TableInfo> get allTables =>
      [decks, verses, tags, verseTagRelations, preferences, scores];
}
