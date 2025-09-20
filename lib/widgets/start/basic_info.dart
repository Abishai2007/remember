import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:app_core/app_core.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:remem_me/util/build_context.dart';
import 'package:remem_me/widgets/settings/settings.dart';
import 'package:repository/repository.dart';

import '../../theme.dart';
import '../svg.dart';

class BasicInfo extends StatefulWidget {
  final void Function()? onRegister;
  final void Function()? onLogin;

  const BasicInfo({super.key, this.onRegister, this.onLogin});

  @override
  State<BasicInfo> createState() => _BasicInfoState();
}

class _BasicInfoState extends State<BasicInfo> {
  final ScrollController _scrollController = ScrollController();
  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isDisposed) return const SizedBox.shrink();

    return ValueListenableBuilder<Box>(
        valueListenable:
            I<Settings>().listenable(keys: [Settings.TIP_VERSES_RECOVER]),
        builder: (context, box, child) {
          final showTip = !kIsWeb &&
              (I<Settings>().getBool(Settings.TIP_VERSES_RECOVER) ?? true);
          final size = screenSize(context);
          final isLargeScreen = size != ScreenSize.small;

          return OrientationBuilder(builder: (context, orientation) {
            return isLargeScreen
                ? _largeScreenLayout(context, orientation, showTip)
                : _smallScreenLayout(context, orientation, showTip);
          });
        });
  }

  Widget _smallScreenLayout(
      BuildContext context, Orientation orientation, bool showTip) {
    return Scrollbar(
        controller: _scrollController,
        child: ScrollConfiguration(
            behavior:
                ScrollConfiguration.of(context).copyWith(scrollbars: false),
            child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.all(16.0),
                child: Center(
                    child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          if (showTip)
                            TipRow.recover(context)
                          else
                            const SizedBox(height: 16.0),
                          const SizedBox(height: 8),
                          orientation == Orientation.landscape
                              ? _landscapeLayout(context)
                              : _portraitLayout(context),
                        ]))))));
  }

  Widget _largeScreenLayout(
      BuildContext context, Orientation orientation, bool showTip) {
    return Column(children: [
      if (showTip)
        Padding(
            padding: const EdgeInsets.all(16.0),
            child: Center(
                child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: TipRow.recover(context),
            ))),
      Expanded(
          child: Scrollbar(
              controller: _scrollController,
              child: ScrollConfiguration(
                  behavior: ScrollConfiguration.of(context)
                      .copyWith(scrollbars: false),
                  child: Center(
                      child: SingleChildScrollView(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(16.0),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 640),
                            child: orientation == Orientation.landscape
                                ? _landscapeLayout(context)
                                : _portraitLayout(context),
                          )))))),
    ]);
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
    return ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            mainAxisSize: MainAxisSize.max,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(width: 16),
              _icon(),
              const SizedBox(width: 16),
              Expanded(child: _text(ctx)),
            ]));
  }

  Widget _icon() {
    return const SvgAsset('appicon', width: 160, height: 160);
  }

  Widget _text(BuildContext ctx) {
    return Container(
        constraints: const BoxConstraints(maxWidth: 336),
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                L10n.of(ctx).t8('App.slogan'),
                style: Theme.of(ctx).textTheme.headlineMedium!.copyWith(
                      color: Theme.of(ctx).colorScheme.primary,
                      letterSpacing: -1.5,
                      fontSize: 28,
                    ),
                textAlign: TextAlign.center,
              ),
              Text(
                L10n.of(ctx).t8('App.name'),
                style: Theme.of(ctx).textTheme.headlineMedium!.copyWith(
                      fontSize: 36,
                      color: Theme.of(ctx).colorScheme.primary,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                L10n.of(ctx).t8('Start.summary'),
                style: Theme.of(ctx).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              _btnRegister(ctx),
              const SizedBox(height: 8),
              _btnLogin(ctx),
              _btnPrivacy(ctx),
            ]));
  }

  ElevatedButton _btnRegister(BuildContext ctx) {
    return _buildActionButton(
      ctx: ctx,
      key: const ValueKey('registerButton'),
      textKey: 'Start.register',
      backgroundColor: AppTheme.light.colorScheme.secondary,
      onPressed: widget.onRegister,
    );
  }

  ElevatedButton _btnLogin(BuildContext ctx) {
    return _buildActionButton(
      ctx: ctx,
      key: const ValueKey('loginButton'),
      textKey: 'Start.login',
      backgroundColor: AppTheme.light.colorScheme.primary,
      onPressed: widget.onLogin,
    );
  }

  TextButton _btnPrivacy(BuildContext ctx) {
    return TextButton(
        onPressed: launchDocumentation(ctx, path: 'privacy/'),
        child: Text(L10n.of(ctx).t8('Documentation.privacy'),
            style: Theme.of(ctx).textTheme.bodySmall));
  }

  ElevatedButton _buildActionButton({
    required BuildContext ctx,
    required String textKey,
    required Color backgroundColor,
    required VoidCallback? onPressed,
    Key? key,
  }) {
    return ElevatedButton(
      key: key,
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        backgroundColor: backgroundColor,
      ),
      onPressed: onPressed,
      child: SizedBox(
        width: double.infinity,
        child: Text(
          L10n.of(ctx).t8(textKey).toUpperCase(),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
