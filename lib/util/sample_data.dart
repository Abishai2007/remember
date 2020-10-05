import 'package:moor/moor.dart';
import 'package:remem_me/bloc/preference_bloc.dart';
import 'package:remem_me/database/database.dart';
import 'package:remem_me/repository/deck_repository.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:remem_me/util/init.dart';

import 'const.dart';

Future<void> addSampleData(PreferenceBloc prefs) async {
  final verseRepo = VerseRepository.instance;
  final deckRepo = DeckRepository.instance;

  String deckId = await deckRepo.insert(DecksCompanion(
    title: Value("My Verses"),
    languageRef: Value("en"),
    languagePsg: Value("en"),
  ));
  
  await initializeDeckPreferences(prefs, deckId);

  await verseRepo.insert(VersesCompanion(
    deckId: Value(deckId),
    reference: Value("Genesis 39:20-21"),
    source: Value("ESV"),
    topic: Value("The Lord Being with You"),
    passage: Value("""And Joseph's master took him and put him into the prison, 
the place where the king’s prisoners were confined,
and he was there in prison.
But the Lord was with Joseph
and showed him steadfast love"""),
  ));
  await verseRepo.insert(VersesCompanion(
      deckId: Value(deckId),
      reference: Value("Isaiah 66:12-13"),
      source: Value("ESV"),
      topic: Value("Motherly Comfort"),
      passage: Value("""Behold, I will extend peace to her like a river,
and the glory of the nations like an overflowing stream;
and you shall nurse, you shall be carried upon her hip,
and bounced upon her knees.
As one whom his mother comforts,
so I will comfort you;
you shall be comforted in Jerusalem.""")));
  await verseRepo.insert(VersesCompanion(
      deckId: Value(deckId),
      reference: Value("Luke 23:42"),
      source: Value("NIV"),
      topic: Value("Remember Me"),
      passage:
          Value("""And he said, “Jesus, remember me when you come into your kingdom.”""")));
  await verseRepo.insert(VersesCompanion(
      deckId: Value(deckId),
      reference: Value("Revelation 22:17"),
      source: Value("NLT"),
      topic: Value("Water"),
      passage: Value("""Let anyone who is thirsty come. 
Let anyone who desires
drink freely from the water of life.""")));
  await verseRepo.insert(VersesCompanion(
      deckId: Value(deckId),
      reference: Value("1 Corinthians 13:1-13"),
      source: Value("ESV"),
      topic: Value("Love"),
      passage:
          Value("""1 If I speak in the tongues of men and of angels, but have not love, I am a noisy gong or a clanging cymbal. 2 And if I have prophetic powers, and understand all mysteries and all knowledge, and if I have all faith, so as to remove mountains, but have not love, I am nothing. 3 If I give away all I have, and if I deliver up my body to be burned,1 but have not love, I gain nothing. 4 Love is patient and kind; love does not envy or boast; it is not arrogant 5 or rude. It does not insist on its own way; it is not irritable or resentful;2 6 it does not rejoice at wrongdoing, but rejoices with the truth. 7 Love bears all things, believes all things, hopes all things, endures all things. 8 Love never ends. As for prophecies, they will pass away; as for tongues, they will cease; as for knowledge, it will pass away. 9 For we know in part and we prophesy in part, 10 but when the perfect comes, the partial will pass away. 11 When I was a child, I spoke like a child, I thought like a child, I reasoned like a child. When I became a man, I gave up childish ways. 12 For now we see in a mirror dimly, but then face to face. Now I know in part; then I shall know fully, even as I have been fully known. 
So now faith, hope, and love abide, these three; but the greatest of these is love.""")));

  deckId = await deckRepo.insert(DecksCompanion(
    title: Value("Meine Verse"),
    languageRef: Value("de"),
    languagePsg: Value("de"),
  ));

  await initializeDeckPreferences(prefs, deckId);

  await verseRepo.insert(VersesCompanion(
    deckId: Value(deckId),
    reference: Value("Genesis 39,20-21"),
    source: Value("LUT"),
    topic: Value("Gott mit dir"),
    passage: Value("""Da nahm ihn Josefs Herr und warf ihn ins Gefängnis, 
in dem des Königs Gefangene waren. 
Und er blieb allda im Gefängnis. 
Aber der HERR war mit Josef und neigte ihm die Herzen zu."""),
  ));
  await verseRepo.insert(VersesCompanion(
      deckId: Value(deckId),
      reference: Value("Jesaja 66,12-13"),
      source: Value("ZB"),
      topic: Value("Mütterlicher Trost"),
      passage:
          Value("""12 Denn so spricht der HERR: Sieh, wie einen Strom leite ich den Frieden zu ihr und den Reichtum der Nationen wie einen flutenden Fluss, und ihr werdet trinken, auf der Hüfte werdet ihr getragen, und auf den Knien werdet ihr geschaukelt. 13 Wie einen, den seine Mutter tröstet, so werde ich euch trösten, und getröstet werdet ihr in Jerusalem.""")));

  await prefs.create(PreferencesCompanion(
      key: Value('prefCurrentDeck'),
      type: Value(PREF_HIDDEN),
      value: Value(deckId.toString())));

}
