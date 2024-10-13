const MAX_INT = 9007199254740991; // pow(2, 53) - 1;
const MS_PER_DAY = 24 * 60 * 60 * 1000;
const WEB_URL = 'https://web.remem.me';
const APP_LOCALES = [
  'bg',
  'cs',
  'de',
  'en',
  'es',
  'fr',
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
const REFERENCE_LOCALES = [
  'af',
  'ar',
  'bg',
  'bm',
  'cs',
  'da',
  'de',
  'en',
  'es',
  'fr',
  'he',
  'hu',
  'id',
  'it',
  'ja',
  'ko',
  'nb',
  'nl',
  'pl',
  'pt',
  'ro',
  'ru',
  'sv',
  'uk',
  // 'ur', // Urdu - right-to-left reference parsing not working yet
  'vi',
  'zh_Hans',
  'zh_Hant',
];
const BIBLE_DEFAULTS = {
  'af': 'NLV',
  'am': 'AMB', // Amharic
  'ar': 'NAV',
  'bg': 'BPB', //Bulgarian
  'bm': 'BAMLSB',
  'cs': 'CEP',
  'da': 'BPH',
  'de': 'LUT',
  'el': 'SBL',
  'en': 'NIV',
  'es': 'NVIE',
  'fi': 'FB92',
  'fr': 'BDS',
  'ha': 'HAU', // Hausa
  'he': 'HHH',
  'hr': 'CKK',
  'hu': 'RUF',
  'id': 'BIMK',
  'ig': 'IGBOB', // Igbo
  'it': 'CEI',
  'ja': 'JAS',
  'ko': 'GAE',
  'la': 'LVB', // Latin
  'mk': 'MKB',
  'ml': 'ML', // Malayalam
  'nb': 'N11BM',
  'nl': 'NBV',
  'pl': 'BW75',
  'pt': 'ARA',
  'ro': 'VDC',
  'ru': 'SRP2',
  'sr': 'SBERV',
  'sv': 'B2000',
  'sw': 'SUV', // Swahili
  'ta': 'TM', // Tamil
  'te': 'TEL', // Telugu
  'th': 'TI', // Thai
  'ti': 'TIB', // Tigrinya
  'tl': 'TLAB', // Tagalog
  'uk': 'CUB',
  'ur': 'URD', // Urdu
  'vi': 'NVB',
  'yo': 'YCE', // Yoruba
  'zh': 'CNV',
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
