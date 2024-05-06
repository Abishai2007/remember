import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/routers/routers.dart';
import 'package:repository/repository.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/rating_service.dart';
import '../../util/util.dart';

class NavigationMenu extends StatelessWidget {
  final bool poppable;

  const NavigationMenu({Key? key, this.poppable = false}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final nav = BlocProvider.of<NavigationCubit>(context);
    final hasCurrentAccount = di<CurrentAccount>().id > -1;
    return BlocBuilder<NavigationCubit, AppRoutePath>(
        builder: (BuildContext ctx, state) {
      final auth = BlocProvider.of<AuthBloc>(ctx).state;
      return Column(children: [
        ListTile(
          leading: const Icon(Icons.home_rounded),
          title: Text(L10n.of(ctx).t8('Verses.title')),
          selected: state is HomePath,
          onTap: () async {
            nav.goHome();
            if (poppable) Navigator.pop(ctx);
          },
        ),
        if (auth is LoginSuccess && hasCurrentAccount)
          ListTile(
            leading: const Icon(Icons.new_label_rounded),
            title: Text(L10n.of(ctx).t8('Tags.edit')),
            selected: state is TagsPath,
            onTap: () async {
              nav.go(TagsPath());
              if (poppable) Navigator.pop(ctx);
            },
          ),
        ListTile(
          leading: const Icon(Icons.collections_bookmark_rounded),
          title: Text(L10n.of(ctx).t8('Collections.title')),
          selected: state is CollectionsPath,
          onTap: () async {
            nav.go(CollectionsPath());
            if (poppable) Navigator.pop(ctx);
          },
        ),
        if (auth is LoginSuccess && hasCurrentAccount)
          ListTile(
            leading: const Icon(Icons.trending_up_rounded),
            title: Text(L10n.of(ctx).t8('Scores.title')),
            selected: state is ScoresPath,
            onTap: () async {
              nav.go(ScoresPath());
              if (poppable) Navigator.pop(ctx);
            },
          ),
        if (auth is LoginSuccess && hasCurrentAccount && kIsWeb)
          ListTile(
            leading: const Icon(Icons.restore_from_trash_rounded),
            title: Text(L10n.of(ctx).t8('Verses.restore')),
            selected: state is VerseBinPath,
            onTap: () async {
              nav.go(VerseBinPath());
              if (poppable) Navigator.pop(ctx);
            },
          ),
        if (auth is LoginSuccess && hasCurrentAccount)
          ListTile(
            leading: const Icon(Icons.folder_shared_rounded),
            title: Row(
              children: [
                Text(L10n.of(ctx).t8('Account.title')),
                const SizedBox(width: 8),
                Expanded(
                    child: Text(di<CurrentAccount>().name,
                        style: Theme.of(context).textTheme.bodyMedium,
                        overflow: TextOverflow.ellipsis)),
              ],
            ),
            selected: state is AccountEditPath,
            onTap: () {
              nav.go(AccountEditPath(di<CurrentAccount>().state!.id));
              if (poppable) Navigator.pop(ctx);
            },
          ),
        ListTile(
          leading: const Icon(Icons.settings_rounded),
          title: Text(L10n.of(ctx).t8('Settings.title')),
          selected: state is SettingsPath,
          onTap: () async {
            nav.go(SettingsPath());
            if (poppable) Navigator.pop(ctx);
          },
        ),
        ListTile(
          leading: const Icon(Icons.help_outline_rounded),
          title: Text(L10n.of(ctx).t8('Documentation.title')),
          onTap: () async {
            await launchDocumentation(ctx, doc: kIsWeb ? '' : 'docs/')();
            if (poppable) Navigator.pop(ctx);
          },
        ),
        if (!kIsWeb && RatingService().isReadyForRating())
          ListTile(
              leading: const Icon(Icons.star_rounded),
              title: Text(L10n.of(ctx).t8('Rating.title')),
              onTap: () => _rate(ctx)),
/*        if (!kIsWeb &&
            RatingService().isReadyForRating() &&
            !RatingService().isRatingDone())
          Card(
              margin: const EdgeInsets.symmetric(horizontal: 8.0),
              color: AppColor.dark,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
              child: InkWell(
                  onTap: () => _rate(ctx),
                  child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          Text(L10n.of(ctx).t8('Rating.message'), style: const TextStyle(color: Colors.white),),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List<Icon>.generate(
                                5,
                                (_) => const Icon(Icons.star_rounded,
                                    color: Flat.amber),
                                growable: false)),
                        ],
                      )))),*/
        if (kDebugMode)
          ListTile(
              leading: const Icon(Icons.style_rounded),
              title: const Text('Styles'),
              onTap: () async {
                nav.go(StylesPath());
                if (poppable) Navigator.pop(ctx);
              }),
      ]);
    });
  }

  Future<void> _rate(BuildContext ctx) async {
    RatingService().markRatingDone();
    final uri = await RatingService().uriStore();
    if (await canLaunchUrl(uri)) await launchUrl(uri);
    if (!ctx.mounted) return; // RETURN
    if (poppable) Navigator.pop(ctx);
  }
}
