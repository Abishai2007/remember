import 'package:flutter/material.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';
import 'package:remem_me/models/bibles/bibles.dart';

class PasteFab extends StatefulWidget {
  final BibleQuery query;

  const PasteFab({
    super.key,
    required this.query,
  });

  @override
  State<StatefulWidget> createState() {
    return _PasteFabState();
  }
}

class _PasteFabState extends State<PasteFab> {
  String? clipboardText;

  @override
  void initState() {
    super.initState();
    // query = BibleQuery('ESV', 66, 1, 1, 2);
    widget.query.get().then((value) async {
      setState(() {
        clipboardText = value;
      });
    });
  }

  @override
  Widget build(BuildContext ctx) {
    return PointerInterceptor(
        child: FloatingActionButton(
      backgroundColor: Theme.of(ctx).colorScheme.secondary,
      onPressed: () async {
        Navigator.of(ctx).pop(clipboardText);
      },
      child: clipboardText == null
          ? const Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(color: Colors.white))
          : const Icon(Icons.paste_rounded),
    ));
  }
}
