# الطريق بلا Docker (أخف) — تشغيل محلي مباشر
المراجع المطبقة: AGENT-BUILD-STANDARD.md، قاعدة المجاني. مناسب لجهاز لا يريد Docker.

## 1) Ollama (أصلي)
- نزّله من https://ollama.com/download وثبّته، ثم:
  - `ollama pull llama3.1:8b`
  - `ollama pull nomic-embed-text`
- يعمل كخدمة على http://localhost:11434 تلقائياً.

## 2) n8n عبر npm (مجاني)
- متطلب: Node.js 20 أو أحدث (من https://nodejs.org).
- `npm install -g n8n`
- التشغيل: `n8n start` ثم افتح http://localhost:5678.
- بياناته في ~/.n8n (لا تفقدها).

## 3) Qdrant — خياران
- الأسهل: حاوية Docker واحدة فقط إن توفر Docker: `docker run -p 6333:6333 -v qdrant_data:/qdrant/storage qdrant/qdrant`.
- بدون Docker إطلاقاً: ثنائي Qdrant من https://github.com/qdrant/qdrant/releases (ملف تنفيذي واحد، شغّله مباشرة).
- بديل مؤقت بلا Qdrant: احذف عقدة "Knowledge RAG tool" من الوكيل الذي تختبره؛ يعمل الوكيل بدون ذاكرة RAG (أضفها لاحقاً).

## 4) الاستيراد والتشغيل
- فك الـ zips الستة داخل مجلد workflows/ بجانب هذه الحزمة.
- بما أن كل شيء على localhost: لا حاجة لتحويل العناوين؛ استورد من واجهة n8n (Import from File) أو سطر الأوامر: `n8n import:workflow --input=workflows/<system>/agents/01-....n8n.json` (كرره لكل ملف؛ سكربت import يخص Docker فقط).
- أنشئ الاعتمادات الثلاثة بالأسماء الحرفية: TELEGRAM_BOT_CREDENTIAL (التوكن عبر رابط الأمان وقت التشغيل)، OLLAMA_CREDENTIAL (Base URL = http://localhost:11434)، QDRANT_CREDENTIAL (URL = http://localhost:6333).
- أنشئ المجموعات: scripts/create-collections.sh (يعمل كما هو على localhost).
- حمّل المعرفة: `python3 scripts/load-knowledge.py all`.
- فعّل workflow واحداً واختبره برسالة تيليجرام، ثم وسّع.

## حدود هذا الطريق
- n8n يعمل أثناء تشغيل الأمر فقط؛ أعد تشغيله بعد إقلاع الجهاز (أو سجّله كخدمة نظام لاحقاً).
- الجدولة تتطلب جهازاً صاحياً وn8n يعمل.
