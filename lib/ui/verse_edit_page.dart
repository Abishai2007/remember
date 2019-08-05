import 'package:flutter/material.dart';
import 'package:remem_me/bloc/bloc_provider.dart';
import 'package:remem_me/model/verse.dart';

class VerseEditPage extends StatelessWidget {
  final _verseReferenceFormController = TextEditingController();
  final _versePassageFormController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: Text("Second Route"),
        ),
        body: Container(
            color: Colors.white,
            child: Padding(
              padding:
              EdgeInsets.only(left: 15, top: 25.0, right: 15, bottom: 30),
              child: ListView(
                children: <Widget>[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Expanded(
                        child: TextFormField(
                          controller: _verseReferenceFormController,
                          textInputAction: TextInputAction.newline,
                          maxLines: 4,
                          style: TextStyle(
                              fontSize: 21, fontWeight: FontWeight.w400),
                          autofocus: true,
                          decoration: const InputDecoration(
                              hintText: 'I have to...',
                              labelText: 'New Verse',
                              labelStyle: TextStyle(
                                  color: Colors.indigoAccent,
                                  fontWeight: FontWeight.w500)),
                          validator: (String value) {
                            if (value.isEmpty) {
                              return 'Empty reference!';
                            }
                            return value.contains('')
                                ? 'Do not use the @ char.'
                                : null;
                          },
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(left: 5, top: 15),
                        child: CircleAvatar(
                          backgroundColor: Colors.indigoAccent,
                          radius: 18,
                          child: IconButton(
                            icon: Icon(
                              Icons.save,
                              size: 22,
                              color: Colors.white,
                            ),
                            onPressed: () {
                              final newVerse = Verse(
                                  reference:
                                  _verseReferenceFormController.value.text);
                              if (newVerse.reference.isNotEmpty) {
                                /*Create new Verse object and make sure
                                    the Verse description is not empty,
                                    because what's the point of saving empty
                                    Verse
                                    */
                                BlocProvider
                                    .of(context)
                                    .verseBloc
                                    .addVerse(newVerse);

                                //dismisses the bottomsheet
                                Navigator.pop(context);
                              }
                            },
                          ),
                        ),
                      )
                    ],
                  ),
                ],
              ),
            )
        )
    );
  }
}
