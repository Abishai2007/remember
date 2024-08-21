import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:app_core/app_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:remem_me/util/build_context.dart';
import 'package:remem_me/widgets/settings/settings.dart';
import 'package:repository/repository.dart';

import '../../config/config.dart';
import '../../theme.dart';
import '../svg.dart';

class BasicInfo extends StatefulWidget {
  final AuthState authState;
  final void Function()? onRegister;
  final void Function()? onLogin;

  const BasicInfo(
      {super.key, required this.authState, this.onRegister, this.onLogin});

  @override
  State<BasicInfo> createState() => _BasicInfoState();
}

class _BasicInfoState extends State<BasicInfo> {
  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(builder: (context, orientation) {
      return ValueListenableBuilder<Box>(
          valueListenable:
              di<Settings>().listenable(keys: [Settings.TIP_VERSES_RECOVER_ON]),
          builder: (context, bx, wdg) {
            return Scrollbar(
              thumbVisibility: true,
              controller: _scrollController,
              child: CustomScrollView(controller: _scrollController, slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16.0, 0.0, 4.0, 0.0),
                    child: !kIsWeb &&
                            Platform.isAndroid &&
                            AppConfig.appFlavor == Flavor.prod &&
                            (Settings()
                                    .getBool(Settings.TIP_VERSES_RECOVER_ON) ??
                                true)
                        ? TipRow.recover()
                        : const SizedBox(height: 16.0),
                  ),
                ),
                SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                        child: orientation == Orientation.landscape
                            ? _landscapeLayout(context)
                            : _portraitLayout(context)))
              ]),
            );
          });
    });
  }

  Widget _portraitLayout(BuildContext ctx) {
    return Column(
        mainAxisAlignment: MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          _icon(),
          const SizedBox(height: 16),
          _text(ctx),
        ]);
  }

  Widget _landscapeLayout(BuildContext ctx) {
    return Row(
        mainAxisAlignment: MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 16),
          _icon(),
          Flexible(child: _text(ctx)),
        ]);
  }

  Widget _icon() {
    return Container(
      color: Colors.transparent,
      child: const SvgAsset('appicon', width: 160, height: 160),
    );
  }

  Widget _text(BuildContext ctx) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 336),
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(L10n.of(ctx).t8('App.slogan'),
              style: Theme.of(ctx).textTheme.headlineMedium!.copyWith(
                    color: Theme.of(ctx).colorScheme.primary,
                    letterSpacing: -1.5,
                    fontSize: 28,
                  )),
          Text(L10n.of(ctx).t8('App.name'),
              style: Theme.of(ctx).textTheme.headlineMedium!.copyWith(
                    fontSize: 36,
                    color: Theme.of(ctx).colorScheme.primary,
                  )),
          const SizedBox(height: 8),
          Text(L10n.of(ctx).t8('Start.summary'),
              style: Theme.of(ctx).textTheme.titleMedium,
              textAlign: TextAlign.center),
          const SizedBox(height: 8),
          _actions(ctx, widget.authState),
        ],
      ),
    );
  }

  Widget _actions(BuildContext ctx, AuthState authState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        authState is RegisterSuccess || authState is ForgotPasswordSuccess
            ? Text(
                (authState as AuthMessageState)
                    .messages['messages']!
                    .join('\n'),
                style: Theme.of(ctx).textTheme.titleMedium)
            : ElevatedButton(
                style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: Theme.of(ctx).colorScheme.secondaryFixed),
                onPressed: widget.onRegister,
                child: Text(L10n.of(ctx).t8('Start.register').toUpperCase())),
        const SizedBox(height: 8),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Theme.of(context).colorScheme.primaryFixed),
          onPressed: widget.onLogin,
          child: Text(L10n.of(ctx).t8('Start.collections').toUpperCase()),
        ),
        TextButton(
            onPressed: launchDocumentation(ctx, path: 'privacy/'),
            child: Text(L10n.of(ctx).t8('Documentation.privacy'),
                style: Theme.of(ctx).textTheme.bodySmall)),
      ],
    );
  }
}
