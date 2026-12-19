part of 'main.dart';

// =====================================================================
// Muslim V16: نظام التصميم + الواجهة الرئيسية + لوحة العبادة
// كل الأرقام هنا مقروءة من بيانات المستخدم الفعلية المحفوظة (SharedPreferences)
// =====================================================================

// ---------- ألوان النظام ----------
const emerald = Color(0xFF0B6B52); // الأساسي
const forest = Color(0xFF063D31); // الثانوي
const ivory = Color(0xFFFAF6EA); // خلفية فاتحة
const inkNavy = Color(0xFF0B1418); // خلفية داكنة

ThemeData buildTheme(Brightness b) {
  final d = b == Brightness.dark;
  final cs = ColorScheme.fromSeed(seedColor: emerald, brightness: b).copyWith(
    primary: d ? const Color(0xFF3DBE98) : emerald,
    secondary: gold,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: cs,
    scaffoldBackgroundColor: d ? inkNavy : ivory,
    pageTransitionsTheme: pt,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: d ? Colors.white : forest),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      backgroundColor: d ? const Color(0xFF0E1D1B) : Colors.white,
      indicatorColor: gold.withOpacity(.28),
      labelTextStyle: WidgetStateProperty.all(const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

// ---------- أدوات إحصاء (من البيانات الحقيقية فقط) ----------
int popc(int x) {
  var c = 0;
  while (x > 0) {
    c += x & 1;
    x >>= 1;
  }
  return c;
}

int prayerCount(DateTime d) => popc(prayMask(d) & 31);

bool wirdDone(DateTime d) => S.i.b('wird_${dayKey(d)}', false);

// أول يوم بدأ فيه التتبع: الأيام قبله "غير مسجّلة" وليست "فائتة"
DateTime trackStartDay() => dOnly(DateTime.fromMillisecondsSinceEpoch(trackStartMs()));

// نسبة إنجاز أذكار قسم معيّن اليوم (التطبيق يحفظ تقدّم اليوم فقط)
double adhkarFrac(String title) {
  final items = sections[title];
  if (items == null || items.isEmpty) return 0;
  final v = S.i.p.getString('p_$title')?.split('|');
  if (v == null || v.length < 2 || v[0] != dayKey(DateTime.now())) return 0;
  final l = v[1].split(',').map((e) => int.tryParse(e) ?? -1).toList();
  if (l.length != items.length) return 0;
  return l.where((e) => e == 0).length / items.length;
}

double dailyScore() {
  final now = DateTime.now();
  return (prayerCount(now) / 5 + (wirdDone(now) ? 1 : 0) + adhkarFrac('أذكار الصباح') + adhkarFrac('أذكار المساء')) / 4;
}

int streakOf(bool Function(DateTime) ok) {
  final now = dOnly(DateTime.now());
  var s = 0;
  for (var i = ok(now) ? 0 : 1; i < 400; i++) {
    if (ok(DateTime(now.year, now.month, now.day - i))) {
      s++;
    } else {
      break;
    }
  }
  return s;
}

double sadaqaSum(bool Function(DateTime) f) {
  var t = 0.0;
  for (final e in S.i.p.getStringList('sad_log') ?? const <String>[]) {
    final p = e.split('|');
    if (p.length < 2) continue;
    final d = DateTime.fromMillisecondsSinceEpoch(int.tryParse(p[0]) ?? 0);
    if (f(d)) t += double.tryParse(p[1]) ?? 0;
  }
  return t;
}

// ---------- مكوّنات مشتركة ----------
class Ring extends StatelessWidget {
  final double v;
  final double size;
  final String label;
  const Ring(this.v, {super.key, this.size = 96, this.label = ''});
  @override
  Widget build(BuildContext c) => Semantics(
        label: '$label ${(v * 100).round()}%',
        child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: v.clamp(0.0, 1.0).toDouble()),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (_, x, __) => SizedBox(
                width: size,
                height: size,
                child: Stack(fit: StackFit.expand, children: [
                  CircularProgressIndicator(value: x, strokeWidth: 9, color: gold, backgroundColor: gold.withOpacity(.15)),
                  Center(child: Text('${(x * 100).round()}%', style: TextStyle(fontSize: size * .24, fontWeight: FontWeight.bold))),
                ]))),
      );
}

Widget secTitle(String s) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
    child: Text(s, style: const TextStyle(color: gold, fontSize: 17, fontWeight: FontWeight.bold)));

Widget barRow(String label, double v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [
      SizedBox(width: 78, child: FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: Text(label, style: const TextStyle(fontSize: 13)))),
      Expanded(child: LinearProgressIndicator(value: v.clamp(0.0, 1.0).toDouble(), minHeight: 7, color: gold, backgroundColor: gold.withOpacity(.15), borderRadius: BorderRadius.circular(8))),
      const SizedBox(width: 8),
      SizedBox(width: 38, child: Text('${(v * 100).round()}%', style: const TextStyle(fontSize: 12))),
    ]));

class TodayCard extends StatelessWidget {
  final VoidCallback? onTap;
  const TodayCard({super.key, this.onTap});
  @override
  Widget build(BuildContext c) {
    final now = DateTime.now();
    return G(
        onTap: onTap,
        child: Column(children: [
          Row(children: [
            Ring(dailyScore(), label: 'نسبة إنجاز عبادات اليوم'),
            const SizedBox(width: 16),
            Expanded(
                child: Column(children: [
              barRow('الصلوات', prayerCount(now) / 5),
              barRow('ورد القرآن', wirdDone(now) ? 1 : 0),
              barRow('أذكار الصباح', adhkarFrac('أذكار الصباح')),
              barRow('أذكار المساء', adhkarFrac('أذكار المساء')),
            ])),
          ]),
          if (onTap != null) const Padding(padding: EdgeInsets.only(top: 8), child: Text('اضغط لعرض لوحة العبادة كاملة', style: TextStyle(fontSize: 12, color: Colors.grey))),
        ]));
  }
}

// ---------- الإطار الرئيسي: شريط تنقل سفلي ----------
class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeS();
}

class _HomeS extends State<Home> {
  int cur = 0, ver = 0;
  final built = <int>{0};

  Widget tab(int i) {
    switch (i) {
      case 0:
        return KeyedSubtree(key: ValueKey(ver), child: const Dashboard());
      case 1:
        return const SurahList();
      case 2:
        return const PrayersPage();
      case 3:
        return const Cats();
      default:
        return const AllFeatures();
    }
  }

  @override
  Widget build(BuildContext c) => Scaffold(
        body: IndexedStack(index: cur, children: [
          for (var i = 0; i < 5; i++) TickerMode(enabled: i == cur, child: built.contains(i) ? tab(i) : const SizedBox.shrink()),
        ]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: cur,
          onDestinationSelected: (i) {
            if (S.i.b('vib', true)) HapticFeedback.selectionClick();
            setState(() {
              if (i == 0 && cur != 0) ver++; // الرئيسية تتحدّث بعد أي تغيير في التابات الأخرى
              cur = i;
              built.add(i);
            });
          },
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'الرئيسية'),
            NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book_rounded), label: 'المصحف'),
            NavigationDestination(icon: Icon(Icons.access_time), selectedIcon: Icon(Icons.access_time_filled_rounded), label: 'الصلاة'),
            NavigationDestination(icon: Icon(Icons.wb_sunny_outlined), selectedIcon: Icon(Icons.wb_sunny_rounded), label: 'الأذكار'),
            NavigationDestination(icon: Icon(Icons.grid_view_outlined), selectedIcon: Icon(Icons.grid_view_rounded), label: 'المزيد'),
          ],
        ),
      );
}

// ---------- لوحة اليوم (الرئيسية) ----------
class Dashboard extends StatefulWidget {
  const Dashboard({super.key});
  @override
  State<Dashboard> createState() => _DashS();
}

class _DashS extends State<Dashboard> {
  Future<void> go(Widget p) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => p));
    if (mounted) setState(() {});
  }

  Widget hero() {
    final n = DateTime.now();
    final g = n.hour < 12 ? 'صباح الخير' : (n.hour < 18 ? 'طاب يومك' : 'مساء الخير');
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(28), boxShadow: [BoxShadow(color: emerald.withOpacity(.35), blurRadius: 22, offset: const Offset(0, 8))]),
      child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 18, 8, 20),
              decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [emerald, forest])),
              child: Row(children: [
                Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('السلام عليكم ورحمة الله', style: TextStyle(color: Colors.white70, fontSize: 13)),
                  const SizedBox(height: 2),
                  Text(g, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => go(const CalendarPage()),
                      child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('${dayNames[n.weekday - 1]} ${n.day} ${monthNames[n.month - 1]} ${n.year}', style: const TextStyle(color: Colors.white, fontSize: 14)),
                            const SizedBox(height: 2),
                            Text(hijriNow(), style: const TextStyle(color: gold, fontSize: 14, fontWeight: FontWeight.w600)),
                          ]))),
                ])),
                IconButton(tooltip: 'بحث', icon: const Icon(Icons.search_rounded, color: Colors.white), onPressed: () => go(const SearchPage())),
                IconButton(
                    tooltip: 'الإعدادات',
                    icon: const Icon(Icons.settings_rounded, color: Colors.white),
                    onPressed: () => go(const Settings())),
              ]),
            ),
            const Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: Pat()))),
          ])),
    );
  }

  Widget quranCard() {
    final last = S.i.n('lastPage', 0);
    return G(
        onTap: () => go(MushafPage(last > 0 ? last : 1)),
        child: Row(children: [
          Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: gold.withOpacity(.2), shape: BoxShape.circle),
              child: const Icon(Icons.menu_book_rounded, color: gold, size: 28)),
          const SizedBox(width: 14),
          Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(last > 0 ? 'أكمل من حيث توقفت' : 'ابدأ القراءة', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(last > 0 ? 'آخر موضع: صفحة $last من 604' : 'لم تبدأ القراءة بعد', style: const TextStyle(fontSize: 13, color: Colors.grey)),
            if (last > 0) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(value: last / 604, minHeight: 6, color: gold, backgroundColor: gold.withOpacity(.15), borderRadius: BorderRadius.circular(8)),
            ],
          ])),
          const Icon(Icons.chevron_left_rounded),
        ]));
  }

  // اقتراحات مبنية على حالتك الفعلية اليوم (قواعد بسيطة وشفافة، ليست ذكاءً اصطناعيًا)
  List<(String, String, IconData, Widget)> suggestions() {
    final n = DateTime.now();
    final out = <(String, String, IconData, Widget)>[];
    final missed = missedList(days: 7).length;
    if (missed > 0) out.add(('صلوات فائتة', 'عندك $missed صلاة تنتظر القضاء هذا الأسبوع', Icons.history_rounded, const MissedPage()));
    if (n.hour < 12 && adhkarFrac('أذكار الصباح') < 1) out.add(('أذكار الصباح', 'لم تكملها اليوم بعد', Icons.wb_sunny_rounded, const Adhkar('أذكار الصباح')));
    if (n.hour >= 15 && adhkarFrac('أذكار المساء') < 1) out.add(('أذكار المساء', 'لم تكملها اليوم بعد', Icons.nights_stay_rounded, const Adhkar('أذكار المساء')));
    if (mpSurah() != 0 && mpAssign() != null && mpTodayCount() < mpPer()) out.add(('مخطط الحفظ', 'هدف اليوم: ${mpPer()} آية (حفظت ${mpTodayCount()})', Icons.psychology_rounded, const MemorizePage()));
    if (!wirdDone(n)) out.add(('ورد اليوم', 'لم تسجّل ورد اليوم بعد', Icons.event_available_rounded, const WirdPage()));
    return out.take(3).toList();
  }

  @override
  Widget build(BuildContext context) {
    final quick = <(String, IconData, Color, Widget)>[
      ('أذكار الصباح', Icons.wb_sunny_rounded, const Color(0xFFF2A93B), const Adhkar('أذكار الصباح')),
      ('أذكار المساء', Icons.nights_stay_rounded, const Color(0xFF8E87F0), const Adhkar('أذكار المساء')),
      ('المسبحة', Icons.touch_app_rounded, const Color(0xFFB07CE8), const Tasbih()),
      ('القبلة', Icons.explore_rounded, const Color(0xFF2FC09F), const QiblaPage()),
      ('الصيام', Icons.no_food_rounded, const Color(0xFF9C7BDB), const FastingPage()),
      ('الصدقة', Icons.volunteer_activism_rounded, const Color(0xFFF06292), const SadaqaPage()),
      ('التسميع', Icons.mic_rounded, const Color(0xFF26A69A), const TasmeePage()),
      ('لوحة العبادة', Icons.insights_rounded, gold, const LifeDashboard()),
    ];
    final sg = suggestions();
    return pg(
      context,
      'مسلم',
      ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 24), children: [
        Fx(0, hero()),
        const SizedBox(height: 14),
        const PrayBanner(),
        const MissedBanner(),
        const NextPrayer(),
        secTitle('إنجازك اليوم'),
        Fx(2, TodayCard(onTap: () => go(const LifeDashboard()))),
        const SizedBox(height: 12),
        Fx(3, quranCard()),
        if (sg.isNotEmpty) secTitle('مقترح لك الآن'),
        for (final s in sg)
          Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: G(
                  onTap: () => go(s.$4),
                  pad: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(children: [
                    Icon(s.$3, color: gold),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(s.$1, style: const TextStyle(fontWeight: FontWeight.bold)), Text(s.$2, style: const TextStyle(fontSize: 12, color: Colors.grey))])),
                    const Icon(Icons.chevron_left_rounded),
                  ]))),
        secTitle('وصول سريع'),
        LayoutBuilder(builder: (ctx, bc) {
          const gap = 10.0;
          final cols = bc.maxWidth >= 600 ? 6 : 4;
          final w = (bc.maxWidth - gap * (cols - 1)) / cols;
          return Wrap(spacing: gap, runSpacing: gap, children: [
            for (final t in quick)
              SizedBox(
                  width: w,
                  child: G(
                      pad: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                      onTap: () => go(t.$4),
                      child: Column(children: [
                        CircleAvatar(radius: 22, backgroundColor: t.$3.withOpacity(.18), child: Icon(t.$2, color: t.$3, size: 24)),
                        const SizedBox(height: 8),
                        Text(t.$1, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      ]))),
          ]);
        }),
        secTitle('تذكير اليوم'),
        const DailyAyah(),
        const SizedBox(height: 12),
        const DailyHadith(),
      ]),
    );
  }
}

// ---------- لوحة العبادة (الميزة 1) ----------
class LifeDashboard extends StatelessWidget {
  const LifeDashboard({super.key});

  Widget statTile(String title, String value, IconData ic) => Expanded(
      child: G(
          child: Column(children: [
        Icon(ic, color: gold),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ])));

  @override
  Widget build(BuildContext context) {
    final today = dOnly(DateTime.now());
    final start = trackStartDay();
    final week = <(String, int?)>[];
    for (var i = 6; i >= 0; i--) {
      final d = DateTime(today.year, today.month, today.day - i);
      week.add((dayLabel(d), d.isBefore(start) ? null : prayerCount(d)));
    }
    final valid = week.where((e) => e.$2 != null).toList();
    final weekPct = valid.isEmpty ? 0 : (valid.fold<int>(0, (a, e) => a + e.$2!) * 100 / (valid.length * 5)).round();

    final dim = DateTime(today.year, today.month + 1, 0).day;
    final month = <(int, int?)>[];
    for (var d = 1; d <= dim; d++) {
      final x = DateTime(today.year, today.month, d);
      month.add((d, (x.isAfter(today) || x.isBefore(start)) ? null : prayerCount(x)));
    }

    final wirdWeek = [for (var i = 6; i >= 0; i--) DateTime(today.year, today.month, today.day - i)];
    final last = S.i.n('lastPage', 0);
    final sMonth = sadaqaSum((d) => d.year == today.year && d.month == today.month);
    final sYear = sadaqaSum((d) => d.year == today.year);
    final sAll = sadaqaSum((d) => true);

    return pg(
      context,
      'لوحة العبادة',
      ListView(padding: const EdgeInsets.fromLTRB(14, 4, 14, 24), children: [
        const TodayCard(),
        const SizedBox(height: 12),
        Row(children: [
          statTile('أيام متتالية بخمس صلوات', '${streakOf((d) => prayerCount(d) == 5)}', Icons.local_fire_department_rounded),
          const SizedBox(width: 12),
          statTile('أيام متتالية للورد', '${streakOf(wirdDone)}', Icons.auto_stories_rounded),
        ]),
        secTitle('الصلوات آخر 7 أيام ($weekPct%)'),
        G(child: _Bars(week)),
        secTitle('ورد القرآن آخر 7 أيام'),
        G(
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          for (final d in wirdWeek)
            Semantics(
                label: '${dayLabel(d)}: ${wirdDone(d) ? 'تم' : 'لم يتم'}',
                child: Column(children: [
                  Icon(wirdDone(d) ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, color: wirdDone(d) ? gold : Colors.grey, size: 26),
                  const SizedBox(height: 4),
                  SizedBox(width: 42, child: FittedBox(fit: BoxFit.scaleDown, child: Text(dayLabel(d), style: const TextStyle(fontSize: 11)))),
                ])),
        ])),
        secTitle('نظرة على شهر ${monthNames[today.month - 1]}'),
        G(
            child: Column(children: [
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final e in month)
              Semantics(
                  label: 'يوم ${e.$1}: ${e.$2 == null ? 'غير مسجّل' : '${e.$2} من 5 صلوات'}',
                  child: Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: e.$2 == null ? Colors.grey.withOpacity(.12) : gold.withOpacity(.12 + .17 * e.$2!),
                          border: e.$1 == today.day ? Border.all(color: gold, width: 1.5) : null),
                      child: Text('${e.$1}', style: const TextStyle(fontSize: 12)))),
          ]),
          const SizedBox(height: 8),
          const Text('كلما كان اللون أغمق زادت الصلوات المؤكَّدة في ذلك اليوم', style: TextStyle(fontSize: 11, color: Colors.grey)),
        ])),
        secTitle('القرآن'),
        G(
            child: Column(children: [
          barRow('موضعك', last / 604),
          Align(alignment: AlignmentDirectional.centerStart, child: Text(last > 0 ? 'آخر موضع محفوظ: صفحة $last من 604' : 'لم يُسجَّل موضع قراءة بعد', style: const TextStyle(fontSize: 12, color: Colors.grey))),
        ])),
        secTitle('الصدقة'),
        Row(children: [
          statTile('هذا الشهر', fmtNum(sMonth), Icons.calendar_month_rounded),
          const SizedBox(width: 10),
          statTile('هذه السنة', fmtNum(sYear), Icons.event_rounded),
          const SizedBox(width: 10),
          statTile('الإجمالي', fmtNum(sAll), Icons.volunteer_activism_rounded),
        ]),
        const SizedBox(height: 18),
        const G(
            child: Text(
                'ملاحظة: الأرقام هنا من تسجيلك الفعلي داخل التطبيق. الأيام السابقة لأول تشغيل للتتبع تظهر "غير مسجّلة". الأذكار يُحفظ تقدّمها لليوم الحالي فقط، والصيام لا يوجد له تسجيل يومي بعد، فلا تُعرض له إحصاءات.',
                style: TextStyle(fontSize: 12, color: Colors.grey, height: 1.6))),
      ]),
    );
  }
}

class _Bars extends StatelessWidget {
  final List<(String, int?)> data;
  const _Bars(this.data);
  @override
  Widget build(BuildContext c) => SizedBox(
      height: 150,
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        for (final e in data)
          Expanded(
              child: Semantics(
                  label: '${e.$1}: ${e.$2 == null ? 'غير مسجّل' : '${e.$2} من 5 صلوات'}',
                  child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                    Text(e.$2 == null ? '–' : '${e.$2}', style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 4),
                    TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: (e.$2 ?? 0) / 5),
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, __) => Container(
                            height: 90 * v + 4,
                            margin: const EdgeInsets.symmetric(horizontal: 5),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: e.$2 == null ? Colors.grey.withOpacity(.2) : null,
                                gradient: e.$2 == null ? null : const LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter, colors: [emerald, gold])))),
                    const SizedBox(height: 4),
                    SizedBox(height: 16, child: FittedBox(fit: BoxFit.scaleDown, child: Text(e.$1, style: const TextStyle(fontSize: 11)))),
                  ]))),
      ]));
}
