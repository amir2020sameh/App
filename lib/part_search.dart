part of 'main.dart';

// =====================================================================
// البحث الموحّد: القرآن، الأذكار والأدعية، الأحاديث، القصص والسيرة والصحابة، ويومياتي
// البحث يتجاهل التشكيل ويوحّد الهمزات (أ إ آ ٱ) والياء/الألف المقصورة والتاء المربوطة.
// أحاديث البخاري ومسلم تُبحث فقط عند اختيار فلتر "الأحاديث" (ملفاتها كبيرة وقد تحتاج تحميلًا أول مرة).
// =====================================================================

final _srchMarks = RegExp('[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED\u0640]');
final _srchHamza = RegExp('[أإآٱ]');

String srchNorm(String s) => s.replaceAll(_srchMarks, '').replaceAll(_srchHamza, 'ا').replaceAll('ى', 'ي').replaceAll('ة', 'ه');

class SrchHit {
  final String kind, title, snippet;
  final bool quranText;
  final void Function(BuildContext) open;
  const SrchHit(this.kind, this.title, this.snippet, this.open, {this.quranText = false});
}

class SrchIndex {
  static List<String>? quranNorm;
  static final hadith = <String, (List<dynamic>, List<String>)>{};
  static const hadithBooks = {'nawawi': 'الأربعون النووية', 'qudsi': 'الأحاديث القدسية', 'bukhari': 'صحيح البخاري', 'muslim': 'صحيح مسلم'};

  static List<String> quranIdx() {
    final c = quranNorm;
    if (c != null) return c;
    final out = <String>[];
    for (var s = 1; s <= 114; s++) {
      for (var v = 1; v <= quran.getVerseCount(s); v++) {
        out.add(srchNorm(quran.getVerse(s, v)));
      }
    }
    return quranNorm = out;
  }

  static Future<(List<dynamic>, List<String>)> book(String id) async {
    final h = hadith[id];
    if (h != null) return h;
    final l = (await hadithDb(id)).where((e) => (e[1] as String).isNotEmpty).toList();
    final r = (l, l.map((e) => srchNorm(e[1] as String)).toList());
    if (l.isNotEmpty) hadith[id] = r;
    return r;
  }
}

String _snip(String t) {
  final s = t.replaceAll(RegExp(r'\s+'), ' ').trim();
  return s.length > 130 ? '${s.substring(0, 130)}…' : s;
}

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SrS();
}

class _SrS extends State<SearchPage> {
  static const filters = ['الكل', 'القرآن', 'الأذكار والأدعية', 'الأحاديث', 'القصص والسيرة', 'محفوظاتي'];
  Timer? deb;
  int f = 0, token = 0;
  String q = '';
  bool busy = false, hadithMissing = false, more = false;
  List<SrchHit> hits = [];

  @override
  void dispose() {
    deb?.cancel();
    super.dispose();
  }

  void changed(String v) {
    q = v;
    deb?.cancel();
    deb = Timer(const Duration(milliseconds: 350), run);
  }

  Future<void> run() async {
    final my = ++token;
    final nq = srchNorm(q.trim());
    if (nq.length < 2) {
      if (mounted) setState(() { hits = []; busy = false; more = false; hadithMissing = false; });
      return;
    }
    setState(() => busy = true);
    await Future<void>.delayed(const Duration(milliseconds: 10)); // أفسح للواجهة أن ترسم مؤشر التحميل
    final out = <SrchHit>[];
    var many = false, hMissing = false;

    if (f == 0 || f == 1) {
      final idx = SrchIndex.quranIdx();
      var n = 0;
      for (var i = 0; i < idx.length; i++) {
        if (!idx[i].contains(nq)) continue;
        if (n >= 40) {
          many = true;
          break;
        }
        n++;
        final a = ayahOfIndex(i);
        out.add(SrchHit('القرآن', 'سورة ${quran.getSurahNameArabic(a.$1)} — آية ${a.$2}', quran.getVerse(a.$1, a.$2, verseEndSymbol: true), (c) => Navigator.push(c, MaterialPageRoute(builder: (_) => MushafPage(quran.getPageNumber(a.$1, a.$2)))), quranText: true));
      }
    }

    if (f == 0 || f == 2) {
      var n = 0;
      for (final e in sections.entries) {
        if (n >= 30) break;
        String? sn0;
        if (srchNorm(e.key).contains(nq)) {
          sn0 = 'القسم: ${e.key}';
        } else {
          for (final z in e.value) {
            if (srchNorm(z.text).contains(nq)) {
              sn0 = z.text;
              break;
            }
          }
        }
        if (sn0 == null) continue;
        n++;
        final title = e.key;
        out.add(SrchHit('الأذكار والأدعية', title, _snip(sn0), (c) => Navigator.push(c, MaterialPageRoute(builder: (_) => Adhkar(title)))));
      }
    }

    if (f == 0 || f == 3) {
      final books = f == 3 ? SrchIndex.hadithBooks.keys.toList() : ['nawawi', 'qudsi'];
      var n = 0, loaded = 0;
      for (final b in books) {
        final d = await SrchIndex.book(b);
        if (my != token) return;
        if (d.$1.isNotEmpty) loaded++;
        final bn = SrchIndex.hadithBooks[b]!;
        for (var i = 0; i < d.$2.length; i++) {
          if (!d.$2[i].contains(nq)) continue;
          if (n >= 40) {
            many = true;
            break;
          }
          n++;
          final h = d.$1[i];
          out.add(SrchHit('الأحاديث', '$bn — ${h[0]}', _snip('${h[1]}'), (c) => showHadith(c, bn, h)));
        }
      }
      if (loaded == 0) hMissing = true;
    }

    if (f == 0 || f == 4) {
      var n = 0;
      for (final s in stories) {
        if (n < 20 && (srchNorm(s.$1).contains(nq) || srchNorm(s.$2).contains(nq))) {
          n++;
          out.add(SrchHit('قصص الأنبياء', s.$1, _snip(s.$2), (c) => Navigator.push(c, MaterialPageRoute(builder: (_) => StoryPage(s.$1, s.$2)))));
        }
      }
      for (final s in sahaba) {
        if (n < 40 && (srchNorm(s.$1).contains(nq) || srchNorm(s.$2).contains(nq))) {
          n++;
          out.add(SrchHit('قصص الصحابة', s.$1, _snip(s.$2), (c) => Navigator.push(c, MaterialPageRoute(builder: (_) => SahabiPage(s.$1, s.$2)))));
        }
      }
      for (var i = 0; i < seerah.length; i++) {
        final s = seerah[i], k = i;
        if (n < 60 && (srchNorm(s.$1).contains(nq) || srchNorm(s.$2).contains(nq))) {
          n++;
          out.add(SrchHit('السيرة النبوية', s.$1, _snip(s.$2), (c) => Navigator.push(c, MaterialPageRoute(builder: (_) => SeerahStory(k)))));
        }
      }
    }

    if (f == 0 || f == 5) {
      for (final e in jrLoad()) {
        if (srchNorm('${e['t'] ?? ''} ${e['x'] ?? ''} ${e['v'] ?? ''}').contains(nq)) {
          final c0 = (((e['c'] as int?) ?? 0).clamp(0, jrCats.length - 1)).toInt();
          out.add(SrchHit('يومياتي', '${jrCats[c0].$1}${'${e['t'] ?? ''}'.isEmpty ? '' : ' — ${e['t']}'}', _snip('${e['x'] ?? e['v'] ?? ''}'), (c) => Navigator.push(c, MaterialPageRoute(builder: (_) => const JournalPage()))));
        }
      }
    }

    if (!mounted || my != token) return;
    setState(() {
      hits = out;
      busy = false;
      more = many;
      hadithMissing = hMissing;
    });
  }

  @override
  Widget build(BuildContext context) {
    String? last;
    return pg(
      context,
      'البحث',
      Column(children: [
        Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
            child: TextField(
                autofocus: true,
                onChanged: changed,
                textInputAction: TextInputAction.search,
                onSubmitted: (v) {
                  q = v;
                  run();
                },
                decoration: InputDecoration(hintText: 'ابحث في القرآن والأذكار والأحاديث والقصص...', prefixIcon: const Icon(Icons.search), filled: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none)))),
        SizedBox(
            height: 46,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 10), children: [
              for (var i = 0; i < filters.length; i++)
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                        label: Text(filters[i]),
                        selected: f == i,
                        onSelected: (_) {
                          setState(() => f = i);
                          run();
                        })),
            ])),
        if (busy) const LinearProgressIndicator(minHeight: 3),
        if (hadithMissing && (f == 0 || f == 3))
          const Padding(padding: EdgeInsets.fromLTRB(16, 6, 16, 0), child: Text('بيانات الأحاديث غير متاحة الآن: افتح صفحة الأحاديث مرة مع الإنترنت لتحميلها.', style: TextStyle(fontSize: 12, color: Colors.orangeAccent))),
        if (f == 0) const Padding(padding: EdgeInsets.fromLTRB(16, 6, 16, 0), child: Text('"الكل" يشمل الأربعين النووية والأحاديث القدسية فقط، ولبحث البخاري ومسلم اختر "الأحاديث".', style: TextStyle(fontSize: 11, color: Colors.grey))),
        Expanded(
            child: hits.isEmpty
                ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(srchNorm(q.trim()).length < 2 ? 'اكتب حرفين على الأقل' : (busy ? '' : 'لا نتائج'), style: const TextStyle(color: Colors.grey))))
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 6, 12, 24),
                    itemCount: hits.length + (more ? 1 : 0),
                    itemBuilder: (_, i) {
                      if (i == hits.length) return const Padding(padding: EdgeInsets.all(12), child: Text('عُرضت أول 40 نتيجة، ضيّق البحث لنتائج أدق.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)));
                      final h = hits[i];
                      final head = h.kind != last;
                      last = h.kind;
                      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        if (head) Padding(padding: const EdgeInsets.fromLTRB(4, 12, 4, 6), child: Text(h.kind, style: const TextStyle(color: gold, fontWeight: FontWeight.bold))),
                        Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: G(
                                onTap: () => h.open(context),
                                pad: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(h.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                  const SizedBox(height: 4),
                                  Text(h.snippet, maxLines: h.quranText ? 4 : 3, overflow: TextOverflow.ellipsis, style: h.quranText ? const TextStyle(fontFamily: 'QuranFont', fontSize: 22, height: 2) : const TextStyle(fontSize: 13, height: 1.6)),
                                ]))),
                      ]);
                    })),
      ]),
    );
  }
}
