import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:logging/logging.dart';
import 'package:pointer_interceptor/pointer_interceptor.dart';
import 'package:remem_me/models/bibles/bibles.dart';

import '../../theme.dart';
import '../web_frame/web_frame.dart';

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
  static final _log = Logger('_PasteFabState');
  String? clipboardText;

  @override
  void initState() {
    super.initState();
    // query = BibleQuery('ESV', 66, 1, 1, 2);
    widget.query.get().then((value) async {
      if (!kIsWebKit) {
        try {
          await Clipboard.setData(ClipboardData(text: value));
        } catch (e) {
          _log.severe('Error copying to clipboard: $e');
        }
      }
      setState(() {
        clipboardText = value;
      });
    });
  }

  @override
  Widget build(BuildContext ctx) {
    return PointerInterceptor(
        child: FloatingActionButton(
      backgroundColor: AppTheme.dark.colorScheme.secondaryFixed,
      onPressed: () async {
        _log.fine('Paste pressed');
        ClipboardData? data;
        if (!kIsWebKit) {
          try {
            data = await Clipboard.getData(Clipboard.kTextPlain);
          } catch (e) {
            _log.severe('Error reading clipboard: $e');
          }
        }
        Navigator.of(ctx).pop(data != null ? data.text : clipboardText);
      },
      child: clipboardText == null
          ? const Padding(
              padding: EdgeInsets.all(16.0),
              child: CircularProgressIndicator(color: Colors.white))
          : const Icon(Icons.paste_rounded),
    ));
  }
}
