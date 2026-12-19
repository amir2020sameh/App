# إعداد المساعد الإسلامي (AI_ENDPOINT)

التطبيق **لا يحتوي أي مفتاح API**. يتصل بخادم وسيط تملكه أنت، والخادم وحده يحتفظ بالمفتاح.

## التفعيل
1. انشر الخادم (مثال أدناه) وضع المفتاح في متغيّر بيئة على الخادم، لا في الكود.
2. في GitHub: Settings → Secrets and variables → Actions → **Variables** → أضف `AI_ENDPOINT` = `https://عنوان-خادمك/ask`.
3. أعد البناء. بدون المتغيّر تظهر شاشة "المساعد غير مُفعَّل" ويبقى البحث المحلي يعمل.

## عقد الطلب والرد
الطلب `POST` بصيغة JSON:
```json
{"lang":"ar","messages":[{"role":"user","content":"ما معنى آية الكرسي؟"}]}
```
الرد:
```json
{"answer":"...","confidence":"verified|partial|uncertain","sources":[{"title":"...","url":"https://..."}]}
```

## ما يجب أن يفعله الخادم (مهم)
- تعليمات نظام صارمة: لا اختلاق آيات أو أحاديث، وذكر الرقم والمصدر، وبيان الخلاف الفقهي، وعدم إصدار الفتوى.
- تحقّق من الآيات المقتبسة مقابل نص المصحف قبل إرجاعها، ومن الأحاديث مقابل مصدر موثوق (مثل dorar.net أو الكتب الستة).
- حدّ للطلبات (rate limit) وتحقّق من حجم الطلب لمنع إساءة الاستخدام.

## مثال خادم (Node 18+، بدون حزم إضافية)
```js
// server.js — شغّله بـ: ANTHROPIC_API_KEY=... node server.js
import http from 'node:http';
const SYSTEM = `أنت مساعد تعليمي إسلامي. لا تختلق آية أو حديثًا. اذكر السورة والآية أو الكتاب ورقم الحديث ودرجته.
بيّن الخلاف المعتبر بين العلماء إن وُجد. لا تُصدر فتاوى؛ انصح بمراجعة أهل العلم. أجب بالعربية.
أرجع JSON فقط: {"answer":string,"confidence":"verified"|"partial"|"uncertain","sources":[{"title":string,"url":string}]}.
ضع confidence=uncertain إن لم تكن متأكدًا، ولا تضع رابطًا لم تتأكد منه.`;
http.createServer(async (req, res) => {
  if (req.method !== 'POST') { res.writeHead(405).end(); return; }
  let body = ''; for await (const c of req) { body += c; if (body.length > 20000) { res.writeHead(413).end(); return; } }
  try {
    const { messages } = JSON.parse(body);
    const r = await fetch('https://api.anthropic.com/v1/messages', {
      method: 'POST',
      headers: { 'content-type': 'application/json', 'x-api-key': process.env.ANTHROPIC_API_KEY, 'anthropic-version': '2023-06-01' },
      body: JSON.stringify({ model: process.env.MODEL, max_tokens: 1200, system: SYSTEM, messages: messages.slice(-12) }),
    });
    const j = await r.json();
    const text = j.content?.map(x => x.text || '').join('') || '{}';
    let out; try { out = JSON.parse(text.replace(/```json|```/g, '').trim()); } catch { out = { answer: text, confidence: 'uncertain', sources: [] }; }
    res.writeHead(200, { 'content-type': 'application/json; charset=utf-8' }).end(JSON.stringify(out));
  } catch { res.writeHead(500).end(); }
}).listen(process.env.PORT || 8787);
```
عيّن `MODEL` بمعرّف نموذج متاح لحسابك. أضف CORS/حدّ الطلبات/مصادقة حسب بيئتك قبل النشر العام.
