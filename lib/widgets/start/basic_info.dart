import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/dialogs/login_dialog.dart';
import 'package:remem_me/routes.dart';
import 'package:remem_me/theme.dart';
import 'package:repository_http/repository_http.dart';

import '../svg.dart';

class BasicInfo extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return Center(
        child: Container(
            constraints: BoxConstraints(maxWidth: 340.0),
            child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                      borderRadius: BorderRadius.all(Radius.circular(64)),
                      child: Container(
                        color: RememMeTheme.appColor,
                        child: SvgAsset('app_logo', width: 340, height: 340),
                      )),
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Remember My Word.',
                            style: Theme.of(ctx)
                                .textTheme
                                .headline4
                                .copyWith(color: RememMeTheme.appColor, fontWeight: FontWeight.w300, letterSpacing: -1.5)),
                        Text('Remember Me.',
                            style: Theme.of(ctx)
                                .textTheme
                                .headline4
                                .copyWith(color: RememMeTheme.appColor, fontWeight: FontWeight.w300, letterSpacing: 5.5)),
                        const SizedBox(height: 16),
                        Text(
                            'Playfully memorize and retain Bible verses. Start today!',
                            style: Theme.of(ctx).textTheme.headline6),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                              primary: Theme.of(ctx).accentColor),
                          child: const Text('GET STARTED'),
                          onPressed: () => Navigator.of(ctx)
                              .pushReplacementNamed(RememMeRoutes.register),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          child: const Text('I ALREADY HAVE AN ACCOUNT'),
                          onPressed: () async {
                            await showDialog<int>(
                                context: ctx,
                                builder: (BuildContext context) => LoginDialog(
                                      onAction: (Map<String, String>
                                              credentials) =>
                                          BlocProvider.of<AuthBloc>(ctx).add(
                                              LoggedIn(
                                                  email:
                                                      credentials['username'],
                                                  password:
                                                      credentials['password'])),
                                    ));
                            // Navigator.pop(ctx);
                          },
                        ),
                      ],
                    ),
                  )
                ])));
  }
}
