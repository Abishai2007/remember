import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

class FlashText extends StatefulWidget {
  final String message;
  final bool isCloseable;

  FlashText(this.message, {super.key, this.isCloseable = false});

  @override
  State<FlashText> createState() => _FlashTextState();
}

class _FlashTextState extends State<FlashText> {
  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return new ConstrainedBox(
      constraints: new BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.68,
      ),
      child: Stack(
        children: [
          Scrollbar(
            thumbVisibility: true,
            controller: _scrollController,
            child: SingleChildScrollView(
                controller: _scrollController,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: 48),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8.0, 8.0, 32.0, 8.0),
                    child: Text(widget.message),
                  ),
                )),
          ),
          Positioned(
              top: 0.0,
              right: 0.0,
              child: IconButton(
                  onPressed: MessageService().clear,
                  icon: Icon(Icons.close_rounded, size: 16)))
        ],
      ),
    );
  }
}
