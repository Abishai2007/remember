import 'package:flutter/material.dart';

class ScrollableText extends StatefulWidget {
  final String message;

  ScrollableText(this.message, {super.key});

  @override
  State<ScrollableText> createState() => _ScrollableTextState();
}

class _ScrollableTextState extends State<ScrollableText> {
  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    return new ConstrainedBox(
      constraints: new BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.68,
      ),
      child: Scrollbar(
        thumbVisibility: true,
        controller: _scrollController,
        child: SingleChildScrollView(
            controller: _scrollController, child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text(widget.message),
            )),
      ),
    );
  }
}
