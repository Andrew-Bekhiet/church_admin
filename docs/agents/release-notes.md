# Release notes

Each app release (a `vX.Y.0` tag) gets three Arabic texts, all written from the commits and PRs in the tag range. The readers are church servants (خدام). Write the texts in chat, ready to paste, and never commit them.

## The three texts

1. **Google Play.** Plain lines that start with `• `. No heading, no sections, no trailing periods. About six to nine lines, and under 500 characters, which is Play's limit; a draft over about 420 needs trimming. Each line is a feature name followed by a short benefit, sometimes as `name: detail`. Speedups share one line (`تحميل أسرع للقوائم`). Fixes share one closing line (`إصلاح أخطاء X وY`).
2. **App Store.** Sections `مميزات جديدة:`, `تحسينات:` and `إصلاحات:`, each followed by a blank line. Each item is `• عنوان: ` plus full sentences that end in a period. Address the reader as أنت (يمكنك، اضغط). A fix describes the old symptom: "… لم تعد تفشل إذا …".
3. **WhatsApp**, the announcement to the servants' group.
   - First line: `⚡ تحديث جديد: *إصدار X.Y.Z*`. Then one summary sentence: "إصدار يضيف …، و…، ويجعل …".
   - One section per feature, headed by an emoji and a `*bold title*`, holding a short paragraph or `• *label:* text` bullets.
   - Concrete examples in parentheses (مثل خدمة إعدادي أو منطقة ب). Arabic-Indic digits in prose (٦، ١٠٠). A performance number when one exists.
   - Then `🛠️ *إصلاحات*`. Server-side fixes that users notice appear only here.
   - Close with the Google Play link, the App Store link and the note about the App Store delay, exactly as in the example below.

## What goes in

- Leave out CI, build, dependency, refactor, generator, test and docs changes.
- Leave out permission edge-case fixes that reach few users.
- Show performance work as faster loading, not by name.
- A small behaviour tweak may appear on Play only.
- Use the app's vocabulary: مخدوم/مخدومين, أسرة/أسر, خدمة, فصل, منطقة, شارع, نطاق, صلاحية التعديل. No ticket IDs, PR numbers or English internals.
- A change to the platform floor, such as a higher Android `minSdk`, has never been part of the copy. Ask the maintainer whether to warn users on old phones.

## Example: v2.20.0

These are the texts published for v2.20.0. They are the reference for tone and length.

### Google Play

• مؤشر اكتمال البيانات بجانب كل أسرة ومخدوم، مع تقرير تفصيلي وفرز حسب الاكتمال
• اختيار المنطقة والشارع تلقائيًا من الشارع أو الموقع أو رقم المنزل
• ترتيب وعرض القوائم: اختر السطر الثاني بشكل مستقل عن الترتيب
• نقل المخدومين والأسر خارج نطاقك مع تنبيه قبل الحفظ
• اسم الزوج أو الزوجة المتوفى اختياري للأسر الأرملة
• قوائم الحضور تعرض الرقم الأساسي أولًا
• تحميل أسرع للقوائم
• إصلاح أخطاء إضافة مخدوم من الفصل وحفظ العناوين

### App Store

مميزات جديدة:

• مؤشر اكتمال البيانات: تظهر بجانب كل أسرة ومخدوم علامة توضح نسبة اكتمال البيانات. اضغط عليها لتفتح تقريرًا بالفحوصات التي نجحت والتي لم تنجح (وجود مسؤول عن الأسرة وفرد آخر، ووجود المنطقة والشارع وعلامة مميزة للعنوان). يمكنك تحديد الأسرة مكتملة أو غير مكتملة بنفسك إن كانت لديك صلاحية التعديل، وفرز القوائم حسب نسبة الاكتمال للبدء بالبيانات الأقل اكتمالًا.

• اختيار المنطقة والشارع تلقائيًا: إذا اخترت شارعًا يقع في منطقة واحدة تُختار المنطقة وحدها. وعند اختيار موقع على الخريطة يقترح التطبيق المنطقة والشارع والحي. وإذا كان الشارع يمر بعدة مناطق وكتبتَ رقم المنزل، يحدد التطبيق المنطقة التي يقع فيها المنزل. وما تختاره بنفسك له الأولوية دائمًا.

• ترتيب وعرض القوائم: صفحة الترتيب أصبحت «ترتيب وعرض». يمكنك الآن اختيار السطر الثاني الظاهر تحت كل اسم بشكل مستقل عن حقل الترتيب، مع معاينة لما سيظهر. ولا يُطبَّق أي تغيير إلا بعد الضغط على «حفظ»، ويُحفظ اختيارك لكل قائمة على حدة.

• نقل المخدومين والأسر خارج نطاقك: يمكنك نقل مخدوم أو أسرة إلى نطاق آخر (مثل خدمة أو منطقة أخرى) حتى لو لم تعد تراه بعد النقل. يسألك التطبيق قبل الحفظ ويخبرك بذلك.

• اسم الزوج أو الزوجة المتوفى أصبح اختياريًا للأسر الأرملة.

تحسينات:

• تحميل أسرع بكثير لشاشات وقوائم المخدومين والأسر للمستخدمين المحددين بنطاق.

إصلاحات:

• إضافة مخدوم من شاشة الفصل لم تعد تفشل إذا ضغطت زر الإضافة قبل اكتمال تحميل الفصل.
• حفظ مخدوم أو أسرة بعنوان بلا منطقة أو شارع لم يعد يفشل برسالة غامضة؛ يطلب التطبيق المنطقة والشارع عند تعديل العنوان.

### WhatsApp

⚡ تحديث جديد: *إصدار 2.20.0*

إصدار يضيف مؤشر اكتمال البيانات، واختيار المنطقة والشارع تلقائيًا، والتحكم في السطر الثاني في القوائم، ويسمح بنقل المخدومين خارج نطاقك بأمان، ويجعل التطبيق أسرع.

✅ *مؤشر اكتمال البيانات*
بجانب كل أسرة وكل مخدوم تظهر علامة توضّح نسبة اكتمال البيانات، لتعرف بنظرة واحدة أين تحتاج البيانات إلى استكمال.
• *معايير الفحص:* وجود مسؤول عن الأسرة (مثل الأب أو الأم) وفرد آخر من غير المسؤولين (مثل الابن)، ووجود المنطقة والشارع وعلامة مميزة للعنوان
• *تقرير تفصيلي:* اضغط على العلامة لتعرف الفحوصات التي نجحت والتي لم تنجح
• *تعديل يدوي:* يمكنك تحديد الأسرة «مكتملة» أو «غير مكتملة» بنفسك إن كانت لديك صلاحية التعديل
• *فرز وبحث:* رتّب القوائم حسب نسبة الاكتمال لتبدأ بالبيانات الأقل اكتمالًا

📍 *اختيار المنطقة والشارع تلقائيًا*
• *من الشارع:* إذا كان الشارع في منطقة واحدة فقط تُختار المنطقة تلقائيًا
• *من الموقع على الخريطة:* يقترح التطبيق المنطقة والشارع والحي، وتقبل الاقتراح بضغطة واحدة
• *من رقم المنزل:* إذا كان الشارع يمر بعدة مناطق، يحدد التطبيق المنطقة التي يقع فيها المنزل
وما تختاره بنفسك له الأولوية دائمًا.

🗂️ *ترتيب وعرض القوائم*
• اختر السطر الثاني الظاهر تحت كل اسم بشكل مستقل عن حقل الترتيب، مع معاينة لما سيظهر
• لا يُطبَّق أي تغيير إلا بعد الضغط على «حفظ»
• يُحفظ اختيارك لكل قائمة على حدة

🔄 *نقل المخدومين والأسر خارج نطاقك*
يمكنك نقل مخدوم أو أسرة إلى نطاق آخر (مثل خدمة إعدادي أو منطقة ب) رغم أنك لن تراه بعد النقل. يسألك التطبيق قبل الحفظ ويخبرك بذلك.

👨‍👩‍👧 *بيانات العائلة*
اسم الزوج أو الزوجة المتوفى أصبح اختياريًا للأسر الأرملة.

⚡ *أداء أسرع*
شاشات وقوائم المخدومين والأسر تُحمَّل أسرع بكثير للمستخدمين المحددين بنطاق (أسرع ب١٠٠ مرة في أفضل الحالات).

🛠️ *إصلاحات*
• إضافة مخدوم من شاشة الفصل لم تعد تفشل قبل اكتمال تحميل الفصل
• حفظ مخدوم أو أسرة بعنوان بلا منطقة أو شارع لم يعد يفشل برسالة غامضة
• زيادة عدد محاولات الدعوة إلى ٦ محاولات كل ٥ ساعات


*Google Play:* https://play.google.com/store/apps/details?id=com.AndroidQuartz.church_admin

 *App Store:* https://apps.apple.com/eg/app/st-marys-church-admin/id6751231423

ملحوظة: التحديث نزل على google play لكن ممكن ياخد ٤٨ ساعة عقبال ما ينزل على app store لأجهزة الios
