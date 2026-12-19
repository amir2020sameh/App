part of 'main.dart';

// =====================================================================
// المساجد القريبة (الميزة 4)
// لا توجد خريطة مضمّنة ولا قائمة تلقائية بالمساجد: ذلك يحتاج مفتاح خرائط/Places API وحزمة خرائط،
// وهي إعدادات لم تُضَف بعد. بدلًا من ذلك:
//  - يفتح التطبيق تطبيق الخرائط على موقعك للبحث عن "مسجد" (يعمل فعليًا).
//  - البحث بنص (مدينة/حي) إذا رُفض إذن الموقع.
//  - مفضّلة محلية بإحداثيات حقيقية: تُحسب المسافة منك ويُفتح الاتجاه في الخرائط.
// =====================================================================

class MqFav {
  final String name;
  final double lat, lng;
  const MqFav(this.name, this.lat, this.lng);
  String get raw => '${name.replaceAll('|', ' ')}|$lat|$lng';
}

List<MqFav> mqFavs() {
  final out = <MqFav>[];
  for (final e in S.i.p.getStringList('mq_fav') ?? const <String>[]) {
    final p = e.split('|');
    if (p.length < 3) continue;
    final a = double.tryParse(p[1]), b = double.tryParse(p[2]);
    if (a == null || b == null) continue;
    out.add(MqFav(p[0], a, b));
  }
  return out;
}

Future<void> mqSave(List<MqFav> l) => S.i.p.setStringList('mq_fav', [for (final f in l) f.raw]);

Future<void> openUrl(BuildContext c, String u) async {
  try {
    if (await launchUrl(Uri.parse(u), mode: LaunchMode.externalApplication)) return;
  } catch (_) {}
  if (c.mounted) ScaffoldMessenger.of(c).showSnackBar(const SnackBar(content: Text('تعذّر فتح تطبيق الخرائط')));
}

class MosquesPage extends StatefulWidget {
  const MosquesPage({super.key});
  @override
  State<MosquesPage> createState() => _MqS();
}

class _MqS extends State<MosquesPage> {
  final q = TextEditingController(), nm = TextEditingController(), ll = TextEditingController();
  String? err;
  bool busy = false;

  @override
  void dispose() {
    q.dispose();
    nm.dispose();
    ll.dispose();
    super.dispose();
  }

  double? get lat => S.i.p.getDouble('lat');
  double? get lng => S.i.p.getDouble('lng');

  Future<bool> locate() async {
    setState(() {
      busy = true;
      err = null;
    });
    try {
      await coords();
      return true;
    } catch (e) {
      // نكمل بآخر موقع محفوظ إن وُجد
      if (lat != null && lng != null) return true;
      err = '$e';
      return false;
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> nearby() async {
    if (!await locate() || !mounted) return;
    final a = lat!, b = lng!;
    if (Platform.isAndroid) {
      try {
        if (await launchUrl(Uri.parse('geo:$a,$b?q=mosque'), mode: LaunchMode.externalApplication)) return;
      } catch (_) {}
    }
    if (mounted) await openUrl(context, 'https://www.google.com/maps/search/mosque/@$a,$b,15z');
  }

  Future<void> saveHere() async {
    final name = nm.text.trim();
    if (name.isEmpty) {
      setState(() => err = 'اكتب اسم المسجد أولًا');
      return;
    }
    if (!await locate()) return;
    final l = mqFavs()..add(MqFav(name, lat!, lng!));
    await mqSave(l);
    nm.clear();
    if (mounted) setState(() => err = null);
  }

  Future<void> saveCoords() async {
    final p = ll.text.split(RegExp(r'[,،\s]+')).where((e) => e.isNotEmpty).toList();
    final a = p.length == 2 ? double.tryParse(p[0]) : null, b = p.length == 2 ? double.tryParse(p[1]) : null;
    final name = nm.text.trim();
    if (a == null || b == null || a.abs() > 90 || b.abs() > 180 || name.isEmpty) {
      setState(() => err = 'اكتب الاسم والإحداثيات بصيغة: 30.0444, 31.2357');
      return;
    }
    final l = mqFavs()..add(MqFav(name, a, b));
    await mqSave(l);
    nm.clear();
    ll.clear();
    if (mounted) setState(() => err = null);
  }

  String dist(MqFav f) {
    if (lat == null || lng == null) return 'الموقع غير محدد';
    final d = Geolocator.distanceBetween(lat!, lng!, f.lat, f.lng);
    return d < 1000 ? '${d.round()} م' : '${(d / 1000).toStringAsFixed(1)} كم';
  }

  @override
  Widget build(BuildContext c) {
    final fav = mqFavs();
    return pg(
        c,
        'مساجد قريبة',
        ListView(padding: const EdgeInsets.all(14), children: [
          G(
              child: Column(children: [
            const Icon(Icons.place_rounded, color: gold, size: 40),
            const SizedBox(height: 8),
            Text(lat == null ? 'لم يُحدَّد موقعك بعد' : 'آخر موقع محفوظ: ${lat!.toStringAsFixed(3)}, ${lng!.toStringAsFixed(3)}', style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 10),
            FilledButton.icon(onPressed: busy ? null : nearby, icon: busy ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.map_rounded), label: const Text('ابحث عن مساجد قريبة في الخرائط')),
            if (err != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(err!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.redAccent))),
          ])),
          secTitle('بحث بالمنطقة (بدون إذن الموقع)'),
          Row(children: [
            Expanded(child: TextField(controller: q, decoration: const InputDecoration(hintText: 'اسم المدينة أو الحي'))),
            const SizedBox(width: 8),
            IconButton.filled(
                tooltip: 'بحث',
                onPressed: () {
                  final t = q.text.trim();
                  if (t.isNotEmpty) openUrl(c, 'https://www.google.com/maps/search/${Uri.encodeComponent('مسجد $t')}');
                },
                icon: const Icon(Icons.search_rounded)),
          ]),
          secTitle('مساجدي المفضّلة'),
          TextField(controller: nm, decoration: const InputDecoration(hintText: 'اسم المسجد')),
          const SizedBox(height: 8),
          TextField(controller: ll, textDirection: TextDirection.ltr, decoration: const InputDecoration(hintText: 'الإحداثيات (اختياري): 30.0444, 31.2357')),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: saveHere, icon: const Icon(Icons.my_location_rounded), label: const Text('حفظ موقعي الحالي'))),
            const SizedBox(width: 8),
            Expanded(child: OutlinedButton.icon(onPressed: saveCoords, icon: const Icon(Icons.add_location_alt_rounded), label: const Text('حفظ بالإحداثيات'))),
          ]),
          const SizedBox(height: 8),
          if (fav.isEmpty) const Padding(padding: EdgeInsets.all(16), child: Text('لا توجد مساجد محفوظة. احفظ موقعك وأنت في المسجد ليظهر هنا مع المسافة والاتجاهات.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey))),
          for (var i = 0; i < fav.length; i++)
            Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: G(
                    child: Row(children: [
                  const Icon(Icons.mosque_rounded, color: gold),
                  const SizedBox(width: 10),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(fav[i].name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)), Text('تبعد ${dist(fav[i])}', style: const TextStyle(fontSize: 12, color: Colors.grey))])),
                  IconButton(tooltip: 'الاتجاهات', icon: const Icon(Icons.directions_rounded), onPressed: () => openUrl(c, 'https://www.google.com/maps/dir/?api=1&destination=${fav[i].lat},${fav[i].lng}')),
                  IconButton(
                      tooltip: 'حذف',
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () async {
                        final l = mqFavs()..removeAt(i);
                        await mqSave(l);
                        if (mounted) setState(() {});
                      }),
                ]))),
          const SizedBox(height: 8),
          const Text('الخرائط تُفتح في تطبيق خارجي. العرض على خريطة داخل التطبيق وقائمة المساجد التلقائية يحتاجان مفتاح خرائط وحزمة خرائط لم تُضَف بعد.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.grey)),
        ]));
  }
}
