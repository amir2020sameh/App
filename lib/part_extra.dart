part of 'main.dart';

// =====================================================================
// أدوات مشتركة + النسخ الاحتياطي المحلي والتصدير + التنبيهات الذكية للميزات الجديدة
// النسخ السحابي والمزامنة بين الأجهزة غير مُنفَّذين: يحتاجان خادمًا/خدمة مصادقة لم تُضبط بعد.
// =====================================================================

Future<T?> pushPage<T>(BuildContext c, Widget w) => Navigator.push<T>(c, MaterialPageRoute<T>(builder: (_) => w));

DateTime addDaysV(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

Widget emptyState(IconData i, String t, [String? sub]) => Center(
    child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(i, size: 56, color: gold.withOpacity(.7)),
          const SizedBox(height: 12),
          Text(t, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          if (sub != null) ...[const SizedBox(height: 6), Text(sub, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey))],
        ])));

// ---------- النسخ الاحتياطي ----------
bool _bkSkip(String k) => k == 'chV3' || k == 'sumShown' || k.startsWith('fl_') || k == 'adhanSound';

Map<String, Object?> bkSnapshot() {
  final p = S.i.p, out = <String, Object?>{};
  for (final k in p.getKeys()) {
    if (_bkSkip(k)) continue;
    final v = p.get(k);
    if (v is bool || v is int || v is double || v is String) {
      out[k] = v;
    } else if (v is List) {
      out[k] = v.map((e) => '$e').toList();
    }
  }
  return out;
}

String bkJson() => jsonEncode({'app': 'muslim', 'format': 1, 'created': DateTime.now().toIso8601String(), 'data': bkSnapshot()});

Future<File> bkWrite(String name, String content) async {
  final d = Directory('${(await getApplicationDocumentsDirectory()).path}/backups');
  await d.create(recursive: true);
  return File('${d.path}/$name').writeAsString(content);
}

String bkCsv() {
  final now = dOnly(DateTime.now()), b = StringBuffer('date,prayers_on_time,quran_wird_done,charity_amount\n');
  for (var i = 89; i >= 0; i--) {
    final d = addDaysV(now, -i);
    final amt = sadaqaSum((x) => dayKey(x) == dayKey(d));
    b.writeln('${dayKey(d)},${prayerCount(d)},${wirdDone(d) ? 1 : 0},${fmtNum(amt)}');
  }
  return b.toString();
}

// يطبّق نسخة: يدمج المفاتيح الموجودة فيها (المفاتيح المحلية غير الموجودة بالنسخة تبقى كما هي)
Future<int> bkApply(String text) async {
  final j = jsonDecode(text);
  if (j is! Map || j['app'] != 'muslim' || j['data'] is! Map) throw 'الملف ليس نسخة احتياطية صالحة لتطبيق مسلم';
  final p = S.i.p;
  var n = 0;
  for (final e in (j['data'] as Map).entries) {
    final k = '${e.key}', v = e.value;
    if (_bkSkip(k)) continue;
    if (v is bool) {
      await p.setBool(k, v);
    } else if (v is int) {
      await p.setInt(k, v);
    } else if (v is double) {
      await p.setDouble(k, v);
    } else if (v is String) {
      await p.setString(k, v);
    } else if (v is List) {
      await p.setStringList(k, v.map((x) => '$x').toList());
    } else {
      continue;
    }
    n++;
  }
  S.i.bump();
  reschedule();
  return n;
}

class BackupPage extends StatefulWidget {
  const BackupPage({super.key});
  @override
  State<BackupPage> createState() => _BkS();
}

class _BkS extends State<BackupPage> {
  final tc = TextEditingController();
  String? msg;

  @override
  void dispose() {
    tc.dispose();
    super.dispose();
  }

  void say(String s) => setState(() => msg = s);

  Future<void> exportJson() async {
    try {
      final s = bkJson();
      final f = await bkWrite('muslim_backup_${DateTime.now().millisecondsSinceEpoch}.json', s);
      await Clipboard.setData(ClipboardData(text: s));
      say('تم النسخ للحافظة وحُفظ الملف في:\n${f.path}');
    } catch (e) {
      say('تعذّر التصدير: $e');
    }
  }

  Future<void> exportCsv() async {
    try {
      final s = bkCsv();
      final f = await bkWrite('muslim_activity_${DateTime.now().millisecondsSinceEpoch}.csv', s);
      await Clipboard.setData(ClipboardData(text: s));
      say('تم نسخ نشاط آخر 90 يومًا (CSV) للحافظة وحُفظ في:\n${f.path}');
    } catch (e) {
      say('تعذّر التصدير: $e');
    }
  }

  Future<void> restore(String text) async {
    try {
      final j = jsonDecode(text);
      if (j is! Map || j['app'] != 'muslim' || j['data'] is! Map) throw 'الملف ليس نسخة احتياطية صالحة لتطبيق مسلم';
      final cnt = (j['data'] as Map).length;
      final ok = await showDialog<bool>(
          context: context,
          builder: (d) => AlertDialog(
                title: const Text('استعادة نسخة؟'),
                content: Text('ستُدمج $cnt قيمة في بياناتك الحالية وتُستبدل القيم المتطابقة. سيُحفظ قبلها ملف بنسختك الحالية للأمان.'),
                actions: [TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('إلغاء')), FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('استعادة'))],
              ));
      if (ok != true) return;
      final safe = await bkWrite('before_restore_${DateTime.now().millisecondsSinceEpoch}.json', bkJson());
      final n = await bkApply(text);
      say('تمت استعادة $n قيمة. نسخة الأمان: ${safe.path}\nأعد فتح التطبيق لتحديث كل الشاشات.');
    } catch (e) {
      say('تعذّرت الاستعادة: $e');
    }
  }

  Future<void> pickFile() async {
    try {
      final r = await FilePicker.platform.pickFiles();
      final path = r?.files.single.path;
      if (path == null) return;
      await restore(await File(path).readAsString());
    } catch (e) {
      say('تعذّر قراءة الملف: $e');
    }
  }

  @override
  Widget build(BuildContext c) => pg(
      c,
      'نسخ احتياطي وتصدير',
      ListView(padding: const EdgeInsets.all(14), children: [
        G(child: const Text('بياناتك كلها محفوظة على جهازك فقط. هنا تنسخها أو تنقلها يدويًا. النسخ السحابي والمزامنة التلقائية بين الأجهزة غير مُفعّلين لأنهما يحتاجان خادمًا وحساب مستخدم لم يُضبطا.', style: TextStyle(height: 1.8))),
        secTitle('تصدير'),
        FilledButton.icon(onPressed: exportJson, icon: const Icon(Icons.save_alt_rounded), label: const Text('نسخة كاملة (JSON)')),
        const SizedBox(height: 8),
        OutlinedButton.icon(onPressed: exportCsv, icon: const Icon(Icons.table_chart_rounded), label: const Text('نشاطي آخر 90 يومًا (CSV)')),
        secTitle('استعادة'),
        OutlinedButton.icon(onPressed: pickFile, icon: const Icon(Icons.folder_open_rounded), label: const Text('اختيار ملف نسخة')),
        const SizedBox(height: 8),
        TextField(controller: tc, minLines: 3, maxLines: 6, textDirection: TextDirection.ltr, decoration: const InputDecoration(hintText: 'أو الصق محتوى النسخة هنا')),
        const SizedBox(height: 8),
        FilledButton.tonal(onPressed: () => tc.text.trim().isEmpty ? say('الصق محتوى النسخة أولًا') : restore(tc.text.trim()), child: const Text('استعادة من النص')),
        if (msg != null) Padding(padding: const EdgeInsets.only(top: 14), child: SelectableText(msg!, style: const TextStyle(color: gold, height: 1.7))),
      ]));
}

// ---------- التنبيهات الذكية للميزات الجديدة ----------
// قاعدة: تنبيه واحد كحد أقصى يوميًا لكل ميزة، وكلها مُعطّلة افتراضيًا حتى يفعّلها المستخدم.
const _calKey = ['أول أيام رمضان', 'عيد الفطر', 'يوم عرفة', 'عيد الأضحى', 'عاشوراء'];

Future<void> smartSchedule(Future<void> Function(int id, String t, String b, DateTime w) at) async {
  final s = S.i, now = DateTime.now();
  for (var d = 0; d < 7; d++) {
    final day = addDaysV(now, d);
    if (s.b('nMem', false) && mpSurah() > 0 && mpAssign() != null) {
      await at(8700000 + dayIdx(day), 'موعد الحفظ والمراجعة', 'حان وقت وردك من الحفظ ومراجعة ما حفظت 📖', day.add(Duration(minutes: s.n('nMemT', 1080))));
    }
    if (s.b('nQuiz', false) && !(d == 0 && qzDailyDone(day))) {
      await at(8710000 + dayIdx(day), 'تحدّي اليوم', 'خمسة أسئلة جديدة تنتظرك 🏆', day.add(Duration(minutes: s.n('nQuizT', 1230))));
    }
    if (s.b('nJr', false)) {
      await at(8720000 + dayIdx(day), 'يومياتي', 'دقيقة تأمّل: ماذا تعلّمت اليوم؟ ✍️', day.add(Duration(minutes: s.n('nJrT', 1320))));
    }
  }
  if (s.b('nCal', false)) {
    for (var d = 1; d <= 30; d++) {
      final day = addDaysV(now, d), h = hijriOf(day);
      final ev = eventsOn(h.$1, h.$2).where(_calKey.contains).toList();
      if (ev.isEmpty) continue;
      await at(8730000 + dayIdx(day), 'غدًا: ${ev.join('، ')}', 'التواريخ تقريبية وقد تختلف يومًا برؤية الهلال في بلدك.', addDaysV(day, -1).add(Duration(minutes: s.n('nCalT', 1200))));
    }
  }
}

class SmartNotifPage extends StatefulWidget {
  const SmartNotifPage({super.key});
  @override
  State<SmartNotifPage> createState() => _SnS();
}

class _SnS extends State<SmartNotifPage> {
  String t(int m) => '${(m ~/ 60) % 12 == 0 ? 12 : (m ~/ 60) % 12}:${(m % 60).toString().padLeft(2, '0')} ${m ~/ 60 >= 12 ? 'م' : 'ص'}';

  Future<void> pick(String k, int d) async {
    final cur = S.i.n(k, d);
    final x = await showTimePicker(context: context, initialTime: TimeOfDay(hour: cur ~/ 60, minute: cur % 60));
    if (x != null) {
      S.i.set(k, x.hour * 60 + x.minute);
      reschedule();
    }
  }

  Widget row(String title, String sub, String k, String kt, int dt) => G(
      child: Column(children: [
    SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(title),
        subtitle: Text(sub, style: const TextStyle(fontSize: 12)),
        value: S.i.b(k, false),
        onChanged: (v) {
          S.i.set(k, v);
          reschedule();
        }),
    if (S.i.b(k, false)) ListTile(contentPadding: EdgeInsets.zero, dense: true, title: Text('الوقت: ${t(S.i.n(kt, dt))}'), trailing: const Icon(Icons.schedule_rounded), onTap: () => pick(kt, dt)),
  ]));

  @override
  Widget build(BuildContext c) => ListenableBuilder(
      listenable: S.i,
      builder: (c, _) => pg(
          c,
          'تنبيهات الميزات الجديدة',
          ListView(padding: const EdgeInsets.all(14), children: [
            const Text('كلها مُعطّلة افتراضيًا، وبحد أقصى تنبيه واحد يوميًا لكل ميزة.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 10),
            row('الحفظ والمراجعة', 'يعمل عند وجود خطة حفظ مفعّلة', 'nMem', 'nMemT', 1080),
            const SizedBox(height: 8),
            row('تحدّي الاختبار اليومي', 'لا يُرسل إن أنجزت تحدّي اليوم', 'nQuiz', 'nQuizT', 1230),
            const SizedBox(height: 8),
            row('اليوميات', 'تذكير بكتابة تأمّل اليوم', 'nJr', 'nJrT', 1320),
            const SizedBox(height: 8),
            row('مناسبات التقويم', 'رمضان والعيدان وعرفة وعاشوراء، قبلها بيوم', 'nCal', 'nCalT', 1200),
          ])));
}
