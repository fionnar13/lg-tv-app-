# آماده‌سازی محیط توسعه روی Windows

## نصب‌های پیشنهادی
1. Git for Windows
2. Visual Studio Code
3. Node.js LTS فقط برای ابزارهای بعدی webOS و اسکریپت‌های کمکی
4. 7-Zip برای بازکردن بسته‌ها

## آنچه Windows انجام می‌دهد
- ویرایش Swift و مستندات
- نگهداری Git repository
- توسعه بخش JavaScript/HTML گیرنده webOS
- اجرای برخی ابزارهای خط فرمان webOS، پس از بررسی سازگاری نسخه SDK

## آنچه Windows به‌تنهایی انجام نمی‌دهد
- اجرای Xcode
- ساخت و امضای اپلیکیشن iOS
- اجرای iOS Simulator
- نصب مستقیم build توسعه‌ای روی iPhone از مسیر معمول Xcode

## مسیرهای ادامه
- استفاده از Mac شخصی یا قرضی
- استفاده از سرویس Mac ابری/اجاره‌ای که Xcode و اتصال signing را پشتیبانی کند
- همکاری با توسعه‌دهنده دارای Mac برای build و امضا

## دستورهای Git اولیه
```powershell
cd path\to\LGConnect_Prototype_0_1
git init
git add .
git commit -m "Initial LG Connect prototype scaffold"
```
