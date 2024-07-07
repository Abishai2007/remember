import 'package:app_core/app_core.dart';
import 'package:flutter/material.dart';

class FlashText extends StatefulWidget {
  final String message;
  final bool isCloseable;
  final String? font;

  FlashText(this.message, {super.key, this.isCloseable = false, this.font});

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
                    padding: const EdgeInsets.fromLTRB(16.0, 16.0, 24.0, 16.0),
                    child: Text(widget.message,
                        style: TextStyle(
                            fontSize: 15, fontFamily: widget.font ?? 'Sans')),
                  ),
                )),
          ),
          Positioned(
              top: 0.0,
              right: 0.0,
              child: IconButton(
                  padding: EdgeInsets.all(4.0),
                  constraints: BoxConstraints(),
                  onPressed: MessageService().clear,
                  icon: Icon(Icons.close_rounded)))
        ],
      ),
    );
  }
}
