# الدليل العربي السريع — مشروع `Sovereign-WinRust` 🦀⚡

هذا المشروع يحوّل أي لابتوب أو كمبيوتر يعمل بنظام **Windows 10 / 11** إلى أسرع وأنظف جهاز ممكن ببيئة **`100% Pure-Rust`** — **بدون فورمات**، **بدون فقدان ملفاتك أو محادثات واتساب ويب**، و**بدون أي عناء تقني**!

---

## الطريقة الأسهل على الإطلاق (عبر أي أداة ذكاء اصطناعي!)

1. حمّل هذا المجلد (أو اعمل له `git clone`).
2. افتح المجلد داخل أي أداة برمجة بالذكاء الاصطناعي (**Antigravity**، **OpenCode**، **Claude Code**، **Codex**، **Cursor**، أو **Gemini CLI**).
3. أرسل لها جملة واحدة فقط:
   > **`ادرس جهازي بالكامل بالعربي ونفّذ خطة Sovereign-WinRust كاملة بأعلى الصلاحيات بدون ما تضيع أي بيانات.`**
4. اترك الجهاز — الأداة ستقرأ ملف `AGENTS.md` تلقائياً، تفحص جهازك بالعربي، تنقذ ملفات OneDrive وتنسخ متصفحك احتياطياً، وتنفذ كل شيء من الألف إلى الياء!

---

## الطريقة اليدوية (عبر PowerShell كمسؤول)

```powershell
# 1. فحص الجهاز فقط وإخراج تقرير عربي كامل (بدون أي تعديل)
.\Invoke-SovereignSetup.ps1 -AuditOnly

# 2. التنفيذ الكامل (WinRust + مدير الملفات والشريط واللغات + المتجرين Altair وRustyard + متصفح Helium لكروم إكستنشن)
.\Invoke-SovereignSetup.ps1 -Profile Full

# (اختياري) لجعل واجهة WinRust بالكامل بالعربية فوراً أضف: -WinRustLang ar
.\Invoke-SovereignSetup.ps1 -Profile Full -WinRustLang ar

# 3. التنفيذ الكامل + حزمة أتمتة المتصفح (خيارات إضافية: -IncludeZen لـ Zen Browser و -IncludeZed لـ Zed)
.\Invoke-SovereignSetup.ps1 -Profile Full -IncludeAutomation

# 4. وضع الألعاب (يحافظ على خدمات Xbox/GameBar مع تسريع كل شيء آخر)
.\Invoke-SovereignSetup.ps1 -Profile Gaming
```

---

## ضمانات الأمان والاسترجاع خلال 30 ثانية
- **لا يُحذف متصفحك القديم (مثل Chrome):** نأخذ نسخة احتياطية كاملة لكل بروفايلاتك وجلسات واتساب ويب ونُبقي Chrome مثبتاً بجانب **Zen Browser** حتى تتأكد بنفسك من انتقالك.
- **لا تُحذف ملفات OneDrive:** تُنقل كل ملفات `Desktop` و`Documents` و`Pictures` بأمان إلى المجلدات المحلية أولاً، ولا يُمسح مجلد OneDrive إلا بعد التحقق من وجود **صفر** ملفات متبقية فيه.
- **حماية ويندوز تبقى شغالة 100%:** لا نُعطّل Windows Defender ولا UAC ولا SmartScreen.
- **التراجع الفوري:** في أي وقت شغّل `.\scripts\99-Emergency-Rollback.ps1` بصلاحيات المسؤول، أو اضغط `Ctrl+Alt+Del` ← Task Manager ← `explorer.exe` ← `rstrui.exe`.
