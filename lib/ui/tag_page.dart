import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:moor/moor.dart';
import 'package:provider/provider.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/bloc/tag_bloc.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/l10n.dart';
import 'package:remem_me/ui/empty.dart';
import 'package:remem_me/util/theme.dart';

import 'loading.dart';
import 'tag_edit_dialog.dart';

/// Navigation endpoint for tag management
/// Creates a TagScreen
/// Provides a bloc that can be injected to the TagScreen
class TagPage extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return Provider<TagBloc>(
      create: (context) => TagBloc(Provider.of<PreferenceBloc>(ctx)),
      dispose: (context, value) => value.dispose(),
      child: _TagScreen(),
    );
  }
}

/// Screen for viewing and managing a list of tags
class _TagScreen extends StatelessWidget {
  TagBloc _bloc(BuildContext ctx) {
    return Provider.of<TagBloc>(ctx, listen: false);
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
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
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
    return FloatingActionButton(
      onPressed: () async {
        final prefs = Provider.of<PreferenceBloc>(ctx, listen: false);
        final deckId = prefs.getString('prefCurrentDeck');
        final tagId = await showDialog<String>(
            context: ctx,
            builder: (BuildContext context) =>
                TagEditDialog(tag: TagsCompanion(deckId: Value(deckId))));
        print('Tag saved with id $tagId');
        if (tagId != null) {
          _bloc(ctx).fetchTags();
        }
      },
      backgroundColor: Theme.of(ctx).primaryColor,
      child: Icon(
        Icons.add,
        size: 32.0,
        color: Colors.white,
      ),
    );
  }
}
