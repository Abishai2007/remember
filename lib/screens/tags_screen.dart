import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/blocs/blocs.dart';
import 'package:remem_me/blocs/entities/entities.dart';
import 'package:remem_me/blocs/verses/verses_event.dart';
import 'package:remem_me/dialogs/deck_publish_dialog.dart';
import 'package:remem_me/dialogs/dialogs.dart';
import 'package:message_core/message_core.dart';
import 'package:repository_core/repository_core.dart';

/// Navigation endpoint for tag management
/// Creates a TagScreen
/// Screen for viewing and managing a list of tags
class TagsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext ctx) {
    return Scaffold(
      appBar: AppBar(
        title: Text(L10n.of(ctx).t8('menu_sets')),
      ),
      body: Container(margin: EdgeInsets.all(16.0), child: _content(ctx)),
      floatingActionButton: _btnAddTag(ctx),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _content(BuildContext ctx) {
    return BlocBuilder<TagsBloc, EntitiesState>(
      builder: (BuildContext ctx, EntitiesState state) {
        if (state is EntitiesLoadSuccess) {
          return _listWidget(ctx, state.entities as List<TagEntity>);
        } else {
          return Text('Loading...');
        }
      },
    );
  }

  Widget _listWidget(BuildContext ctx, List<TagEntity> tags) {
    return tags.length > 0
        ? ListView.builder(
            itemCount: tags.length,
            itemBuilder: (ctx, itemPosition) {
              TagEntity tag = tags[itemPosition];
              return _tagItem(ctx, tag);
            },
          )
        : Text('No tags.');
  }

  Widget _tagItem(BuildContext ctx, TagEntity tag) {
    return ListTile(
      leading: _btnEditTag(ctx, tag),
      title: Text(tag.text),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        tag.published ? _btnUpdateDeck(tag, ctx) : _btnCreateDeck(tag, ctx),
        _btnDeleteTag(ctx, tag),
      ]),
    );
  }

  IconButton _btnDeleteTag(BuildContext ctx, TagEntity tag) {
    return IconButton(
      icon: Icon(Icons.delete_rounded),
      onPressed: () {
        BlocProvider.of<TagsBloc>(ctx)
            .add(EntitiesUpdated<TagEntity>([tag.copyWith(deleted: true)]));
        BlocProvider.of<VersesBloc>(ctx).add(TagDeleted(tag.id));
      },
    );
  }

  Widget _btnCreateDeck(TagEntity tag, BuildContext ctx) {
    return IconButton(
      icon: Icon(Icons.public_off_rounded),
      onPressed: () async {
        final repository = RepositoryProvider.of<DecksRepository>(ctx);
        await showDialog<int>(
            context: ctx,
            builder: (BuildContext context) => DeckPublishDialog(
                  deck: DeckEntity(id: tag.id, name: tag.text),
                  onSave: (deck) async {
                    await repository.create(deck);
                    BlocProvider.of<TagsBloc>(ctx).add(
                        EntitiesUpdated<TagEntity>(
                            [tag.copyWith(published: true)],
                            persist: false));
                  },
                ));
      },
    );
  }

  Widget _btnUpdateDeck(TagEntity tag, BuildContext ctx) {
    return IconButton(
      icon: Icon(Icons.public_rounded),
      onPressed: () async {
        final repository = RepositoryProvider.of<DecksRepository>(ctx);
        final deck = await repository.read(tag.id);
        await showDialog<int>(
            context: ctx,
            builder: (BuildContext context) => DeckPublishDialog(
                  deck: deck,
                  onSave: (deck) async {
                    await repository.update(deck);
                    BlocProvider.of<TagsBloc>(ctx).add(
                        EntitiesUpdated<TagEntity>(
                            [tag.copyWith(published: true)],
                            persist: false));
                  },
                  onDelete: (deck) async {
                    await repository.delete(deck);
                    BlocProvider.of<TagsBloc>(ctx).add(
                        EntitiesUpdated<TagEntity>(
                            [tag.copyWith(published: false)],
                            persist: false));
                  },
                ));
      },
    );
  }

  Widget _btnEditTag(BuildContext ctx, TagEntity tag) {
    return IconButton(
      icon: Icon(Icons.edit_rounded),
      onPressed: () async {
        await showDialog<int>(
            context: ctx,
            builder: (BuildContext context) => TagEditDialog(
                  tag: tag,
                  onSave: (TagEntity tag) => BlocProvider.of<TagsBloc>(ctx)
                      .add(EntitiesUpdated<TagEntity>([tag])),
                ));
      },
    );
  }

  Widget _btnAddTag(BuildContext ctx) {
    return FloatingActionButton(
      onPressed: () async {
        await showDialog<int>(
            context: ctx,
            builder: (BuildContext context) => TagEditDialog(
                  onSave: (TagEntity tag) => BlocProvider.of<TagsBloc>(ctx)
                      .add(EntitiesAdded<TagEntity>([tag])),
                ));
      },
      backgroundColor: Theme.of(ctx).colorScheme.primary,
      child: Icon(
        Icons.add_rounded,
      ),
    );
  }
}
