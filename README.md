# حزمة التشغيل المحلي — OneTech Agent Stack (v0.1)
المراجع المطبقة: AGENT-BUILD-STANDARD.md، قاعدة المجاني، free-tier-research-2026-12-03.md، قرار المستخدم 03:18 بالتشغيل المحلي.
كل شيء هنا مجاني ويعمل على جهازك. لا أسرار في أي ملف؛ توكن تيليجرام يُدخل في واجهة n8n وقت التشغيل (يصلك عبر رابط الأمان).

## المكونات
- n8n (مجتمعي، مجاني): منصة تشغيل الوكلاء على المنفذ 5678.
- Ollama (مجاني): النماذج المحلية llama3.1:8b (محادثة) + nomic-embed-text (تضمين RAG).
- Qdrant (مجاني): قاعدة المتجهات لذاكرة RAG على المنفذ 6333.

## ما الذي يمكن اختباره من طرفنا بدون جهازك، وما الذي يحتاج جهازك
يُختبر من طرفنا (تم فعلاً): سلامة JSON لكل workflow (207/207)، صحة الاتصالات بين العقد، نسخ العقد typeVersions صالحة وقابلة للاستيراد (مقابلة بمصدر n8n الرسمي بتاريخ 2026-12-03)، أسماء مجموعات Qdrant معرّفة في كل وكيل ومطابقة لسكربت التحميل.
يحتاج جهازك: الاستيراد الفعلي داخل n8n، إنشاء الاعتمادات (credentials)، سحب النماذج (عدة غيغابايت)، تفعيل الـ workflows، اختبار رسالة تيليجرام حقيقية، وتحميل ملفات المعرفة في Qdrant.

## المتطلبات
- Docker + Docker Compose (أسهل طريق)، أو طريق بلا Docker في no-docker/.
- ذاكرة 8 غيغابايت على الأقل (12 أفضل)، وقرص فارغ ~10 غيغابايت للنماذج.
- تنزيل الأنظمة الستة: من مكتبة "مسار الوكلاء والأتمتة" ← 01-systems ← الـ zips الستة، فك كل واحد داخل مجلد workflows/ بجانب هذا الملف بحيث يكون الشكل: workflows/marketing-agent-system/agents/... إلخ.

## التشغيل خطوة بخطوة (Docker)
1. انسخ .env.template إلى .env (يحصل تلقائياً في الخطوة التالية) وراجع القيم.
2. `scripts/setup.sh` — يشغل الحاويات الثلاث ويسحب النموذجين (أول مرة فقط، عدة غيغابايت).
3. `scripts/import-workflows.sh all` — يستورد كل الـ workflows (207) في n8n. يمكن استيراد نظام واحد باسمه.
4. `scripts/create-collections.sh` — ينشئ مجموعة Qdrant لكل وكيل (201 مجموعة).
5. `python3 scripts/load-knowledge.py all` — يضمّن ملفات المعرفة في Qdrant (ذاكرة RAG). يحتاج python3 فقط.
6. افتح http://localhost:5678 وأنشئ الاعتمادات الثلاثة بالأسماء الحرفية التالية:
   - TELEGRAM_BOT_CREDENTIAL (نوع Telegram API): التوكن يصلك عبر رابط الأمان من المساعد وقت التشغيل.
   - OLLAMA_CREDENTIAL (نوع Ollama API): Base URL = http://ollama:11434 (بدون كلمة سر).
   - QDRANT_CREDENTIAL (نوع Qdrant API): URL = http://qdrant:6333 (بدون API key).
7. في نفس الاعتمادات: املأ OWNER_CHAT_ID في .env (معرّف محادثتك) لرسائل التصعيد، ثم `docker compose up -d` مجدداً.
8. فعّل (Activate) الـ workflows من واجهة n8n بعد ضبط الاعتمادات.

## قائمة فحص الاختبار
- [ ] `scripts/health-check.sh` يظهر n8n وOllama وQdrant تعمل.
- [ ] الاستيراد طبع "imported" لكل ملف (أي "CHECK" يعني مراجعة ذلك الملف).
- [ ] الاعتمادات الثلاثة تعمل (اختبار الاتصال داخل n8n: Test credential).
- [ ] سحب النموذجين تم: `docker exec $(docker compose ps -q ollama) ollama list`.
- [ ] مجموعات Qdrant ظاهرة: افتح http://localhost:6333/dashboard.
- [ ] وكيل واحد على الأقل يرد على رسالة تيليجرام تجريبية (ابدأ بوكيل واحد، فعّله فقط).
- [ ] الجدولة تعمل: workflow مشروع واحد بمشغل Schedule يعمل عند وقته.
- [ ] لا أسرار ظاهرة في أي execution log.

## ملاحظات
- السكربت import-workflows.sh يحوّل localhost إلى أسماء الخدمات داخل شبكة Docker تلقائياً (لا تعدّل الملفات يدوياً).
- التشغيل المحلي يتوقف بنوم الجهاز؛ الجدولة تعمل فقط والجهاز صاحٍ. للوصول من الإنترنت (webhook تيليجرام) تحتاج tunnel مثل Cloudflare Quick Tunnel (للاختبار فقط) وتحديث WEBHOOK_URL في .env.
- طريق بلا Docker (أخف، n8n عبر npm وOllama أصلي): no-docker/README-nodocker.md.
