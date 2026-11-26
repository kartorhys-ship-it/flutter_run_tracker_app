# Run Tracker

Assignment 08 · `flutter_run_tracker_app`

แอป Flutter สำหรับบันทึกสถานที่วิ่ง ผู้ร่วมวิ่ง ระยะทางเป็นกิโลเมตร และรูปภาพประกอบได้ตามต้องการ รองรับดู เพิ่ม แก้ไข และลบบันทึก เชื่อม Supabase Database และ Storage เมื่อกำหนดค่าโปรเจ็กต์แล้ว

## รันสำหรับตรวจงาน

ต้องใช้ Flutter 3.47.0 / Dart 3.13.0 ขึ้นไป

```sh
flutter pub get
flutter run -d chrome --dart-define-from-file=supabase.review.json
```

ไฟล์ [supabase.review.json](supabase.review.json) มี Project URL และ Publishable Key สำหรับโปรเจ็กต์ตรวจงาน รันได้หลัง clone โดยไม่ต้องสร้าง Supabase project หรือขอรหัสฐานข้อมูล

เมื่อเปิดแอปครั้งแรก หน้าแรกจะแสดงว่า “ยังไม่มีบันทึกการวิ่ง” ให้กด **+** เพิ่มรายการและแนบรูป แล้วรีเฟรชเพื่อตรวจว่าข้อมูลยังอยู่ สามารถแตะรายการเพื่อแก้ไขหรือลบได้ แต่ละเบราว์เซอร์มีบัญชี anonymous ของตัวเองและเห็นเฉพาะรายการของบัญชีนั้น

รันบน Android ได้ด้วย `flutter run --dart-define-from-file=supabase.review.json` เมื่อเปิด emulator หรือเชื่อมอุปกรณ์แล้ว หากต้องการลองโหมดตัวอย่างที่เก็บข้อมูลชั่วคราวในหน่วยความจำ ให้รัน `flutter run` โดยไม่ส่งไฟล์คอนฟิก

## ใช้ Supabase โปรเจ็กต์ของตัวเอง

1. สร้าง Supabase project และเปิด Anonymous sign-in ใน Auth
2. นำ [supabase/schema.sql](supabase/schema.sql) ไปรันใน SQL Editor ของโปรเจ็กต์ หรือใช้ Supabase CLI
3. คัดลอก `supabase.local.example.json` เป็น `supabase.local.json` แล้วใส่ Project URL และ Publishable Key
4. รันแอปด้วยไฟล์ตั้งค่าในเครื่อง:

   ```sh
   flutter run --dart-define-from-file=supabase.local.json
   ```

ไฟล์ `supabase.local.json` ถูกละเว้นจาก Git ใช้เฉพาะ Publishable Key ในแอป Flutter และห้ามใส่ service-role/secret key ใน client หรือ repository

สคีมาจำกัดแถว `run_tb` และไฟล์ใน bucket `run_bk` ให้เจ้าของ anonymous session เท่านั้น Bucket เป็น private และแอปสร้าง signed URL อายุ 1 ชั่วโมงเพื่อแสดงรูป คอลัมน์ `runImageUrl` คงชื่อเดิมตามแบบงาน แต่เก็บ storage object path แทน URL สาธารณะ บัญชี anonymous ผูกกับการติดตั้งแอป; เมื่อลบแอปหรือล้างข้อมูล อาจกู้บันทึกเดิมไม่ได้

## วิธีใช้

- กดปุ่ม `+` เพื่อเพิ่มบันทึก กรอกสถานที่ ผู้ร่วมวิ่ง และระยะทางจำนวนเต็มที่มากกว่า 0
- เพิ่มรูปจากกล้องหรือคลังภาพได้ หรือบันทึกโดยไม่ใส่รูปก็ได้
- แตะรายการเพื่อแก้ไขข้อมูลหรือเลือกลบ ระบบถามยืนยันก่อนลบ
- หากรูปภาพเดิมลบจาก Storage ไม่สำเร็จหลังจากบันทึกหรือลบข้อมูล แอปจะแจ้งเตือนว่ามีไฟล์ค้างให้ตรวจสอบ

## ตรวจสอบและ Build

```sh
flutter analyze
flutter test
flutter build apk --debug
flutter build web --dart-define-from-file=supabase.review.json
```

การทดสอบ Supabase จริงเป็นแบบ opt-in และควรใช้โปรเจ็กต์ทดสอบที่แยกไว้:

```sh
flutter test test/supabase_service_integration_test.dart --dart-define-from-file=supabase.local.json
```

การทดสอบนี้สร้าง anonymous test user และข้อมูลชั่วคราวใน Supabase จึงควรใช้กับ test project เท่านั้น การ build iOS ต้องใช้ macOS และ Xcode

## โครงสร้าง

- `lib/main.dart` เริ่ม Supabase anonymous session เมื่อมี config หรือเลือก in-memory demo service
- `lib/models/run.dart` แปลงข้อมูล `run_tb` เป็น Dart model และแยก storage path ออกจาก signed URL ที่ใช้แสดงรูป
- `lib/services/supabase_service.dart` จัดการ CRUD, upload, signed URL, rollback และ cleanup
- `lib/views/` มี splash, รายการ, ฟอร์มเพิ่ม และฟอร์มแก้ไข/ลบ
- `assets/images/` และ `assets/icon/` ใช้โลโก้และไอคอนจาก ZIP ที่แนบมากับงาน
- `supabase/schema.sql` ตั้งค่าตาราง, RLS และ private Storage bucket
- [workflow/CONTEXT.md](workflow/CONTEXT.md) เชื่อมข้อกำหนด การตัดสินใจ และ [ผลการตรวจสอบ](workflow/03-verification/results.md)

## อ้างอิง

- [Figma mockup: Project–flutter_run_tracker_app](https://www.figma.com/design/lLp119crNtKqtX4YC00DLw/Project--flutter_run_tracker_app?node-id=0-1&t=hhV5rp79vVYSdbhn-1)
- ไฟล์แนบ `flutter_run_tracker_app.zip` และ `FLUTTER_PROJECT_WORKFLOW.md`
