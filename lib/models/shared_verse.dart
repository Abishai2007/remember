class SharedVerse {
  String? reference;
  String? source;
  String? passage;

  SharedVerse(String data) {
    if (data.contains('https://bible.com/bible/')) {
      _parseYouVersion(data);
    } else {
      passage = data;
    }
  }

  // Ein Lied von David. Der Herr ist mein Hirte, nichts wird mir fehlen. Er weidet mich auf saftigen Wiesen und führt mich zu frischen Quellen. Er gibt mir neue Kraft. Er leitet mich auf sicheren Wegen und macht seinem Namen damit alle Ehre. Auch wenn es durch dunkle Täler geht, fürchte ich kein Unglück, denn du, Herr, bist bei mir. Dein Hirtenstab gibt mir Schutz und Trost. Du lädst mich ein und deckst mir den Tisch vor den Augen meiner Feinde. Du begrüßt mich wie ein Hausherr seinen Gast und füllst meinen Becher bis zum Rand. Deine Güte und Liebe begleiten mich Tag für Tag; in deinem Haus darf ich bleiben mein Leben lang.
  // Psalm 23:1‭-‬6 HFA
  //
  // https://bible.com/bible/73/psa.23.1-6.HFA
  _parseYouVersion(String data) {
    var segments = data.replaceAll(RegExp(r'[\u202D,\u202C]'), '').split('\n');
    passage = segments[0];
    final i = segments[1].lastIndexOf(' ');
    reference = segments[1].substring(0, i);
    source = segments[1].substring(i + 1, segments[1].length);
  }

  // Psalmen 23 (ESV) " The LORD Is My Shepherd
  // A PSALM OF DAVID.
  // ​1 The LORD is my shepherd; I shall not want.
  // 2 He makes me lie down in green pastures.
  // He leads me beside still waters.
  // 3 He restores my soul.
  // He leads me in paths of righteousness
  // for his name's sake.
  // 4 Even though I walk through the valley of the shadow of death,
  // I will fear no evil,
  // for you are with me;
  // your rod and your staff,
  // they comfort me.
  // 5 You prepare a table before me
  // in the presence of my enemies;
  // you anoint my head with oil;
  // my cup overflows.
  // 6 Surely goodness and mercy shall follow me
  // all the days of my life,
  // and I shall dwell in the house of the LORD
  // forever.
  // " (http://olivetree.com/b3/Ps.23.1-6.ESV)
  _parseOliveTree(String data) {

  }
}
