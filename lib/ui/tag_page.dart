import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:moor/moor.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/tag_bloc.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/ui/empty.dart';
import 'package:remem_me/util/theme.dart';

import '../l10n.dart';
import 'tag_edit_dialog.dart';
import 'loading.dart';

/// Navigation endpoint for tag management
/// Creates a TagScreen
/// Provides a bloc that can be injected to the TagScreen
class TagPage extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return BlocProvider(
      bloc: TagBloc(BlocProvider.of<PreferenceBloc>(ctx)),
      child: _TagScreen(),
    );
  }
}

/// Screen for viewing and managing a list of tags
class _TagScreen extends StatelessWidget {
  TagBloc _bloc(BuildContext ctx) {
    return BlocProvider.of<TagBloc>(ctx);
  }

  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
      appBar: AppBar(
        title: Text(L10ns.of(ctx).translate('menu_tags')),
        backgroundColor: RememMeTheme.appColor,
      ),
      body: Container(margin: EdgeInsets.all(16.0), child: _content(ctx)),
      floatingActionButton: _addButton(ctx),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _content(BuildContext ctx) {
    return StreamBuilder(
      stream: _bloc(ctx).list$,
      builder: (BuildContext ctx, AsyncSnapshot<List<Tag>> snapshot) {
        return snapshot.hasData ? _listWidget(ctx, snapshot.data) : Loading();
      },
    );
  }

  Widget _listWidget(BuildContext ctx, List<Tag> tags) {
    return tags.length > 0
        ? ListView.builder(
      itemCount: tags.length,
      itemBuilder: (ctx, itemPosition) {
        Tag tag = tags[itemPosition];
        return _tagItem(ctx, tag);
      },
    )
        : Empty();
  }

  Widget _tagItem(BuildContext ctx, Tag tag) {
    return ListTile(
      leading: IconButton(
        icon: Icon(Icons.edit),
        onPressed: () async {
          final tagId = await showDialog<int>(
              context: ctx,
              builder: (BuildContext context) =>
                  TagEditDialog(tag: tag.createCompanion(false)));
          print('Tag saved with id $tagId');
          if (tagId != null) {
            _bloc(ctx).fetchTags();
          }
        },
      ),
      title: Text(tag.name),
      trailing: IconButton(
        icon: Icon(Icons.delete),
        onPressed: () => {},
      ),
    );
  }

  Widget _addButton(BuildContext ctx) {
    return Padding(
      padding: EdgeInsets.only(bottom: 24.0),
      child: FloatingActionButton(
        elevation: 5.0,
        onPressed: () async {
          final prefs = BlocProvider.of<PreferenceBloc>(ctx);
          final deckId = prefs.getInt('prefCurrentDeck');
          final tagId = await showDialog<int>(
              context: ctx,
              builder: (BuildContext context) =>
                  TagEditDialog(tag: TagsCompanion(deckId: Value(deckId))));
          print('Tag saved with id $tagId');
          if (tagId != null) {
            _bloc(ctx).fetchTags();
          }
        },
        backgroundColor: Theme
            .of(ctx)
            .primaryColor,
        child: Icon(
          Icons.add,
          size: 32.0,
          color: Colors.white,
        ),
      ),
    );
  }
}
