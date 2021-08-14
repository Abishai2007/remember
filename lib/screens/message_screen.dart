import 'package:flutter/material.dart';
import 'package:message_core/message_core.dart';
import 'package:remem_me/utils/build_context.dart';

class MessageScreen extends StatelessWidget {
  final String? title;
  final Map<String, List<String>> messages;

  const MessageScreen(this.messages, {Key? key, this.title}) : super(key: key);

  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
        appBar: AppBar(
          title: Text(L10n.of(ctx)!.t8('Start.title')!),
          actions: [
            IconButton(
                onPressed: launchDocumentation(ctx),
                icon: Icon(Icons.info_outline_rounded))
          ],
        ),
        body: Padding(
            padding: EdgeInsets.all(16.0),
            child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (title != null)
                Text(
                  title!,
                  style: Theme.of(ctx).textTheme.headline4,
                ),
              if (title != null) const SizedBox(height: 16),
              Text(
                messages['messages']!.join('\n'),
                style: Theme.of(ctx).textTheme.subtitle1,
              ),
            ]))));
  }
}
