import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/blocs/current_account/current_account.dart';
import 'package:remem_me/blocs/navigation/navigation_cubit.dart';
import 'package:remem_me/services/subscription_service.dart';
import 'package:remem_me/paths/paths.dart';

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
  late SubscriptionService _subscriptionService;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _subscriptionService = I<SubscriptionService>();
  }

  bool get _isSubscribed => _subscriptionService.isSubscribed(widget.deckId);

  bool get _canSubscribe {
    final account = I<CurrentAccount>().state;
    if (account == null) return false;
    if (account.id == widget.publisherId) return false; // Can't subscribe to own
    return !_isSubscribed;
  }

  @override
  Widget build(BuildContext context) {
    if (_isSubscribed) {
      return _subscribedButton(context);
    }

    return IconButton(
      tooltip: _getTooltip(context),
      icon: _isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.bookmark_add_rounded),
      onPressed: _canSubscribe && !_isLoading ? _subscribe : null,
    );
  }

  Widget _subscribedButton(BuildContext context) {
    return IconButton(
      tooltip: L10n.of(context).t8('Subscription.subscribed'),
      icon: const Icon(Icons.bookmark_added_rounded),
      color: Theme.of(context).colorScheme.primary,
      onPressed: () => _navigateToTagsList(context),
    );
  }

  String _getTooltip(BuildContext context) {
    final account = I<CurrentAccount>().state;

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
      final result = await _subscriptionService.subscribe(widget.deckId);

      if (!mounted) return;

      // Show success snackbar with navigation to tags list
      MessageService().show(
        SnackBar(
          content: Text(L10n.of(context).t8('Subscription.subscribeSuccess',
              ['${result.versesAdded}'])),
          action: SnackBarAction(
            label: L10n.of(context).t8('Subscription.viewInCollections'),
            onPressed: () => _navigateToTagsList(context),
          ),
          duration: const Duration(seconds: 8),
        ),
      );

      setState(() => _isLoading = false);
    } on MessageException catch (e) {
      if (!mounted) return;

      MessageService().show(
        SnackBar(
          content: Text(e.messages.values.expand((list) => list).join('\n')),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );

      setState(() => _isLoading = false);
    }
  }

  void _navigateToTagsList(BuildContext context) {
    I<NavigationCubit>().go(TagsPath());
  }
}
