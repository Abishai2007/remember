import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/accounts/accounts.dart';
import 'package:remem_me/blocs/entities/entities_state.dart';
import 'package:remem_me/routes.dart';
import 'package:remem_me/widgets/user/user.dart';
import 'package:repository_core/repository_core.dart';
import 'package:repository_http/repository_http.dart';

class RegisterScreen extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _RegisterScreenState();
  }
}

class _RegisterScreenState extends State<RegisterScreen> {
  @override
  void initState() {
    super.initState();
    BlocProvider.of<AccountsBloc>(context).listen((state) {
      if (state is AccountsLoadSuccess && state.currentAccount != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          Navigator.of(context).pushNamed(RememMeRoutes.home);
        });
      }
    });
  }

  @override
  Widget build(BuildContext ctx) {
    return BlocBuilder<AccountsBloc, EntitiesState<AccountEntity>>(
        builder: (ctx, state) {
      return Scaffold(
          appBar: AppBar(),
          body: UserForm(
            onAction: (credentials) {
              BlocProvider.of<AuthBloc>(ctx).add(LoggedIn(
                  email: credentials['email'],
                  password: credentials['password']));
            },
          ));
    });
  }
}
