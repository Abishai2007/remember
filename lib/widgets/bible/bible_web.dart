import 'package:easy_web_view/easy_web_view.dart';
import 'package:flutter/material.dart';
import 'package:remem_me/services/bible_query_service.dart';
import 'package:remem_me/theme.dart';
import 'package:remem_me/utils/color.dart';

class BibleWeb extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final query = BibleQuery('ESV', 66, 1, 1, 2);
    return Dialog(
        child: Scaffold(
      body: EasyWebView(
        src: query.uri.toString(),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Container(
            height: 48.0,
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            alignment: Alignment.centerLeft,
            child: Text(query.bibleSite.domain,
                style: RememMeTheme.dark.textTheme.headline6.copyWith(
                  fontSize: 20.0,
                  fontWeight: FontWeight.w600,
                  color: Flat.amber,
                ))),
        color: Colors.black87,
      ),
      extendBody: true,
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.paste_rounded),
          backgroundColor: RememMeTheme.dark.primaryColor,
          onPressed: () {}, ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endDocked,
    ));
  }
}
