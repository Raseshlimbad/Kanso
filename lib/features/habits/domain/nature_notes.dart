/// A tiny nature line for Today, from the old 72-part calendar of
/// five-day seasons (in English). Dates are approximate and move by a day
/// from year to year.
class NatureNote {
  const NatureNote({
    required this.text,
    required this.start,
    required this.end,
  });

  final String text;

  /// First and last day this note covers.
  final DateTime start;
  final DateTime end;
}

/// (month, day, text): the start of each five-day season.
const List<(int, int, String)> _seasons = [
  (1, 5, 'Parsley flourishes in the cold'),
  (1, 10, 'Frozen springs begin to thaw'),
  (1, 15, 'Pheasants start to call'),
  (1, 20, 'Butterburs bud under the frost'),
  (1, 25, 'Ice thickens on mountain streams'),
  (1, 30, 'Hens start laying eggs'),
  (2, 4, 'East wind melts the ice'),
  (2, 9, 'Warblers start singing in the hills'),
  (2, 14, 'Fish rise up through the ice'),
  (2, 19, 'Rain moistens the soil'),
  (2, 24, 'Mist starts to linger'),
  (3, 1, 'Grass sprouts and trees bud'),
  (3, 6, 'Sleeping insects wake up'),
  (3, 11, 'First peach blossoms open'),
  (3, 16, 'Caterpillars become butterflies'),
  (3, 21, 'Sparrows start to nest'),
  (3, 26, 'First cherry blossoms open'),
  (3, 31, 'Distant thunder rolls'),
  (4, 5, 'Swallows return'),
  (4, 10, 'Wild geese fly north'),
  (4, 15, 'First rainbows appear'),
  (4, 20, 'First reeds sprout'),
  (4, 25, 'Last frost; rice seedlings grow'),
  (4, 30, 'Peonies bloom'),
  (5, 5, 'Frogs start singing'),
  (5, 10, 'Worms surface'),
  (5, 15, 'Bamboo shoots sprout'),
  (5, 21, 'Silkworms feast on mulberry leaves'),
  (5, 26, 'Safflowers bloom'),
  (5, 31, 'Wheat ripens for harvest'),
  (6, 6, 'Praying mantises hatch'),
  (6, 11, 'Fireflies rise from the grass'),
  (6, 16, 'Plums turn yellow'),
  (6, 21, 'Self-heal flowers wither'),
  (6, 26, 'Irises bloom'),
  (7, 2, 'Crow-dipper sprouts'),
  (7, 7, 'Warm winds blow'),
  (7, 12, 'First lotus blossoms open'),
  (7, 17, 'Young hawks learn to fly'),
  (7, 23, 'Paulownia trees set seed'),
  (7, 28, 'The earth is damp, the air humid'),
  (8, 2, 'Great rains sometimes fall'),
  (8, 8, 'Cool winds blow'),
  (8, 13, 'Evening cicadas sing'),
  (8, 18, 'Thick fog settles'),
  (8, 23, 'Cotton flowers open'),
  (8, 28, 'The heat starts to ease'),
  (9, 2, 'Rice ripens'),
  (9, 8, 'Dew shines white on the grass'),
  (9, 13, 'Wagtails sing'),
  (9, 18, 'Swallows leave'),
  (9, 23, 'Thunder goes quiet'),
  (9, 28, 'Insects tuck in underground'),
  (10, 3, 'Farmers drain the fields'),
  (10, 8, 'Wild geese return'),
  (10, 13, 'Chrysanthemums bloom'),
  (10, 18, 'Crickets chirp by the door'),
  (10, 23, 'First frost'),
  (10, 28, 'Light rains sometimes fall'),
  (11, 2, 'Maple leaves and ivy turn red'),
  (11, 7, 'Camellias bloom'),
  (11, 12, 'The ground starts to freeze'),
  (11, 17, 'Daffodils bloom'),
  (11, 22, 'Rainbows hide away'),
  (11, 27, 'North wind strips the trees'),
  (12, 2, 'Citrus trees turn yellow'),
  (12, 7, 'Cold sets in; winter begins'),
  (12, 12, 'Bears settle into their dens'),
  (12, 16, 'Salmon gather and swim upstream'),
  (12, 21, 'Self-heal sprouts'),
  (12, 26, 'Deer shed their antlers'),
  (12, 31, 'Wheat sprouts under the snow'),
];

/// The nature note for [date].
NatureNote natureNoteFor(DateTime date) {
  final day = DateTime(date.year, date.month, date.day);
  DateTime startOf(int index, int year) {
    final (m, d, _) = _seasons[index];
    return DateTime(year, m, d);
  }

  // Find the last season that started on or before [day].
  var index = -1;
  for (var i = 0; i < _seasons.length; i++) {
    if (!startOf(i, day.year).isAfter(day)) index = i;
  }
  final DateTime start;
  if (index == -1) {
    // Early January: still in last year's final season.
    index = _seasons.length - 1;
    start = startOf(index, day.year - 1);
  } else {
    start = startOf(index, day.year);
  }
  final next =
      index + 1 < _seasons.length
          ? startOf(index + 1, start.year)
          : startOf(0, start.year + 1);
  return NatureNote(
    text: _seasons[index].$3,
    start: start,
    end: DateTime(next.year, next.month, next.day - 1),
  );
}
