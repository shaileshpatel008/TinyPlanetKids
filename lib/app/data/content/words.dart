/// A picture word. `pic` is an emoji placeholder; swap for illustrated
/// artwork later by mapping the same `word` to an asset.
class PicWord {
  const PicWord(this.word, this.pic);
  final String word;
  final String pic;
  String get first => word[0];
}

/// Letter sounds spelled so text-to-speech says the phonics sound
/// ("buh") rather than the letter name ("bee"). Replace with recorded
/// voice clips for the final release.
const Map<String, String> letterSounds = {
  'a': 'ah', 'b': 'buh', 'c': 'kuh', 'd': 'duh', 'e': 'eh', 'f': 'fff',
  'g': 'guh', 'h': 'huh', 'i': 'ih', 'j': 'juh', 'k': 'kuh', 'l': 'lll',
  'm': 'mmm', 'n': 'nnn', 'o': 'aw', 'p': 'puh', 'q': 'kwuh', 'r': 'rrr',
  's': 'sss', 't': 'tuh', 'u': 'uh', 'v': 'vvv', 'w': 'wuh', 'x': 'ks',
  'y': 'yuh', 'z': 'zzz',
};

/// Words grouped by first letter (used by sound match, tracing hints).
const Map<String, List<PicWord>> wordsByLetter = {
  'a': [PicWord('apple', '🍎'), PicWord('ant', '🐜'), PicWord('alligator', '🐊')],
  'b': [PicWord('ball', '⚽'), PicWord('bear', '🐻'), PicWord('banana', '🍌'), PicWord('bus', '🚌')],
  'c': [PicWord('cat', '🐱'), PicWord('cake', '🍰'), PicWord('car', '🚗')],
  'd': [PicWord('dog', '🐶'), PicWord('duck', '🦆'), PicWord('drum', '🥁')],
  'e': [PicWord('egg', '🥚'), PicWord('elephant', '🐘')],
  'f': [PicWord('fish', '🐟'), PicWord('frog', '🐸'), PicWord('flower', '🌸')],
  'g': [PicWord('goat', '🐐'), PicWord('grapes', '🍇'), PicWord('gift', '🎁')],
  'h': [PicWord('hat', '🎩'), PicWord('horse', '🐴'), PicWord('house', '🏠')],
  'i': [PicWord('igloo', '🏔️'), PicWord('insect', '🐛')],
  'j': [PicWord('jam', '🍯'), PicWord('juice', '🧃')],
  'k': [PicWord('key', '🔑'), PicWord('kangaroo', '🦘'), PicWord('koala', '🐨')],
  'l': [PicWord('lion', '🦁'), PicWord('leaf', '🍃'), PicWord('lemon', '🍋')],
  'm': [PicWord('moon', '🌙'), PicWord('monkey', '🐵'), PicWord('milk', '🥛')],
  'n': [PicWord('nose', '👃'), PicWord('nut', '🥜')],
  'o': [PicWord('octopus', '🐙'), PicWord('orange', '🍊'), PicWord('owl', '🦉')],
  'p': [PicWord('pig', '🐷'), PicWord('pizza', '🍕'), PicWord('penguin', '🐧')],
  'q': [PicWord('queen', '👸'), PicWord('question', '❓')],
  'r': [PicWord('rabbit', '🐰'), PicWord('rainbow', '🌈'), PicWord('rocket', '🚀')],
  's': [PicWord('sun', '☀️'), PicWord('star', '⭐'), PicWord('snail', '🐌')],
  't': [PicWord('tiger', '🐯'), PicWord('tree', '🌳'), PicWord('turtle', '🐢')],
  'u': [PicWord('umbrella', '☂️'), PicWord('unicorn', '🦄')],
  'v': [PicWord('van', '🚐'), PicWord('violin', '🎻'), PicWord('volcano', '🌋')],
  'w': [PicWord('whale', '🐳'), PicWord('watermelon', '🍉'), PicWord('worm', '🪱')],
  'x': [PicWord('box', '📦'), PicWord('fox', '🦊')],
  'y': [PicWord('yarn', '🧶'), PicWord('yogurt', '🥣')],
  'z': [PicWord('zebra', '🦓'), PicWord('zipper', '🤐')],
};

/// Words used by "Build a word", by difficulty.
const List<PicWord> easyWords = [
  PicWord('cat', '🐱'), PicWord('dog', '🐶'), PicWord('sun', '☀️'), PicWord('hat', '🎩'),
  PicWord('pig', '🐷'), PicWord('bus', '🚌'), PicWord('fox', '🦊'), PicWord('cup', '☕'),
  PicWord('bed', '🛏️'), PicWord('box', '📦'), PicWord('egg', '🥚'), PicWord('car', '🚗'),
  PicWord('owl', '🦉'), PicWord('bat', '🦇'), PicWord('hen', '🐔'), PicWord('ant', '🐜'),
];

const List<PicWord> hardWords = [
  PicWord('fish', '🐟'), PicWord('frog', '🐸'), PicWord('duck', '🦆'), PicWord('cake', '🍰'),
  PicWord('star', '⭐'), PicWord('moon', '🌙'), PicWord('tree', '🌳'), PicWord('ball', '⚽'),
  PicWord('lion', '🦁'), PicWord('bear', '🐻'), PicWord('kite', '🪁'), PicWord('drum', '🥁'),
];

const List<String> numberWords = [
  'zero', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine', 'ten',
  'eleven', 'twelve', 'thirteen', 'fourteen', 'fifteen', 'sixteen', 'seventeen', 'eighteen',
  'nineteen', 'twenty',
];

/// Emoji objects used for counting / adding.
const List<String> countables = ['🍎', '⭐', '🐞', '🎈', '🍓', '🐟', '🌸', '🧁', '🦋', '🍪'];
