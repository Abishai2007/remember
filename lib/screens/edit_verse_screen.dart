import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:logging/logging.dart';
import 'package:remem_me/dialogs/bible_version_bottom_sheet.dart';
import 'package:remem_me/models/bibles/bibles.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/bible_service.dart';
import 'package:remem_me/theme.dart';
import 'package:remem_me/widgets/bible/bible.dart';
import 'package:repository/repository.dart';

import '../blocs/blocs.dart';
import '../util/build_context.dart';
import '../widgets/widgets.dart';

class EditVerseScreen extends EntityForm<VerseEntity> {
  final Scripture? shared;

  EditVerseScreen(
      {super.key,
      required super.onSave,
      Verse? verse,
      String? sharedData})
      : shared = (sharedData != null ? Scripture(sharedData) : null),
        super(entity: verse?.toEntity(), poppable: true);

  @override
  EditVerseScreenState createState() => EditVerseScreenState();
}

class EditVerseScreenState
    extends EntityFormState<VerseEntity, EditVerseScreen> {
  static final _log = Logger('EditVerseScreenState');
  final _referenceKey = GlobalKey<FormFieldState>();
  final _sourceKey = GlobalKey<FormFieldState>();
  final _topicKey = GlobalKey<FormFieldState>();
  final _imageKey = GlobalKey<FormFieldState>();
  final _passageKey = GlobalKey<FormFieldState>();
  final _commitKey = GlobalKey<FormFieldState>();
  final _levelKey = GlobalKey<FormFieldState>();

  String? _reference;
  String? _passage;
  String? _topic;
  String? _source;
  String? _image;
  LocalDate? _commit;
  int? _level;

  BibleQuery? _query;
  var _includeNumbers = false;

  // Language state for Bible version bottom sheet
  late Locale _bibleLanguage;
  late Locale _refLanguage;

  EditVerseScreenState();

  @override
  void initState() {
    super.initState();
    _bibleLanguage = I<CurrentAccount>().language;
    _refLanguage = I<CurrentAccount>().langRef;
    setState(() {
      _includeNumbers = I<Settings>().getBool(Settings.INCLUDE_NUMBERS) ?? true;
      //errors = {'reference': ['not recognized']};
    });
    I<BibleService>()
        .init(I<CurrentAccount>().language, checksApi: true)
        .then((_) => _createQuery());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = I<Settings>();
    return Scaffold(
        appBar: AppBar(
            title: _query == null
                ? Text(widget.entity?.reference ??
                    L10n.of(context).t8('Verse.add'))
                : null,
            leading: IconButton(
              tooltip: L10n.of(context).t8('Button.save'),
              icon: const Icon(Icons.save_rounded),
              onPressed: saveForm,
            ),
            actions: [
              if (_query != null) ...[
                Tooltip(
                    message: L10n.of(context).t8('Verse.numbers'),
                    child: const Icon(Icons.format_list_numbered_rounded)),
                Theme(
                  data: theme.copyWith(
                      colorScheme: theme.colorScheme
                          .copyWith(outline: Colors.transparent)),
                  child: Switch(
                      value: _includeNumbers,
                      thumbColor: WidgetStateProperty.resolveWith<Color>((states) {
                        if (states.contains(WidgetState.selected)) {
                          return AppTheme.dark.colorScheme.secondary;
                        }
                        if (states.contains(WidgetState.disabled)) {
                          return Colors.grey.shade400;
                        }
                        return Colors.white;
                      }),
                      trackColor: WidgetStateProperty.resolveWith<Color>((states) {
                        if (states.contains(WidgetState.selected)) {
                          final c = AppTheme.dark.colorScheme.secondary;
                          return c.withValues(alpha: 0.4);
                        }
                        if (states.contains(WidgetState.disabled)) {
                          return Colors.grey.shade200;
                        }
                        return Colors.white30;
                      }),
                      activeThumbColor: AppTheme.dark.colorScheme.secondary,
                      inactiveTrackColor: Colors.white30,
                      inactiveThumbColor: Colors.white70,
                      onChanged: (value) {
                        Settings().putBool(Settings.INCLUDE_NUMBERS, value);
                        setState(() => _includeNumbers = value);
                      }),
                ),
                const SizedBox(width: 96)
              ] else ...[
                const HelpButton('verses/'),
                btnCancel(context),
              ]
            ]),
        body: Stack(children: [
          Form(
              key: formKey,
              onChanged: _createQuery,
              child: Scrollbar(
                child: SingleChildScrollView(
                    primary: true,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 16.0),
                      // listen to tips getting removed from within the form
                      child: ValueListenableBuilder<Box>(
                          valueListenable: settings.listenable(keys: [
                            Settings.TIP_VERSE_FETCH,
                            Settings.TIP_VERSE_FORMAT,
                          ]),
                          builder: (context, bx, wdg) {
                            return SafeArea(
                                child: Column(children: fields(context)));
                          }),
                    )),
              )),
          if (isUpdating) const LoadingIndicator(),
        ]),
        floatingActionButtonLocation: FloatingActionButtonLocation.endTop,
        floatingActionButton: _query != null
            ? FloatingActionButton(
                backgroundColor: AppTheme.dark.colorScheme.secondaryFixed,
                onPressed: () => _retrievePassage(context),
                child: const Icon(Icons.menu_book_rounded))
            : null);
  }

  void _retrievePassage(BuildContext ctx) async {
    final result = await showDialog<String>(
        useRootNavigator: false,
        context: ctx,
        builder: (BuildContext context) {
          return BibleWeb(_query!);
        });
    if (result != null) _passageKey.currentState!.didChange(result);
  }

  @override
  VerseEntity updatedEntity() {
    return widget.entity!.copyWith(
        reference: _reference,
        passage: _passage!.replaceAll('\r', ''),
        topic: _topic,
        source: _source,
        image: _image,
        commit: _commit,
        level: _level,
        nullValues: [
          if (_topic == null) 'topic',
          if (_source == null) 'source',
          if (_image == null) 'image',
        ]);
  }

  @override
  VerseEntity createdEntity() {
    final tagged =
        BlocProvider.of<TaggedVersesBloc>(context).state as TaggedVersesSuccess;
    final tags = Map.fromEntries(tagged.tags
        .where((tag) => tag.included == true)
        .map((tag) => MapEntry(tag.id, tag.label)));
    return VerseEntity(_reference!, _passage!,
        topic: _topic,
        source: _source,
        image: _image,
        level: _level ?? -1,
        accountId: I<CurrentAccount>().id,
        tags: tags);
  }

  @override
  List<Widget> fields(BuildContext ctx) {
    return super.fields(ctx)
      ..addAll([
        ..._referenceRows(),
        ..._sourceAndTopicRows(),
        ..._imageRows(),
        ..._passageRows(),
        if (widget.entity != null && widget.entity!.commit != null) ..._commitRows(),
        if (widget.entity != null && widget.entity!.level >= 0) ..._levelRows(),
      ]);
  }

  List<Widget> _referenceRows() {
    final example = TextUtil.lookupByLocale(REFERENCE_DEFAULTS, I<CurrentAccount>().langRef, 'en')!;
    return [
      if ((I<Settings>().getBool(Settings.TIP_VERSE_FETCH) ?? true) &&
          (widget.shared == null && _query == null)) ...[
        TipRow(Tip(
          l10nKey: 'Tip.verse.fetch',
          icon: Icon(Icons.menu_book_rounded,
              color: Theme.of(context).disabledColor),
          settingKey: Settings.TIP_VERSE_FETCH,
        )),
        SizedBox(height: 8.0),
      ] else
        SizedBox(height: spacing),
      StringAutocomplete(
        l10nKey: 'Verse.reference',
        l10nKeySummary: L10n.of(context).t8('Verse.reference.summary',
            [example]),
        optionsBuilder: _bookOptionBuilder,
        initialValue: widget.shared?.reference ?? widget.entity?.reference,
        fieldKey: _referenceKey,
        textDirection: I<CurrentAccount>().langRefDirection,
        autofocus: widget.entity == null && widget.shared?.reference == null,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: Validators.compose([
          Validators.error<String?>(errors['reference'], _reference),
          Validators.required<String?>(context),
          Validators.maxLength(context, 500),
        ]),
        onSaved: (value) => _reference = value,
      )
    ];
  }

  List<Widget> _sourceAndTopicRows() {
    return [
      SizedBox(height: spacing),
      Row(
        children: [
          SizedBox(
              width: 128,
              child: StringInput(
                  fieldKey: _sourceKey,
                  l10nKey: 'Verse.source',
                  initialValue: widget.shared?.source ??
                      widget.entity?.source ??
                      (widget.entity == null && widget.shared?.passage == null
                          ? I<CurrentAccount>().defaultSource ??
                              TextUtil.lookupByLocale(BIBLE_DEFAULTS, _bibleLanguage)?.bibleDefault
                          : null),
                  actionButton: IconButton(
                    icon: const Icon(Icons.unfold_more),
                    tooltip: L10n.of(context).t8('Bible.versions'),
                    onPressed: () => _showBibleVersionBottomSheet(context),
                  ),
                  validator: Validators.maxLength(context, 250),
                  onSaved: (value) => _source = value?.trim())),
          SizedBox(width: spacing),
          Expanded(
            child: StringInput(
                fieldKey: _topicKey,
                l10nKey: 'Verse.topic',
                initialValue: widget.entity?.topic,
                validator: Validators.maxLength(context, 1000),
                onSaved: (value) => _topic = value?.trim()),
          ),
        ],
      ),
    ];
  }

  List<Widget> _imageRows() {
    return [
      SizedBox(height: spacing),
      StringInput(
        fieldKey: _imageKey,
        l10nKey: 'Verse.image',
        initialValue: widget.entity?.image,
        inputFormatters: [
          FilteringTextInputFormatter.deny(RegExp(' ')),
        ],
        validator: Validators.compose([
          Validators.url(context),
          Validators.maxLength(context, 1500),
        ]),
        onSaved: (value) => _image = value?.trim(),
        actionButton: IconButton(
            onPressed: () async {
              final result = await retrieveImage(context);
              if (result != null) _imageKey.currentState!.didChange(result);
            },
            icon: const Icon(Icons.image)),
      ),
    ];
  }

  List<Widget> _passageRows() {
    final currentValue = _passageKey.currentState?.value;
    final font = I<CurrentAccount>().font;
    return [
      if ((I<Settings>().getBool(Settings.TIP_VERSE_FORMAT) ?? true) &&
          (currentValue is String && currentValue.isNotEmpty)) ...[
        TipRow(Tip(
          l10nKey: 'Tip.verse.format',
          icon: Icon(Icons.info_outline_rounded,
              color: Theme.of(context).disabledColor),
          settingKey: Settings.TIP_VERSE_FORMAT,
        )),
        SizedBox(height: 8.0),
      ] else
        SizedBox(height: spacing),
      Typograph(
          fieldKey: _passageKey,
          maxLines: null,
          minLines: 3,
          l10nKey: 'Verse.passage',
          textDirection: I<CurrentAccount>().languageDirection,
          initialValue: widget.shared?.passage ?? widget.entity?.passage,
          fontFamily: font,
          fontFamilyFallback: AppTheme.fallbackFor(font),
          validator: Validators.compose([
            Validators.required<String?>(context),
            Validators.maxLength(context, 50000),
          ]),
          onSaved: (value) => _passage = value),
    ];
  }

  List<Widget> _commitRows() {
    return [
      SizedBox(height: spacing),
      DateInput(
        fieldKey: _commitKey,
        l10nKey: 'Verse.commit',
        initialValue: widget.entity?.commit,
        onSaved: (value) => _commit = value,
      ),
    ];
  }

  List<Widget> _levelRows() {
    return [
      SizedBox(height: spacing),
      IntegerInput(
          fieldKey: _levelKey,
          l10nKey: 'Verse.level',
          initialValue: widget.entity?.level,
          validator: Validators.compose([
            Validators.minimum(context, 0),
            Validators.maximum(context, 99)
          ]),
          onSaved: (value) => _level = value),
    ];
  }

  Future<void> _createQuery() async {
    if (_referenceKey.currentState!.value != null &&
        _sourceKey.currentState!.value != null) {
      final query = await I<BibleService>().query(_sourceKey.currentState!.value,
          _referenceKey.currentState!.value, I<CurrentAccount>().books);
      setState(() {
        _query = query;
      });
    }
  }

  FutureOr<Iterable<String>> _bookOptionBuilder(TextEditingValue value) {
    return I<CurrentAccount>().books.entries
        .where((entry) =>
            RegExp(r'^' + entry.key + r'$').hasMatch(value.text.toLowerCase()))
        .map((entry) => '${entry.value.name} ');
  }

  void _showBibleVersionBottomSheet(BuildContext ctx) {
    showBibleVersionBottomSheet(
      context: ctx,
      initialLanguage: _bibleLanguage,
      initialLangRef: _refLanguage,
      initialVersion: _sourceKey.currentState?.value,
      onVersionSelected: _onVersionSelected,
      onLanguagesChanged: _onLanguagesChanged,
    );
  }

  void _onVersionSelected(String version) {
    _sourceKey.currentState!.didChange(version);
    _createQuery();
  }

  Future<void> _onLanguagesChanged(Locale language, Locale langRef) async {
    // Update local state
    setState(() {
      _bibleLanguage = language;
      _refLanguage = langRef;
    });

    // Capture context-dependent objects before async gap
    final accountsRepository = RepositoryProvider.of<AccountsRepository>(context);
    final accountsBloc = BlocProvider.of<AccountsBloc>(context);

    // Persist to account
    final previousLanguage = I<CurrentAccount>().language;
    final account = I<CurrentAccount>().state!.copyWith(
      language: language,
      langRef: langRef,
      nullValues: [if (language != previousLanguage) 'defaultSource'],
    );
    await accountsRepository.update(account);
    await I<CurrentAccount>().setEntity(account);
    accountsBloc.add(EntitiesUpdated<AccountEntity>([account], persist: false));

    if (!mounted) return;

    // Recreate query with new settings
    _createQuery();
  }
}
