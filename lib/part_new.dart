part of 'main.dart';

// ================= قراءة النصوص =================
class ReadPage extends StatelessWidget {
  final String title, text;
  const ReadPage(this.title, this.text, {super.key});
  @override
  Widget build(BuildContext c) => pg(c, title, ListView(padding: const EdgeInsets.all(14), children: [G(child: SelectableText(text, style: TextStyle(fontSize: S.i.f('fs', 22) - 2, height: 2.1)))]));
}

Widget lessonList(BuildContext c, String title, List<(String, String)> l, {Widget? top}) => pg(
    c,
    title,
    ListView(padding: const EdgeInsets.all(12), children: [
      if (top != null) top,
      for (var i = 0; i < l.length; i++)
        Fx(
            i < 8 ? i : 0,
            Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: G(
                    onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => ReadPage(l[i].$1, l[i].$2))),
                    child: Row(children: [
                      Expanded(child: Text(l[i].$1, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600))),
                      const Icon(Icons.menu_book_rounded, color: gold),
                    ])))),
    ]));

class LearnSalah extends StatelessWidget {
  const LearnSalah({super.key});
  @override
  Widget build(BuildContext c) {
    final all = {for (final e in [...salahLessons, ...salahExtra]) e.$1: e};
    const groups = <(String, List<String>)>[
      ('الطهارة والاستعداد', ['١. الوضوء', 'شروط الصلاة', '٢. قبل الدخول في الصلاة']),
      ('الصلاة المفروضة بالتفصيل', ['عدد الركعات', 'الركعة خطوة بخطوة', 'التشهد والتسليم', 'الفجر بالترتيب', 'الظهر والعصر والعشاء بالترتيب', 'المغرب بالترتيب', 'أذكار بعد الصلاة']),
      ('الأركان والمبطلات', ['أركان الصلاة', 'مبطلات الصلاة', 'المكروهات وسجود السهو']),
      ('النوافل', ['السنن الرواتب', 'تحية المسجد', 'صلاة الضحى', 'صلاة الوتر والقنوت', 'قيام الليل والتهجد', 'صلاة الاستخارة']),
      ('صلوات رمضان والمناسبات', ['صلاة التراويح', 'صلاة العيد', 'صلاة الجمعة، المسافر، المريض', 'صلاة الكسوف', 'صلاة الاستسقاء', 'صلاة الجنازة']),
    ];
    final tiles = <Widget>[
      Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: G(onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => const PosturesPage())), child: const Row(children: [Expanded(child: Text('الصلاة بالصور', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600))), Icon(Icons.accessibility_new_rounded, color: gold)]))),
    ];
    for (final g in groups) {
      tiles.add(Padding(padding: const EdgeInsets.fromLTRB(4, 12, 4, 8), child: Text(g.$1, style: const TextStyle(color: gold, fontSize: 17, fontWeight: FontWeight.bold))));
      for (final t in g.$2) {
        final e = all[t];
        if (e == null) continue;
        tiles.add(Padding(padding: const EdgeInsets.only(bottom: 10), child: G(onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => ReadPage(e.$1, e.$2))), child: Row(children: [Expanded(child: Text(e.$1, style: const TextStyle(fontSize: 18))), const Icon(Icons.menu_book_rounded, color: gold)]))));
      }
    }
    return pg(c, 'تعليم الصلاة', ListView(padding: const EdgeInsets.all(12), children: tiles));
  }
}

class PosturePainter extends CustomPainter {
  final int k;
  final Color col;
  PosturePainter(this.k, this.col);
  // الأوضاع: 0 تكبير، 1 قيام، 2 ركوع، 3 اعتدال، 4 سجود، 5 جلوس بين السجدتين، 6 تشهد، 7 تسليم
  @override
  void paint(Canvas cv, Size s) {
    final p = Paint()..color = col..strokeWidth = 5..strokeCap = StrokeCap.round..style = PaintingStyle.stroke;
    Offset o(double x, double y) => Offset(x * s.width / 100, y * s.height / 100);
    void l(List<double> a) {
      for (var i = 0; i + 3 < a.length; i += 2) {
        cv.drawLine(o(a[i], a[i + 1]), o(a[i + 2], a[i + 3]), p);
      }
    }
    void head(double x, double y) => cv.drawCircle(o(x, y), s.width * .07, p..style = PaintingStyle.fill);
    cv.drawLine(o(2, 94), o(98, 94), Paint()..color = col.withOpacity(.3)..strokeWidth = 3);
    p.style = PaintingStyle.stroke;
    switch (k) {
      case 0:
      case 1:
      case 3:
        head(50, 12);
        l([50, 19, 50, 58, 50, 58, 46, 92, 50, 58, 54, 92]);
        if (k == 0) l([50, 26, 58, 30, 58, 30, 58, 16]);
        if (k == 1) l([50, 26, 58, 36, 58, 36, 51, 33]);
        if (k == 3) l([50, 26, 50, 44, 50, 44, 50, 58]);
        break;
      case 2:
        head(80, 52);
        l([40, 58, 72, 58, 40, 58, 40, 75, 40, 75, 40, 92, 72, 58, 42, 75]);
        break;
      case 4:
        head(80, 84);
        l([45, 62, 68, 78, 45, 62, 32, 86, 32, 86, 18, 92, 68, 78, 80, 92]);
        break;
      default:
        head(42, 34);
        l([42, 42, 40, 80, 40, 80, 64, 86, 64, 86, 30, 92, 42, 50, 56, 66, 56, 66, 60, 82]);
        if (k == 6) l([60, 82, 68, 74]);
        if (k == 7) l([50, 30, 58, 30]);
    }
  }

  @override
  bool shouldRepaint(PosturePainter o) => o.k != k;
}

class PosturesPage extends StatelessWidget {
  const PosturesPage({super.key});
  static const steps = <(int, String, String)>[
    (0, 'تكبيرة الإحرام', 'ارفع يديك حذو منكبيك أو أذنيك وقل: الله أكبر'),
    (1, 'القيام', 'ضع يدك اليمنى على اليسرى على صدرك، وانظر إلى موضع سجودك، واقرأ الفاتحة وسورة'),
    (2, 'الركوع', 'ظهرك مستوٍ ويداك على ركبتيك: سبحان ربي العظيم (٣)'),
    (3, 'الرفع من الركوع', 'سمع الله لمن حمده، ربنا ولك الحمد'),
    (4, 'السجود', 'الجبهة والأنف والكفان والركبتان وأطراف القدمين على الأرض: سبحان ربي الأعلى (٣)'),
    (5, 'الجلوس بين السجدتين', 'تفترش اليسرى وتنصب اليمنى: رب اغفر لي'),
    (6, 'التشهد', 'التحيات لله... وتشير بالسبابة اليمنى'),
    (7, 'التسليم', 'تلتفت يمينًا ثم يسارًا: السلام عليكم ورحمة الله'),
  ];
  @override
  Widget build(BuildContext c) => pg(
      c,
      'الصلاة بالصور',
      ListView(padding: const EdgeInsets.all(12), children: [
        for (final e in steps)
          Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: G(
                  child: Row(children: [
                SizedBox(width: 110, height: 110, child: CustomPaint(painter: PosturePainter(e.$1, Theme.of(c).colorScheme.onSurface))),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('${e.$1 + 1}. ${e.$2}', style: const TextStyle(fontSize: 18, color: gold)), const SizedBox(height: 6), Text(e.$3)])),
              ]))),
      ]));
}

const salahExtra = <(String, String)>[
  ('السنن الرواتب', 'اثنتا عشرة ركعة في اليوم والليلة، ومن حافظ عليها بُني له بيت في الجنة:\nركعتان قبل الفجر (وهي آكدها).\nأربع قبل الظهر وركعتان بعده.\nركعتان بعد المغرب.\nركعتان بعد العشاء.'),
  ('تحية المسجد', 'ركعتان خفيفتان لمن دخل المسجد قبل أن يجلس، وتكفي عنهما صلاة الفريضة أو السنة الراتبة إن صلاها عند الدخول.'),
  ('صلاة الضحى', 'وقتها من ارتفاع الشمس قدر رمح (بعد الشروق بنحو ١٥ دقيقة) إلى قبيل الظهر بقليل.\nأقلها ركعتان، وتصلى ركعتين ركعتين، والأفضل أن تكون عند اشتداد الحر.'),
  ('صلاة الوتر والقنوت', 'وقته بعد صلاة العشاء إلى طلوع الفجر، وهو سنة مؤكدة.\nأقله ركعة، وأكثره إحدى عشرة. يصلى ركعتين ركعتين ثم يوتر بواحدة، أو ثلاثًا متصلة.\nيقرأ في الثلاث بعد الفاتحة: سبح اسم ربك الأعلى، ثم الكافرون، ثم الإخلاص.\nدعاء القنوت: اللهم اهدني فيمن هديت، وعافني فيمن عافيت، وتولني فيمن توليت، وبارك لي فيما أعطيت، وقني شر ما قضيت، فإنك تقضي ولا يقضى عليك، وإنه لا يذل من واليت، تباركت ربنا وتعاليت.'),
  ('قيام الليل والتهجد', 'ركعتان ركعتان، وأفضل وقته الثلث الأخير من الليل، وأقله ركعتان، ويختم بالوتر.\nقال النبي ﷺ: أفضل الصلاة بعد الفريضة صلاة الليل.'),
  ('صلاة الاستخارة', 'إذا همّ العبد بأمر مباح صلى ركعتين من غير الفريضة، ثم دعا قبل السلام أو بعده:\nاللهم إني أستخيرك بعلمك، وأستقدرك بقدرتك، وأسألك من فضلك العظيم، فإنك تقدر ولا أقدر، وتعلم ولا أعلم، وأنت علام الغيوب.\nاللهم إن كنت تعلم أن هذا الأمر (ويسمي حاجته) خير لي في ديني ومعاشي وعاقبة أمري، فاقدره لي ويسره لي ثم بارك لي فيه.\nوإن كنت تعلم أن هذا الأمر شر لي في ديني ومعاشي وعاقبة أمري، فاصرفه عني واصرفني عنه، واقدر لي الخير حيث كان ثم أرضني به.\nثم امضِ فيما ينشرح له صدرك وتيسر لك، ولا يشترط رؤية منام.'),
  ('صلاة التراويح', 'قيام رمضان سنة مؤكدة، بعد العشاء إلى الفجر، وتصلى جماعة في المسجد.\nركعتان ركعتان بتسليم، ثم الوتر.\nالثابت عن النبي ﷺ إحدى عشرة ركعة، وصلاها المسلمون عشرين ركعة منذ عهد عمر رضي الله عنه، والأمر فيه سعة ولا إنكار.\nقال النبي ﷺ: من قام مع الإمام حتى ينصرف كتب له قيام ليلة.\nيستحب ختم القرآن فيها ولو في الشهر كله، والعشر الأواخر أحرص على القيام وطلب ليلة القدر.'),
  ('صلاة العيد', 'سنة مؤكدة (وقيل واجبة)، ركعتان في الفطر والأضحى بعد ارتفاع الشمس قدر رمح، قبل الخطبة، بغير أذان ولا إقامة.\nالركعة الأولى: تكبيرة الإحرام، دعاء الاستفتاح، ثم سبع تكبيرات زوائد، ثم الفاتحة وسورة (سبح أو ق).\nالثانية: تكبر للقيام ثم خمس تكبيرات زوائد، ثم الفاتحة وسورة (الغاشية أو القمر)، ثم تكمل الصلاة وتسلم. (عند الحنفية ثلاث تكبيرات في كل ركعة).\nثم خطبتان.\nمن السنن: الاغتسال والتطيب ولبس أحسن الثياب، والأكل قبل الخروج في الفطر وبعد الصلاة في الأضحى، والتكبير، والذهاب من طريق والرجوع من آخر.'),
  ('صلاة الجمعة، المسافر، المريض', 'الجمعة: خطبتان ثم ركعتان جهرًا، وتنصت للخطبة.\nالمسافر: يقصر الرباعية ركعتين، وله الجمع بين الظهر والعصر وبين المغرب والعشاء عند الحاجة.\nالمريض: يصلي قائمًا، فإن لم يستطع فقاعدًا، فإن لم يستطع فعلى جنبه، ويومئ بالركوع والسجود.'),
  ('صلاة الكسوف', 'عند كسوف الشمس أو خسوف القمر، ركعتان في كل ركعة قيامان وركوعان، تطيل فيهما، وتصلى جماعة، ثم خطبة وذكر ودعاء وصدقة.'),
  ('صلاة الاستسقاء', 'عند الجدب: يخرج الناس إلى المصلى متذللين، فيصلون ركعتين جهرًا، ثم خطبة فيها كثرة الاستغفار والدعاء، ويحول الإمام رداءه.'),
  ('صلاة الجنازة', 'أربع تكبيرات بلا ركوع ولا سجود:\nالأولى: الفاتحة.\nالثانية: الصلاة الإبراهيمية.\nالثالثة: اللهم اغفر له وارحمه وعافه واعف عنه، وأكرم نزله ووسع مدخله.\nالرابعة: وقفة قصيرة ثم تسليمة واحدة (أو اثنتان).\nوهي فرض كفاية.'),
];

const kSahabaAudio = 'way2sona_20160319_2229';
String normAr(String x) => x.replaceAll(RegExp('[أإآ]'), 'ا');

class SahabaPage extends StatelessWidget {
  const SahabaPage({super.key});
  @override
  Widget build(BuildContext c) {
    void go(Widget w) => Navigator.push(c, MaterialPageRoute(builder: (_) => w));
    Widget tile(String t, IconData i, Widget w) => Padding(padding: const EdgeInsets.only(bottom: 10), child: G(onTap: () => go(w), child: Row(children: [Expanded(child: Text(t, style: const TextStyle(fontSize: 18))), Icon(i, color: gold)])));
    return DefaultTabController(
        length: 2,
        child: pg(
            c,
            'قصص الصحابة',
            Column(children: [
              const TabBar(tabs: [Tab(text: 'قراءة'), Tab(text: 'استماع')]),
              Expanded(
                  child: TabBarView(children: [
                ListView(padding: const EdgeInsets.all(12), children: [for (final x in sahaba) tile(x.$1, Icons.menu_book_rounded, SahabiPage(x.$1, x.$2))]),
                ListView(padding: const EdgeInsets.all(12), children: [
                  tile('شخصيات وعِبَر - نبيل العوضي', Icons.headphones_rounded, const ArchiveFiles(kSahabaAudio, 'شخصيات وعِبَر')),
                  tile('الخلفاء الراشدون - نبيل العوضي', Icons.headphones_rounded, const ArchiveFiles('Selselet_Kholafa2_A-Rachidin_Cheikh_Nabil_Al-awadi_up-by-muslem', 'الخلفاء الراشدون')),
                  tile('بحث عن تسجيلات أخرى', Icons.search, const ArchiveSearch('قصص الصحابة')),
                ]),
              ])),
            ])));
  }
}

class SahabiPage extends StatelessWidget {
  final String name, text;
  const SahabiPage(this.name, this.text, {super.key});
  @override
  Widget build(BuildContext c) => pg(
      c,
      name,
      ListView(padding: const EdgeInsets.all(14), children: [
        FilledButton.icon(
            onPressed: () => Navigator.push(c, MaterialPageRoute(builder: (_) => ArchiveFiles(kSahabaAudio, name, filter: name.startsWith('أبو بكر') ? 'بكر' : name.split(' ').first))),
            icon: const Icon(Icons.headphones_rounded),
            label: const Text('استمع للقصة')),
        const SizedBox(height: 12),
        G(child: SelectableText(text, style: TextStyle(fontSize: S.i.f('fs', 22) - 2, height: 2.1))),
      ]));
}

const salahLessons = <(String, String)>[
  ('١. الوضوء', 'النية في القلب ثم: بسم الله.\nاغسل الكفين ثلاثًا.\nتمضمض واستنشق ثلاثًا.\nاغسل الوجه ثلاثًا.\nاغسل اليدين إلى المرفقين ثلاثًا، اليمنى ثم اليسرى.\nامسح الرأس والأذنين مرة.\nاغسل الرجلين إلى الكعبين ثلاثًا.\nثم قل: أشهد أن لا إله إلا الله وحده لا شريك له، وأشهد أن محمدًا عبده ورسوله.\nنواقضه: الخارج من السبيلين، والنوم المستغرق، وزوال العقل، وأكل لحم الإبل ومس الفرج على خلاف بين العلماء.'),
  ('٢. قبل الدخول في الصلاة', 'تأكد من دخول الوقت والطهارة وستر العورة واستقبال القبلة.\nردد مع المؤذن، وقل عند الحيعلتين: لا حول ولا قوة إلا بالله، ثم صل على النبي ﷺ وقل: اللهم رب هذه الدعوة التامة والصلاة القائمة آت محمدًا الوسيلة والفضيلة وابعثه مقامًا محمودًا الذي وعدته.\nاتخذ سترة، وانو الصلاة بقلبك.'),
  ('شروط الصلاة', 'الإسلام والعقل والتمييز.\nدخول الوقت.\nالطهارة من الحدث (الوضوء أو الغسل).\nطهارة البدن والثوب والمكان.\nستر العورة.\nاستقبال القبلة.\nالنية، ومحلها القلب.'),
  ('عدد الركعات', 'الفجر: ركعتان، جهرية.\nالظهر: أربع، سرية.\nالعصر: أربع، سرية.\nالمغرب: ثلاث، يجهر في الأوليين.\nالعشاء: أربع، يجهر في الأوليين.\nالجمعة: ركعتان بعد الخطبة.\nالسنن المؤكدة: ركعتان قبل الفجر، وأربع قبل الظهر واثنتان بعده، واثنتان بعد المغرب، واثنتان بعد العشاء.'),
  ('الركعة خطوة بخطوة', '١. كبّر قائلًا: الله أكبر، ارفع يديك وضع اليمنى على اليسرى.\n٢. دعاء الاستفتاح (سنة في الأولى): سبحانك اللهم وبحمدك، وتبارك اسمك، وتعالى جدك، ولا إله غيرك.\n٣. استعذ وبسمل واقرأ الفاتحة، ثم سورة أو آيات في الركعتين الأوليين.\n٤. كبّر واركع وقل: سبحان ربي العظيم (ثلاثًا).\n٥. ارفع قائلًا: سمع الله لمن حمده، ثم: ربنا ولك الحمد.\n٦. كبّر واسجد على الجبهة مع الأنف والكفين والركبتين وأطراف القدمين، وقل: سبحان ربي الأعلى (ثلاثًا).\n٧. كبّر واجلس وقل: رب اغفر لي، رب اغفر لي.\n٨. اسجد السجدة الثانية كالأولى، ثم قم للركعة التالية مكبرًا.'),
  ('التشهد والتسليم', 'بعد الركعة الثانية: التحيات لله والصلوات والطيبات، السلام عليك أيها النبي ورحمة الله وبركاته، السلام علينا وعلى عباد الله الصالحين، أشهد أن لا إله إلا الله وأشهد أن محمدًا عبده ورسوله.\nوفي التشهد الأخير تزيد: اللهم صل على محمد وعلى آل محمد كما صليت على إبراهيم وعلى آل إبراهيم إنك حميد مجيد، اللهم بارك على محمد وعلى آل محمد كما باركت على إبراهيم وعلى آل إبراهيم إنك حميد مجيد.\nثم تستعيذ من عذاب جهنم وعذاب القبر وفتنة المحيا والممات وفتنة المسيح الدجال.\nثم تسلم يمينًا ويسارًا: السلام عليكم ورحمة الله.'),
  ('الفجر بالترتيب', 'سنة الفجر ركعتان أولًا.\nالفرض: تكبيرة الإحرام، الاستفتاح، الفاتحة وسورة جهرًا، ركوع، رفع، سجدتان.\nالركعة الثانية: الفاتحة وسورة، ركوع، رفع، سجدتان، ثم التشهد كاملًا مع الصلاة الإبراهيمية، ثم التسليم.'),
  ('الظهر والعصر والعشاء بالترتيب', 'الركعة ١: تكبيرة الإحرام، استفتاح، فاتحة وسورة، ركوع، رفع، سجدتان.\nالركعة ٢: فاتحة وسورة، ركوع، رفع، سجدتان، التشهد الأول.\nالركعة ٣: قم مكبرًا، الفاتحة، ركوع، رفع، سجدتان.\nالركعة ٤: الفاتحة، ركوع، رفع، سجدتان، التشهد الأخير، التسليم.\nالعشاء يجهر في أولييها، والظهر والعصر سرًا.'),
  ('المغرب بالترتيب', 'ركعتان كالسابق جهرًا ثم التشهد الأول، ثم ركعة ثالثة بالفاتحة سرًا، ثم التشهد الأخير والتسليم. وبعدها ركعتان سنة.'),
  ('أذكار بعد الصلاة', 'أستغفر الله (ثلاثًا).\nاللهم أنت السلام ومنك السلام تباركت يا ذا الجلال والإكرام.\nسبحان الله (٣٣)، الحمد لله (٣٣)، الله أكبر (٣٣)، وتمام المئة: لا إله إلا الله وحده لا شريك له، له الملك وله الحمد وهو على كل شيء قدير.\nآية الكرسي، ثم الإخلاص والمعوذتان.'),
  ('أركان الصلاة', 'القيام مع القدرة، وتكبيرة الإحرام، والفاتحة، والركوع، والرفع منه، والسجود، والجلوس بين السجدتين، والطمأنينة، والتشهد الأخير وجلوسه، والتسليم، والترتيب.\nمن ترك ركنًا لزمه الإتيان به، ولا يجبره سجود السهو وحده.'),
  ('مبطلات الصلاة', 'انتقاض الوضوء.\nالكلام عمدًا.\nالأكل أو الشرب عمدًا.\nالضحك بصوت (القهقهة).\nالحركة الكثيرة المتوالية لغير ضرورة.\nترك ركن أو شرط عمدًا، أو زيادة ركوع أو سجود عمدًا.\nكشف العورة مع القدرة على سترها.\nالانحراف عن القبلة بلا عذر.\nقطع النية.'),
  ('المكروهات وسجود السهو', 'يكره: الالتفات بلا حاجة، والعبث، ورفع البصر إلى السماء، والصلاة مع مدافعة البول أو بحضرة طعام تشتهيه. وهي لا تبطل الصلاة.\nسجود السهو: سجدتان عند الزيادة أو النقص أو الشك. إن شككت في العدد فابنِ على الأقل. ويكون قبل السلام أو بعده على تفصيل بين المذاهب.\nوفي تفاصيل الأحكام خلاف بين المذاهب، فاسأل أهل العلم فيما يشكل عليك.'),
];

const sahaba = <(String, String)>[
  ('أبو بكر الصديق', 'أول من أسلم من الرجال، وصاحب النبي ﷺ في الغار والهجرة. أنفق ماله في سبيل الله وأعتق بلالًا. ولي الخلافة بعد النبي ﷺ فثبّت المسلمين وأمر بجمع القرآن.'),
  ('عمر بن الخطاب', 'كان إسلامه عزًّا للمسلمين، ولقب بالفاروق. اشتهر بالعدل وتفقد الرعية ليلًا. فتحت في خلافته الشام ومصر وفارس، واستشهد وهو يصلي الفجر.'),
  ('عثمان بن عفان', 'ذو النورين، تزوج ابنتي النبي ﷺ رقية ثم أم كلثوم. جهز جيش العسرة، واشترى بئر رومة للمسلمين، ونسخ المصاحف وأرسلها إلى الأمصار. استشهد وهو يقرأ القرآن.'),
  ('علي بن أبي طالب', 'ابن عم النبي ﷺ وزوج فاطمة، وأول من أسلم من الصبيان. نام في فراش النبي ليلة الهجرة، وأعطاه الراية يوم خيبر. عرف بالشجاعة والعلم، وكان رابع الخلفاء.'),
  ('بلال بن رباح', 'عذبه أمية بن خلف في رمضاء مكة فكان يقول: أحد أحد. اشتراه أبو بكر وأعتقه، وصار مؤذن رسول الله ﷺ، وأذن فوق الكعبة يوم الفتح.'),
  ('مصعب بن عمير', 'كان من أنعم شباب مكة، فترك النعيم لأجل الإسلام. أرسله النبي ﷺ إلى المدينة معلمًا فأسلم على يديه كثيرون. استشهد يوم أحد حاملًا اللواء ولم يجدوا ما يكفي لتكفينه.'),
  ('سلمان الفارسي', 'خرج من فارس يبحث عن الدين الحق وتنقل بين الرهبان حتى بيع رقيقًا إلى المدينة، فعرف علامات النبوة وأسلم. وهو صاحب مشورة حفر الخندق.'),
  ('خالد بن الوليد', 'أسلم قبل فتح مكة، ولقبه النبي ﷺ سيف الله. أنقذ الجيش يوم مؤتة، وقاد معارك الردة واليرموك. ومات على فراشه بعد حياة كلها جهاد.'),
];

// ================= ذكّرني بالله =================
class ZikrSettings extends StatefulWidget {
  const ZikrSettings({super.key});
  @override
  State<ZikrSettings> createState() => _ZkS();
}

class _ZkS extends State<ZikrSettings> {
  void set(String k, Object v) {
    S.i.set(k, v);
    setState(() {});
    reschedule();
  }

  @override
  Widget build(BuildContext c) {
    const names = ['صلِّ على النبي ﷺ', 'اذكر الله', 'لا إله إلا الله', 'سبحان الله', 'أستغفر الله'];
    return pg(
        c,
        'ذكّرني بالله',
        ListView(padding: const EdgeInsets.all(16), children: [
          for (var i = 0; i < 5; i++) ...[
            Text(names[i], style: const TextStyle(fontSize: 18, color: gold)),
            Wrap(spacing: 8, children: [
              for (final v in [0, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 20, 30, 45, 60, 120, 180]) ChoiceChip(label: Text(v == 0 ? 'إيقاف' : '$v د'), selected: S.i.n('zkEvery_$i', 0) == v, onSelected: (_) => set('zkEvery_$i', v)),
            ]),
            const SizedBox(height: 10),
          ],
          SwitchListTile(title: const Text('هدوء من ١١ مساءً إلى ٦ صباحًا'), value: S.i.b('zkQuiet', true), onChanged: (v) => set('zkQuiet', v)),
        ]));
  }
}

// ================= أصوات التنبيهات =================
class VoicePage extends StatefulWidget {
  const VoicePage({super.key});
  @override
  State<VoicePage> createState() => _VoiceS();
}

class _VoiceS extends State<VoicePage> {
  final pl = AudioPlayer();
  Directory? dir;
  final keys = <(String, String)>[
    for (var i = 0; i < 5; i++) ...[
      ('soon_$i', 'اقتربت صلاة ${prayerNames[i]}'),
      ('remind_$i', 'هل صليت ${prayerNames[i]}؟'),
      ('missed_$i', 'فاتتك صلاة ${prayerNames[i]}'),
    ],
    ('fast', 'تذكير الصيام'),
    ('sadaqa', 'تذكير الصدقة'),
    ('qada', 'صلوات القضاء'),
    ('zikr_0', 'صلِّ على النبي ﷺ'),
    ('zikr_1', 'اذكر الله'),
    ('zikr_2', 'لا إله إلا الله'),
    ('zikr_3', 'سبحان الله'),
    ('zikr_4', 'أستغفر الله'),
  ];

  @override
  void initState() {
    super.initState();
    getApplicationDocumentsDirectory().then((d) async {
      final v = await Directory('${d.path}/voice').create(recursive: true);
      if (mounted) setState(() => dir = v);
    });
  }

  @override
  void dispose() {
    pl.dispose();
    super.dispose();
  }

  File own(String k) => File('${dir!.path}/$k');

  @override
  Widget build(BuildContext c) => pg(
      c,
      'أصوات التنبيهات',
      dir == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.all(12), children: [
              const Text('سجّل الجملة بصوتك أو نزّل تسجيلًا، ثم اختره من زر المجلد. بدونه يعمل الصوت الافتراضي من الأذان.', textAlign: TextAlign.center),
              FilledButton.icon(onPressed: () async { await Navigator.push(c, MaterialPageRoute(builder: (_) => const ArchiveSearch('تنبيه الصلاة'))); if (mounted) setState(() {}); }, icon: const Icon(Icons.search), label: const Text('ابحث وحمّل أصواتًا من الإنترنت')),
              for (final k in keys)
                ListTile(
                  title: Text(k.$2),
                  subtitle: Text(own(k.$1).existsSync() ? 'صوتك' : 'افتراضي'),
                  leading: IconButton(icon: const Icon(Icons.play_circle_fill_rounded, color: gold), onPressed: () => pl.play(own(k.$1).existsSync() ? DeviceFileSource(own(k.$1).path) : AssetSource('alerts/${k.$1}.mp3'))),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(
                        icon: const Icon(Icons.folder_open_rounded),
                        onPressed: () async {
                          final src = (await FilePicker.platform.pickFiles(type: FileType.audio))?.files.single.path;
                          if (src == null) return;
                          await File(src).copy(own(k.$1).path);
                          if (mounted) setState(() {});
                        }),
                    IconButton(
                        icon: const Icon(Icons.restore_rounded),
                        onPressed: () async {
                          if (own(k.$1).existsSync()) await own(k.$1).delete();
                          if (mounted) setState(() {});
                        }),
                  ]),
                ),
            ]));
}

// ================= مكتبة صوتية من archive.org =================
Future<Map<String, dynamic>> getJson(Uri u) async {
  final h = HttpClient()..connectionTimeout = const Duration(seconds: 20);
  try {
    final r = await (await h.getUrl(u)).close();
    return jsonDecode(await r.transform(utf8.decoder).join()) as Map<String, dynamic>;
  } finally {
    h.close();
  }
}

class ArchiveSearch extends StatefulWidget {
  final String q;
  const ArchiveSearch(this.q, {super.key});
  @override
  State<ArchiveSearch> createState() => _ArS();
}

class _ArS extends State<ArchiveSearch> {
  late final t = TextEditingController(text: widget.q);
  late Future<Map<String, dynamic>> f = find();
  Future<Map<String, dynamic>> find() => getJson(Uri.https('archive.org', '/advancedsearch.php', {'q': '(${t.text}) AND mediatype:audio', 'fl[]': 'identifier,title', 'sort[]': 'downloads desc', 'rows': '30', 'output': 'json'}));
  @override
  Widget build(BuildContext c) => pg(
      c,
      'بحث صوتي',
      Column(children: [
        Padding(padding: const EdgeInsets.all(12), child: TextField(controller: t, textInputAction: TextInputAction.search, onSubmitted: (_) => setState(() => f = find()))),
        Expanded(
            child: FutureBuilder<Map<String, dynamic>>(
                future: f,
                builder: (_, s) {
                  if (s.hasError) return const Center(child: Text('تأكد من الإنترنت'));
                  if (s.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
                  final l = s.data!['response']['docs'] as List;
                  return ListView(children: [
                    for (final d in l) ListTile(title: Text('${d['title']}'), onTap: () => Navigator.push(c, MaterialPageRoute(builder: (_) => ArchiveFiles('${d['identifier']}', '${d['title']}')))),
                  ]);
                })),
      ]));
}

class ArchiveFiles extends StatefulWidget {
  final String id, title, filter;
  const ArchiveFiles(this.id, this.title, {super.key, this.filter = ''});
  @override
  State<ArchiveFiles> createState() => _ArF();
}

class _ArF extends State<ArchiveFiles> {
  final pl = AudioPlayer();
  late final f = getJson(Uri.https('archive.org', '/metadata/${widget.id}'));
  List<String> names = [];
  int cur = -1;
  Duration pos = Duration.zero, dur = Duration.zero;
  bool playing = false;
  double sp = 1;

  Widget bar() => Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Slider(min: 0, max: dur.inSeconds.toDouble().clamp(1, 1e9), value: pos.inSeconds.toDouble().clamp(0, dur.inSeconds.toDouble().clamp(1, 1e9)), onChanged: (v) => pl.seek(Duration(seconds: v.round()))),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('${pos.inMinutes}:${(pos.inSeconds % 60).toString().padLeft(2, '0')}'),
          IconButton(icon: const Icon(Icons.skip_next_rounded), onPressed: cur + 1 < names.length ? () => play(cur + 1, force: true) : null),
          IconButton(icon: const Icon(Icons.replay_10_rounded), onPressed: () => pl.seek(pos - const Duration(seconds: 15))),
          IconButton(iconSize: 44, color: gold, icon: Icon(playing ? Icons.pause_circle_filled_rounded : Icons.play_circle_filled_rounded), onPressed: () => cur < 0 ? play(0) : (playing ? pl.pause() : pl.resume())),
          IconButton(icon: const Icon(Icons.forward_10_rounded), onPressed: () => pl.seek(pos + const Duration(seconds: 15))),
          IconButton(icon: const Icon(Icons.skip_previous_rounded), onPressed: cur > 0 ? () => play(cur - 1, force: true) : null),
          TextButton(onPressed: () { sp = sp >= 2 ? .75 : sp + .25; pl.setPlaybackRate(sp); setState(() {}); }, child: Text('${sp}x')),
          Text('${dur.inMinutes}:${(dur.inSeconds % 60).toString().padLeft(2, '0')}'),
        ]),
      ]));

  @override
  void initState() {
    super.initState();
    pl.onPositionChanged.listen((d) { if (mounted) setState(() => pos = d); });
    pl.onDurationChanged.listen((d) { if (mounted) setState(() => dur = d); });
    pl.onPlayerStateChanged.listen((s) { if (mounted) setState(() => playing = s == PlayerState.playing); });
    pl.onPlayerComplete.listen((_) {
      if (cur + 1 < names.length) play(cur + 1);
    });
  }

  @override
  void dispose() {
    pl.dispose();
    super.dispose();
  }

  Uri url(String n) => Uri(scheme: 'https', host: 'archive.org', pathSegments: ['download', widget.id, ...n.split('/')]);

  Future<void> play(int i, {bool force = false}) async {
    if (i == cur && !force) {
      await pl.stop();
      setState(() => cur = -1);
      return;
    }
    setState(() => cur = i);
    await pl.play(UrlSource(url(names[i]).toString()));
    await pl.setPlaybackRate(sp);
  }

  // تحميل الملف كصوت لتنبيه يختاره المستخدم
  Future<void> save(String n) async {
    const keys = {'soon': 'اقتربت', 'remind': 'هل صليت', 'missed': 'فاتتك'};
    final opts = <(String, String)>[
      for (var i = 0; i < 5; i++) for (final k in keys.entries) ('${k.key}_$i', '${k.value} ${prayerNames[i]}'),
      ('fast', 'الصيام'),
      for (var i = 0; i < 5; i++) ('zikr_$i', ['الصلاة على النبي', 'اذكر الله', 'لا إله إلا الله', 'سبحان الله', 'أستغفر الله'][i]),
    ];
    final k = await showDialog<String>(context: context, builder: (c) => SimpleDialog(title: const Text('استخدمه لـ'), children: [for (final o in opts) SimpleDialogOption(onPressed: () => Navigator.pop(c, o.$1), child: Text(o.$2))]));
    if (k == null || !mounted) return;
    var ok = true;
    final h = HttpClient();
    try {
      final d = await Directory('${(await getApplicationDocumentsDirectory()).path}/voice').create(recursive: true);
      final r = await (await h.getUrl(url(n))).close();
      if (r.statusCode != 200) throw Exception();
      await r.pipe(File('${d.path}/$k.part').openWrite());
      await File('${d.path}/$k.part').rename('${d.path}/$k');
    } catch (_) {
      ok = false;
    } finally {
      h.close();
    }
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'تم الحفظ' : 'تعذّر التحميل')));
  }

  @override
  Widget build(BuildContext c) => pg(
      c,
      widget.title,
      FutureBuilder<Map<String, dynamic>>(
          future: f,
          builder: (_, s) {
            if (s.hasError) return const Center(child: Text('تأكد من الإنترنت'));
            if (!s.hasData) return const Center(child: CircularProgressIndicator());
            names = [for (final x in (s.data!['files'] as List? ?? [])) if ('${x['name']}'.toLowerCase().endsWith('.mp3') && normAr('${x['name']}').contains(normAr(widget.filter))) '${x['name']}'];
            names.sort((a, b) => a.replaceAllMapped(RegExp(r'\d+'), (m) => m[0]!.padLeft(4, '0')).compareTo(b.replaceAllMapped(RegExp(r'\d+'), (m) => m[0]!.padLeft(4, '0'))));
            return Column(children: [Expanded(child: ListView.builder(
                itemCount: names.length,
                itemBuilder: (_, i) => ListTile(
                    leading: IconButton(icon: Icon(cur == i ? Icons.stop_circle : Icons.play_circle, color: gold), onPressed: () => play(i)),
                    title: Text(names[i].replaceAll('.mp3', '')),
                    trailing: IconButton(icon: const Icon(Icons.download), onPressed: () => save(names[i]))))), bar()]);
          }));
}
