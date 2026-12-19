part of 'main.dart';

// =====================================================================
// أهداف الصدقة (الميزة 7)
// تستخدم نفس سجل الصدقة الموجود (sad_log) بصيغة: وقت|مبلغ|ملاحظة|تصنيف
// فكل ما سجّلته سابقًا في صفحة الصدقة يظهر هنا (بتصنيف "غير مصنّف").
// لا توجد معالجة دفع: التطبيق يسجّل ما تتصدق به أنت فقط.
// =====================================================================

const sadCats = ['صدقة عامة', 'زكاة', 'صدقة جارية', 'كفالة يتيم', 'إفطار صائم', 'أخرى'];

class SadEntry {
  final int ms;
  final double amt;
  final String note;
  final int cat; // -1 = غير مصنّف
  const SadEntry(this.ms, this.amt, this.note, this.cat);
  DateTime get d => DateTime.fromMillisecondsSinceEpoch(ms);
  String get catName => cat >= 0 && cat < sadCats.length ? sadCats[cat] : 'غير مصنّف';
}

List<SadEntry> sadLoad() {
  final out = <SadEntry>[];
  for (final e in S.i.p.getStringList('sad_log') ?? const <String>[]) {
    final p = e.split('|');
    if (p.length < 2) continue;
    final ms = int.tryParse(p[0]), a = double.tryParse(p[1]);
    if (ms == null || a == null) continue;
    out.add(SadEntry(ms, a, p.length > 2 ? p[2] : '', p.length > 3 ? (int.tryParse(p[3]) ?? -1) : -1));
  }
  return out;
}

class CharityGoalsPage extends StatefulWidget {
  const CharityGoalsPage({super.key});
  @override
  State<CharityGoalsPage> createState() => _CgS();
}

class _CgS extends State<CharityGoalsPage> {
  final amount = TextEditingController(), note = TextEditingController();
  int cat = 0;

  SharedPreferences get p => S.i.p;
  double get goal => p.getDouble('sad_goal') ?? 0;
  String get cur => p.getString('sad_cur') ?? '';
  String money(double v) => cur.isEmpty ? fmtNum(v) : '${fmtNum(v)} $cur';

  @override
  void dispose() {
    amount.dispose();
    note.dispose();
    super.dispose();
  }

  Future<void> editGoal() async {
    final g = TextEditingController(text: goal > 0 ? fmtNum(goal) : ''), cu = TextEditingController(text: cur);
    final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
              title: const Text('هدف الصدقة الشهري'),
              content: Column(mainAxisSize: MainAxisSize.min, children: [
                TextField(controller: g, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ المستهدف شهريًا')),
                TextField(controller: cu, decoration: const InputDecoration(labelText: 'العملة (اختياري)، مثل: جنيه')),
              ]),
              actions: [
                TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
                FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('حفظ')),
              ],
            ));
    final gv = double.tryParse(g.text.replaceAll(',', '.').trim()) ?? 0, cv = cu.text.trim();
    g.dispose();
    cu.dispose();
    if (ok != true) return;
    await p.setDouble('sad_goal', gv < 0 ? 0 : gv);
    await p.setString('sad_cur', cv);
    if (mounted) setState(() {});
  }

  Future<void> add() async {
    final v = double.tryParse(amount.text.replaceAll(',', '.').trim()) ?? 0;
    if (v <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('اكتب مبلغًا صحيحًا')));
      return;
    }
    final l = p.getStringList('sad_log') ?? <String>[];
    l.add('${DateTime.now().millisecondsSinceEpoch}|$v|${note.text.replaceAll('|', ' ').trim()}|$cat');
    await p.setStringList('sad_log', l);
    amount.clear();
    note.clear();
    if (S.i.b('vib', true)) HapticFeedback.mediumImpact();
    if (mounted) setState(() {});
  }

  Future<void> del(int ms) async {
    final l = p.getStringList('sad_log') ?? <String>[];
    l.removeWhere((e) => e.startsWith('$ms|'));
    await p.setStringList('sad_log', l);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final all = sadLoad();
    final month = all.where((e) => e.d.year == now.year && e.d.month == now.month).toList();
    final year = all.where((e) => e.d.year == now.year).toList();
    double sum(Iterable<SadEntry> l) => l.fold(0.0, (a, e) => a + e.amt);
    final mTotal = sum(month), yTotal = sum(year);
    final g = goal;
    final ratio = g > 0 ? mTotal / g : 0.0;
    final dim = DateTime(now.year, now.month + 1, 0).day, left = dim - now.day + 1;
    final remain = g > mTotal ? g - mTotal : 0.0;

    final byMonth = [for (var i = 1; i <= 12; i++) sum(year.where((e) => e.d.month == i))];
    final maxM = byMonth.fold<double>(0, (a, v) => v > a ? v : a);

    final byCat = <int, double>{};
    for (final e in month) {
      byCat[e.cat] = (byCat[e.cat] ?? 0) + e.amt;
    }
    final cats = byCat.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return pg(
      context,
      'أهداف الصدقة',
      ListView(padding: const EdgeInsets.fromLTRB(14, 4, 14, 24), children: [
        G(
            child: Column(children: [
          Row(children: [
            Ring(ratio, size: 92, label: 'نسبة تحقيق هدف الصدقة الشهري'),
            const SizedBox(width: 16),
            Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('هذا الشهر: ${money(mTotal)}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              if (g > 0) ...[
                Text('الهدف: ${money(g)}', style: const TextStyle(fontSize: 13, color: Colors.grey)),
                const SizedBox(height: 4),
                Text(remain == 0 ? 'ما شاء الله! حققت هدف الشهر 🤍' : 'المتبقي ${money(remain)} (≈ ${money(remain / left)} يوميًا لـ $left يوم)', style: const TextStyle(fontSize: 12, color: gold, height: 1.5)),
              ] else
                const Text('لم تحدد هدفًا شهريًا بعد', style: TextStyle(fontSize: 13, color: Colors.grey)),
            ])),
          ]),
          TextButton.icon(onPressed: editGoal, icon: const Icon(Icons.flag_rounded), label: Text(g > 0 ? 'تعديل الهدف' : 'حدّد هدفًا شهريًا')),
        ])),
        secTitle('تسجيل صدقة'),
        G(
            child: Column(children: [
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (var i = 0; i < sadCats.length; i++) ChoiceChip(label: Text(sadCats[i]), selected: cat == i, onSelected: (_) => setState(() => cat = i)),
          ]),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(flex: 2, child: TextField(controller: amount, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ'))),
            const SizedBox(width: 8),
            Expanded(flex: 3, child: TextField(controller: note, decoration: const InputDecoration(labelText: 'ملاحظة (اختياري)'))),
          ]),
          const SizedBox(height: 10),
          FilledButton.icon(onPressed: add, icon: const Icon(Icons.add_rounded), label: const Text('تسجيل')),
        ])),
        secTitle('تقرير الشهر حسب التصنيف'),
        G(
            child: cats.isEmpty
                ? const Text('لا توجد صدقات مسجّلة هذا الشهر', style: TextStyle(color: Colors.grey))
                : Column(children: [
                    for (final e in cats)
                      Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(children: [
                            SizedBox(width: 84, child: FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: Text(e.key >= 0 && e.key < sadCats.length ? sadCats[e.key] : 'غير مصنّف', style: const TextStyle(fontSize: 13)))),
                            Expanded(child: LinearProgressIndicator(value: mTotal == 0 ? 0 : e.value / mTotal, minHeight: 7, color: gold, backgroundColor: gold.withOpacity(.15), borderRadius: BorderRadius.circular(8))),
                            const SizedBox(width: 8),
                            Text(fmtNum(e.value), style: const TextStyle(fontSize: 12)),
                          ])),
                  ])),
        secTitle('تقرير السنة (${money(yTotal)})'),
        G(
            child: SizedBox(
                height: 130,
                child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  for (var i = 0; i < 12; i++)
                    Expanded(
                        child: Semantics(
                            label: '${monthNames[i]}: ${money(byMonth[i])}',
                            child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                              TweenAnimationBuilder<double>(
                                  tween: Tween(begin: 0, end: maxM == 0 ? 0 : byMonth[i] / maxM),
                                  duration: const Duration(milliseconds: 600),
                                  curve: Curves.easeOutCubic,
                                  builder: (_, v, __) => Container(
                                      height: 90 * v + 3,
                                      margin: const EdgeInsets.symmetric(horizontal: 3),
                                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(6), color: i + 1 == now.month ? gold : gold.withOpacity(.45)))),
                              const SizedBox(height: 4),
                              Text('${i + 1}', style: const TextStyle(fontSize: 11)),
                            ]))),
                ]))),
        if (year.isNotEmpty) secTitle('آخر تسجيلاتي'),
        for (final e in (year.toList()..sort((a, b) => b.ms.compareTo(a.ms))).take(15))
          Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: G(
                  pad: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  child: Row(children: [
                    Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${money(e.amt)}  •  ${e.catName}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      Text('${e.d.day}/${e.d.month}/${e.d.year}${e.note.isEmpty ? '' : ' — ${e.note}'}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    ])),
                    IconButton(tooltip: 'حذف', icon: const Icon(Icons.delete_outline), onPressed: () => del(e.ms)),
                  ]))),
        const SizedBox(height: 12),
        const G(child: Text('هذه الصفحة تسجّل صدقاتك لمتابعتها فقط، ولا تُجري أي دفع. الصدقة التطوعية تختلف عن الزكاة الواجبة، وحاسبة الزكاة في صفحة الصدقة.', style: TextStyle(fontSize: 12, color: Colors.grey, height: 1.6))),
      ]),
    );
  }
}
