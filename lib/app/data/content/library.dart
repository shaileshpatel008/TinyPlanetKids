/// Stories, songs, sorting sets and routines. All original content.
/// `{hero}` is replaced with the current theme's mascot name (Pip / Luma).
library;

class StoryPage {
  const StoryPage(this.text, {this.props = const [], this.sky = 0, this.heroX = 0.5, this.heroMood = 'happy'});
  final String text;

  /// Emoji props placed in the scene (left to right).
  final List<String> props;

  /// 0 = day, 1 = sunset, 2 = night.
  final int sky;
  final double heroX;
  final String heroMood;
}

class Story {
  const Story(this.id, this.title, this.pages);
  final String id;
  final String title;
  final List<StoryPage> pages;
}

const stories = <Story>[
  Story('lost_star', '{hero} and the Little Lost Star', [
    StoryPage('One night, {hero} saw a tiny star fall down from the sky.', props: ['🌙', '⭐'], sky: 2, heroX: 0.3),
    StoryPage('The little star was sad. "I can\'t find my way home!"', props: ['⭐'], sky: 2, heroX: 0.4, heroMood: 'happy'),
    StoryPage('"I will help you!" said {hero}. They zoomed up, up, up!', props: ['🚀', '⭐'], sky: 2, heroX: 0.55, heroMood: 'cheer'),
    StoryPage('Home at last! The star twinkled bright to say thank you.', props: ['✨', '⭐', '✨'], sky: 2, heroX: 0.5, heroMood: 'cheer'),
  ]),
  Story('blue_balloon', '{hero} and the Big Blue Balloon', [
    StoryPage('{hero} found a big blue balloon by the bay.', props: ['🎈', '🌊'], sky: 1, heroX: 0.35),
    StoryPage('Up, up went the balloon, and {hero} too!', props: ['🎈', '☁️'], sky: 1, heroX: 0.5, heroMood: 'cheer'),
    StoryPage('A bird said, "Hello! Where are you going?"', props: ['🐦', '🎈'], sky: 0, heroX: 0.45),
    StoryPage('"Home for dinner!" Bye-bye, bay. Hello, bright blue sky!', props: ['🏠', '🎈'], sky: 0, heroX: 0.55, heroMood: 'cheer'),
  ]),
  Story('rainbow_garden', 'The Rainbow Garden', [
    StoryPage('{hero} planted one tiny seed in the garden.', props: ['🌱'], sky: 0, heroX: 0.4),
    StoryPage('Rain fell: drip, drop, drip. The sun said hello.', props: ['🌧️', '☀️'], sky: 0, heroX: 0.45),
    StoryPage('The seed grew and grew into a red, yellow and blue flower!', props: ['🌷', '🌻', '💐'], sky: 0, heroX: 0.5, heroMood: 'cheer'),
    StoryPage('A rainbow came to see. What a happy garden!', props: ['🌈', '🦋'], sky: 1, heroX: 0.5, heroMood: 'cheer'),
  ]),
  Story('sleepy_moon', 'Good Night, Moon Friends', [
    StoryPage('The sun went down and the sky turned purple.', props: ['🌅'], sky: 1, heroX: 0.4),
    StoryPage('{hero} said good night to the owl and the fox.', props: ['🦉', '🦊'], sky: 2, heroX: 0.45),
    StoryPage('The moon sang a soft song: la, la, la.', props: ['🌙', '🎵'], sky: 2, heroX: 0.5),
    StoryPage('{hero} yawned a big yawn. Sweet dreams, everyone!', props: ['⭐', '😴'], sky: 2, heroX: 0.5, heroMood: 'sleepy'),
  ]),
];

class Song {
  const Song(this.id, this.title, this.notes);
  final String id;
  final String title;

  /// Indexes into the 8 bars (0 = C4 ... 7 = C5).
  final List<int> notes;
}

/// Public-domain nursery melodies.
const songs = <Song>[
  Song('twinkle', 'Twinkle, Twinkle', [0, 0, 4, 4, 5, 5, 4, 3, 3, 2, 2, 1, 1, 0]),
  Song('mary', 'Mary Had a Little Lamb', [2, 1, 0, 1, 2, 2, 2, 1, 1, 1, 2, 4, 4]),
  Song('buns', 'Hot Cross Buns', [2, 1, 0, 2, 1, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 1, 0]),
];

class SortSet {
  const SortSet(this.id, this.title, this.bins, this.items);
  final String id;
  final String title;

  /// (label, emoji) per bin.
  final List<(String, String)> bins;

  /// (emoji, name, bin index).
  final List<(String, String, int)> items;
}

const sortSets = <SortSet>[
  SortSet('homes', 'Where do animals live?', [('Ocean', '🌊'), ('Farm', '🚜'), ('Jungle', '🌴')], [
    ('🐟', 'fish', 0), ('🐮', 'cow', 1), ('🐒', 'monkey', 2), ('🐙', 'octopus', 0), ('🐔', 'hen', 1),
    ('🦜', 'parrot', 2), ('🐳', 'whale', 0), ('🐷', 'pig', 1), ('🐯', 'tiger', 2),
  ]),
  SortSet('food', 'Fruits or veggies?', [('Fruits', '🧺'), ('Veggies', '🥗')], [
    ('🍎', 'apple', 0), ('🥕', 'carrot', 1), ('🍌', 'banana', 0), ('🥦', 'broccoli', 1),
    ('🍇', 'grapes', 0), ('🌽', 'corn', 1), ('🍓', 'strawberry', 0), ('🍆', 'eggplant', 1),
  ]),
  SortSet('weather', 'What do we wear?', [('Sunny', '☀️'), ('Snowy', '❄️')], [
    ('🕶️', 'sunglasses', 0), ('🧣', 'scarf', 1), ('🩳', 'shorts', 0), ('🧤', 'gloves', 1),
    ('👒', 'sun hat', 0), ('🧥', 'coat', 1), ('🩴', 'sandals', 0), ('🥾', 'boots', 1),
  ]),
  SortSet('daynight', 'Day or night?', [('Day', '🌞'), ('Night', '🌜')], [
    ('🌻', 'sunflower', 0), ('🦉', 'owl', 1), ('🏖️', 'beach', 0), ('⭐', 'stars', 1),
    ('🐓', 'rooster', 0), ('🛌', 'bedtime', 1), ('🌈', 'rainbow', 0), ('🌙', 'moon', 1),
  ]),
];

class Routine {
  const Routine(this.id, this.title, this.steps);
  final String id;
  final String title;

  /// (emoji, label) in the correct order.
  final List<(String, String)> steps;
}

const routines = <Routine>[
  Routine('teeth', 'Brushing teeth', [('🧴', 'Add toothpaste'), ('🪥', 'Brush, brush!'), ('🚰', 'Rinse'), ('😁', 'Big smile')]),
  Routine('dressed', 'Getting dressed', [('👕', 'Shirt on'), ('👖', 'Pants on'), ('🧦', 'Socks on'), ('👟', 'Shoes on')]),
  Routine('hands', 'Washing hands', [('🚿', 'Wet hands'), ('🧼', 'Add soap'), ('👏', 'Scrub, scrub'), ('🧻', 'Dry hands')]),
  Routine('seed', 'Growing a plant', [('🌰', 'Plant a seed'), ('💧', 'Water it'), ('🌱', 'It sprouts'), ('🌻', 'It blooms!')]),
  Routine('bedtime', 'Bedtime', [('🛁', 'Bath time'), ('👚', 'Pajamas'), ('📖', 'Story time'), ('😴', 'Sleep tight')]),
];

/// Collectibles (stickers in Tiny Planet, holo Dream Cards in Dream Worlds).
const collectibles = <(String, String, String)>[
  ('c01', '🦄', 'Rainbow Unicorn'), ('c02', '🐬', 'Happy Dolphin'), ('c03', '🦋', 'Butterfly'),
  ('c04', '🌈', 'Rainbow'), ('c05', '🚀', 'Rocket'), ('c06', '🌟', 'Super Star'),
  ('c07', '🍦', 'Ice Cream'), ('c08', '🐢', 'Turtle'), ('c09', '🦕', 'Dino'),
  ('c10', '🐙', 'Octopus'), ('c11', '🦉', 'Owl'), ('c12', '🍩', 'Donut'),
  ('c13', '🎈', 'Balloon'), ('c14', '🌻', 'Sunflower'), ('c15', '🐝', 'Bee'),
  ('c16', '🦁', 'Lion'), ('c17', '🐼', 'Panda'), ('c18', '🐧', 'Penguin'),
  ('c19', '🍓', 'Strawberry'), ('c20', '🎨', 'Paint'), ('c21', '🎵', 'Music'),
  ('c22', '🪐', 'Planet'), ('c23', '🌙', 'Moon'), ('c24', '☀️', 'Sun'),
  ('c25', '🐳', 'Whale'), ('c26', '🦊', 'Fox'), ('c27', '🐰', 'Bunny'),
  ('c28', '🍉', 'Watermelon'), ('c29', '🎁', 'Gift'), ('c30', '👑', 'Crown'),
];

/// Wardrobe items bought with stars: (id, emoji, name, cost).
const hats = <(String, String, String, int)>[
  ('cap', '🧢', 'Sporty cap', 10),
  ('bow', '🎀', 'Pretty bow', 15),
  ('flower', '🌸', 'Flower clip', 20),
  ('tophat', '🎩', 'Magic top hat', 30),
  ('grad', '🎓', 'Smarty cap', 40),
  ('crown', '👑', 'Royal crown', 60),
];
