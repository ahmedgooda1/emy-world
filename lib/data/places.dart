/// The twenty-two places of the Cairo map, with the coordinates and Arabic
/// blurbs transcribed from the original browser build.
class Place {
  const Place({
    required this.id,
    required this.name,
    required this.blurb,
    required this.x,
    required this.z,
    required this.radius,
    this.interiorPlate,
    this.facadePlate,
    this.enterLabel,
    this.hotspotLabel,
  });

  final String id;
  final String name;
  final String blurb;
  final double x;
  final double z;
  final double radius;

  /// Asset path of the painted interior plate, when the place has one.
  final String? interiorPlate;

  /// Asset path of the painted street-level facade plate, when the place has
  /// one. The facade layer sits between the map and the interior: you walk up
  /// to the building, see it head-on, then step inside.
  final String? facadePlate;
  final String? enterLabel;
  final String? hotspotLabel;

  bool get hasInterior => interiorPlate != null;
  bool get hasFacade => facadePlate != null;
}

const List<Place> places = <Place>[
  Place(
    id: 'cinema',
    name: 'سينما ليدو',
    blurb: 'قلب البلد. سينما ليدو على الطريق، والفيلم اللي معروض اسمه «حدوتة».',
    x: 0,
    z: -16,
    radius: 14,
    interiorPlate: 'art/int_cinema.webp',
    facadePlate: 'art/facade_cinema.webp',
    enterLabel: 'ادخل القاعة',
    hotspotLabel: 'اتفرج على «حدوتة»',
  ),
  Place(
    id: 'gem',
    name: 'المتحف المصري الكبير',
    blurb: 'المتحف بواجهته العالية، والأهرامات وراه على طول.',
    x: 86,
    z: -64,
    radius: 18,
    interiorPlate: 'art/int_museum.webp',
    facadePlate: 'art/facade_museum.webp',
    enterLabel: 'ادخل القاعات',
    hotspotLabel: 'شوف القناع الذهبي',
  ),
  Place(
    id: 'pyramids',
    name: 'الأهرامات',
    blurb: 'تلات أهرام في الرملة، والقعدة هناك هادية والهوا حلو.',
    x: 90,
    z: -150,
    radius: 30,
    interiorPlate: 'art/int_pyramid.webp',
    facadePlate: 'art/facade_pyramids.webp',
    enterLabel: 'ادخل الهرم',
    hotspotLabel: 'افتح حجرة الملك',
  ),
  Place(
    id: 'mosque',
    name: 'مسجد نوري خطاب',
    blurb: 'مسجد نوري خطاب بقبته ومنارتين، وساحته واسعة.',
    interiorPlate: 'art/int_mosque.webp',
    facadePlate: 'art/facade_mosque.webp',
    enterLabel: 'ادخل الجامع',
    hotspotLabel: 'اقرا الفاتحة',
    x: -56,
    z: -26,
    radius: 14,
  ),
  Place(
    id: 'uni',
    name: 'جامعة الأزهر',
    blurb: 'جامعة الأزهر بأقواسها وأروقتها، والمدينة الجامعية جنبها.',
    x: 45,
    z: 56,
    radius: 16,
    facadePlate: 'art/facade_uni.webp',
  ),
  Place(
    id: 'dorm',
    name: 'المدينة الجامعية',
    interiorPlate: 'art/int_dorm.webp',
    facadePlate: 'art/facade_dorm.webp',
    enterLabel: 'ادخل الأوضة',
    hotspotLabel: 'ذاكر شوية',
    blurb: 'المدينة الجامعية: عمارة طويلة بنور وبلكونات وشبابيك كتير.',
    x: 95,
    z: 42,
    radius: 14,
  ),
  Place(
    id: 'ashrafco',
    name: 'أشرفكو للدهانات',
    blurb: 'أشرفكو للدهانات: مخزن وعلب ألوان ورشّة، وريحة بوية حلوة.',
    x: 24,
    z: 74,
    radius: 12,
    facadePlate: 'art/facade_ashrafco.webp',
  ),
  Place(
    id: 'villa',
    name: 'فيلا إيمان',
    blurb: 'البيت. فيلا واسعة بحوش وشجر وحمام سباحة، وإيمان قاعدة مستنياك.',
    x: -58,
    z: 70,
    radius: 16,
  ),
  Place(
    id: 'cafe',
    name: 'كافيه إيمي',
    interiorPlate: 'art/int_cafe.webp',
    enterLabel: 'اقعد في الكافيه',
    hotspotLabel: 'اشرب شاي بالنعناع',
    blurb: 'كافيه إيمي على الناصية: طربيزات برة وقعدة هادية مع إيمي.',
    x: -74,
    z: 20,
    radius: 12,
  ),
  Place(
    id: 'park',
    name: 'مدينة الملاهي',
    blurb: 'مدينة الملاهي: عجلة كبيرة بتلف، كاروسيل، وقطار صغير بيلف حوالين الحديقة.',
    x: -104,
    z: -58,
    radius: 20,
    interiorPlate: 'art/int_park.webp',
    enterLabel: 'ادخل مدينة الملاهي',
    hotspotLabel: 'اركب العجلة الكبيرة',
  ),
  Place(
    id: 'mall',
    name: 'مول إيمي',
    interiorPlate: 'art/int_mall.webp',
    enterLabel: 'ادخل المول',
    hotspotLabel: 'اتفرج على المحلات',
    blurb: 'مول إيمي: هدوم وإكسسوارات تلبّسها لإيمي وتغيّر شكلها.',
    x: 26,
    z: 130,
    radius: 15,
  ),
  Place(
    id: 'nile',
    name: 'مرسى النيل',
    interiorPlate: 'art/int_nile.webp',
    enterLabel: 'اقعد على المرسى',
    hotspotLabel: 'اتفرج على النيل',
    blurb: 'مرسى النيل: فلوكة بشراع تلف بيها وتشوف المعالم من المية.',
    x: 122,
    z: 44,
    radius: 14,
  ),
  Place(
    id: 'party',
    name: 'حفلة وسط البلد',
    blurb: 'حفلة وسط البلد: مسرح وكشافات وحاجات ملوّنة، والدنيا بتبقى ليل.',
    // Moved to the painted tent on the plate (was 0, 40).
    x: 9,
    z: 16,
    radius: 13,
  ),
  Place(
    id: 'rest',
    name: 'مطعم إيمي',
    blurb: 'مطعم إيمي: افتح المطعم، استقبل الزباين، وخلّيه من مطعم صغير لمشهور.',
    x: -40,
    z: 128,
    radius: 14,
    interiorPlate: 'art/int_rest.webp',
    enterLabel: 'اقعد في المطعم',
    hotspotLabel: 'اطلب أكل',
  ),
  Place(
    id: 'zoo',
    name: 'حديقة الحيوانات',
    blurb: 'حديقة الحيوانات: أسد وفيل وزرافة، تدخل وتتفرج وتطعمهم بإيدك.',
    x: 80,
    z: 124,
    radius: 18,
    interiorPlate: 'art/int_zoo.webp',
    enterLabel: 'ادخل الحديقة',
    hotspotLabel: 'شوف الطاووس',
  ),
  Place(
    id: 'station',
    name: 'محطة بنزين',
    blurb: 'محطة بنزين: عبّي العربية واغسلها، والبنزين بيخلص من السواقة.',
    x: -20,
    z: 112,
    radius: 16,
    interiorPlate: 'art/int_station.webp',
    enterLabel: 'اقعد في المحطة',
    hotspotLabel: 'اغسل العربية',
  ),
  Place(
    id: 'bday',
    name: 'عيد ميلاد إيمي',
    blurb: 'حفلة عيد ميلاد إيمي: كعكة وشموع وهدايا وبالونات.',
    x: 52,
    z: 98,
    radius: 14,
    interiorPlate: 'art/int_bday.webp',
    enterLabel: 'ادخل الحفلة',
    hotspotLabel: 'اقطع التورتة',
  ),
  Place(
    id: 'tower',
    name: 'برج القاهرة',
    blurb: 'برج القاهرة: اطلع فوقه وشوف المدينة كلها من فوق.',
    x: -118,
    z: 24,
    radius: 16,
    interiorPlate: 'art/int_tower.webp',
    enterLabel: 'اطلع البرج',
    hotspotLabel: 'بص على القاهرة',
  ),
  Place(
    id: 'wed',
    name: 'جنينة الفرح',
    blurb: 'جنينة الفرح: كوشة وكراسي وورد، ومكان تقول فيه لإيمي اللي في قلبك.',
    x: -104,
    z: 150,
    radius: 16,
    interiorPlate: 'art/int_wed.webp',
    enterLabel: 'ادخل الجنينة',
    hotspotLabel: 'قولها',
  ),
  Place(
    id: 'flat',
    name: 'شقة أحمد',
    interiorPlate: 'art/int_flat.webp',
    enterLabel: 'اطلع الشقة',
    hotspotLabel: 'اتفرج على الصور',
    blurb: 'شقتك انت. بتفرشها باللي بتجمعه من اللعبة.',
    x: 60,
    z: -40,
    radius: 12,
  ),
  Place(
    id: 'train',
    name: 'محطة مصر',
    blurb: 'محطة مصر: من هنا تركب القطر لإسكندرية، وتلف البحر والكورنيش وترجع.',
    x: 100,
    z: 80,
    radius: 16,
    interiorPlate: 'art/int_train.webp',
    enterLabel: 'اقعد في المحطة',
    hotspotLabel: 'اركب القطر',
  ),
  Place(
    id: 'airport',
    name: 'مطار القاهرة',
    blurb: 'مطار القاهرة: من هنا تسافر إسكندرية وتشوف القلعة والمكتبة والكورنيش.',
    x: 150,
    z: 118,
    radius: 20,
    interiorPlate: 'art/int_airport.webp',
    enterLabel: 'ادخل الصالة',
    hotspotLabel: 'اطلع الطيارة',
  ),
];

Place? placeById(String id) {
  for (final Place place in places) {
    if (place.id == id) return place;
  }
  return null;
}
