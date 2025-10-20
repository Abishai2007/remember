import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';
import 'package:remem_me/blocs/navigation/navigation_cubit.dart';
import 'package:remem_me/blocs/tab/tab_bloc.dart';
import 'package:remem_me/blocs/tab/tab_event.dart';
import 'package:remem_me/models/box.dart';
import 'package:remem_me/models/collections/fetch_exception.dart';
import 'package:remem_me/services/subscription_service.dart';
import 'package:remem_me/paths/paths.dart';
import 'package:remem_me/theme.dart';
import 'package:repository/repository.dart';

/// Button for subscribing to collections.
/// Shows three states: Subscribe / Subscribed / Loading
class SubscribeButton extends StatefulWidget {
  final int deckId;
  final int publisherId;

  const SubscribeButton({
    required this.deckId,
    required this.publisherId,
    super.key,
  });

  @override
  State<SubscribeButton> createState() => _SubscribeButtonState();
}

class _SubscribeButtonState extends State<SubscribeButton> {
  bool _isLoading = false;

  bool get _isSubscribed => I<SubscriptionService>().isSubscribed(widget.deckId);

  bool get _canSubscribe {
    final auth = I<AuthBloc>().state;
    if (auth is! Access) return false;

    final account = I<CurrentAccount>().state;
    if (account == null) return false;
    if (account.id == widget.publisherId) return false;
    return !_isSubscribed;
  }

  @override
  Widget build(BuildContext context) {
    if (_isSubscribed) {
      return _subscribedButton(context);
    }

    return IconButton(
      disabledColor: AppTheme.dark.disabledColor,
      tooltip: _getTooltip(context),
      icon: _isLoading
          ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).appBarTheme.foregroundColor ?? Colors.white,
                  )),
            )
          : const Icon(Icons.bookmark_add_rounded),
      onPressed: _canSubscribe && !_isLoading ? _subscribe : null,
    );
  }

  Widget _subscribedButton(BuildContext context) {
    return IconButton(
      tooltip: L10n.of(context).t8('Subscription.subscribed'),
      icon: const Icon(Icons.bookmark_added_rounded),
      onPressed: () => I<NavigationCubit>().go(const TagsPath()),
    );
  }

  String _getTooltip(BuildContext context) {
    final auth = I<AuthBloc>().state;
    final account = I<CurrentAccount>().state;

    if (auth is! Access) {
      return '${L10n.of(context).t8('Subscription.subscribe')} '
          '(${L10n.of(context).t8('User.login.required')})';
    }

    if (account == null) {
      return '${L10n.of(context).t8('Subscription.subscribe')} '
          '(${L10n.of(context).t8('Account.missing')})';
    }

    if (account.id == widget.publisherId) {
      return L10n.of(context).t8('Subscription.ownCollection');
    }

    return L10n.of(context).t8('Subscription.subscribe');
  }

  Future<void> _subscribe() async {
    setState(() => _isLoading = true);

    try {
      final result = await I<SubscriptionService>().subscribe(widget.deckId);

      if (!mounted) return;

      // Navigate to home screen, NEW tab to show imported verses
      I<NavigationCubit>().go(const HomePath());
      I<TabBloc>().add(const TabUpdated(VerseBox.NEW));

      // Show simple info message
      I<MessageService>().info(
        L10n.of(context)
            .t8('Subscription.subscribeSuccess', ['${result.versesAdded}']),
      );
    } on MessageException catch (e) {
      if (!mounted) return;
      I<MessageService>().warn(
        e.messages.values.expand((list) => list).join('\n'),
      );
    } on FetchException catch (e) {
      if (!mounted) return;
      I<MessageService>().warn(
        '${L10n.of(context).t8('Error.network')}: ${e.message}',
      );
    } on TimeoutException catch (_) {
      if (!mounted) return;
      I<MessageService>().warn(
        L10n.of(context).t8('Error.timeout'),
      );
    } catch (e) {
      if (!mounted) return;
      I<MessageService>().warn(
        '${L10n.of(context).t8('Error.general')}: $e',
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
