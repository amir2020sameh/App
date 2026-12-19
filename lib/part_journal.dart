part of 'main.dart';

// =====================================================================
// يومياتي الإسلامية (الميزة 9)
// تُحفظ محليًا على جهازك فقط (SharedPreferences) ولا تُرسل لأي خادم.
// الآية المفضلة يُجلب نصها من مكتبة المصحف داخل التطبيق (لا تُكتب يدويًا).
// =====================================================================

const jrCats = <(String, IconData)>[
  ('تأمل', Icons.self_improvement_rounded),
  ('فائدة', Icons.lightbulb_rounded),
  ('آية مفضلة', Icons.menu_book_rounded),
  ('دعاء شخصي', Icons.favorite_rounded),
  ('هدف روحي', Icons.flag_rounded),
];

List<Map<String, dynamic>> jrLoad() {
  final out = <Map<String, dynamic>>[];
  for (final e in S.i.p.getStringList('jr_entries') ?? const <String>[]) {
    try {
      final o = jsonDecode(e);
      if (o is Map) out.add(Map<String, dynamic>.from(o));
    } catch (_) {}
  }
  return out;
}

Future<void> jrSave(List<Map<String, dynamic>> l) => S.i.p.setStringList('jr_entries', [for (final e in l) jsonEncode(e)]);

String jrDate(String k) {
  final d = DateTime.tryParse(k);
  return d == null ? k : '${d.day} ${monthNames[d.month - 1]} ${d.year}';
}

class JournalPage extends StatefulWidget {
  const JournalPage({super.key});
  @override
  State<JournalPage> createState() => _JrS();
}

class _JrS extends State<JournalPage> {
  String q = '';
  int? cat; // null = الكل

  Future<void> edit([Map<String, dynamic>? e]) async {
    final r = await showModalBottomSheet<Object>(context: context, isScrollControlled: true, builder: (_) => _JrEditor(e));
    if (r == null) return;
    final l = jrLoad();
    if (r == 'del') {
      l.removeWhere((x) => x['id'] == e?['id']);
    } else if (r is Map<String, dynamic>) {
      final i = l.indexWhere((x) => x['id'] == r['id']);
      if (i >= 0) {
        l[i] = r;
      } else {
        l.add(r);
      }
    }
    await jrSave(l);
    if (mounted) setState(() {});
  }

  Future<void> toggleGoal(Map<String, dynamic> e) async {
    final l = jrLoad();
    final i = l.indexWhere((x) => x['id'] == e['id']);
    if (i < 0) return;
    l[i]['g'] = !(l[i]['g'] == true);
    await jrSave(l);
    if (S.i.b('vib', true)) HapticFeedback.lightImpact();
    if (mounted) setState(() {});
  }

  Future<void> export(List<Map<String, dynamic>> l) async {
    final b = StringBuffer('يومياتي الإسلامية\n\n');
    for (final e in l) {
      final c = (e['c'] as int?) ?? 0;
      b.writeln('[${jrCats[c.clamp(0, jrCats.length - 1).toInt()].$1}] ${jrDate('${e['d']}')}');
      if ('${e['t'] ?? ''}'.isNotEmpty) b.writeln(e['t']);
      if (e['v'] != null) b.writeln('${e['v']} (سورة ${quran.getSurahNameArabic(e['s'] as int)}: ${e['a']})');
      if ('${e['x'] ?? ''}'.isNotEmpty) b.writeln(e['x']);
      b.writeln();
    }
    await Clipboard.setData(ClipboardData(text: b.toString()));
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ اليوميات إلى الحافظة، الصقها في أي ملف لحفظها')));
  }

  @override
  Widget build(BuildContext context) {
    final all = jrLoad()..sort((a, b) => ((b['id'] as int?) ?? 0).compareTo((a['id'] as int?) ?? 0));
    final nq = strip(q.trim());
    final l = all.where((e) {
      if (cat != null && e['c'] != cat) return false;
      if (nq.isEmpty) return true;
      return strip('${e['t'] ?? ''} ${e['x'] ?? ''} ${e['v'] ?? ''}').contains(nq);
    }).toList();
    String? lastDay;
    return pg(
      context,
      'يومياتي',
      Column(children: [
        Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
            child: TextField(
                onChanged: (v) => setState(() => q = v),
                decoration: InputDecoration(hintText: 'ابحث في يومياتك...', prefixIcon: const Icon(Icons.search), filled: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none)))),
        SizedBox(
            height: 46,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 10), children: [
              Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: ChoiceChip(label: const Text('الكل'), selected: cat == null, onSelected: (_) => setState(() => cat = null))),
              for (var i = 0; i < jrCats.length; i++)
                Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: ChoiceChip(avatar: Icon(jrCats[i].$2, size: 16), label: Text(jrCats[i].$1), selected: cat == i, onSelected: (_) => setState(() => cat = i))),
            ])),
        Expanded(
            child: l.isEmpty
                ? Center(
                    child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.edit_note_rounded, color: gold, size: 56),
                          const SizedBox(height: 10),
                          Text(all.isEmpty ? 'لم تكتب شيئًا بعد. دوّن تأملاتك وفوائدك وأدعيتك وأهدافك الروحية. تُحفظ على جهازك فقط.' : 'لا نتائج مطابقة', textAlign: TextAlign.center, style: const TextStyle(height: 1.7)),
                          if (all.isEmpty) ...[const SizedBox(height: 14), FilledButton.icon(onPressed: () => edit(), icon: const Icon(Icons.add_rounded), label: const Text('اكتب أول تدوينة'))],
                        ])))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 24),
                    itemCount: l.length,
                    itemBuilder: (_, i) {
                      final e = l[i];
                      final c = (((e['c'] as int?) ?? 0).clamp(0, jrCats.length - 1)).toInt();
                      final day = '${e['d']}';
                      final head = day != lastDay;
                      lastDay = day;
                      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        if (head) Padding(padding: const EdgeInsets.fromLTRB(4, 12, 4, 6), child: Text(jrDate(day), style: const TextStyle(color: gold, fontWeight: FontWeight.bold))),
                        Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: G(
                                onTap: () => edit(e),
                                pad: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Icon(jrCats[c].$2, color: gold, size: 22),
                                  const SizedBox(width: 12),
                                  Expanded(
                                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(jrCats[c].$1, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                    if ('${e['t'] ?? ''}'.isNotEmpty) Text('${e['t']}', style: TextStyle(fontWeight: FontWeight.bold, decoration: (c == 4 && e['g'] == true) ? TextDecoration.lineThrough : null)),
                                    if (e['v'] != null) ...[
                                      Text('${e['v']}', maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'QuranFont', fontSize: 20, height: 1.9)),
                                      Text('سورة ${quran.getSurahNameArabic(e['s'] as int)}: ${e['a']}', style: const TextStyle(fontSize: 11, color: gold)),
                                    ],
                                    if ('${e['x'] ?? ''}'.isNotEmpty) Text('${e['x']}', maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, height: 1.6)),
                                  ])),
                                  if (c == 4) Checkbox(value: e['g'] == true, onChanged: (_) => toggleGoal(e)),
                                ]))),
                      ]);
                    })),
      ]),
      a: [
        IconButton(tooltip: 'نسخ كل اليوميات', icon: const Icon(Icons.ios_share_rounded), onPressed: all.isEmpty ? null : () => export(all)),
        IconButton(tooltip: 'تدوينة جديدة', icon: const Icon(Icons.add_rounded), onPressed: () => edit()),
      ],
    );
  }
}

class _JrEditor extends StatefulWidget {
  final Map<String, dynamic>? e;
  const _JrEditor(this.e);
  @override
  State<_JrEditor> createState() => _JrES();
}

class _JrES extends State<_JrEditor> {
  late int cat = (widget.e?['c'] as int?) ?? 0;
  late final title = TextEditingController(text: '${widget.e?['t'] ?? ''}');
  late final text = TextEditingController(text: '${widget.e?['x'] ?? ''}');
  late final sur = TextEditingController(text: widget.e?['s'] == null ? '' : '${widget.e?['s']}');
  late final ay = TextEditingController(text: widget.e?['a'] == null ? '' : '${widget.e?['a']}');
  String? err;

  @override
  void dispose() {
    title.dispose();
    text.dispose();
    sur.dispose();
    ay.dispose();
    super.dispose();
  }

  void save() {
    final t = title.text.trim(), x = text.text.trim();
    final o = <String, dynamic>{
      'id': widget.e?['id'] ?? DateTime.now().millisecondsSinceEpoch,
      'd': widget.e?['d'] ?? dayKey(DateTime.now()),
      'c': cat,
      't': t,
      'x': x,
      'g': widget.e?['g'] ?? false,
    };
    if (cat == 2) {
      final s = int.tryParse(sur.text.trim()), a = int.tryParse(ay.text.trim());
      if (s == null || a == null || s < 1 || s > 114 || a < 1 || a > quran.getVerseCount(s)) {
        setState(() => err = 'رقم السورة (1–114) أو رقم الآية غير صحيح');
        return;
      }
      o['s'] = s;
      o['a'] = a;
      o['v'] = quran.getVerse(s, a);
    } else if (t.isEmpty && x.isEmpty) {
      setState(() => err = 'اكتب شيئًا أولًا');
      return;
    }
    Navigator.pop(context, o);
  }

  @override
  Widget build(BuildContext c) => SafeArea(
      child: Padding(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(c).viewInsets.bottom),
          child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Wrap(spacing: 8, children: [
              for (var i = 0; i < jrCats.length; i++) ChoiceChip(avatar: Icon(jrCats[i].$2, size: 16), label: Text(jrCats[i].$1), selected: cat == i, onSelected: (_) => setState(() => cat = i)),
            ]),
            const SizedBox(height: 12),
            if (cat == 2)
              Row(children: [
                Expanded(child: TextField(controller: sur, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'رقم السورة'))),
                const SizedBox(width: 12),
                Expanded(child: TextField(controller: ay, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'رقم الآية'))),
              ]),
            TextField(controller: title, decoration: const InputDecoration(labelText: 'العنوان (اختياري)')),
            TextField(controller: text, minLines: 3, maxLines: 8, decoration: InputDecoration(labelText: cat == 2 ? 'ملاحظتك على الآية (اختياري)' : 'اكتب هنا')),
            if (err != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(err!, style: const TextStyle(color: Colors.redAccent))),
            const SizedBox(height: 14),
            Row(children: [
              if (widget.e != null) TextButton(onPressed: () => Navigator.pop(c, 'del'), child: const Text('حذف', style: TextStyle(color: Colors.redAccent))),
              const Spacer(),
              TextButton(onPressed: () => Navigator.pop(c), child: const Text('إلغاء')),
              const SizedBox(width: 8),
              FilledButton(onPressed: save, child: const Text('حفظ')),
            ]),
          ]))));
}
