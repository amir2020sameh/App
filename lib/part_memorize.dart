part of 'main.dart';

// =====================================================================
// مخطط حفظ القرآن (الميزة 2)
// يعتمد على نفس بيانات الحفظ الموجودة (mem_<سورة> = سلسلة 0/1 لكل آية)،
// فكل ما حفظته في "تعليم الأطفال" يظهر هنا والعكس.
// جدول المراجعة: مراجعة بعد 1 و3 و7 و14 و30 يومًا من الحفظ (جدول تكرار متباعد مقترح).
// =====================================================================

const mpSteps = [1, 3, 7, 14, 30];

int memCount(int s) => memOf(s).split('1').length - 1;

int mpSurah() => S.i.n('mp_surah', 0);
int mpPer() => S.i.n('mp_per', 3).clamp(1, 30).toInt();

class MpLog {
  final String day;
  final int s, a, b;
  const MpLog(this.day, this.s, this.a, this.b);
  String get key => '$day|$s|$a|$b';
  int get count => b - a + 1;
}

List<MpLog> mpLogs() {
  final out = <MpLog>[];
  for (final e in S.i.p.getStringList('mp_log') ?? const <String>[]) {
    final p = e.split('|');
    if (p.length < 4) continue;
    final s = int.tryParse(p[1]), a = int.tryParse(p[2]), b = int.tryParse(p[3]);
    if (s == null || a == null || b == null) continue;
    out.add(MpLog(p[0], s, a, b));
  }
  return out;
}

// الآيات المحفوظة اليوم من خلال المخطط
int mpTodayCount() => mpLogs().where((l) => l.day == dayKey(DateTime.now())).fold<int>(0, (a, l) => a + l.count);

// مقطع اليوم: أول آيات متتالية غير محفوظة في سورة الخطة (بحد أقصى هدف اليوم)
(int, int)? mpAssign() {
  final s = mpSurah();
  if (s == 0) return null;
  final mem = memOf(s), n = quran.getVerseCount(s);
  final i0 = mem.indexOf('0');
  if (i0 < 0 || i0 >= n) return null;
  var b = i0;
  while (b + 1 < n && b + 1 - i0 < mpPer() && mem[b + 1] == '0') {
    b++;
  }
  return (i0 + 1, b + 1);
}

class MemorizePage extends StatefulWidget {
  const MemorizePage({super.key});
  @override
  State<MemorizePage> createState() => _MemS();
}

class _MemS extends State<MemorizePage> {
  bool hidden = false;

  SharedPreferences get p => S.i.p;

  Future<void> pickSurah() async {
    final v = await showModalBottomSheet<int>(
        context: context,
        isScrollControlled: true,
        builder: (c) => SafeArea(
            child: SizedBox(
                height: MediaQuery.of(c).size.height * .7,
                child: ListView.builder(
                    itemCount: 114,
                    itemBuilder: (_, i) {
                      final n = i + 1;
                      return ListTile(
                          leading: CircleAvatar(backgroundColor: gold.withOpacity(.2), child: Text('$n')),
                          title: Text('سورة ${quran.getSurahNameArabic(n)}'),
                          subtitle: Text('محفوظ ${memCount(n)} من ${quran.getVerseCount(n)}'),
                          onTap: () => Navigator.pop(c, n));
                    }))));
    if (v == null) return;
    await p.setInt('mp_surah', v);
    if (mounted) setState(() {});
  }

  void markDone() {
    final a = mpAssign();
    if (a == null) return;
    final s = mpSurah();
    final mem = memOf(s).split('');
    for (var v = a.$1; v <= a.$2; v++) {
      mem[v - 1] = '1';
    }
    p.setString('mem_$s', mem.join());
    final l = p.getStringList('mp_log') ?? <String>[];
    l.add('${dayKey(DateTime.now())}|$s|${a.$1}|${a.$2}');
    p.setStringList('mp_log', l);
    if (S.i.b('vib', true)) HapticFeedback.mediumImpact();
    setState(() {});
  }

  void undoLast() {
    final l = p.getStringList('mp_log') ?? <String>[];
    if (l.isEmpty) return;
    final lg = mpLogs();
    if (lg.isEmpty || lg.last.day != dayKey(DateTime.now())) return;
    final x = lg.last;
    final mem = memOf(x.s).split('');
    for (var v = x.a; v <= x.b; v++) {
      mem[v - 1] = '0';
    }
    p.setString('mem_${x.s}', mem.join());
    l.removeLast();
    p.setStringList('mp_log', l);
    // احذف أي مراجعات سُجّلت لهذا المقطع
    final r = (p.getStringList('mp_rev') ?? <String>[]).where((e) => !e.startsWith('${x.key}|')).toList();
    p.setStringList('mp_rev', r);
    setState(() {});
  }

  Set<String> revDoneKeys() => {for (final e in p.getStringList('mp_rev') ?? const <String>[]) e.substring(0, e.lastIndexOf('|'))};

  // المراجعات المستحقة: أول خطوة لم تُنجز لكل مقطع، إن حان موعدها
  List<(MpLog, int, DateTime)> dueRevisions() {
    final done = revDoneKeys();
    final today = dOnly(DateTime.now());
    final out = <(MpLog, int, DateTime)>[];
    for (final l in mpLogs()) {
      final d0 = DateTime.tryParse(l.day);
      if (d0 == null) continue;
      for (var i = 0; i < mpSteps.length; i++) {
        if (done.contains('${l.key}|$i')) continue;
        final due = DateTime(d0.year, d0.month, d0.day + mpSteps[i]);
        if (!due.isAfter(today) && today.difference(due).inDays <= 45) out.add((l, i, due));
        break;
      }
    }
    out.sort((a, b) => a.$3.compareTo(b.$3));
    return out;
  }

  void doneRev(MpLog l, int step) {
    final r = p.getStringList('mp_rev') ?? <String>[];
    r.add('${l.key}|$step|${dayKey(DateTime.now())}');
    p.setStringList('mp_rev', r);
    if (S.i.b('vib', true)) HapticFeedback.lightImpact();
    setState(() {});
  }

  String rng(MpLog l) => l.a == l.b ? 'آية ${l.a}' : 'الآيات ${l.a}–${l.b}';

  @override
  Widget build(BuildContext context) {
    final s = mpSurah(), per = mpPer();
    final n = s == 0 ? 0 : quran.getVerseCount(s);
    final cnt = s == 0 ? 0 : memCount(s);
    final asg = mpAssign();
    final today = mpTodayCount();
    final due = dueRevisions();
    final logs = mpLogs();
    final now = dOnly(DateTime.now());

    var total = 0;
    for (var i = 1; i <= 114; i++) {
      total += memCount(i);
    }

    // آخر 14 يومًا
    final byDay = <String, int>{};
    for (final l in logs) {
      byDay[l.day] = (byDay[l.day] ?? 0) + l.count;
    }
    final days14 = [for (var i = 13; i >= 0; i--) DateTime(now.year, now.month, now.day - i)];
    final week = days14.sublist(7);
    final weekVerses = week.fold<int>(0, (a, d) => a + (byDay[dayKey(d)] ?? 0));
    final weekActive = week.where((d) => (byDay[dayKey(d)] ?? 0) > 0).length;
    final weekRev = (p.getStringList('mp_rev') ?? const <String>[]).where((e) {
      final dd = DateTime.tryParse(e.split('|').last);
      return dd != null && !dd.isBefore(week.first);
    }).length;

    return pg(
      context,
      'مخطط الحفظ',
      ListView(padding: const EdgeInsets.fromLTRB(14, 4, 14, 24), children: [
        if (s == 0)
          G(
              child: Column(children: [
            const Icon(Icons.psychology_rounded, color: gold, size: 40),
            const SizedBox(height: 8),
            const Text('ابدأ خطة حفظ: اختر سورة وحدّد كم آية تحفظ كل يوم، وسيجهّز لك التطبيق مقطع اليوم وجدول المراجعة.', textAlign: TextAlign.center, style: TextStyle(height: 1.7)),
            const SizedBox(height: 12),
            FilledButton.icon(onPressed: pickSurah, icon: const Icon(Icons.add_rounded), label: const Text('اختر سورة')),
          ]))
        else ...[
          G(
              child: Row(children: [
            Ring(n == 0 ? 0 : cnt / n, size: 84, label: 'نسبة حفظ السورة'),
            const SizedBox(width: 16),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('سورة ${quran.getSurahNameArabic(s)}', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              Text('محفوظ $cnt من $n آية', style: const TextStyle(fontSize: 13, color: Colors.grey)),
              const SizedBox(height: 6),
              Row(children: [
                const Text('الهدف اليومي:', style: TextStyle(fontSize: 13)),
                IconButton(tooltip: 'أنقص الهدف', visualDensity: VisualDensity.compact, icon: const Icon(Icons.remove_circle_outline_rounded), onPressed: per > 1 ? () => setState(() => p.setInt('mp_per', per - 1)) : null),
                Text('$per', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: gold)),
                IconButton(tooltip: 'زد الهدف', visualDensity: VisualDensity.compact, icon: const Icon(Icons.add_circle_outline_rounded), onPressed: per < 30 ? () => setState(() => p.setInt('mp_per', per + 1)) : null),
                const Text('آية', style: TextStyle(fontSize: 13)),
              ]),
              TextButton(onPressed: pickSurah, child: const Text('تغيير السورة')),
            ])),
          ])),
          secTitle('مقطع اليوم'),
          G(
              child: asg == null
                  ? const Column(children: [Icon(Icons.verified_rounded, color: gold, size: 36), SizedBox(height: 8), Text('ما شاء الله! أتممت حفظ هذه السورة. اختر سورة جديدة للمتابعة.', textAlign: TextAlign.center)])
                  : Column(children: [
                      Text('${asg.$1 == asg.$2 ? 'آية ${asg.$1}' : 'الآيات ${asg.$1}–${asg.$2}'}  •  حفظت اليوم $today من $per', style: const TextStyle(color: gold, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 10),
                      hidden
                          ? const Padding(padding: EdgeInsets.symmetric(vertical: 20), child: Text('النص مخفي للاختبار. اتلُ ما تحفظه ثم اضغط إظهار للتحقق.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)))
                          : Text([for (var v = asg.$1; v <= asg.$2; v++) quran.getVerse(s, v, verseEndSymbol: true)].join(' '), textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'QuranFont', fontSize: 28, height: 2.1)),
                      const SizedBox(height: 10),
                      Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
                        OutlinedButton.icon(onPressed: () => setState(() => hidden = !hidden), icon: Icon(hidden ? Icons.visibility_rounded : Icons.visibility_off_rounded), label: Text(hidden ? 'إظهار' : 'إخفاء للاختبار')),
                        OutlinedButton.icon(onPressed: () async {
                          await Navigator.push(context, MaterialPageRoute(builder: (_) => KidsSurah(s)));
                          if (mounted) setState(() {});
                        }, icon: const Icon(Icons.headphones_rounded), label: const Text('استمع وكرّر')),
                        FilledButton.icon(onPressed: markDone, icon: const Icon(Icons.check_rounded), label: const Text('حفظتها')),
                      ]),
                      if (logs.isNotEmpty && logs.last.day == dayKey(DateTime.now())) TextButton(onPressed: undoLast, child: const Text('تراجع عن آخر تسجيل')),
                    ])),
        ],
        secTitle('مراجعة اليوم'),
        if (due.isEmpty)
          const G(child: Text('لا توجد مراجعات مستحقة الآن. كل ما تحفظه يُجدوَل تلقائيًا للمراجعة بعد 1 و3 و7 و14 و30 يومًا.', style: TextStyle(fontSize: 13, color: Colors.grey, height: 1.6)))
        else
          for (final d in due.take(8))
            Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: G(
                    pad: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Row(children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('سورة ${quran.getSurahNameArabic(d.$1.s)}: ${rng(d.$1)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text('المراجعة ${d.$2 + 1} من ${mpSteps.length}  •  حُفظت يوم ${d.$1.day}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                      ])),
                      FilledButton.tonal(onPressed: () => doneRev(d.$1, d.$2), child: const Text('راجعتها')),
                    ]))),
        secTitle('تقرير الأسبوع'),
        G(
            child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _mpStat('$weekVerses', 'آية جديدة'),
            _mpStat('$weekActive/7', 'أيام نشطة'),
            _mpStat('$weekRev', 'مراجعات'),
          ]),
          const SizedBox(height: 14),
          Wrap(spacing: 6, runSpacing: 6, alignment: WrapAlignment.center, children: [
            for (final d in days14)
              Semantics(
                  label: '${dayLabel(d)} ${d.day}: ${byDay[dayKey(d)] ?? 0} آية',
                  child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: (byDay[dayKey(d)] ?? 0) == 0 ? Colors.grey.withOpacity(.12) : gold.withOpacity((.25 + .08 * (byDay[dayKey(d)] ?? 0)).clamp(.25, 1.0).toDouble()),
                          border: d == now ? Border.all(color: gold, width: 1.5) : null),
                      child: Text('${d.day}', style: const TextStyle(fontSize: 12)))),
          ]),
          const SizedBox(height: 8),
          const Text('آخر 14 يومًا (اللون الأغمق = آيات أكثر)', style: TextStyle(fontSize: 11, color: Colors.grey)),
          const SizedBox(height: 12),
          barRow('كل المحفوظ', total / 6236),
          Align(alignment: AlignmentDirectional.centerStart, child: Text('$total من 6236 آية (شاملة ما علّمته في تعليم الأطفال)', style: const TextStyle(fontSize: 12, color: Colors.grey))),
        ])),
        if (logs.isNotEmpty) secTitle('سجل الحفظ'),
        for (final l in logs.reversed.take(10))
          Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(children: [
                const Icon(Icons.check_circle_outline_rounded, color: gold, size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text('سورة ${quran.getSurahNameArabic(l.s)}: ${rng(l)}', style: const TextStyle(fontSize: 13))),
                Text(l.day, style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ])),
        const SizedBox(height: 14),
        const G(child: Text('ملاحظة: جدول المراجعة تقديري للمساعدة على التثبيت وليس حكمًا شرعيًا. الأفضل أن يراجع حفظك شيخ أو معلم متقن. تذكير الحفظ اليومي بإشعار غير متوفر بعد.', style: TextStyle(fontSize: 12, color: Colors.grey, height: 1.6))),
      ]),
    );
  }
}

Widget _mpStat(String v, String l) => Column(children: [
      Text(v, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: gold)),
      Text(l, style: const TextStyle(fontSize: 12, color: Colors.grey)),
    ]);
