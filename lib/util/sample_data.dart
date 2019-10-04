import 'package:remem_me/model/collection.dart';
import 'package:remem_me/model/verse.dart';
import 'package:remem_me/repository/collection_repository.dart';
import 'package:remem_me/repository/preference_repository.dart';
import 'package:remem_me/repository/verse_repository.dart';
import 'package:remem_me/model/preference.dart';


addSampleData(bool isEmpty) async {
  if (isEmpty) {
    final verseRepo = VerseRepository();
    final collectionRepo = CollectionRepository();

    int collectionId = await collectionRepo.insert(Collection(
      title: "My Verses",
      languageRef: "en",
      languagePsg: "en",
    ));

    await verseRepo.insert(Verse(
        collectionId: collectionId,
        reference: "Genesis 39:20-21",
        source: "ESV",
        topic: "The Lord Being with You",
        passage: """And Joseph's master took him and put him into the prison, 
the place where the king’s prisoners were confined,
and he was there in prison.
But the Lord was with Joseph
and showed him steadfast love""",));
    await verseRepo.insert(Verse(
        collectionId: collectionId,
        reference: "Isaiah 66:12-13",
        source: "ESV",
        topic: "Motherly Comfort",
        passage: """Behold, I will extend peace to her like a river,
and the glory of the nations like an overflowing stream;
and you shall nurse, you shall be carried upon her hip,
and bounced upon her knees.
As one whom his mother comforts,
so I will comfort you;
you shall be comforted in Jerusalem."""));
    await verseRepo.insert(Verse(
        collectionId: collectionId,
        reference: "Luke 23:42",
        source: "NIV",
        topic: "Remember Me",
        passage:
        """And he said, “Jesus, remember me when you come into your kingdom.”"""));
    await verseRepo.insert(Verse(
        collectionId: collectionId,
        reference: "Revelation 22:17",
        source: "NLT",
        topic: "Water",
        passage: """Let anyone who is thirsty come. 
Let anyone who desires
drink freely from the water of life."""));
    await verseRepo.insert(Verse(
        collectionId: collectionId,
        reference: "1 Corinthians 13:1-13",
        source: "ESV",
        topic: "Love",
        passage: """1 If I speak in the tongues of men and of angels, but have not love, I am a noisy gong or a clanging cymbal. 2 And if I have prophetic powers, and understand all mysteries and all knowledge, and if I have all faith, so as to remove mountains, but have not love, I am nothing. 3 If I give away all I have, and if I deliver up my body to be burned,1 but have not love, I gain nothing. 4 Love is patient and kind; love does not envy or boast; it is not arrogant 5 or rude. It does not insist on its own way; it is not irritable or resentful;2 6 it does not rejoice at wrongdoing, but rejoices with the truth. 7 Love bears all things, believes all things, hopes all things, endures all things. 8 Love never ends. As for prophecies, they will pass away; as for tongues, they will cease; as for knowledge, it will pass away. 9 For we know in part and we prophesy in part, 10 but when the perfect comes, the partial will pass away. 11 When I was a child, I spoke like a child, I thought like a child, I reasoned like a child. When I became a man, I gave up childish ways. 12 For now we see in a mirror dimly, but then face to face. Now I know in part; then I shall know fully, even as I have been fully known. 
So now faith, hope, and love abide, these three; but the greatest of these is love."""));


    collectionId = await collectionRepo.insert(Collection(
      title: "Meine Verse",
      languageRef: "de",
      languagePsg: "de",
    ));

    await verseRepo.insert(Verse(
      collectionId: collectionId,
      reference: "Genesis 39,20-21",
      source: "LUT",
      topic: "Gott mit dir",
      passage: """Da nahm ihn Josefs Herr und warf ihn ins Gefängnis, 
in dem des Königs Gefangene waren. 
Und er blieb allda im Gefängnis. 
Aber der HERR war mit Josef und neigte ihm die Herzen zu.""",));
    await verseRepo.insert(Verse(
        collectionId: collectionId,
        reference: "Jesaja 66,12-13",
        source: "ZB",
        topic: "Mütterlicher Trost",
        passage: """12 Denn so spricht der HERR: Sieh, wie einen Strom leite ich den Frieden zu ihr und den Reichtum der Nationen wie einen flutenden Fluss, und ihr werdet trinken, auf der Hüfte werdet ihr getragen, und auf den Knien werdet ihr geschaukelt. 13 Wie einen, den seine Mutter tröstet, so werde ich euch trösten, und getröstet werdet ihr in Jerusalem."""));

    PreferenceRepository().insert(Preference(
        key: 'prefCurrentCollection',
        type: Preference.HIDDEN,
        value: collectionId.toString())
    );

  }


}