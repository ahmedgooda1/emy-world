/// Every piece of Arabic copy in the slice, in one place.
class S {
  const S._();

  static const String appTitle = 'عالم إيمي';
  static const String appTagline = 'امشي القاهرة مع إيمي، محطة ورا محطة.';

  // intro
  static const String introTitle = 'عالم إيمي';
  static const String introBody =
      'إنت أحمد، وإيمي معاك. امشي بالچويستيك اللي تحت شمال، واجري لو مستعجل.';
  static const String introGoal =
      'الجولة ١٣ محطة. امشي على السهم، وكل محطة توصّلها بتاخد ٥ عملات.';
  static const String introSave = 'تقدمك بيتحفظ لوحده، وتقدر تكمل من نفس المكان.';
  static const String introStart = 'ابدأ الجولة';

  // hud
  static const String coins = 'عملات';
  static const String affection = 'القرب';
  static const String run = 'اجري';
  static const String walk = 'امشي';
  static const String saveOn = 'بيتحفظ';
  static const String saved = 'اتحفظ ✔';
  static const String routeDone = 'خلصت الجولة';
  static const String metres = 'متر';

  // place sheet
  static const String placeSheetEnter = 'ادخل';
  static const String placeSheetDone = 'خلصت الزيارة';
  static const String placeSheetVisited = 'المحطة دي خلصت ✔';
  static const String placeSheetClose = 'اقفل';
  static const String placeSheetStop = 'محطة الجولة';

  // interiors
  static const String placesTitle = 'الأماكن';
  static const String placesHint = 'دوس على أي مكان تروحله على طول.';
  static const String cameraFirst = 'من قدام';
  static const String cameraBehind = 'من ورا';

  static const String exitDoor = 'اخرج برة';
  static const String insideHint = 'امشي على الهدف اللي جوّه.';

  // resume
  static const String resumeTitle = 'كمّل من حيث ما وقفت؟';
  static const String resumeContinue = 'كمّل';
  static const String resumeRestart = 'من الأول';
  static const String resumeLastStop = 'آخر محطة';
  static const String resumeNone = 'لسه ما بدأتش الجولة';

  // completion
  static const String completionTitle = 'خلصت أول ٤ محطات!';
  static const String completionBody =
      'إيمي مبسوطة 🎉 الباقي من الجولة (٩ محطات) في التحديث الجاي. تقدر تتمشى براحتك.';
  static const String completionClose = 'كمّل تتمشى';

  // affection tiers
  static const List<String> affectionTiers = <String>[
    'أصحاب',
    'قريبين من بعض',
    'إيمي بتحبك',
    'قلب واحد',
  ];

  static String visited(String name) => 'وصلت $name ✔';
  static String enterPlace(String name) => 'ادخل $name';
  static String nearPlace(String name) => 'إنت عند $name';
}
