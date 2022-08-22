import 'package:app_core/app_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/services/verse_service.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';
import 'package:share_plus/share_plus.dart';

import '../blocs/blocs.dart';
import '../models/models.dart';
import '../routers/routers.dart';
import '../screens/screens.dart';
import '../utils/const.dart';
import 'navigators.dart';

class HomeNavigator extends BaseNavigator<HomePath> {
  late Box _box;
  late List<Verse>? _verses;
  late NavigationCubit _nav;
  late FlashcardBloc _flashcardBloc;

  HomeNavigator(HomePath path, {required void Function() onNotify})
      : super(path, onNotify: onNotify);

  @override
  Widget build(BuildContext ctx) {
    _init(ctx);
    return Navigator(
      key: BaseNavigator.navigatorKey,
      pages: [
        FadeAnimationPage(
          child: _home(),
          key: ValueKey('HomePage'),
        ),
        if (path.id != null) ...[
          MaterialPage(
            child: _flashcardScreen(ctx),
            key: ValueKey('FlashcardPage'),
          ),
          if (path.activity == HomeActivity.study)
            CupertinoPage(
              child: _studyScreen(),
              key: ValueKey('StudyPage'),
            ),
          if (path.activity == HomeActivity.edit)
            CupertinoPage(
              child: _verseEditScreen(),
              key: ValueKey('VerseEditPage'),
            ),
        ],
        if (path.activity == HomeActivity.add)
          CupertinoPage(
            child: _verseAddScreen(ctx, path.data),
            key: ValueKey('VerseAddPage'),
          )
      ],
      onPopPage: (route, result) {
        if (path.activity != null) {
          _nav.go(HomePath(id: path.id));
        } else if (path.id != null) {
          _nav.go(HomePath());
        }
        return popPage(route, result);
      },
    );
  }

  Widget _flashcardScreen(BuildContext ctx) {
    if (path.quiz != null) {
      var index = 0;
      if(path.id != null) {
        index = _verses!.indexWhere((verse) => verse.id == path.id);
        if(index < 0) index = 0;
      }
      _flashcardBloc.add(MultiFlashcardLoaded(
          verses: _verses!, box: _box, index: index, inverse: path.quiz == Quiz.inverse));
    }
    return BlocProvider<FlashcardBloc>.value(
      value: _flashcardBloc,
      child: FlashcardScreen(
        onEdit: (verse) =>
            _nav.go(HomePath(id: verse.id, activity: HomeActivity.edit)),
        onStudy: (verse) =>
            _nav.go(HomePath(id: verse.id, activity: HomeActivity.study)),
        onShare: (verse) => Share.share(
            '${verse.passage}\n\n${VerseService().subject(verse)}\n$WEB_URL',
            subject: VerseService().subject(verse)),
      ),
    );
  }

  Future<void> _launchFlashcard(BuildContext ctx, Uri uri) async {
    final taggedVersesBloc = BlocProvider.of<TaggedVersesBloc>(ctx);
    int id = uri.port;
    Box box =
        Box.values.firstWhere((box) => box.name == uri.host.toUpperCase());
    final versesState = await taggedVersesBloc.stream
        .startWith(taggedVersesBloc.state)
        .firstWhere((state) =>
            state is TaggedVersesSuccess || state is TaggedVersesFailure);
    if (versesState is TaggedVersesSuccess) {
      final result = versesState.verses.where((verse) => verse.id == id);
      if (result.isNotEmpty) {
        // _tabController.index = Box.values.indexOf(box);
        _flashcardBloc.add(SingleFlashcardLoaded(
            verse: result.first, box: box, inverse: box == Box.KNOWN));
        _nav.go(HomePath(id: id));
      }
    }
  }

  Widget _home() => Builder(builder: (ctx) {
        return MultiBlocProvider(
            providers: [
              BlocProvider<TabBloc>.value(value: di.get<TabBloc>()),
              BlocProvider<FilteredVersesBloc>.value(
                  value: di.get<FilteredVersesBloc>()),
              BlocProvider<FlashcardBloc>.value(value: _flashcardBloc),
              BlocProvider<SelectionBloc>(
                  create: (ctx) => SelectionBloc(
                      tabBloc: di.get<TabBloc>(),
                      versesBloc: di.get<VersesBloc>())),
            ],
            child: BlocBuilder<TabBloc, TabState>(
                buildWhen: (prev, next) => prev.isBoxed != next.isBoxed,
                builder: (context, state) {
                  return HomeScreen(state.isBoxed,
                      key: ValueKey(state.isBoxed));
                }));
      });

  Builder _studyScreen() {
    return Builder(builder: (context) {
      final verse =
          (BlocProvider.of<FlashcardBloc>(context).state as FlashcardRun).verse;
      return BlocProvider<StudyBloc>(
          create: (ctx) => StudyBloc()..add(StudyStarted(verse)),
          child: StudyScreen());
    });
  }

  Widget _verseAddScreen(BuildContext ctx, String? data) => EditVerseScreen(
        onSave: (context, verse) async {
          final accountsBloc = BlocProvider.of<AccountsBloc>(ctx);
          var account = di.get<CurrentAccount>().state!;
          if (verse.source != account.defaultSource) {
            if (verse.source == null) {
              account = account.copyWith(nullValues: ['defaultSource']);
            } else {
              account = account.copyWith(defaultSource: verse.source);
            }
            await RepositoryProvider.of<AccountsRepository>(ctx)
                .update(account);
            accountsBloc
                .add(EntitiesUpdated<Account>([account], persist: false));
          }
          await RepositoryProvider.of<VersesRepository>(ctx).create(verse);
          BlocProvider.of<VersesBloc>(ctx)
              .add(EntitiesAdded<Verse>([verse], persist: false));
        },
        sharedData: data,
      );

  Widget _verseEditScreen() {
    return Builder(builder: (ctx) {
      return EditVerseScreen(
          onSave: (context, verse) async {
            await RepositoryProvider.of<VersesRepository>(ctx).update(verse);
            BlocProvider.of<VersesBloc>(ctx)
                .add(EntitiesUpdated<Verse>([verse], persist: false));
            BlocProvider.of<FlashcardBloc>(context)
                .add(FlashcardVerseUpdated(verse));
          },
          verse: (BlocProvider.of<FlashcardBloc>(ctx).state as FlashcardRun)
              .verse);
    });
  }

  void _init(BuildContext ctx) {
    _nav = di.get<NavigationCubit>();
    _flashcardBloc = di.get<HomeFlashcardBloc>();
    TabBloc tabBloc = di.get<TabBloc>();
    final currentOrderBloc = OrderedVersesBloc.from(ctx, tabBloc.state);
    if (path.id == null ||
        currentOrderBloc.state is! OrderSuccess) {
      _box = tabBloc.state.box;
      _verses = null;
    } else {
      final OrderedVersesBloc orderBloc;
      if (tabBloc.state.isBoxed) {
        orderBloc = [
          di.get<OrderedVersesNewBloc>(),
          di.get<OrderedVersesDueBloc>(),
          di.get<OrderedVersesKnownBloc>(),
        ].firstWhere((bloc) => (bloc.state as OrderSuccess)
            .verses
            .any((verse) => verse.id == path.id));
      } else {
        orderBloc = di.get<OrderedVersesAllBloc>();
      }
      _box = orderBloc.box;
      _verses = (orderBloc.state as OrderSuccess).verses;
    }
  }
}
