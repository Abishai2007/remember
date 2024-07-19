import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:app_core/app_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:remem_me/config/app_config.dart';
import 'package:remem_me/util/build_context.dart';
import 'package:remem_me/widgets/settings/settings.dart';
import 'package:repository/repository.dart';

import '../../config/config.dart';
import '../../theme.dart';
import '../svg.dart';

class BasicInfo extends StatelessWidget {
  final AuthState authState;
  final void Function()? onRegister;
  final void Function()? onLogin;

  const BasicInfo(
      {super.key, required this.authState, this.onRegister, this.onLogin});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, viewport) {
        return OrientationBuilder(
            builder: (context, orientation) {
          return ValueListenableBuilder<Box>(
                  valueListenable: di<Settings>()
                      .listenable(keys: [Settings.TIP_VERSES_RECOVER_ON]),
                  builder: (context, bx, wdg) {
                    return Container(
                      constraints: BoxConstraints(maxHeight: viewport.maxHeight),
                      child: CustomScrollView(
                        slivers: [
                          if (!kIsWeb &&
                              Platform.isAndroid &&
                              AppConfig.appFlavor == Flavor.prod &&
                              (Settings().getBool(Settings.TIP_VERSES_RECOVER_ON) ??
                                  true))
                            SliverToBoxAdapter(child: TipRow.recover()),
                          SliverFillRemaining(
                            hasScrollBody: false,
                            child: Center(
                                child: orientation == Orientation.landscape
                                    ? _landscapeLayout(context)
                                    : _portraitLayout(context)),
                          ),
                        ],
                      ),
                    );
                  });
        });
      }
    );
  }

  Widget _portraitLayout(BuildContext ctx) {
    return Container(
        constraints: const BoxConstraints(maxWidth: 340.0),
        child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              _icon(),
              const SizedBox(height: 16),
              _text(ctx),
            ]));
  }

  Widget _landscapeLayout(BuildContext ctx) {
    return Container(
        constraints: const BoxConstraints(maxWidth: 816),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [_icon(), const SizedBox(width: 16), _text(ctx)]));
  }

  Widget _icon() {
    return Container(
      color: Colors.transparent,
      child: const SvgAsset('appicon', width: 192, height: 192),
    );
  }

  Widget _text(BuildContext ctx) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 340),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(L10n.of(ctx).t8('App.slogan'),
              style: Theme.of(ctx)
                  .textTheme
                  .headlineMedium!
                  .copyWith(letterSpacing: -1.5, fontSize: 28)),
          Text(L10n.of(ctx).t8('App.name'),
              style: Theme.of(ctx)
                  .textTheme
                  .headlineMedium!
                  .copyWith(fontSize: 36)),
          const SizedBox(height: 8),
          Text(L10n.of(ctx).t8('Start.summary'),
              style: Theme.of(ctx).textTheme.titleMedium,
              textAlign: TextAlign.center),
          const SizedBox(height: 8),
          _actions(ctx, authState),
        ],
      ),
    );
  }

  Widget _actions(BuildContext ctx, AuthState authState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        authState is RegisterSuccess || authState is ForgotPasswordSuccess
            ? Container(
                child: Text(
                    (authState as AuthMessageState)
                        .messages['messages']!
                        .join('\n'),
                    style: Theme.of(ctx).textTheme.titleMedium))
            : ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor:
                        AppTheme.appBar.colorScheme.secondaryContainer),
                onPressed: onRegister,
                child: Text(L10n.of(ctx).t8('Start.register').toUpperCase())),
        const SizedBox(height: 8),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.appBar.colorScheme.primary),
          onPressed: onLogin,
          child: Text(L10n.of(ctx).t8('Start.collections').toUpperCase()),
        ),
        TextButton(
            onPressed: launchDocumentation(ctx, path: 'privacy/'),
            child: Text(L10n.of(ctx).t8('Documentation.privacy'),
                style: Theme.of(ctx).textTheme.labelSmall)),
      ],
    );
  }
}
