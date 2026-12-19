part of 'main.dart';

// =====================================================================
// وضع العائلة (الميزة 8)
// - ملفات أفراد منفصلة (بالغ/طفل) وأهداف يومية لكل فرد وتتبّع فردي لآخر 7 أيام.
// - تحدّي أسبوعي مشترك يُسجّله كل فرد بنفسه.
// - الطفل: اختبار أسئلة المستوى السهل + الوصول لصفحة تعليم الأطفال الموجودة.
// - ضبط الوالدين: رمز PIN اختياري يمنع إضافة/حذف الملفات وتغيير التحدي.
//   تنبيه: الرمز يُحفظ محليًا كقفل خصوصية بسيط وليس تشفيرًا. التخزين الآمن يحتاج حزمة flutter_secure_storage.
// - بيانات الأفراد كلها على الجهاز ولا تُرسل لأي مكان.
// =====================================================================

const fmTasks = ['الصلوات الخمس', 'أذكار الصباح', 'أذكار المساء', 'ورد القرآن', 'بر الوالدين'];
const fmEmojis = ['👨', '👩', '👦', '👧', '🧒', '👴', '👵'];
const fmChallenges = [
  'قراءة صفحة من القرآن يوميًا لكل فرد',
  'المحافظة على أذكار الصباح والمساء',
  'الحضور لصلاة الفجر أو قضاؤها فور الاستيقاظ',
  'صدقة يومية ولو يسيرة من كل فرد',
];

class FmP {
  final String id, name, emoji;
  final bool kid;
  const FmP(this.id, this.name, this.emoji, this.kid);
  String get raw => '$id|${name.replaceAll('|', ' ')}|$emoji|${kid ? 1 : 0}';
}

List<FmP> fmProfiles() {
  final out = <FmP>[];
  for (final e in S.i.p.getStringList('fm_profiles') ?? const <String>[]) {
    final p = e.split('|');
    if (p.length < 4) continue;
    out.add(FmP(p[0], p[1], p[2], p[3] == '1'));
  }
  return out;
}

Future<void> fmSave(List<FmP> l) => S.i.p.setStringList('fm_profiles', [for (final f in l) f.raw]);

Set<int> fmDone(String id, DateTime d) =>
    (S.i.p.getString('fm_${id}_${dayKey(d)}') ?? '').split(',').where((e) => e.isNotEmpty).map(int.parse).toSet();

Future<void> fmToggle(String id, DateTime d, int t) async {
  final s = fmDone(id, d);
  s.contains(t) ? s.remove(t) : s.add(t);
  await S.i.p.setString('fm_${id}_${dayKey(d)}', s.join(','));
}

double fmFrac(String id, DateTime d) => fmDone(id, d).length / fmTasks.length;

bool fmChalDone(String id, DateTime d) => S.i.b('fmc_${id}_${dayKey(d)}', false);

// رمز الوالدين
Future<bool> fmPin(BuildContext c) async {
  final pin = S.i.p.getString('fm_pin') ?? '';
  if (pin.isEmpty) return true;
  final tc = TextEditingController();
  final ok = await showDialog<bool>(
      context: c,
      builder: (d) => AlertDialog(
            title: const Text('رمز الوالدين'),
            content: TextField(controller: tc, keyboardType: TextInputType.number, obscureText: true, maxLength: 4, autofocus: true, decoration: const InputDecoration(hintText: '4 أرقام')),
            actions: [
              TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('إلغاء')),
              FilledButton(onPressed: () => Navigator.pop(d, tc.text == pin), child: const Text('تأكيد')),
            ],
          ));
  final typed = tc.text;
  tc.dispose();
  if (ok == false && c.mounted && typed.isNotEmpty) ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('الرمز غير صحيح')));
  return ok ?? false;
}

class FamilyPage extends StatefulWidget {
  const FamilyPage({super.key});
  @override
  State<FamilyPage> createState() => _FamS();
}

class _FamS extends State<FamilyPage> {
  Future<void> add() async {
    if (!await fmPin(context) || !mounted) return;
    final nc = TextEditingController();
    var kid = false, em = fmEmojis[0];
    final ok = await showDialog<bool>(
        context: context,
        builder: (d) => StatefulBuilder(
            builder: (d, ss) => AlertDialog(
                  title: const Text('إضافة فرد'),
                  content: Column(mainAxisSize: MainAxisSize.min, children: [
                    TextField(controller: nc, decoration: const InputDecoration(hintText: 'الاسم')),
                    const SizedBox(height: 8),
                    Wrap(spacing: 6, children: [for (final e in fmEmojis) ChoiceChip(label: Text(e), selected: em == e, onSelected: (_) => ss(() => em = e))]),
                    SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('ملف طفل'), value: kid, onChanged: (v) => ss(() => kid = v)),
                  ]),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('إلغاء')),
                    FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('إضافة')),
                  ],
                )));
    final name = nc.text.trim();
    nc.dispose();
    if (ok != true || name.isEmpty) return;
    final l = fmProfiles()..add(FmP('${DateTime.now().millisecondsSinceEpoch}', name, em, kid));
    await fmSave(l);
    if (mounted) setState(() {});
  }

  Future<void> settings() async {
    if (!await fmPin(context) || !mounted) return;
    final c = context;
    await showModalBottomSheet(
        context: c,
        builder: (d) => SafeArea(
                child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(12), children: [
              const Text('تحدّي الأسبوع العائلي', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              for (var i = 0; i < fmChallenges.length; i++)
                RadioListTile<int>(
                    title: Text(fmChallenges[i]),
                    value: i,
                    groupValue: S.i.n('fm_chal', -1),
                    onChanged: (v) {
                      S.i.p.setInt('fm_chal', v!);
                      S.i.p.setString('fm_chal_start', dayKey(DateTime.now()));
                      Navigator.pop(d);
                    }),
              const Divider(),
              ListTile(
                  leading: const Icon(Icons.lock_rounded),
                  title: Text((S.i.p.getString('fm_pin') ?? '').isEmpty ? 'تفعيل رمز الوالدين' : 'تغيير/إلغاء رمز الوالدين'),
                  onTap: () async {
                    Navigator.pop(d);
                    await setPin();
                  }),
            ])));
    if (mounted) setState(() {});
  }

  Future<void> setPin() async {
    final tc = TextEditingController();
    final r = await showDialog<String>(
        context: context,
        builder: (d) => AlertDialog(
              title: const Text('رمز الوالدين (4 أرقام)'),
              content: TextField(controller: tc, keyboardType: TextInputType.number, maxLength: 4, decoration: const InputDecoration(hintText: 'اتركه فارغًا لإلغاء الرمز')),
              actions: [
                TextButton(onPressed: () => Navigator.pop(d), child: const Text('إلغاء')),
                FilledButton(onPressed: () => Navigator.pop(d, tc.text), child: const Text('حفظ')),
              ],
            ));
    tc.dispose();
    if (r == null) return;
    if (r.isNotEmpty && !RegExp(r'^\d{4}$').hasMatch(r)) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الرمز يجب أن يكون 4 أرقام')));
      return;
    }
    await S.i.p.setString('fm_pin', r);
  }

  @override
  Widget build(BuildContext c) {
    final ps = fmProfiles(), now = DateTime.now(), ch = S.i.n('fm_chal', -1);
    return Stack(children: [
      pg(
          c,
          'وضع العائلة',
          ps.isEmpty
              ? Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.family_restroom_rounded, size: 60, color: gold),
                  const SizedBox(height: 10),
                  const Text('أضف أفراد عائلتك لمتابعة عبادة كل فرد', textAlign: TextAlign.center, style: TextStyle(fontSize: 18)),
                  const SizedBox(height: 14),
                  FilledButton.icon(onPressed: add, icon: const Icon(Icons.person_add_rounded), label: const Text('إضافة فرد')),
                ])))
              : ListView(padding: const EdgeInsets.fromLTRB(14, 6, 14, 90), children: [
                  if (ch >= 0) G(color: gold.withOpacity(.16), child: Row(children: [const Icon(Icons.flag_rounded, color: gold), const SizedBox(width: 10), Expanded(child: Text('تحدّي الأسبوع: ${fmChallenges[ch.clamp(0, fmChallenges.length - 1).toInt()]}', style: const TextStyle(fontSize: 15)))])),
                  const SizedBox(height: 10),
                  for (final p in ps)
                    Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: G(
                            onTap: () async {
                              await pushPage(c, MemberPage(p));
                              if (mounted) setState(() {});
                            },
                            child: Row(children: [
                              Text(p.emoji, style: const TextStyle(fontSize: 34)),
                              const SizedBox(width: 12),
                              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(p.name, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)), Text(p.kid ? 'طفل' : 'بالغ', style: const TextStyle(fontSize: 12, color: Colors.grey))])),
                              Ring(fmFrac(p.id, now), size: 64, label: 'إنجاز ${p.name} اليوم'),
                            ]))),
                ]),
          a: [IconButton(tooltip: 'الإعدادات وضبط الوالدين', icon: const Icon(Icons.tune_rounded), onPressed: settings)]),
      if (ps.isNotEmpty) Positioned(left: 16, bottom: 20, child: FloatingActionButton.extended(onPressed: add, icon: const Icon(Icons.person_add_rounded), label: const Text('إضافة فرد'))),
    ]);
  }
}

class MemberPage extends StatefulWidget {
  final FmP p;
  const MemberPage(this.p, {super.key});
  @override
  State<MemberPage> createState() => _MbS();
}

class _MbS extends State<MemberPage> {
  FmP get p => widget.p;

  Future<void> del() async {
    if (!await fmPin(context) || !mounted) return;
    final ok = await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
              title: Text('حذف ${p.name}؟'),
              content: const Text('سيُحذف الملف وسجلّه من هذا الجهاز.'),
              actions: [TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('إلغاء')), FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('حذف'))],
            ));
    if (ok != true) return;
    final l = fmProfiles()..removeWhere((e) => e.id == p.id);
    await fmSave(l);
    for (final k in S.i.p.getKeys().where((k) => k.startsWith('fm_${p.id}_') || k.startsWith('fmc_${p.id}_') || k == 'fm_mem_${p.id}').toList()) {
      await S.i.p.remove(k);
    }
    if (mounted) Navigator.pop(context);
  }

  void startKidQuiz() {
    final pool = qzAll.where((q) => q.lvl == 0).toList()..shuffle();
    pushPage(context, QuizRun(pool.take(5).toList(), 'اختبار ${p.name}')).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext c) {
    final now = DateTime.now(), done = fmDone(p.id, now), ch = S.i.n('fm_chal', -1);
    final week = [for (var i = 6; i >= 0; i--) addDaysV(now, -i)];
    final mem = S.i.n('fm_mem_${p.id}', 0);
    return pg(
        c,
        '${p.emoji} ${p.name}',
        ListView(padding: const EdgeInsets.all(14), children: [
          secTitle('أهداف اليوم'),
          for (var i = 0; i < fmTasks.length; i++)
            CheckboxListTile(
                value: done.contains(i),
                title: Text(fmTasks[i], style: const TextStyle(fontSize: 17)),
                onChanged: (_) async {
                  await fmToggle(p.id, now, i);
                  if (S.i.b('vib', true)) HapticFeedback.selectionClick();
                  if (mounted) setState(() {});
                }),
          if (ch >= 0) ...[
            secTitle('تحدّي الأسبوع'),
            CheckboxListTile(
                value: fmChalDone(p.id, now),
                title: Text(fmChallenges[ch.clamp(0, fmChallenges.length - 1).toInt()]),
                onChanged: (v) {
                  S.i.set('fmc_${p.id}_${dayKey(now)}', v ?? false);
                  setState(() {});
                }),
          ],
          secTitle('آخر 7 أيام'),
          SizedBox(
              height: 120,
              child: Row(crossAxisAlignment: CrossAxisAlignment.end, mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
                for (final d in week)
                  Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                    TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: fmFrac(p.id, d)),
                        duration: const Duration(milliseconds: 500),
                        builder: (_, v, __) => Container(width: 22, height: 6 + 70 * v, decoration: BoxDecoration(color: gold, borderRadius: BorderRadius.circular(8)))),
                    const SizedBox(height: 4),
                    Text(dayNames[d.weekday - 1].substring(0, 3), style: const TextStyle(fontSize: 10)),
                  ]),
              ])),
          Center(child: Text('أيام متتالية بإنجاز 60% فأكثر: ${streakOf((d) => fmFrac(p.id, d) >= .6)}', style: const TextStyle(fontSize: 13, color: Colors.grey))),
          secTitle('تعلّم القرآن'),
          G(
              child: Row(children: [
            Expanded(child: Text('آيات محفوظة (تسجيل يدوي): $mem', style: const TextStyle(fontSize: 16))),
            IconButton(onPressed: mem > 0 ? () => setState(() => S.i.p.setInt('fm_mem_${p.id}', mem - 1)) : null, icon: const Icon(Icons.remove_circle_outline_rounded)),
            IconButton(onPressed: () => setState(() => S.i.p.setInt('fm_mem_${p.id}', mem + 1)), icon: const Icon(Icons.add_circle_outline_rounded)),
          ])),
          if (p.kid) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(onPressed: () => pushPage(c, const KidsPage()), icon: const Icon(Icons.child_care_rounded), label: const Text('تعليم الأطفال: السور والتكرار')),
            const SizedBox(height: 8),
            FilledButton.icon(onPressed: startKidQuiz, icon: const Icon(Icons.quiz_rounded), label: const Text('اختبار الأطفال (أسئلة سهلة)')),
          ],
          const SizedBox(height: 16),
          TextButton.icon(onPressed: del, icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent), label: const Text('حذف هذا الملف', style: TextStyle(color: Colors.redAccent))),
        ]));
  }
}
