part of 'main.dart';

// =====================================================================
// مدير المحتوى دون إنترنت (الميزة 10)
// يعرض فقط ما هو موجود فعلًا على الجهاز، ولا يدّعي توفر شيء دون إنترنت إلا لو كان كذلك:
//  - نص القرآن: مدمج في التطبيق (يعمل دون إنترنت).
//  - الأحاديث: مضمّنة وقت البناء أو محمّلة على الجهاز، ويمكن تحميلها وحذفها من هنا.
//  - الأذان المخصص وأصوات التنبيهات: ملفات على الجهاز، يمكن حذفها من هنا.
//  - صوت القرّاء والمحاضرات والقصص الصوتية: تُبثّ من الإنترنت ولا يوجد لها تحميل بعد.
// =====================================================================

String fmtBytes(int b) => b < 1024 ? '$b B' : (b < 1048576 ? '${(b / 1024).toStringAsFixed(0)} KB' : '${(b / 1048576).toStringAsFixed(1)} MB');

Future<int> dirSize(Directory d) async {
  var t = 0;
  try {
    if (!await d.exists()) return 0;
    await for (final e in d.list(recursive: true, followLinks: false)) {
      if (e is File) {
        try {
          t += await e.length();
        } catch (_) {}
      }
    }
  } catch (_) {}
  return t;
}

class OfflinePage extends StatefulWidget {
  const OfflinePage({super.key});
  @override
  State<OfflinePage> createState() => _OffS();
}

class _OffS extends State<OfflinePage> {
  bool loading = true;
  String? busy; // كتاب الحديث الجاري تحميله
  late String docs;
  final bundled = <String>{};
  final dl = <String, int>{}; // كتب محمّلة على الجهاز: الحجم
  final adhan = <File>[], voice = <File>[];
  int total = 0;

  Future<void> refresh() async {
    final d = (await getApplicationDocumentsDirectory()).path;
    final b = <String>{};
    try {
      final mf = await AssetManifest.loadFromAssetBundle(rootBundle);
      for (final a in mf.listAssets()) {
        if (a.startsWith('assets/data/hadith_') && a.endsWith('.json')) b.add(a.split('/').last.replaceFirst('hadith_', '').replaceFirst('.json', ''));
      }
    } catch (_) {}
    final m = <String, int>{};
    for (final k in SrchIndex.hadithBooks.keys) {
      final f = File('$d/data/hadith_$k.json');
      if (await f.exists()) m[k] = await f.length();
    }
    Future<List<File>> files(String sub) async {
      final dir = Directory('$d/$sub');
      if (!await dir.exists()) return [];
      return (await dir.list().toList()).whereType<File>().toList()..sort((x, y) => x.path.compareTo(y.path));
    }

    final a = await files('adhan'), v = await files('voice');
    final t = await dirSize(Directory('$d/data')) + await dirSize(Directory('$d/adhan')) + await dirSize(Directory('$d/voice'));
    if (!mounted) return;
    setState(() {
      docs = d;
      bundled
        ..clear()
        ..addAll(b);
      dl
        ..clear()
        ..addAll(m);
      adhan
        ..clear()
        ..addAll(a);
      voice
        ..clear()
        ..addAll(v);
      total = t;
      loading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    refresh();
  }

  void toast(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

  Future<void> download(String k) async {
    setState(() => busy = k);
    final l = await hadithDb(k);
    if (!mounted) return;
    setState(() => busy = null);
    if (l.isEmpty) toast('تعذّر التحميل، تأكد من اتصال الإنترنت ثم أعد المحاولة');
    await refresh();
  }

  Future<void> delBook(String k) async {
    final ok = await confirm('حذف ${SrchIndex.hadithBooks[k]} من الجهاز؟ يمكنك تحميله مرة أخرى بالإنترنت.');
    if (ok != true) return;
    try {
      await File('$docs/data/hadith_$k.json').delete();
    } catch (_) {}
    SrchIndex.hadith.remove(k);
    await refresh();
  }

  Future<void> delFile(File f, {bool adhanFile = false}) async {
    final ok = await confirm('حذف هذا الملف؟');
    if (ok != true) return;
    try {
      await f.delete();
    } catch (e) {
      toast('تعذّر الحذف: $e');
    }
    if (adhanFile && S.i.p.getString('adhanSound') == 'file:${f.path}') {
      S.i.set('adhanSound', '');
      reschedule();
    }
    await refresh();
  }

  Future<bool?> confirm(String msg) => showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(content: Text(msg), actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('إلغاء')),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('حذف')),
          ]));

  Widget chip(String t, bool ok) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: (ok ? green : Colors.orange).withOpacity(.2), borderRadius: BorderRadius.circular(10)),
      child: Text(t, style: TextStyle(fontSize: 11, color: ok ? (dk(context) ? const Color(0xFF7FE3C2) : green) : Colors.orange)));

  Widget fileRow(File f, {bool adhanFile = false}) {
    final name = f.path.split('/').last;
    return FutureBuilder<int>(
        future: f.length(),
        builder: (_, s) => ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(adhanFile ? name : (soundNames[name] ?? name), maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(s.hasData ? fmtBytes(s.data!) : '...'),
            trailing: IconButton(tooltip: 'حذف', icon: const Icon(Icons.delete_outline), onPressed: () => delFile(f, adhanFile: adhanFile))));
  }

  @override
  Widget build(BuildContext context) => pg(
      context,
      'المحتوى دون إنترنت',
      loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: refresh,
              child: ListView(padding: const EdgeInsets.fromLTRB(14, 4, 14, 24), children: [
                G(
                    child: Row(children: [
                  const Icon(Icons.storage_rounded, color: gold, size: 34),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('المساحة المستخدمة للمحتوى المحمّل', style: TextStyle(fontSize: 13, color: Colors.grey)),
                    Text(fmtBytes(total), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  ])),
                ])),
                secTitle('الأحاديث'),
                G(
                    child: Column(children: [
                  for (final e in SrchIndex.hadithBooks.entries)
                    ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(e.value),
                        subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: bundled.contains(e.key)
                                    ? chip('مضمّن في التطبيق • يعمل دون إنترنت', true)
                                    : (dl.containsKey(e.key) ? chip('محمّل على الجهاز • ${fmtBytes(dl[e.key]!)}', true) : chip('غير محمّل • يحتاج إنترنت', false)))),
                        trailing: busy == e.key
                            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 3))
                            : (bundled.contains(e.key)
                                ? null
                                : (dl.containsKey(e.key)
                                    ? IconButton(tooltip: 'حذف', icon: const Icon(Icons.delete_outline), onPressed: () => delBook(e.key))
                                    : IconButton(tooltip: 'تحميل', icon: const Icon(Icons.download_rounded, color: gold), onPressed: busy == null ? () => download(e.key) : null)))),
                ])),
                secTitle('الأذان المخصص'),
                G(child: adhan.isEmpty ? const Text('لا توجد ملفات أذان أضفتها بنفسك', style: TextStyle(color: Colors.grey)) : Column(children: [for (final f in adhan) fileRow(f, adhanFile: true)])),
                secTitle('أصوات التنبيهات المخصصة'),
                G(child: voice.isEmpty ? const Text('لا توجد أصوات تنبيه سجّلتها أو أضفتها', style: TextStyle(color: Colors.grey)) : Column(children: [for (final f in voice) fileRow(f)])),
                secTitle('حالة باقي المحتوى'),
                G(
                    child: Column(children: [
                  _offRow('نص القرآن الكريم', 'مدمج في التطبيق', true),
                  _offRow('الأذكار والأدعية وأسماء الله الحسنى', 'مدمجة في التطبيق', true),
                  _offRow('قصص الأنبياء والصحابة والسيرة (النصوص)', 'مدمجة في التطبيق', true),
                  _offRow('أوقات الصلاة والقبلة', 'تُحسب على الجهاز (تحتاج آخر موقع محفوظ)', true),
                  _offRow('تلاوات القرّاء وتعليم الأطفال', 'تُبثّ من الإنترنت، ولا يوجد تحميل لها بعد', false),
                  _offRow('المحاضرات والقصص الصوتية', 'تُبثّ من archive.org، ولا يوجد تحميل لها بعد', false),
                  _offRow('الترجمات', 'غير متوفرة في التطبيق حاليًا', false),
                ])),
                const SizedBox(height: 12),
                const G(child: Text('لا يُعرض هنا نموذج التسميع الصوتي لأن مكان حفظه تديره مكتبة خارجية ولم أتحقق منه.', style: TextStyle(fontSize: 12, color: Colors.grey, height: 1.6))),
              ])));
}

Widget _offRow(String t, String s, bool ok) => ListTile(
    dense: true,
    contentPadding: EdgeInsets.zero,
    leading: Icon(ok ? Icons.check_circle_rounded : Icons.cloud_outlined, color: ok ? green : Colors.orange),
    title: Text(t, style: const TextStyle(fontSize: 14)),
    subtitle: Text(s, style: const TextStyle(fontSize: 12)));
