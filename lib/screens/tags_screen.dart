import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/dialogs/dialogs.dart';
import 'package:remem_me/l10n.dart';
import 'package:repository_core/repository_core.dart';

/// Navigation endpoint for tag management
/// Creates a TagScreen
/// Screen for viewing and managing a list of tags
class TagsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
      appBar: AppBar(
        title: Text(L10ns.of(ctx).t8('menu_sets')),
        // backgroundColor: RememMeTheme.appColor,
      ),
      body: Container(margin: EdgeInsets.all(16.0), child: _content(ctx)),
      floatingActionButton: _addButton(ctx),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _content(BuildContext ctx) {
    return BlocBuilder<TagsBloc, EntitiesState>(
      builder: (BuildContext ctx, EntitiesState state) {
        if (state is EntitiesLoadSuccess) {
          return _listWidget(ctx, state.entities as List<Tag>);
        } else {
          return Text('Loading...');
        }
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
        : Text('No tags.');
  }

  Widget _tagItem(BuildContext ctx, Tag tag) {
    return ListTile(
      leading: IconButton(
        icon: Icon(Icons.edit),
        onPressed: () async {
          await showDialog<int>(
              context: ctx,
              builder: (BuildContext context) => TagEditDialog(
                    tag: tag,
                    onSave: (Tag tag) =>
                        BlocProvider.of<TagsBloc>(ctx).add(EntityUpdated<Tag>(tag)),
                  ));
        },
      ),
      title: Text(tag.text),
      trailing: IconButton(
        icon: Icon(Icons.delete),
        onPressed: () => {},
      ),
    );
  }

  Widget _addButton(BuildContext ctx) {
    return FloatingActionButton(
      onPressed: () async {
/*        final prefs = Provider.of<PreferenceBloc>(ctx, listen: false);
        final deckId = prefs.getString('prefCurrentDeck');
        final tagId = await showDialog<String>(
            context: ctx,
            builder: (BuildContext context) =>
                TagEditDialog(tag: TagsCompanion(deckId: Value(deckId))));
        print('Tag saved with id $tagId');
        if (tagId != null) {
          _bloc(ctx).loadTags();
        }*/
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
