
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/accounts/accounts.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:repository_core/repository_core.dart';

import '../../l10n.dart';

class CollectionsTitle extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) => Text(L10ns.of(ctx).t8('menu_collections'));
}