part of 'main.dart';

// =====================================================================
// المساعد الإسلامي (الميزة 6)
// التطبيق لا يحتوي أي مفتاح API. يتصل بخادم وسيط تضبطه أنت (AI_ENDPOINT) عند البناء:
//   --dart-define=AI_ENDPOINT=https://your-server.example/ask
// عقد الطلب والرد موثّق في docs/AI_BACKEND.md مع مثال خادم.
// بدون الخادم تظهر شاشة إعداد، ويبقى البحث المحلي الموحّد متاحًا.
// الإجابات تعليمية وليست فتاوى، وتُعرض مع التنبيه والمصادر التي يرجعها الخادم.
// =====================================================================

const kAiEndpoint = String.fromEnvironment('AI_ENDPOINT');

class AiMsg {
  final bool user;
  final String text;
  final List<(String, String)> sources; // (عنوان، رابط)
  final String confidence; // verified | partial | uncertain | ''
  const AiMsg(this.user, this.text, {this.sources = const [], this.confidence = ''});
}

class AssistantPage extends StatefulWidget {
  const AssistantPage({super.key});
  @override
  State<AssistantPage> createState() => _AiS();
}

class _AiS extends State<AssistantPage> {
  final msgs = <AiMsg>[];
  final tc = TextEditingController(), sc = ScrollController();
  bool busy = false;

  @override
  void dispose() {
    tc.dispose();
    sc.dispose();
    super.dispose();
  }

  Future<AiMsg> ask() async {
    final hc = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final rq = await hc.postUrl(Uri.parse(kAiEndpoint));
      rq.headers.contentType = ContentType.json;
      final hist = msgs.length > 12 ? msgs.sublist(msgs.length - 12) : msgs;
      rq.write(jsonEncode({
        'lang': 'ar',
        'messages': [for (final x in hist) {'role': x.user ? 'user' : 'assistant', 'content': x.text}],
      }));
      final rs = await rq.close().timeout(const Duration(seconds: 60));
      final body = await rs.transform(utf8.decoder).join();
      if (rs.statusCode != 200) return AiMsg(false, 'تعذّر الحصول على إجابة (رمز ${rs.statusCode}).');
      final j = jsonDecode(body) as Map;
      final src = <(String, String)>[];
      for (final s in (j['sources'] as List? ?? const [])) {
        if (s is Map && s['url'] != null) src.add(('${s['title'] ?? s['url']}', '${s['url']}'));
      }
      return AiMsg(false, '${j['answer'] ?? ''}', sources: src, confidence: '${j['confidence'] ?? ''}');
    } catch (e) {
      return const AiMsg(false, 'تعذّر الاتصال بالخادم. تحقّق من الإنترنت ومن إعداد AI_ENDPOINT.');
    } finally {
      hc.close();
    }
  }

  Future<void> send() async {
    final t = tc.text.trim();
    if (t.isEmpty || busy) return;
    tc.clear();
    setState(() {
      msgs.add(AiMsg(true, t));
      busy = true;
    });
    final r = await ask();
    if (!mounted) return;
    setState(() {
      msgs.add(r);
      busy = false;
    });
    await Future.delayed(const Duration(milliseconds: 100));
    if (sc.hasClients) sc.animateTo(sc.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  }

  String conf(String k) => k == 'verified' ? 'موثّق من مصادر' : (k == 'partial' ? 'موثّق جزئيًا' : (k == 'uncertain' ? 'غير مؤكَّد، راجع أهل العلم' : ''));

  @override
  Widget build(BuildContext c) {
    if (kAiEndpoint.isEmpty) {
      return pg(
          c,
          'المساعد الإسلامي',
          ListView(padding: const EdgeInsets.all(16), children: [
            const Icon(Icons.support_agent_rounded, size: 60, color: gold),
            const SizedBox(height: 12),
            const Text('المساعد غير مُفعَّل بعد', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            G(
                child: const Text(
                    'لحماية مفتاح الـ API لا يُضمَّن في التطبيق أبدًا. المطلوب:\n'
                    '١) نشر خادم وسيط صغير يحتفظ بالمفتاح كمتغيّر بيئة (مثال جاهز في docs/AI_BACKEND.md).\n'
                    '٢) بناء التطبيق مع:\n--dart-define=AI_ENDPOINT=https://عنوان-خادمك/ask\n'
                    '٣) في GitHub Actions أضف السطر نفسه إلى أمر flutter build.',
                    style: TextStyle(height: 1.9))),
            const SizedBox(height: 10),
            OutlinedButton.icon(onPressed: () => pushPage(c, const SearchPage()), icon: const Icon(Icons.search_rounded), label: const Text('افتح البحث الموحّد (يعمل دون خادم)')),
          ]));
    }
    return pg(
        c,
        'المساعد الإسلامي',
        Column(children: [
          Container(
              width: double.infinity,
              color: gold.withOpacity(.14),
              padding: const EdgeInsets.all(8),
              child: const Text('إجابات تعليمية آلية وليست فتوى. للمسائل الشرعية الخاصة راجع أهل العلم الثقات.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12))),
          Expanded(
              child: msgs.isEmpty
                  ? emptyHint()
                  : ListView.builder(
                      controller: sc,
                      padding: const EdgeInsets.all(12),
                      itemCount: msgs.length,
                      itemBuilder: (_, i) {
                        final x = msgs[i];
                        return Align(
                            alignment: x.user ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
                            child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                constraints: BoxConstraints(maxWidth: MediaQuery.of(c).size.width * .86),
                                decoration: BoxDecoration(color: x.user ? green.withOpacity(.3) : Colors.white.withOpacity(dk(c) ? .08 : .8), borderRadius: BorderRadius.circular(18), border: Border.all(color: gold.withOpacity(.3))),
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  SelectableText(x.text, style: const TextStyle(fontSize: 16, height: 1.8)),
                                  if (!x.user && conf(x.confidence).isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(conf(x.confidence), style: const TextStyle(fontSize: 12, color: gold))),
                                  for (final s in x.sources) TextButton.icon(onPressed: () => openUrl(c, s.$2), icon: const Icon(Icons.link_rounded, size: 16), label: Text(s.$1, overflow: TextOverflow.ellipsis)),
                                ])));
                      })),
          if (busy) const LinearProgressIndicator(),
          SafeArea(
              top: false,
              child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
                  child: Row(children: [
                    Expanded(child: TextField(controller: tc, minLines: 1, maxLines: 4, onSubmitted: (_) => send(), decoration: const InputDecoration(hintText: 'اسأل عن آية أو حديث أو مصطلح...'))),
                    const SizedBox(width: 8),
                    IconButton.filled(tooltip: 'إرسال', onPressed: busy ? null : send, icon: const Icon(Icons.send_rounded)),
                  ]))),
        ]));
  }

  Widget emptyHint() => emptyState(Icons.chat_bubble_outline_rounded, 'اسأل عن تفسير آية، أو شرح حديث، أو معنى مصطلح', 'تُعرض المصادر ودرجة التوثيق مع كل إجابة');
}
