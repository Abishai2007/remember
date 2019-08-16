import 'package:flutter/material.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/bloc/verse_edit_bloc.dart';

class VerseEditPage extends StatelessWidget {


  @override
  Widget build(BuildContext context) {
    return BlocProvider(
          bloc: VerseEditBloc(),
          child: Scaffold(
              appBar: AppBar(
                title: Text("Second Route"),
                backgroundColor: Colors.transparent,
              ),
              body: Container(
                  margin: EdgeInsets.all(20.0),
                  child: Column(
                    children: <Widget>[
                      _referenceField(context),
                    ],
                  )
              )
          )
      );
  }

  Widget _referenceField(BuildContext context) {
    VerseEditBloc bloc = BlocProvider.of<VerseEditBloc>(context);
    return StreamBuilder(
      stream: BlocProvider.of<VerseEditBloc>(context).reference$,
      builder: (context, snapshot) {
        return TextField(
          onChanged: bloc.onReferenceChanged,
          decoration: InputDecoration(
            hintText: 'e.g. 1 Joh 4,16',
            labelText: 'Reference',
            errorText: snapshot.error,
          ),
        );
      },
    );  }
}
