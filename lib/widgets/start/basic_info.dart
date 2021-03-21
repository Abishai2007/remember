import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/dialogs/login_dialog.dart';
import 'package:remem_me/theme.dart';
import 'package:repository_http/repository_http.dart';

import '../svg.dart';

class BasicInfo extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return Center(
        child: Container(
            constraints: BoxConstraints(maxWidth: 340.0),
            child: Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                elevation: 2.0,
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        color: RememMeTheme.appColor,
                        child: SvgAsset('app_logo', width: 340, height: 340),
                      ),
                      Padding(
                          padding: EdgeInsets.all(16),
                          child: Column(children: [
                            Text('Remember My Word.',
                                style: Theme
                                    .of(ctx)
                                    .textTheme
                                    .headline5),
                            Text('Remember Me.',
                                style: Theme
                                    .of(ctx)
                                    .textTheme
                                    .headline5),
                            const SizedBox(height: 16),
                            Text(
                                'Playfully memorize and retain Bible verses. Start today!',
                                style: Theme
                                    .of(ctx)
                                    .textTheme
                                    .headline6),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: <Widget>[
                                TextButton(
                                  child: const Text('REGISTER'),
                                  onPressed: () {
                                    /* ... */
                                  },
                                ),
                                const SizedBox(width: 8),
                                TextButton(
                                  child: const Text('LOG IN'),
                                  onPressed: () async {
                                    await showDialog<int>(
                                        context: ctx,
                                        builder: (BuildContext context) =>
                                            LoginDialog(
                                              onAction: (Map<String,
                                                  String> credentials) =>
                                                  BlocProvider.of<AuthBloc>(ctx)
                                                      .add(LoggedIn(
                                                      email: credentials['username'],
                                                      password: credentials['password'])),
                                            ));
                                    // Navigator.pop(ctx);
                                  },
                                ),
                              ],
                            ),
                          ]))
                    ]))));
  }
}
