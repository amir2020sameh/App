part of 'main.dart';

// =====================================================================
// التقويم الإسلامي (الميزة 5): عرض هجري/ميلادي + المناسبات المتفق عليها
// التاريخ الهجري محسوب جدوليًا (hijriOf) وقد يختلف يومًا عن رؤية الهلال في بلدك.
// لم أدرج مناسبات مختلفًا في ثبوتها (كالمولد النبوي وليلة الإسراء) عمدًا.
// =====================================================================

const _calHead = ['السبت', 'الأحد', 'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة'];

// مناسبات اليوم الهجري (يوم، شهر)
List<String> eventsOn(int hd, int hm) {
  final out = <String>[];
  if (hm == 1 && hd == 1) out.add('رأس السنة الهجرية');
  if (hm == 1 && hd == 9) out.add('تاسوعاء');
  if (hm == 1 && hd == 10) out.add('عاشوراء');
  if (hm == 9 && hd == 1) out.add('أول أيام رمضان');
  if (hm == 9 && hd >= 21) out.add('العشر الأواخر من رمضان');
  if (hm == 10 && hd == 1) out.add('عيد الفطر');
  if (hm == 12 && hd >= 1 && hd <= 9) out.add('العشر الأوائل من ذي الحجة');
  if (hm == 12 && hd == 9) out.add('يوم عرفة');
  if (hm == 12 && hd == 10) out.add('عيد الأضحى');
  if (hm == 12 && hd >= 11 && hd <= 13) out.add('أيام التشريق');
  if (hm != 9 && hd >= 13 && hd <= 15) out.add('من الأيام البيض');
  return out;
}

// أول يوم في الشهر الهجري الذي يقع فيه التاريخ d
DateTime hijriFirst(DateTime d) {
  final h = hijriOf(d);
  return DateTime(d.year, d.month, d.day - (h.$1 - 1));
}

DateTime hijriNextFirst(DateTime first) {
  var d = DateTime(first.year, first.month, first.day + 29);
  for (var i = 0; i < 3 && hijriOf(d).$1 != 1; i++) {
    d = DateTime(d.year, d.month, d.day + 1);
  }
  return d;
}

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});
  @override
  State<CalendarPage> createState() => _CalS();
}

class _CalS extends State<CalendarPage> {
  bool hijriView = true;
  late DateTime today = dOnly(DateTime.now());
  late DateTime anchor = hijriFirst(today); // أول يوم من الشهر المعروض (بحسب نوع العرض)
  late DateTime sel = today;

  void toggle(bool h) {
    setState(() {
      hijriView = h;
      anchor = h ? hijriFirst(sel) : DateTime(sel.year, sel.month, 1);
    });
  }

  void step(int dir) {
    setState(() {
      if (hijriView) {
        if (dir > 0) {
          anchor = hijriNextFirst(anchor);
        } else {
          anchor = hijriFirst(DateTime(anchor.year, anchor.month, anchor.day - 1));
        }
      } else {
        anchor = DateTime(anchor.year, anchor.month + dir, 1);
      }
    });
  }

  List<DateTime> monthDays() {
    if (!hijriView) {
      final dim = DateTime(anchor.year, anchor.month + 1, 0).day;
      return [for (var i = 1; i <= dim; i++) DateTime(anchor.year, anchor.month, i)];
    }
    final out = <DateTime>[];
    var d = anchor;
    do {
      out.add(d);
      d = DateTime(d.year, d.month, d.day + 1);
    } while (hijriOf(d).$1 != 1 && out.length < 31);
    return out;
  }

  String title() {
    if (!hijriView) return '${monthNames[anchor.month - 1]} ${anchor.year}';
    final h = hijriOf(anchor);
    return '${hMonths[h.$2 - 1]} ${h.$3} هـ';
  }

  String fullDate(DateTime d) {
    final h = hijriOf(d);
    return '${dayNames[d.weekday - 1]} ${d.day} ${monthNames[d.month - 1]} ${d.year} م  •  ${h.$1} ${hMonths[h.$2 - 1]} ${h.$3} هـ';
  }

  // أقرب المناسبات القادمة (بدون الأيام البيض حتى لا تزدحم القائمة)
  List<(String, DateTime)> upcoming() {
    final out = <(String, DateTime)>[];
    String? prev;
    for (var i = 0; i < 400 && out.length < 6; i++) {
      final d = DateTime(today.year, today.month, today.day + i);
      final h = hijriOf(d);
      final ev = eventsOn(h.$1, h.$2).where((e) => e != 'من الأيام البيض' && e != 'العشر الأواخر من رمضان' && e != 'العشر الأوائل من ذي الحجة').toList();
      if (ev.isEmpty) {
        prev = null;
        continue;
      }
      final first = ev.first;
      if (first == prev) continue; // أيام التشريق مثلًا: نعرض أولها فقط
      prev = first;
      out.add((first, d));
    }
    return out;
  }

  Widget cell(DateTime d, double w) {
    final h = hijriOf(d);
    final ev = eventsOn(h.$1, h.$2);
    final isSel = d == sel, isToday = d == today;
    final big = hijriView ? '${h.$1}' : '${d.day}';
    final small = hijriView ? '${d.day}' : '${h.$1}';
    return Semantics(
        label: fullDate(d) + (ev.isEmpty ? '' : '، ${ev.join('، ')}'),
        button: true,
        child: GestureDetector(
            onTap: () => setState(() => sel = d),
            child: Container(
                width: w,
                height: w * 1.05,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: isSel ? gold.withOpacity(.3) : (ev.isNotEmpty ? gold.withOpacity(.10) : Colors.transparent),
                    border: isToday ? Border.all(color: gold, width: 1.6) : null),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(big, style: TextStyle(fontSize: 16, fontWeight: isToday ? FontWeight.bold : FontWeight.w500)),
                  Text(small, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                  SizedBox(height: 6, child: ev.isEmpty ? null : Center(child: Container(width: 5, height: 5, decoration: const BoxDecoration(color: gold, shape: BoxShape.circle)))),
                ]))));
  }

  @override
  Widget build(BuildContext context) {
    final days = monthDays();
    final lead = (days.first.weekday + 1) % 7; // الأسبوع يبدأ بالسبت
    final sh = hijriOf(sel);
    final ev = eventsOn(sh.$1, sh.$2);
    final fasts = noFast(sh.$1, sh.$2)
        ? <String>[]
        : [for (final t in fastTypes) if (t.id != 'rajab_all' && t.match(sel, sh.$1, sh.$2)) t.title];
    final up = upcoming();
    return pg(
      context,
      'التقويم الإسلامي',
      ListView(padding: const EdgeInsets.fromLTRB(14, 4, 14, 24), children: [
        Center(
            child: SegmentedButton<bool>(
                segments: const [ButtonSegment(value: true, label: Text('هجري')), ButtonSegment(value: false, label: Text('ميلادي'))],
                selected: {hijriView},
                onSelectionChanged: (s) => toggle(s.first))),
        const SizedBox(height: 12),
        G(
            child: Column(children: [
          Row(children: [
            IconButton(tooltip: 'الشهر السابق', icon: const Icon(Icons.chevron_right_rounded), onPressed: () => step(-1)),
            Expanded(child: Text(title(), textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            IconButton(tooltip: 'الشهر التالي', icon: const Icon(Icons.chevron_left_rounded), onPressed: () => step(1)),
          ]),
          LayoutBuilder(builder: (ctx, bc) {
            final w = (bc.maxWidth - 6 * 4) / 7;
            return Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                for (final n in _calHead) SizedBox(width: w, child: FittedBox(fit: BoxFit.scaleDown, child: Text(n, style: const TextStyle(fontSize: 11, color: Colors.grey)))),
              ]),
              const SizedBox(height: 6),
              Wrap(spacing: 4, runSpacing: 4, children: [
                for (var i = 0; i < lead; i++) SizedBox(width: w, height: w * 1.05),
                for (final d in days) cell(d, w),
              ]),
            ]);
          }),
          const SizedBox(height: 8),
          TextButton.icon(
              onPressed: () => setState(() {
                    sel = today;
                    anchor = hijriView ? hijriFirst(today) : DateTime(today.year, today.month, 1);
                  }),
              icon: const Icon(Icons.today_rounded),
              label: const Text('اليوم')),
        ])),
        secTitle('اليوم المحدد'),
        G(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(fullDate(sel), style: const TextStyle(fontWeight: FontWeight.bold)),
          if (ev.isNotEmpty) ...[const SizedBox(height: 8), for (final e in ev) Text('• $e', style: const TextStyle(color: gold, fontWeight: FontWeight.w600))],
          if (noFast(sh.$1, sh.$2)) ...[const SizedBox(height: 8), const Text('يحرم صيام هذا اليوم', style: TextStyle(color: Colors.redAccent))],
          if (fasts.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Text('صيام مشروع في هذا اليوم:', style: TextStyle(fontSize: 12, color: Colors.grey)),
            for (final f in fasts) Text('• $f', style: const TextStyle(fontSize: 13)),
          ],
          if (ev.isEmpty && fasts.isEmpty && !noFast(sh.$1, sh.$2)) const Padding(padding: EdgeInsets.only(top: 6), child: Text('لا توجد مناسبة مسجّلة في هذا اليوم', style: TextStyle(fontSize: 12, color: Colors.grey))),
        ])),
        if (up.isNotEmpty) secTitle('المناسبات القادمة'),
        for (final u in up)
          Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: G(
                  onTap: () => setState(() {
                        sel = u.$2;
                        anchor = hijriView ? hijriFirst(u.$2) : DateTime(u.$2.year, u.$2.month, 1);
                      }),
                  pad: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(children: [
                    const Icon(Icons.event_rounded, color: gold),
                    const SizedBox(width: 12),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(u.$1, style: const TextStyle(fontWeight: FontWeight.bold)), Text(fullDate(u.$2), style: const TextStyle(fontSize: 11, color: Colors.grey))])),
                    Text(u.$2 == today ? 'اليوم' : 'بعد ${u.$2.difference(today).inDays} يوم', style: const TextStyle(color: gold, fontSize: 12)),
                  ]))),
        const SizedBox(height: 14),
        const G(
            child: Text(
                'تنبيه: التاريخ الهجري هنا محسوب حسابيًا (جدوليًا) وقد يختلف يومًا عن إعلان الجهة الرسمية في بلدك برؤية الهلال. اعتمد إعلان دار الإفتاء أو الجهة المختصة لبداية رمضان والعيدين. لم تُدرج مناسبات اختلف العلماء في ثبوتها (كالمولد النبوي وليلة الإسراء).',
                style: TextStyle(fontSize: 12, color: Colors.grey, height: 1.6))),
      ]),
    );
  }
}
