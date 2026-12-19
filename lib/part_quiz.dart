part of 'main.dart';

// =====================================================================
// الاختبارات والتحديات (الميزة 3)
// - أسئلة القرآن عن الأعداد والترتيب تُولَّد برمجيًا من بيانات المصحف المضمّنة، فهي صحيحة بحكم المصدر.
// - الأسئلة الأخرى مختارة عمدًا من المسائل المتفق عليها، ومعها المصدر في كل سؤال.
// - لم أُدرج أسئلة خلافية. يُنصح بعرض بنك الأسئلة على أهل علم قبل النشر العام.
// =====================================================================

const qzCats = ['القرآن', 'الأنبياء', 'الصحابة', 'التاريخ الإسلامي', 'الحديث', 'عام'];
const qzLvls = ['سهل', 'متوسط', 'صعب'];

class QzQ {
  final String cat, q, right, why, src;
  final List<String> wrong;
  final int lvl;
  const QzQ(this.cat, this.lvl, this.q, this.right, this.wrong, this.why, this.src);
}

const qzCurated = <QzQ>[
  QzQ('عام', 0, 'كم عدد أركان الإسلام؟', '5', ['4', '6', '7'], 'جاء في الحديث: «بُني الإسلام على خمس»: الشهادتان، والصلاة، والزكاة، وصوم رمضان، وحج البيت.', 'متفق عليه (البخاري 8، مسلم 16)'),
  QzQ('عام', 0, 'كم عدد ركعات صلاة الفجر المفروضة؟', 'ركعتان', ['ثلاث ركعات', 'أربع ركعات', 'ركعة واحدة'], 'صلاة الفجر ركعتان فرضًا باتفاق العلماء.', 'مُجمَع عليه'),
  QzQ('عام', 0, 'كم عدد ركعات صلاة المغرب المفروضة؟', 'ثلاث ركعات', ['ركعتان', 'أربع ركعات', 'خمس ركعات'], 'المغرب ثلاث ركعات فرضًا باتفاق العلماء.', 'مُجمَع عليه'),
  QzQ('عام', 0, 'إلى أي جهة يتجه المسلمون في صلاتهم؟', 'الكعبة المشرّفة', ['المسجد الأقصى', 'المسجد النبوي', 'جبل عرفة'], 'قال تعالى: «فَوَلِّ وَجْهَكَ شَطْرَ الْمَسْجِدِ الْحَرَامِ».', 'سورة البقرة: 144'),
  QzQ('عام', 1, 'كم عدد أيام التشريق؟', 'ثلاثة أيام', ['يومان', 'أربعة أيام', 'خمسة أيام'], 'أيام التشريق هي الحادي عشر والثاني عشر والثالث عشر من ذي الحجة، وهي أيام أكل وشرب وذكر لله، ولا يُصام فيها.', 'صحيح مسلم، كتاب الصيام'),
  QzQ('القرآن', 1, 'كم عدد سور القرآن الكريم؟', '114', ['110', '113', '116'], 'عدد سور المصحف 114 سورة، أولها الفاتحة وآخرها الناس.', 'المصحف الشريف'),
  QzQ('القرآن', 0, 'أي سورة وصفها النبي ﷺ بأنها تعدل ثلث القرآن؟', 'سورة الإخلاص', ['سورة الفاتحة', 'سورة الكوثر', 'سورة الناس'], 'قال النبي ﷺ عن «قل هو الله أحد»: «والذي نفسي بيده إنها لتعدل ثلث القرآن».', 'صحيح البخاري 5013'),
  QzQ('القرآن', 1, 'ما أول ما نزل من القرآن الكريم على النبي ﷺ؟', 'أوائل سورة العلق', ['أوائل سورة المدثر', 'سورة الفاتحة', 'سورة الفتح'], 'جاء في حديث عائشة رضي الله عنها في بدء الوحي أن جبريل قال له: «اقرأ». وهذا قول جمهور العلماء، وروي عن جابر رضي الله عنه أن أول ما نزل «يا أيها المدثر»، والجمهور يحمل ذلك على أول ما نزل بعد فترة الوحي.', 'صحيح البخاري 3 / سورة العلق: 1-5'),
  QzQ('القرآن', 0, 'في أي شهر أُنزل القرآن الكريم؟', 'رمضان', ['رجب', 'شعبان', 'محرم'], 'قال تعالى: «شَهْرُ رَمَضَانَ الَّذِي أُنزِلَ فِيهِ الْقُرْآنُ».', 'سورة البقرة: 185'),
  QzQ('الأنبياء', 0, 'من النبي الذي التقمه الحوت؟', 'يونس عليه السلام', ['نوح عليه السلام', 'أيوب عليه السلام', 'موسى عليه السلام'], 'ذُكرت قصته في سورتي الأنبياء والصافات.', 'الأنبياء: 87-88، الصافات: 139-144'),
  QzQ('الأنبياء', 1, 'من النبي الملقّب بخليل الله؟', 'إبراهيم عليه السلام', ['موسى عليه السلام', 'عيسى عليه السلام', 'نوح عليه السلام'], 'قال تعالى: «وَاتَّخَذَ اللَّهُ إِبْرَاهِيمَ خَلِيلًا».', 'سورة النساء: 125'),
  QzQ('الأنبياء', 1, 'من النبي الذي كلّمه الله تكليمًا؟', 'موسى عليه السلام', ['إبراهيم عليه السلام', 'يوسف عليه السلام', 'هود عليه السلام'], 'قال تعالى: «وَكَلَّمَ اللَّهُ مُوسَىٰ تَكْلِيمًا».', 'سورة النساء: 164'),
  QzQ('الأنبياء', 1, 'من النبي الذي أَلان الله له الحديد؟', 'داود عليه السلام', ['سليمان عليه السلام', 'صالح عليه السلام', 'إدريس عليه السلام'], 'قال تعالى: «وَأَلَنَّا لَهُ الْحَدِيدَ».', 'سورة سبأ: 10'),
  QzQ('الأنبياء', 1, 'من النبي الذي اشتهر بالصبر على المرض؟', 'أيوب عليه السلام', ['يعقوب عليه السلام', 'لوط عليه السلام', 'شعيب عليه السلام'], 'قال تعالى: «إِنَّا وَجَدْنَاهُ صَابِرًا ۚ نِّعْمَ الْعَبْدُ».', 'سورة ص: 44'),
  QzQ('الأنبياء', 0, 'ما اسم والدة عيسى عليه السلام؟', 'مريم', ['آسية', 'هاجر', 'سارة'], 'سُمّيت سورة في القرآن باسمها، وهي مريم بنت عمران.', 'سورة مريم'),
  QzQ('الصحابة', 0, 'من أول الخلفاء الراشدين؟', 'أبو بكر الصديق', ['عمر بن الخطاب', 'عثمان بن عفان', 'علي بن أبي طالب'], 'تولى أبو بكر رضي الله عنه الخلافة بعد وفاة النبي ﷺ، ثم عمر ثم عثمان ثم علي رضي الله عنهم.', 'مُجمَع عليه في كتب السيرة والتاريخ'),
  QzQ('الصحابة', 0, 'من الصحابي الملقّب بالفاروق؟', 'عمر بن الخطاب', ['أبو بكر الصديق', 'خالد بن الوليد', 'الزبير بن العوام'], 'لُقّب عمر رضي الله عنه بالفاروق لتفريقه بين الحق والباطل.', 'مشهور في كتب السيرة والتراجم'),
  QzQ('الصحابة', 2, 'من الصحابي الوحيد الذي ذُكر اسمه صراحة في القرآن؟', 'زيد بن حارثة', ['أبو بكر الصديق', 'بلال بن رباح', 'سلمان الفارسي'], 'ورد اسمه في قوله تعالى: «فَلَمَّا قَضَىٰ زَيْدٌ مِّنْهَا وَطَرًا».', 'سورة الأحزاب: 37'),
  QzQ('الصحابة', 1, 'من أول مؤذن في الإسلام؟', 'بلال بن رباح', ['أبو محذورة', 'عبد الله بن زيد', 'عمار بن ياسر'], 'بعد رؤيا عبد الله بن زيد قال النبي ﷺ: «ألقِها على بلال فإنه أندى صوتًا منك».', 'سنن أبي داود (حديث رؤيا الأذان)'),
  QzQ('الصحابة', 2, 'من الصحابي الذي قال عنه النبي ﷺ: «أمين هذه الأمة»؟', 'أبو عبيدة بن الجراح', ['سعد بن أبي وقاص', 'طلحة بن عبيد الله', 'عبد الرحمن بن عوف'], 'قال ﷺ: «لكل أمة أمين وأمين هذه الأمة أبو عبيدة بن الجراح».', 'صحيح البخاري، كتاب المناقب'),
  QzQ('التاريخ الإسلامي', 0, 'في أي مدينة وُلد النبي ﷺ؟', 'مكة المكرمة', ['المدينة المنورة', 'الطائف', 'القدس'], 'وُلد النبي ﷺ في مكة المكرمة عام الفيل.', 'كتب السيرة النبوية'),
  QzQ('التاريخ الإسلامي', 0, 'إلى أي مدينة هاجر النبي ﷺ من مكة؟', 'المدينة المنورة', ['الطائف', 'الحبشة', 'دمشق'], 'هاجر النبي ﷺ إلى المدينة المنورة (يثرب سابقًا) وبدأ منها التاريخ الهجري.', 'كتب السيرة النبوية'),
  QzQ('التاريخ الإسلامي', 1, 'في أي شهر وقعت غزوة بدر الكبرى؟', 'رمضان', ['شوال', 'ذو القعدة', 'ربيع الأول'], 'وقعت في السنة الثانية للهجرة في السابع عشر من رمضان، وذُكرت في قوله تعالى: «وَلَقَدْ نَصَرَكُمُ اللَّهُ بِبَدْرٍ».', 'آل عمران: 123 / كتب السيرة'),
  QzQ('التاريخ الإسلامي', 1, 'بأي اسم تُعرف غزوة الأحزاب أيضًا؟', 'غزوة الخندق', ['غزوة تبوك', 'غزوة حنين', 'غزوة مؤتة'], 'سُمّيت الخندق لأن المسلمين حفروا خندقًا حول المدينة بإشارة من سلمان الفارسي رضي الله عنه.', 'كتب السيرة / سورة الأحزاب'),
  QzQ('التاريخ الإسلامي', 2, 'في عهد أي خليفة بدأ العمل بالتقويم الهجري؟', 'عمر بن الخطاب', ['أبو بكر الصديق', 'عثمان بن عفان', 'علي بن أبي طالب'], 'اعتُمد التقويم الهجري في خلافة عمر رضي الله عنه واتُّخذت الهجرة مبدأً له.', 'كتب التاريخ (الطبري وغيره)'),
  QzQ('الحديث', 0, 'من راوي حديث «إنما الأعمال بالنيات»؟', 'عمر بن الخطاب', ['أبو هريرة', 'أنس بن مالك', 'عبد الله بن عمر'], 'هو الحديث الأول في الأربعين النووية.', 'متفق عليه (البخاري 1، مسلم 1907)'),
  QzQ('الحديث', 1, 'من راوي حديث «الدين النصيحة»؟', 'تميم الداري', ['أبو ذر الغفاري', 'معاذ بن جبل', 'جابر بن عبد الله'], 'هو الحديث السابع في الأربعين النووية.', 'صحيح مسلم 55'),
  QzQ('الحديث', 1, 'من راوي حديث «بُني الإسلام على خمس»؟', 'عبد الله بن عمر', ['أبو هريرة', 'عائشة', 'أنس بن مالك'], 'رواه عبد الله بن عمر رضي الله عنهما، وهو الحديث الثالث في الأربعين النووية.', 'متفق عليه (البخاري 8، مسلم 16)'),
];

List<QzQ> _qzGen() {
  final r = m.Random(7), out = <QzQ>[];
  String nm(int s) => 'سورة ${quran.getSurahNameArabic(s)}';
  QzQ num_(int lvl, String q, int v, String why, {int max = 100000}) {
    final c = <int>{};
    for (final d in [-3, -2, -1, 1, 2, 3, 5, -5, 10, -10]) {
      final x = v + d;
      if (x > 0 && x <= max && x != v) c.add(x);
    }
    final l = c.toList()..shuffle(r);
    return QzQ('القرآن', lvl, q, '$v', [for (final x in l.take(3)) '$x'], why, 'بيانات المصحف المضمّنة في التطبيق');
  }

  final picks = <int>{};
  while (picks.length < 14) {
    picks.add(1 + r.nextInt(114));
  }
  var k = 0;
  for (final s in picks) {
    final n = quran.getVerseCount(s);
    if (k % 3 == 0) {
      out.add(num_(1, 'كم عدد آيات ${nm(s)}؟', n, 'عدد آيات ${nm(s)} هو $n بحسب عدّ المصحف المتداول.'));
    } else if (k % 3 == 1) {
      out.add(num_(1, 'ما ترتيب ${nm(s)} في المصحف؟', s, '${nm(s)} هي السورة رقم $s في ترتيب المصحف.', max: 114));
    } else {
      final others = <int>{};
      while (others.length < 3) {
        final o = 1 + r.nextInt(114);
        if (o != s) others.add(o);
      }
      out.add(QzQ('القرآن', 1, 'ما اسم السورة رقم $s في المصحف؟', nm(s), [for (final o in others) nm(o)], 'السورة رقم $s هي ${nm(s)}.', 'بيانات المصحف المضمّنة في التطبيق'));
    }
    k++;
  }
  for (final s in [1, 2, 9, 18, 36, 55, 67, 78, 93, 103, 112]) {
    if (s >= 114) continue;
    final o = <int>{};
    while (o.length < 3) {
      final x = 1 + r.nextInt(114);
      if (x != s + 1) o.add(x);
    }
    out.add(QzQ('القرآن', 0, 'ما السورة التي تأتي بعد ${nm(s)} مباشرة؟', nm(s + 1), [for (final x in o) nm(x)], 'تأتي ${nm(s + 1)} بعد ${nm(s)} في ترتيب المصحف.', 'بيانات المصحف المضمّنة في التطبيق'));
  }
  final by = List<int>.generate(114, (i) => i + 1)..sort((a, b) => quran.getVerseCount(b).compareTo(quran.getVerseCount(a)));
  out.add(QzQ('القرآن', 0, 'ما أطول سورة في القرآن الكريم؟', nm(by[0]), [nm(by[1]), nm(by[2]), nm(by[3])],
      '${nm(by[0])} أطول السور بعدد ${quran.getVerseCount(by[0])} آية.', 'بيانات المصحف المضمّنة في التطبيق'));
  return out;
}

final List<QzQ> qzAll = [...qzCurated, ..._qzGen()];

// ---------- بيانات المستخدم ----------
class QzHist {
  final int ms, score, total;
  final String cat;
  const QzHist(this.ms, this.cat, this.score, this.total);
}

List<QzHist> qzHistory() {
  final out = <QzHist>[];
  for (final e in S.i.p.getStringList('qz_hist') ?? const <String>[]) {
    final p = e.split('|');
    if (p.length < 4) continue;
    final ms = int.tryParse(p[0]), sc = int.tryParse(p[2]), t = int.tryParse(p[3]);
    if (ms == null || sc == null || t == null) continue;
    out.add(QzHist(ms, p[1], sc, t));
  }
  return out;
}

int qzDailyScore(DateTime d) => S.i.n('qz_daily_${dayKey(d)}', -1);
bool qzDailyDone(DateTime d) => qzDailyScore(d) >= 0;

List<QzQ> qzDailySet() {
  final l = [...qzAll]..shuffle(m.Random(dayNo()));
  return l.take(5).toList();
}

List<(String, String, bool)> qzBadges() {
  final h = qzHistory(), correct = S.i.n('qz_correct', 0);
  return [
    ('أول اختبار', 'أكملت أول اختبار', h.isNotEmpty),
    ('خمسة اختبارات', 'أكملت 5 اختبارات', h.length >= 5),
    ('علامة كاملة', 'أجبت عن كل أسئلة اختبار (5 أسئلة فأكثر) إجابات صحيحة', h.any((e) => e.total >= 5 && e.score == e.total)),
    ('50 إجابة صحيحة', 'مجموع إجاباتك الصحيحة 50', correct >= 50),
    ('200 إجابة صحيحة', 'مجموع إجاباتك الصحيحة 200', correct >= 200),
    ('ثلاثة أيام متتالية', 'أنجزت تحدي اليوم 3 أيام متتالية', streakOf(qzDailyDone) >= 3),
  ];
}

// ---------- الصفحة الرئيسية للاختبارات ----------
class QuizHome extends StatefulWidget {
  const QuizHome({super.key});
  @override
  State<QuizHome> createState() => _QzHS();
}

class _QzHS extends State<QuizHome> {
  final cats = <String>{};
  int lvl = -1, count = 10;

  Future<void> run(List<QzQ> qs, String title, {String? dailyKey}) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => QuizRun(qs, title, dailyKey: dailyKey)));
    if (mounted) setState(() {});
  }

  void start() {
    final pool = qzAll.where((q) => (cats.isEmpty || cats.contains(q.cat)) && (lvl < 0 || q.lvl == lvl)).toList()..shuffle();
    if (pool.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لا توجد أسئلة بهذا الاختيار، غيّر التصنيف أو المستوى')));
      return;
    }
    run(pool.take(count).toList(), cats.length == 1 ? cats.first : 'اختبار متنوع');
  }

  @override
  Widget build(BuildContext c) {
    final h = qzHistory().reversed.toList(), now = DateTime.now(), ds = qzDailyScore(now);
    return pg(
        c,
        'اختبر معلوماتك',
        ListView(padding: const EdgeInsets.all(14), children: [
          Fx(
              0,
              G(
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                _stat('${S.i.n('qz_correct', 0)}', 'إجابات صحيحة'),
                _stat('${h.length}', 'اختبارات'),
                _stat('${streakOf(qzDailyDone)}', 'أيام التحدي'),
              ]))),
          const SizedBox(height: 12),
          G(
              color: gold.withOpacity(.16),
              onTap: () => run(qzDailySet(), 'تحدي اليوم', dailyKey: 'qz_daily_${dayKey(now)}'),
              child: Row(children: [
                const Icon(Icons.emoji_events_rounded, color: gold, size: 36),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('تحدي اليوم', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(ds >= 0 ? 'نتيجتك اليوم: $ds من 5 (يمكنك الإعادة للتدرّب)' : '5 أسئلة جديدة كل يوم', style: const TextStyle(fontSize: 13, color: Colors.grey)),
                ])),
                const Icon(Icons.chevron_left_rounded),
              ])),
          secTitle('اختبار مخصّص'),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final k in qzCats) FilterChip(label: Text(k), selected: cats.contains(k), onSelected: (v) => setState(() => v ? cats.add(k) : cats.remove(k))),
          ]),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            ChoiceChip(label: const Text('كل المستويات'), selected: lvl < 0, onSelected: (_) => setState(() => lvl = -1)),
            for (var i = 0; i < 3; i++) ChoiceChip(label: Text(qzLvls[i]), selected: lvl == i, onSelected: (_) => setState(() => lvl = i)),
          ]),
          const SizedBox(height: 8),
          Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            const Text('عدد الأسئلة:'),
            for (final n in [5, 10, 20]) ChoiceChip(label: Text('$n'), selected: count == n, onSelected: (_) => setState(() => count = n)),
          ]),
          const SizedBox(height: 12),
          FilledButton.icon(onPressed: start, icon: const Icon(Icons.play_arrow_rounded), label: const Text('ابدأ الاختبار')),
          secTitle('الأوسمة'),
          for (final b in qzBadges())
            ListTile(
                dense: true,
                leading: Icon(b.$3 ? Icons.military_tech_rounded : Icons.lock_outline_rounded, color: b.$3 ? gold : Colors.grey),
                title: Text(b.$1),
                subtitle: Text(b.$2)),
          secTitle('سجلّ الاختبارات'),
          if (h.isEmpty) const Padding(padding: EdgeInsets.all(12), child: Text('لم تجرِ أي اختبار بعد', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey))),
          for (final e in h.take(15))
            ListTile(
                dense: true,
                leading: CircleAvatar(backgroundColor: gold.withOpacity(.2), child: Text('${e.score}/${e.total}', style: const TextStyle(fontSize: 11))),
                title: Text(e.cat),
                subtitle: Text(dayKey(DateTime.fromMillisecondsSinceEpoch(e.ms)))),
          const SizedBox(height: 12),
          const Text('الأسئلة الدينية هنا محصورة في المسائل المتفق عليها مع ذكر المصدر. ينبغي عرض بنك الأسئلة على أهل العلم قبل النشر العام.',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)),
        ]));
  }

  Widget _stat(String v, String l) => Column(children: [
        Text(v, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: gold)),
        Text(l, style: const TextStyle(fontSize: 12)),
      ]);
}

// ---------- تشغيل الاختبار ----------
class QuizRun extends StatefulWidget {
  final List<QzQ> qs;
  final String title;
  final String? dailyKey;
  const QuizRun(this.qs, this.title, {super.key, this.dailyKey});
  @override
  State<QuizRun> createState() => _QzRS();
}

class _QzRS extends State<QuizRun> {
  late final List<List<String>> opts = [
    for (final q in widget.qs) ([q.right, ...q.wrong].toSet().toList()..shuffle()),
  ];
  int i = 0, picked = -1, score = 0;
  bool finished = false;

  void pick(int k) {
    if (picked >= 0) return;
    final ok = opts[i][k] == widget.qs[i].right;
    if (S.i.b('vib', true)) ok ? HapticFeedback.lightImpact() : HapticFeedback.heavyImpact();
    if (ok) {
      score++;
      S.i.p.setInt('qz_correct', S.i.n('qz_correct', 0) + 1);
    }
    setState(() => picked = k);
  }

  Future<void> next() async {
    if (i + 1 < widget.qs.length) {
      setState(() {
        i++;
        picked = -1;
      });
      return;
    }
    final p = S.i.p, h = p.getStringList('qz_hist') ?? <String>[];
    h.add('${DateTime.now().millisecondsSinceEpoch}|${widget.title}|$score|${widget.qs.length}');
    await p.setStringList('qz_hist', h.length > 60 ? h.sublist(h.length - 60) : h);
    final dk = widget.dailyKey;
    if (dk != null && p.getInt(dk) == null) await p.setInt(dk, score);
    if (mounted) setState(() => finished = true);
  }

  @override
  Widget build(BuildContext c) {
    if (finished) {
      final t = widget.qs.length;
      return pg(
          c,
          widget.title,
          Center(
              child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Ring(score / t, size: 130, label: 'نتيجة الاختبار'),
                    const SizedBox(height: 16),
                    Text('أجبت إجابة صحيحة عن $score من $t', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    FilledButton(onPressed: () => Navigator.pop(c), child: const Text('رجوع')),
                  ]))));
    }
    final q = widget.qs[i];
    return pg(
        c,
        widget.title,
        ListView(padding: const EdgeInsets.all(16), children: [
          LinearProgressIndicator(value: (i + 1) / widget.qs.length, color: gold, minHeight: 6, borderRadius: BorderRadius.circular(6)),
          const SizedBox(height: 6),
          Text('سؤال ${i + 1} من ${widget.qs.length}  •  ${q.cat}  •  ${qzLvls[q.lvl]}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 14),
          G(child: Text(q.q, textAlign: TextAlign.center, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, height: 1.7))),
          const SizedBox(height: 12),
          for (var k = 0; k < opts[i].length; k++)
            Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: G(
                    color: picked < 0
                        ? null
                        : (opts[i][k] == q.right ? green.withOpacity(.35) : (k == picked ? Colors.red.withOpacity(.3) : null)),
                    onTap: () => pick(k),
                    child: Row(children: [
                      Expanded(child: Text(opts[i][k], style: const TextStyle(fontSize: 18))),
                      if (picked >= 0 && opts[i][k] == q.right) const Icon(Icons.check_circle_rounded, color: green),
                      if (picked >= 0 && k == picked && opts[i][k] != q.right) const Icon(Icons.cancel_rounded, color: Colors.red),
                    ]))),
          if (picked >= 0) ...[
            G(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(opts[i][picked] == q.right ? 'إجابة صحيحة' : 'الإجابة الصحيحة: ${q.right}', style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 6),
              Text(q.why, style: const TextStyle(height: 1.8, fontSize: 15)),
              const SizedBox(height: 6),
              Text('المصدر: ${q.src}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ])),
            const SizedBox(height: 10),
            FilledButton(onPressed: next, child: Text(i + 1 < widget.qs.length ? 'السؤال التالي' : 'إنهاء')),
          ],
        ]));
  }
}
