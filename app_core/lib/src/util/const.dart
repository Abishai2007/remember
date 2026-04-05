const MAX_INT = 9007199254740991; // pow(2, 53) - 1;
const MAX_INT_SERVER = 2147483647;
const MAX_REVIEW_LIMIT = 999;
const MAX_INT_INPUT = 99999;
const MS_PER_DAY = 24 * 60 * 60 * 1000;
const WEB_URL = 'https://web.remem.me';
const APP_LOCALES = [
  'en',  // fallback locale
  'ar',
  'bg',
  'cs',
  'de',
  'es',
  'fr',
  'he',
  'hu',
  'it',
  'ja',
  'ko',
  'nb', // Norwegian Bokmål
  'nl',
  'no', // Norwegian
  'pl',
  'pt',
  'ro',
  'ru',
  'sv',
  'uk',
  'ur', // Urdu
  'zh_Hans',
  'zh_Hant',
];
/// Configuration for language-specific Bible defaults and sample text
class LanguageConfig {
  final String bibleDefault;
  final String sample;  // Psalm 119:11 or John 1:1 sample text

  const LanguageConfig({
    required this.bibleDefault,
    required this.sample,
  });
}

const REFERENCE_DEFAULTS = {
  'af': '1Joh 3:16-18',
  'ar': '١ يو ٣:١٦-١٨', // st-takla.org uses "1 يو 3: 16", Arabic.Bible uses Arabic-Indic
  'bg': '1Йн 3:16-18',
  'bm': '1 Yuhana 3:16-18',
  'cs': '1Jan 3:16-18',
  'da': '1Joh 3,16-18',
  'de': '1Joh 3,16-18',
  'el': '1Ιω 3:16-18',
  'en': '1Jn 3:16-18',
  'es': '1Jn 3:16-18',
  'fr': '1Jn 3:16-18',
  'he': 'א יוח ג׳,ט״ז-י״ח', // abbreviated; full name: יוחנן א
  'hu': '1Jn 3:16-18',
  'id': '1Yo 3:16-18',
  'it': '1Gv 3:16-18',
  'ja': '一ヨハ3・16～18',
  'ko': '1요한3:16-18',
  'la': '1Io 3:16-18',
  'nb': '1Joh 3:16-18',
  'nl': '1Joh 3:16-18',
  'pl': '1J 3:16-18',
  'pt': '1Jo 3:16-18',
  'ro': '1In 3:16-18',
  'ru': '1Ин 3:16-18',
  'sv': '1Joh 3:16-18',
  'uk': '1Ів 3:16-18',
  'ur': 'یوحنا 3:16',
  'vi': '1Gi 3:16-18',
  'zh_Hans_CN': '约一3：16-18',  // Simplified Chinese / Mandarin (full-width colon)
  'zh_Hant_HK': '約一3：16-18',  // Traditional Chinese / Cantonese (full-width colon)
  'zh_Hant_TW': '約一3：16-18',  // Traditional Chinese / Mandarin (full-width colon)
};
const BIBLE_DEFAULTS = {
  'af': LanguageConfig(bibleDefault: 'NLV', sample: 'Ek het u woord in my hart gebêre sodat ek nie teen U sou sondig nie.'),
  'am': LanguageConfig(bibleDefault: 'AMB', sample: 'አንተ እንዳልበድል፥ ቃልህን በልቤ ሰወርሁ።'), // Amharic
  'ar': LanguageConfig(bibleDefault: 'NAV', sample: 'خَبَأْتُ كَلامَكَ فِي قَلْبِي، لِئَلّا أُخْطِئَ إِلَيْكَ'),
  'bg': LanguageConfig(bibleDefault: 'BPB', sample: 'Скрил съм в сърцето си Твоето слово.'), // Bulgarian
  'bm': LanguageConfig(bibleDefault: 'BAMLSB', sample: 'Fɔlɔfɔlɔ, sani diɲɛ ka da, min bɛ wele Kuma, o tun bɛ yen. O Kuma tun bɛ Ala da fɛ, o Kuma tun ye Ala de ye.'), // Bambara - John 1:1
  'cs': LanguageConfig(bibleDefault: 'CEP', sample: 'Skryl jsem tvé slovo ve svém srdci.'),
  'da': LanguageConfig(bibleDefault: 'BPH', sample: 'Jeg gemmer dit ord i mit hjerte for ikke at synde imod dig.'),
  'de': LanguageConfig(bibleDefault: 'LUT', sample: 'Ich behalte dein Wort in meinem Herzen.'),
  'el': LanguageConfig(bibleDefault: 'SBL', sample: 'ἐν τῇ καρδίᾳ μου ἔκρυψα τὰ λόγιά σου ὅπως ἂν μὴ ἁμάρτω σοι'),
  'en': LanguageConfig(bibleDefault: 'NIV', sample: 'I have hidden your word in my heart.'),
  'es': LanguageConfig(bibleDefault: 'NVIE', sample: 'En mi corazón he atesorado tu palabra.'),
  'fi': LanguageConfig(bibleDefault: 'FB92', sample: 'Minä talletan kaikki ohjeesi sydämeeni, etten rikkoisi sinua vastaan.'),
  'fr': LanguageConfig(bibleDefault: 'BDS', sample: 'J\'ai caché ta parole dans mon cœur.'),
  'ha': LanguageConfig(bibleDefault: 'HAU', sample: 'Na riƙe maganarka a zuciyata, Don kada in yi maka zunubi.'), // Hausa
  'he': LanguageConfig(bibleDefault: 'HHH', sample: 'בלבי צפנתי אמרתך למען לא אחטא־לך'),
  'hr': LanguageConfig(bibleDefault: 'CKK', sample: 'Tvoju riječ sam sakrio u srce svoje, da protiv tebe ne sagriješim.'),
  'hu': LanguageConfig(bibleDefault: 'RUF', sample: 'Szívemben őrzöm a szavad.'),
  'id': LanguageConfig(bibleDefault: 'BIMK', sample: 'Ajaran-Mu kusimpan dalam hatiku, supaya aku jangan berdosa terhadap-Mu.'),
  'ig': LanguageConfig(bibleDefault: 'IGBOB', sample: 'Ezoola m okwu gị niile nʼobi m, igbochi m imehie imegide gị.'), // Igbo
  'it': LanguageConfig(bibleDefault: 'CEI', sample: 'Ho nascosto la tua parola nel mio cuore.'),
  'ja': LanguageConfig(bibleDefault: 'JAS', sample: '...心のうちにみ言葉をたくわえました。（詩編119:11）'),
  'ko': LanguageConfig(bibleDefault: 'GAE', sample: '내 마음에 당신의 말씀을 간직했습니다.'),
  'la': LanguageConfig(bibleDefault: 'LVB', sample: 'in corde meo abscondi eloquium tuum ut non peccem tibi'), // Latin
  'lt': LanguageConfig(bibleDefault: 'LBD', sample: 'Branginu širdyje tavo žodį, kad tau nenusidėčiau.'), // Lithuanian
  'mk': LanguageConfig(bibleDefault: 'MKB', sample: 'Во срцето го запазив Твојот збор, за да не згрешам против Тебе.'),
  'ml': LanguageConfig(bibleDefault: 'ML', sample: 'ഞാൻ നിന്നോട് പാപം ചെയ്യാതിരിക്കേണ്ടതിന് നിന്റെ വചനം എന്റെ ഹൃദയത്തിൽ സംഗ്രഹിക്കുന്നു.'), // Malayalam
  'my': LanguageConfig(bibleDefault: 'JBMLE', sample: 'ကိုယ်တော်ကို မပြစ်မှားဘဲ နေနိုင်မည် အကြောင်း၊ ဗျာဒိတ်တော်ကို နှလုံးထဲမှာ သိုထားပါပြီ။'), // Burmese
  'nb': LanguageConfig(bibleDefault: 'N11BM', sample: 'Jeg har gjemt ditt ord i mitt hjerte.'),
  'nl': LanguageConfig(bibleDefault: 'NBV', sample: 'Ik heb uw woord in mijn hart verborgen'),
  'pl': LanguageConfig(bibleDefault: 'BW75', sample: 'Ukryłem twoje słowo w moim sercu.'),
  'pt': LanguageConfig(bibleDefault: 'ARA', sample: 'No meu coração guardei a tua palavra.'),
  'ro': LanguageConfig(bibleDefault: 'VDC', sample: 'Strâng Cuvântul Tău în inima mea'),
  'ru': LanguageConfig(bibleDefault: 'SRP2', sample: 'Я сокрыл слово Твое в сердце моем'),
  'sr': LanguageConfig(bibleDefault: 'SBERV', sample: 'У срце своје затворио сам реч Твоју, да Ти не грешим.'),
  'sv': LanguageConfig(bibleDefault: 'B2000', sample: 'Jag bevarar ditt ord i mitt hjärta'),
  'sw': LanguageConfig(bibleDefault: 'SUV', sample: 'Moyoni mwangu nimeliweka neno lako, Nisije nikakutenda dhambi.'), // Swahili
  'ta': LanguageConfig(bibleDefault: 'TM', sample: 'நான் உமக்கு விரோதமாய்ப் பாவஞ்செய்யாதபடிக்கு, உமது வாக்கை என்னிருதயத்தில் வைத்து வைத்தேன்.'), // Tamil
  'te': LanguageConfig(bibleDefault: 'TEL', sample: 'నీ యెదుట నేను పాపము చేయకుండునట్లు నా హృదయములో నీ వాక్యము ఉంచుకొని యున్నాను.'), // Telugu
  'th': LanguageConfig(bibleDefault: 'THSV11', sample: 'ข้าพระองค์ได้เก็บรักษาพระดำรัสของพระองค์ไว้ในใจ เพื่อข้าพระองค์จะไม่ทำบาปต่อพระองค์'), // Thai
  'ti': LanguageConfig(bibleDefault: 'TIB', sample: 'ብመጀመርታ ቓል ነበረ፤ እቲ ቓል ድማ ኣብ እግዚኣብሄር ነበረ፤ እቲ ቓልውን እግዚኣብሄር ነበረ።'), // Tigrinya - John 1:1
  'tl': LanguageConfig(bibleDefault: 'TLAB', sample: 'Ang salita mo\'y aking iningatan sa aking puso: upang huwag akong magkasala laban sa iyo.'), // Tagalog
  'uk': LanguageConfig(bibleDefault: 'CUB', sample: 'Я сховав слово Твоє в моєму серці'),
  'ur': LanguageConfig(bibleDefault: 'URD', sample: 'میرے دل میں تیرا کلام سنبھالا ہوا ہے۔'), // Urdu
  'vi': LanguageConfig(bibleDefault: 'NVB', sample: 'Tôi đã giấu lời Chúa trong lòng tôi, Ðể tôi không phạm tội cùng Chúa.'),
  'yo': LanguageConfig(bibleDefault: 'YCE', sample: 'Mo ti fi ọ̀rọ̀ rẹ sọ́kàn, kí n má baà ṣẹ̀ ọ́.'), // Yoruba
  'zh_Hans_CN': LanguageConfig(bibleDefault: 'CNVS', sample: '我将你的话藏在心里，免得我得罪你。'), // Simplified Chinese / Mandarin
  'zh_Hant_HK': LanguageConfig(bibleDefault: 'CNV', sample: '我 將 你 的 話 藏 在 心 裡 ， 免 得 我 得 罪 你 。'), // Traditional Chinese / Cantonese
  'zh_Hant_TW': LanguageConfig(bibleDefault: 'CNV', sample: '我 將 你 的 話 藏 在 心 裡 ， 免 得 我 得 罪 你 。'), // Traditional Chinese / Mandarin
};
const RTL_LANGUAGES = [
  'ar',  // Arabic
  'dv',  // Divehi
  'fa',  // Persian
  'ha',  // Hausa
  'he',  // Hebrew
  'ks',  // Kashmiri
  'ku',  // Kurdish
  'ps',  // Pushto
  'sd',  // Sindhi
  'ur',  // Urdu
  'yi',  // Yiddish
];

