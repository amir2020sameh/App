part of 'main.dart';

// =====================================================================
// المساجد القريبة (الميزة 4) — خريطة داخل التطبيق
// - الخريطة: مربعات OpenStreetMap عبر flutter_map (بدون مفتاح API).
// - المساجد: استعلام Overpass API عن amenity=place_of_worship + religion=muslim حول الموقع.
//   البيانات يغذّيها متطوعو OpenStreetMap، فقد تنقص أو تتأخر في بعض المناطق.
// - البحث بنص المدينة: Nominatim (OpenStreetMap) كبديل عند رفض إذن الموقع.
// - المفضّلة محلية، وتُضاف بالضغط المطوّل على الخريطة أو من بطاقة المسجد المحدد.
// - الاتجاهات تُفتح في تطبيق الخرائط الخارجي.
// سياسة OSM تقتضي استخدامًا معقولًا للمربعات والخوادم العامة؛ للاستخدام الكثيف اعتمد مزوّد مربعات خاصًا.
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

class Mq {
  final String name;
  final double lat, lng;
  double dist;
  Mq(this.name, this.lat, this.lng, this.dist);
}

Future<String> _mqHttp(String url, {String? post}) async {
  final hc = HttpClient()
    ..connectionTimeout = const Duration(seconds: 15)
    ..userAgent = 'MuslimApp/1.0 (Flutter)';
  try {
    final rq = post == null ? await hc.getUrl(Uri.parse(url)) : await hc.postUrl(Uri.parse(url));
    if (post != null) {
      rq.headers.contentType = ContentType('application', 'x-www-form-urlencoded', charset: 'utf-8');
      rq.write(post);
    }
    final rs = await rq.close().timeout(const Duration(seconds: 35));
    if (rs.statusCode != 200) throw 'رمز الاستجابة ${rs.statusCode}';
    return await rs.transform(utf8.decoder).join();
  } finally {
    hc.close();
  }
}

Future<List<Mq>> mqFetch(double lat, double lng, int radius) async {
  final q = '[out:json][timeout:25];nwr["amenity"="place_of_worship"]["religion"="muslim"](around:$radius,$lat,$lng);out center 80;';
  final j = jsonDecode(await _mqHttp('https://overpass-api.de/api/interpreter', post: 'data=${Uri.encodeQueryComponent(q)}')) as Map;
  final out = <Mq>[];
  for (final e in (j['elements'] as List? ?? const [])) {
    if (e is! Map) continue;
    final tags = (e['tags'] as Map?) ?? const {};
    final ctr = e['center'] as Map?;
    final la = (e['lat'] ?? ctr?['lat']) as num?, lo = (e['lon'] ?? ctr?['lon']) as num?;
    if (la == null || lo == null) continue;
    final name = '${tags['name:ar'] ?? tags['name'] ?? 'مسجد (بدون اسم مسجّل)'}';
    out.add(Mq(name, la.toDouble(), lo.toDouble(), Geolocator.distanceBetween(lat, lng, la.toDouble(), lo.toDouble())));
  }
  out.sort((a, b) => a.dist.compareTo(b.dist));
  return out;
}

String mqDist(double d) => d < 1000 ? '${d.round()} م' : '${(d / 1000).toStringAsFixed(1)} كم';

class MosquesPage extends StatefulWidget {
  const MosquesPage({super.key});
  @override
  State<MosquesPage> createState() => _MqS();
}

class _MqS extends State<MosquesPage> {
  final mc = MapController();
  final qc = TextEditingController();
  late LatLng ref; // نقطة الأصل للمسافات: موقعك أو المكان الذي بحثت عنه
  LatLng? me;
  List<Mq> found = [];
  Mq? sel;
  int radius = 3000, tab = 0;
  bool busy = false;
  String? err, note;

  @override
  void initState() {
    super.initState();
    final la = S.i.p.getDouble('lat'), lo = S.i.p.getDouble('lng');
    if (la != null && lo != null) me = LatLng(la, lo);
    ref = me ?? const LatLng(30.0444, 31.2357);
    _loadCache();
    Future.microtask(() => refresh());
  }

  @override
  void dispose() {
    qc.dispose();
    mc.dispose();
    super.dispose();
  }

  void _loadCache() {
    try {
      final s = S.i.p.getString('mq_cache');
      if (s == null) return;
      final j = jsonDecode(s) as Map;
      final la = (j['lat'] as num).toDouble(), lo = (j['lng'] as num).toDouble();
      if (Geolocator.distanceBetween(la, lo, ref.latitude, ref.longitude) > 2000) return;
      found = [for (final e in (j['items'] as List)) Mq('${e[0]}', (e[1] as num).toDouble(), (e[2] as num).toDouble(), Geolocator.distanceBetween(ref.latitude, ref.longitude, (e[1] as num).toDouble(), (e[2] as num).toDouble()))];
      found.sort((a, b) => a.dist.compareTo(b.dist));
      note = 'نتائج محفوظة من آخر تحديث';
    } catch (_) {}
  }

  void _moveTo(LatLng p, double z) {
    try {
      mc.move(p, z);
    } catch (_) {}
  }

  double get zoom => radius <= 1000 ? 15.0 : (radius <= 3000 ? 14.0 : 13.0);

  Future<void> refresh({bool gps = true}) async {
    setState(() {
      busy = true;
      err = null;
      if (gps) note = null;
    });
    try {
      if (gps) {
        try {
          await coords();
        } catch (e) {
          if (S.i.p.getDouble('lat') == null) throw '$e\nيمكنك البحث باسم المدينة أو الحي بدلًا من ذلك.';
          note = 'تعذّر تحديث موقعك، يُستخدم آخر موقع محفوظ';
        }
        me = LatLng(S.i.p.getDouble('lat')!, S.i.p.getDouble('lng')!);
        ref = me!;
      }
      final l = await mqFetch(ref.latitude, ref.longitude, radius);
      await S.i.p.setString('mq_cache', jsonEncode({'t': DateTime.now().millisecondsSinceEpoch, 'lat': ref.latitude, 'lng': ref.longitude, 'items': [for (final x in l) [x.name, x.lat, x.lng]]}));
      if (!mounted) return;
      setState(() {
        found = l;
        sel = null;
        if (l.isEmpty) note = 'لم تُسجَّل مساجد في هذا النطاق على OpenStreetMap، جرّب توسيع النطاق';
      });
      _moveTo(ref, zoom);
    } catch (e) {
      if (mounted) setState(() => err = 'تعذّر جلب المساجد: $e${found.isNotEmpty ? '\nتُعرض آخر نتائج محفوظة.' : ''}');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> searchPlace() async {
    final t = qc.text.trim();
    if (t.isEmpty) return;
    setState(() {
      busy = true;
      err = null;
    });
    try {
      final r = jsonDecode(await _mqHttp('https://nominatim.openstreetmap.org/search?format=json&limit=1&q=${Uri.encodeQueryComponent(t)}')) as List;
      if (r.isEmpty) throw 'لم يُعثر على المكان';
      ref = LatLng(double.parse('${r[0]['lat']}'), double.parse('${r[0]['lon']}'));
      _moveTo(ref, zoom);
      await refresh(gps: false);
    } catch (e) {
      if (mounted) setState(() => err = 'تعذّر البحث: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> addFav(String name, double la, double lo) async {
    final l = mqFavs();
    if (l.any((f) => Geolocator.distanceBetween(f.lat, f.lng, la, lo) < 30)) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('هذا المسجد محفوظ بالفعل')));
      return;
    }
    l.add(MqFav(name, la, lo));
    await mqSave(l);
    if (mounted) setState(() {});
  }

  Future<void> longPress(LatLng p) async {
    final tc = TextEditingController();
    final ok = await showDialog<bool>(
        context: context,
        builder: (d) => AlertDialog(
              title: const Text('حفظ هذا الموضع كمسجد مفضّل'),
              content: TextField(controller: tc, autofocus: true, decoration: const InputDecoration(hintText: 'اسم المسجد')),
              actions: [TextButton(onPressed: () => Navigator.pop(d, false), child: const Text('إلغاء')), FilledButton(onPressed: () => Navigator.pop(d, true), child: const Text('حفظ'))],
            ));
    final name = tc.text.trim();
    tc.dispose();
    if (ok == true && name.isNotEmpty) await addFav(name, p.latitude, p.longitude);
  }

  Future<void> delFav(MqFav f) async {
    final l = mqFavs()..removeWhere((x) => x.lat == f.lat && x.lng == f.lng && x.name == f.name);
    await mqSave(l);
    if (mounted) setState(() {});
  }

  void pick(Mq x) {
    setState(() => sel = x);
    _moveTo(LatLng(x.lat, x.lng), 16);
  }

  Widget pin(IconData i, Color col, VoidCallback? onTap, {double size = 34}) => GestureDetector(onTap: onTap, child: Icon(i, color: col, size: size, shadows: const [Shadow(blurRadius: 6, color: Colors.black54)]));

  @override
  Widget build(BuildContext c) {
    final h = MediaQuery.of(c).size.height, favs = mqFavs();
    final markers = <Marker>[
      for (final x in found)
        Marker(point: LatLng(x.lat, x.lng), width: 44, height: 44, child: pin(Icons.mosque_rounded, identical(sel, x) ? gold : green, () => pick(x), size: identical(sel, x) ? 42 : 32)),
      for (final f in favs) Marker(point: LatLng(f.lat, f.lng), width: 40, height: 40, child: pin(Icons.star_rounded, gold, () => _moveTo(LatLng(f.lat, f.lng), 16), size: 30)),
      if (me != null) Marker(point: me!, width: 30, height: 30, child: const Icon(Icons.my_location_rounded, color: Colors.blue, size: 26)),
    ];
    return pg(
        c,
        'مساجد قريبة',
        Column(children: [
          Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: SizedBox(
                  height: (h * .38).clamp(220.0, 420.0).toDouble(),
                  child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Stack(children: [
                        FlutterMap(
                          mapController: mc,
                          options: MapOptions(initialCenter: ref, initialZoom: zoom, minZoom: 3, maxZoom: 18, onLongPress: (_, p) => longPress(p)),
                          children: [
                            TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.muslim.muslim_app'),
                            MarkerLayer(markers: markers),
                            const RichAttributionWidget(attributions: [TextSourceAttribution('© مساهمو OpenStreetMap')]),
                          ],
                        ),
                        PositionedDirectional(
                            top: 8,
                            end: 8,
                            child: Column(children: [
                              FloatingActionButton.small(heroTag: 'mq_gps', tooltip: 'موقعي وتحديث المساجد', onPressed: busy ? null : () => refresh(), child: busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.my_location_rounded)),
                            ])),
                      ])))),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(children: [
                Expanded(child: TextField(controller: qc, textInputAction: TextInputAction.search, onSubmitted: (_) => searchPlace(), decoration: const InputDecoration(hintText: 'ابحث عن مدينة أو حي', prefixIcon: Icon(Icons.search_rounded), isDense: true))),
                const SizedBox(width: 8),
                PopupMenuButton<int>(
                    tooltip: 'نطاق البحث',
                    icon: const Icon(Icons.radar_rounded),
                    onSelected: (v) {
                      setState(() => radius = v);
                      refresh(gps: false);
                    },
                    itemBuilder: (_) => [for (final r in [1000, 3000, 5000]) CheckedPopupMenuItem(value: r, checked: radius == r, child: Text('${r ~/ 1000} كم'))]),
              ])),
          Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
              child: SegmentedButton<int>(
                  segments: [ButtonSegment(value: 0, label: Text('قريبة (${found.length})'), icon: const Icon(Icons.mosque_rounded)), ButtonSegment(value: 1, label: Text('المفضّلة (${favs.length})'), icon: const Icon(Icons.star_rounded))],
                  selected: {tab},
                  onSelectionChanged: (s) => setState(() => tab = s.first))),
          if (err != null) Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 0), child: Text(err!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.redAccent, fontSize: 13))),
          if (note != null && err == null) Padding(padding: const EdgeInsets.fromLTRB(16, 4, 16, 0), child: Text(note!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey, fontSize: 12))),
          if (sel != null && tab == 0)
            Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                child: G(
                    color: gold.withOpacity(.16),
                    child: Row(children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(sel!.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)), Text('يبعد ${mqDist(sel!.dist)}', style: const TextStyle(fontSize: 12, color: Colors.grey))])),
                      IconButton(tooltip: 'حفظ في المفضّلة', icon: const Icon(Icons.star_border_rounded), onPressed: () => addFav(sel!.name, sel!.lat, sel!.lng)),
                      IconButton(tooltip: 'الاتجاهات', icon: const Icon(Icons.directions_rounded), onPressed: () => openUrl(c, 'https://www.google.com/maps/dir/?api=1&destination=${sel!.lat},${sel!.lng}')),
                    ]))),
          Expanded(
              child: tab == 0
                  ? (found.isEmpty
                      ? emptyState(Icons.mosque_rounded, busy ? 'جارٍ البحث عن المساجد...' : 'لا توجد نتائج', 'اضغط زر الموقع في الخريطة أو ابحث باسم مدينة')
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 6, 12, 16),
                          itemCount: found.length,
                          itemBuilder: (_, i) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: G(
                                  pad: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                  onTap: () => pick(found[i]),
                                  child: Row(children: [
                                    const Icon(Icons.mosque_rounded, color: gold),
                                    const SizedBox(width: 10),
                                    Expanded(child: Text(found[i].name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
                                    Text(mqDist(found[i].dist), style: const TextStyle(color: gold)),
                                  ])))))
                  : (favs.isEmpty
                      ? emptyState(Icons.star_border_rounded, 'لا توجد مساجد مفضّلة', 'اضغط ضغطة مطوّلة على الخريطة لحفظ مسجد، أو اختر مسجدًا واضغط النجمة')
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 6, 12, 16),
                          itemCount: favs.length,
                          itemBuilder: (_, i) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: G(
                                  pad: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                  onTap: () => _moveTo(LatLng(favs[i].lat, favs[i].lng), 16),
                                  child: Row(children: [
                                    const Icon(Icons.star_rounded, color: gold),
                                    const SizedBox(width: 10),
                                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(favs[i].name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)), Text('يبعد ${mqDist(Geolocator.distanceBetween(ref.latitude, ref.longitude, favs[i].lat, favs[i].lng))}', style: const TextStyle(fontSize: 12, color: Colors.grey))])),
                                    IconButton(tooltip: 'الاتجاهات', icon: const Icon(Icons.directions_rounded), onPressed: () => openUrl(c, 'https://www.google.com/maps/dir/?api=1&destination=${favs[i].lat},${favs[i].lng}')),
                                    IconButton(tooltip: 'حذف', icon: const Icon(Icons.delete_outline_rounded), onPressed: () => delFav(favs[i])),
                                  ])))))),
        ]));
  }
}
