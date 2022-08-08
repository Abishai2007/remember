import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:home_widget/home_widget.dart';
import 'package:app_core/app_core.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/text_to_speech/tts.dart';
import 'package:remem_me/blocs/text_to_speech/tts_handler.dart';
import 'package:remem_me/dialogs/dialogs.dart';
import 'package:remem_me/models/models.dart';
import 'package:remem_me/services/home_widget_service.dart';
import 'package:remem_me/services/rating_service.dart';
import 'package:remem_me/utils/build_context.dart';
import 'package:remem_me/utils/color.dart';
import 'package:remem_me/widgets/home_bar/undo_button.dart';
import 'package:remem_me/widgets/search/search.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:repository/repository.dart';
import 'package:rxdart/rxdart.dart';
import 'package:time_machine/time_machine.dart';

import '../routers/routers.dart';

final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

class HomeScreen extends StatefulWidget {
  final bool isBoxedView;

  const HomeScreen(this.isBoxedView, {Key? key}) : super(key: key);

  @override
  State<StatefulWidget> createState() {
    return _HomeScreenState();
  }
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late TabController _tabController;
  LocalDate today = DateService().today;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (!kIsWeb) HomeWidget.setAppGroupId('me.remem.app');
    _initTabController();
    _setTabToNewIfNoDueVerses();

    // For sharing or opening urls/text coming from outside the app while the app is in the memory
    ReceiveSharingIntent.getTextStream().listen((String value) {
      final nav = BlocProvider.of<NavigationCubit>(context);
      debugPrint('Text received when app in memory: $value');
      nav.go(HomePath(activity: 'edit'));
    }, onError: (err) {
      debugPrint("$err");
    });

    // For sharing or opening urls/text coming from outside the app while the app is closed
    ReceiveSharingIntent.getInitialText().then((String? value) {
      final nav = BlocProvider.of<NavigationCubit>(context);
      debugPrint('Text received when app closed: $value');
      nav.go(HomePath(activity: 'edit'));    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!kIsWeb) {
      HomeWidget.initiallyLaunchedFromHomeWidget().then(_launchedFromWidget);
      HomeWidget.widgetClicked.listen(_launchedFromWidget);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && DateService().today != today) {
      today = DateService().today;
      BlocProvider.of<TaggedVersesBloc>(context).add(TodayChanged());
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext ctx) {
    Future.delayed(Duration.zero, () => _checkForRating());
    final size = screenSize(ctx);
    switch (size) {
      case ScreenSize.small:
        return _scaffoldSmall(ctx);
      case ScreenSize.medium:
        return _scaffoldMedium(ctx);
      case ScreenSize.large:
        return _scaffoldLarge(ctx);
    }
  }

  void _checkForRating() {
    if (!kIsWeb && Platform.isIOS) {
      if (RatingService().isReadyForRating()) {
        showDialog(context: context, builder: (ctx) => RatingDialog());
      } else {
        RatingService().countTillRating();
      }
    }
  }

  void _initTabController() {
    final tabBloc = BlocProvider.of<TabBloc>(context);
    _tabController = TabController(vsync: this, length: 3)
      ..addListener(() {
        if (!_tabController.indexIsChanging) {
          tabBloc.add(TabUpdated(Box.values[_tabController.index]));
        }
      });
    _tabController.index = Box.values.indexOf(tabBloc.state.box);
  }

  void _setTabToNewIfNoDueVerses() async {
    final dueVerses = (await BlocProvider.of<OrderedVersesDueBloc>(context)
        .stream
        .firstWhere((state) => state is OrderSuccess)) as OrderSuccess;
    if (dueVerses.verses.isEmpty) {
      _tabController.index = Box.values.indexOf(Box.NEW);
    }
  }

  Scaffold _scaffoldSmall(BuildContext ctx) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: _appBar(ctx),
      body: _tabView(ctx),
      floatingActionButton: _fabRow(ctx),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      drawer: NavigationDrawer(nav: BlocProvider.of<NavigationCubit>(ctx)),
      endDrawer: const NavigationTags(),
    );
  }

  Widget _scaffoldMedium(BuildContext ctx) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: _appBar(ctx),
      body: _tabView(ctx),
      floatingActionButton: _fabRow(ctx),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      endDrawer: const NavigationTags(),
    );
  }

  Widget _scaffoldLarge(BuildContext ctx) {
    return Row(children: [
      Expanded(
          flex: 3,
          child: Scaffold(
            key: _scaffoldKey,
            appBar: _appBar(ctx, hasEndDrawer: false),
            body: _tabView(ctx),
            floatingActionButton: _fabRow(ctx),
            floatingActionButtonLocation:
                FloatingActionButtonLocation.centerFloat,
          )),
      Expanded(
          flex: 1,
          child: Container(
              decoration: const BoxDecoration(
                border: const Border(
                  left: const BorderSide(width: 1.0, color: AppColor.dark),
                ),
              ),
              child: const NavigationTags(popping: false))),
    ]);
  }

  Widget _tabView(BuildContext ctx) {
    return widget.isBoxedView
        ? TabBarView(controller: _tabController, children: [
            BlocProvider<OrderedVersesBloc>.value(
              value: BlocProvider.of<OrderedVersesNewBloc>(ctx),
              child: OrderedVerses(),
            ),
            BlocProvider<OrderedVersesBloc>.value(
              value: BlocProvider.of<OrderedVersesDueBloc>(ctx),
              child: OrderedVerses(),
            ),
            BlocProvider<OrderedVersesBloc>.value(
              value: BlocProvider.of<OrderedVersesKnownBloc>(ctx),
              child: OrderedVerses(),
            )
          ])
        : BlocProvider<OrderedVersesBloc>.value(
            value: BlocProvider.of<OrderedVersesAllBloc>(ctx),
            child: OrderedVerses());
  }

  PreferredSizeWidget _appBar(BuildContext ctx, {bool hasEndDrawer = true}) {
    return StackedBar(
        key: const ValueKey('homeBar'),
        base: _homeBar(ctx, hasEndDrawer),
        overlay: BlocBuilder<SelectionBloc, SelectionState>(
            builder: (context, state) {
          return Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: state.isSearchActive
                  ? const SearchBar()
                  : state.selection.length > 0
                      ? SelectionBar()
                      : const SizedBox.shrink());
        }));
  }

  PreferredSizeWidget _homeBar(BuildContext ctx, bool hasEndDrawer) {
    return AppBar(
      title: HomeTitle(),
      actions: [
        const UndoButton(),
        SearchButton(),
        if (hasEndDrawer)
          IconButton(
            tooltip: L10n.of(ctx).t8('Tags.navigation'),
            icon: FilterIcon(),
            onPressed: () => _scaffoldKey.currentState!.openEndDrawer(),
          ),
      ],
      bottom: widget.isBoxedView
          ? BoxTabBar(_tabController)
          : const BoxAllBar() as PreferredSizeWidget,
    );
  }

  Widget _fabRow(BuildContext ctx) {
    return BlocBuilder<AccountsBloc, EntitiesState<AccountEntity>>(builder:
        (BuildContext ctx, EntitiesState<AccountEntity> accountsState) {
      return Visibility(
          visible: accountsState is EntitiesLoadSuccess<AccountEntity>,
          child: StreamBuilder<PlaybackState>(
              stream: TtsHandler().playbackState,
              builder: (ctx, snapshot) =>
                  snapshot.data?.processingState == AudioProcessingState.ready
                      ? TtsFabRow()
                      : BoxFabRow()));
    });
  }

  void _launchedFromWidget(Uri? uri) async {
    debugPrint('HomeScreen._launchedFromWidget()');
    debugPrint('uri: $uri');
    if(!mounted) return;  // RETURN
    final filteredBloc = BlocProvider.of<FilteredVersesBloc>(context);
    if (uri != null) {
      await _launchFlashcard(uri);
    } else if (filteredBloc.state is FilteredVersesLoadSuccess) {
      _refreshTab();
    }
  }

  Future<void> _launchFlashcard(Uri uri) async {
    final nav = BlocProvider.of<NavigationCubit>(context);
    final flashcardBloc = BlocProvider.of<FlashcardBloc>(context);
    final taggedVersesBloc = BlocProvider.of<TaggedVersesBloc>(context);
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
        _tabController.index = Box.values.indexOf(box);
        flashcardBloc.add(SingleFlashcardLoaded(
            verse: result.first, box: box, inverse: box == Box.KNOWN));
        nav.go(HomePath(id: id));
      }
    }
  }

  void _refreshTab() {
    setState(() {});
    final tabBloc = BlocProvider.of<TabBloc>(context);
    _tabController.index = Box.values.indexOf(tabBloc.state.box);
  }
}
