import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/widgets/settings/flashcard_setting.dart';
import 'package:remem_me/widgets/settings/general_setting.dart';

import '../utils/build_context.dart';
import '../widgets/widgets.dart';

/// Navigation endpoint for settings management
/// Screen for accessing the various settings dialogs
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
      appBar: AppBar(title: Text(L10n.of(ctx).t8('Settings.title'))),
      body: Container(margin: const EdgeInsets.all(16.0), child: content(ctx)),
      drawer: screenSize(ctx) == ScreenSize.small
          ? NavDrawer(nav: BlocProvider.of<NavigationCubit>(ctx))
          : null,
    );
  }
  Widget content(BuildContext ctx) {
    return ListView(children: const [
      if (!kIsWeb) ReminderSetting(),
      SpeechSetting(),
      // FlashcardSetting(),
      StudySetting(),
      GeneralSetting(),
    ]);
  }
}
