import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/widgets/loading_indicator.dart';
import 'package:repository/repository.dart';

import '../util/util.dart';
import '../widgets/form/form.dart';

// This is the type used by the popup menu.
enum AccountMenuAction {
  delete,
}

class EditAccountScreen extends EntityForm<AccountEntity> {
  const EditAccountScreen(
      {super.key, required super.onSave, super.onDelete, super.entity})
      : super(poppable: true);

  @override
  _EditAccountScreenState createState() => _EditAccountScreenState();
}

class _EditAccountScreenState
    extends EntityFormState<AccountEntity, EditAccountScreen> {
  final _fontTypeKey = GlobalKey<FormFieldState>();

  String? _name;
  Locale? _language;
  Locale? _langRef;
  double? _reviewFrequency;
  int? _reviewLimit;
  int? _dailyGoal;
  int? _reviewBatch;
  int? _inverseLimit;
  bool? _referenceIncluded;
  bool? _topicPreferred;
  Canon? _canon;
  FontType? _fontType;

  Map<String, String>? _languageMap;
  Map<String, String>? _langRefMap;
  Map<double, String>? _frequencyMap;
  Map<Canon, String>? _canonMap;

  @override
  void didChangeDependencies() {
    _options();
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.entity?.name ?? L10n.of(ctx).t8('Account.create')),
        leading: IconButton(
            tooltip: L10n.of(ctx).t8('Button.save'),
            icon: const Icon(Icons.save_rounded),
            onPressed: saveForm),
        actions: [
          if (widget.onDelete != null) _popupMenu(ctx),
        ],
      ),
      body: Stack(children: [
        Form(
            key: formKey,
            child: Scrollbar(
              thumbVisibility: true,
              child: SingleChildScrollView(
                  child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: fields(ctx),
                      ))),
            )),
        if (isUpdating) const LoadingIndicator(),
      ]),
    );
  }

  PopupMenuButton<AccountMenuAction> _popupMenu(BuildContext ctx) {
    return PopupMenuButton<AccountMenuAction>(
        icon: const Icon(Icons.more_vert_rounded),
        onSelected: (AccountMenuAction result) {
          if (result == AccountMenuAction.delete) {
            deleteEntity();
          }
        },
        itemBuilder: (BuildContext context) =>
            <PopupMenuEntry<AccountMenuAction>>[
              PopupMenuItem<AccountMenuAction>(
                  value: AccountMenuAction.delete,
                  child: Text(L10n.of(ctx).t8('Button.delete')))
            ]);
  }

  @override
  AccountEntity updatedEntity() {
    return widget.entity!.copyWith(
        name: _name,
        language: _language,
        langRef: _langRef,
        reviewFrequency: _reviewFrequency,
        reviewLimit: _reviewLimit,
        dailyGoal: _dailyGoal,
        reviewBatch: _reviewBatch,
        inverseLimit: _inverseLimit,
        referenceIncluded: _referenceIncluded,
        topicPreferred: _topicPreferred,
        canon: _canon,
        fontType: _fontType,
        nullValues: [
          if (_langRef == null) 'langRef',
          if (_reviewFrequency == null) 'reviewFrequency',
          if (_reviewLimit == null) 'reviewLimit',
          if (_dailyGoal == null) 'dailyGoal',
          if (_reviewBatch == null) 'reviewBatch',
          if (_inverseLimit == null) 'inverseLimit',
          if (_language != widget.entity?.language) 'defaultSource',
        ]);
  }

  @override
  AccountEntity createdEntity() {
    return AccountEntity(
      _name!,
      language: _language!,
      langRef: _langRef!,
      reviewFrequency: _reviewFrequency!,
      reviewLimit: _reviewLimit!,
      dailyGoal: _dailyGoal!,
      reviewBatch: _reviewBatch!,
      inverseLimit: _inverseLimit!,
      referenceIncluded: _referenceIncluded ?? false,
      topicPreferred: _topicPreferred ?? false,
      canon: _canon!,
      fontType: _fontType ?? FontType.Sans,
      orderNew: VerseOrder.CANON,
      orderDue: VerseOrder.LEVEL,
      orderKnown: VerseOrder.DATE,
      orderAll: VerseOrder.CANON,
    );
  }

  @override
  List<Widget> fields(BuildContext ctx) {
    return super.fields(ctx)
      ..addAll([
        StringInput(
            l10nKey: 'Account.name',
            iconData: Icons.folder_shared_rounded,
            initialValue: widget.entity?.name,
            autofocus: widget.entity == null,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: Validators.compose([
              Validators.error<String?>(errors['name'], _name),
              Validators.required<String?>(ctx)
            ]),
            onSaved: (value) => _name = value),
        SizedBox(height: spacing),
        DropdownInput<String?>(
            l10nKey: 'Account.language',
            iconData: Icons.language_rounded,
            items: _languageMap!,
            initialValue:
                (widget.entity?.language ?? L10n.of(ctx).locale).toString(),
            // eg. 'en_US'
            validator: Validators.compose([
              Validators.error<String?>(
                  errors['language'], _language.toString()),
              Validators.required<String?>(ctx)
            ]),
            onSaved: (value) =>
                _language = value != null ? TextUtil.toLocale(value) : null),
        SizedBox(height: spacing),
        DropdownInput<String?>(
            l10nKey: 'Account.langRef',
            iconData: Icons.translate_rounded,
            items: _langRefMap!,
            initialValue:
                (widget.entity?.langRef ?? L10n.of(ctx).locale).toString(),
            validator: Validators.compose([
              Validators.error<String?>(errors['langRef'], _langRef.toString()),
              Validators.required<String?>(ctx)
            ]),
            onSaved: (value) =>
                _langRef = value != null ? TextUtil.toLocale(value) : null),
        SizedBox(height: spacing),
        IntegerInput(
            l10nKey: 'Account.dailyGoal.title',
            l10nKeySummary: 'Account.dailyGoal.summary',
            iconData: Icons.flag,
            initialValue: widget.entity?.dailyGoal ?? 128,
            validator: Validators.error<int?>(errors['dailyGoal'], _dailyGoal),
            onSaved: (value) => _dailyGoal = value),
        SizedBox(height: spacing),
        DropdownInput<double>(
            l10nKey: 'Account.reviewBase.title',
            l10nKeySummary: 'Account.reviewBase.summary',
            iconData: Icons.date_range_rounded,
            items: _frequencyMap!,
            initialValue: widget.entity?.reviewFrequency ?? 2.0,
            validator: Validators.compose([
              Validators.error<double?>(
                  errors['reviewFrequency'], _reviewFrequency),
              Validators.required<double?>(ctx)
            ]),
            onSaved: (value) => _reviewFrequency = value),
        SizedBox(height: spacing),
        IntegerInput(
            l10nKey: 'Account.reviewLimit.title',
            l10nKeySummary: 'Account.reviewLimit.summary',
            iconData: Icons.event_rounded,
            initialValue: widget.entity?.reviewLimit ?? 128,
            validator:
                Validators.error<int?>(errors['reviewLimit'], _reviewLimit),
            onSaved: (value) => _reviewLimit = value),
        SizedBox(height: spacing),
        IntegerInput(
            l10nKey: 'Account.reviewBatch.title',
            l10nKeySummary: 'Account.reviewBatch.summary',
            iconData: Icons.library_add_check_outlined,
            initialValue: widget.entity?.reviewBatch ?? 5,
            validator:
                Validators.error<int?>(errors['reviewBatch'], _reviewBatch),
            onSaved: (value) => _reviewBatch = value),
        SizedBox(height: spacing),
        IntegerInput(
            l10nKey: 'Account.inverseLimit.title',
            l10nKeySummary: 'Account.inverseLimit.summary',
            iconData: Icons.library_add_check_rounded,
            initialValue: widget.entity?.inverseLimit ?? 7,
            validator:
                Validators.error<int?>(errors['inverseLimit'], _inverseLimit),
            onSaved: (value) => _inverseLimit = value),
        SizedBox(height: spacing),
        BoolToggle(
          l10nKey: 'Account.referenceIncluded.title',
          l10nKeySummary: 'Account.referenceIncluded.summary',
          iconData: Icons.menu_book_rounded,
          initialValue:
              _referenceIncluded ?? widget.entity?.referenceIncluded ?? false,
          onChanged: (bool value) {
            setState(() {
              _referenceIncluded = value;
            });
          },
        ),
        SizedBox(height: spacing),
        BoolToggle(
          l10nKey: 'Account.topicPreferred.title',
          l10nKeySummary: 'Account.topicPreferred.summary',
          iconData: Icons.topic,
          initialValue:
              _topicPreferred ?? widget.entity?.topicPreferred ?? false,
          onChanged: (bool value) {
            setState(() {
              _topicPreferred = value;
            });
          },
        ),
        SizedBox(height: spacing),
        FontToggle(
            fieldKey: _fontTypeKey,
            l10nKey: 'Account.fontType.title',
            iconData: Icons.font_download_rounded,
            initialValue: widget.entity?.fontType ?? _fontType ?? FontType.Sans,
            onSaved: (value) => _fontType = value),
        SizedBox(height: spacing),
        DropdownInput<Canon>(
            l10nKey: 'Account.canon.title',
            iconData: Icons.sort,
            items: _canonMap!,
            initialValue: _canonMap != null &&
                    _canonMap!.containsKey(widget.entity?.canon)
                ? widget.entity?.canon
                : Canon.protestant,
            validator: Validators.compose([
              Validators.error<Canon?>(errors['canon'], _canon),
              Validators.required<Canon?>(ctx)
            ]),
            onSaved: (value) => _canon = value),
      ]);
  }

  void _options() {
    _languageMap = languageMap(context, includingCurrentLocales: true);
    _langRefMap = langRefMap(context, includingCurrentLocales: true);

    _frequencyMap = {
      1.25: L10n.of(context).t8('Frequency.veryOften'),
      1.5: L10n.of(context).t8('Frequency.often'),
      2.0: L10n.of(context).t8('Frequency.normally'),
      2.5: L10n.of(context).t8('Frequency.rarely'),
      3.0: L10n.of(context).t8('Frequency.veryRarely')
    };

    _canonMap = {
      Canon.protestant: L10n.of(context).t8('Canon.protestant'),
      Canon.lutheran: L10n.of(context).t8('Canon.lutheran'),
      Canon.eastern: L10n.of(context).t8('Canon.eastern'),
      Canon.roman: L10n.of(context).t8('Canon.roman'),
    };
  }
}
