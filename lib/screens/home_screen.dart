import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/text_to_speech/tts.dart';
import 'package:remem_me/routes.dart';
import 'package:remem_me/services/legacy_service.dart';
import 'package:remem_me/widgets/search/search.dart';
import 'package:remem_me/widgets/user/user.dart';
import 'package:remem_me/widgets/widgets.dart';
import 'package:repository_core/repository_core.dart';
import 'package:repository_http/repository_http.dart';

final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

class HomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return DefaultTabController(
        length: 3,
        child: Scaffold(
          key: _scaffoldKey,
          appBar: _appBar(ctx),
          body: _tabView(ctx),
          floatingActionButton: _fabRow(ctx),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
          drawer: NavigationDrawer(
              onAction: (action, {payload}) => _do(ctx, action, payload)),
          endDrawer: NavigationTags(),
        ));
  }

  TabBarView _tabView(BuildContext ctx) {
    return TabBarView(children: [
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
      ),
    ]);
  }

  PreferredSizeWidget _appBar(BuildContext ctx) {
    return StackedBar(
        base: _homeBar(ctx),
        overlay: BlocBuilder<SelectionBloc, SelectionState>(
            builder: (context, state) {
          return state.isSearchActive
              ? SearchBar()
              : state.selection.length > 0
                  ? SelectionBar()
                  : SizedBox.shrink();
        }));
  }

  PreferredSizeWidget _homeBar(BuildContext ctx) {
    return AppBar(
/*      flexibleSpace: Container(
        decoration: new BoxDecoration(
          gradient: new LinearGradient(
              colors: [
                Color(0xFFdd1133),
                Color(0xFFb31133),
              ],
              begin: const FractionalOffset(0.0, 0.0),
              end: const FractionalOffset(0.0, 1.0),
              tileMode: TileMode.clamp),
        ),
      ),*/
      title: HomeTitle(),
      actions: [
        IconButton(
          icon: Icon(Icons.search_rounded),
          onPressed: () {
            BlocProvider.of<SelectionBloc>(ctx).add(SearchActivated());
          },
        ),
        IconButton(
          icon: Icon(Icons.label_off_rounded),
          onPressed: () => _scaffoldKey.currentState.openEndDrawer(),
        ),
      ],
      bottom: BoxTabBar(),
    );
  }

  Widget _fabRow(BuildContext ctx) {
    return BlocBuilder<TtsBloc, TtsState>(
        builder: (BuildContext ctx, TtsState state) {
      return state is TtsOn ? TtsFabRow() : BoxFabRow();
    });
  }

  void _do(BuildContext ctx, HomeMenuAction action, dynamic payload) {
    switch (action) {
      case HomeMenuAction.attachAccount:
        _attachAccount(ctx);
        break;
      case HomeMenuAction.login:
        // TODO: Handle this case.
        break;
      case HomeMenuAction.logout:
        BlocProvider.of<AuthBloc>(ctx).add(LoggedOut());
        Navigator.of(ctx).pushReplacementNamed(RememMeRoutes.start);
        break;
      case HomeMenuAction.addAccount:
        Navigator.pushNamed(ctx, RememMeRoutes.addAccount);
        break;
      case HomeMenuAction.editAccount:
        Navigator.pushNamed(ctx, RememMeRoutes.editAccount,
            arguments: (BlocProvider.of<AccountsBloc>(ctx).state
            as AccountsLoadSuccess)
                .currentAccount);
        break;
    }
  }

  _attachAccount(BuildContext ctx) async {
    Map<String, String> initialCredentials = const {};
    Map<String, List<String>> errors = const {};
    while (errors != null) {
      errors = await showDialog<Map<String, List<String>>>(
          barrierDismissible: false,
          context: ctx,
          builder: (BuildContext context) => UserForm(
                initial: initialCredentials,
                errors: errors,
                repeatPassword: false,
                emailAsUsername: false,
                titleL10nKey: 'User.login.title',
                submitL10nKey: 'User.login.submit',
                onSubmit: (Map<String, String> credentials) async {
                  initialCredentials = credentials;
                  try {
                    final account = await LegacyService().attachAccount(
                        name: credentials['name'],
                        password: credentials['password']);
                    BlocProvider.of<AccountsBloc>(ctx).add(
                        // todo: Looking up a deactivated widget's ancestor is unsafe.
                        EntitiesAdded<AccountEntity>([account],
                            persist: false));
                    Navigator.of(ctx).pop();
                  } on RepositoryException catch (e) {
                    Navigator.of(ctx).pop(e.messages);
                  }
                },
              ));
    }
  }
}
