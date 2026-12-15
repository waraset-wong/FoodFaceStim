# FoodFaceStim V8 — Single-open display check

Patch ต่อจาก FoodFaceStim V7 (Timing & Error Popup) สำหรับ Run 1, Run 4 และ Display Preview เท่านั้น

## ติดตั้ง

สำรอง `ffs.m` และ Parameter ที่ปรับเอง แล้วคัดลอก 4 ไฟล์ MATLAB ไปยัง root ของโปรเจกต์ `Z:\EEG\FoodFaceStim`:

| ไฟล์ | หน้าที่ |
|---|---|
| `ffs.m` | ตรวจ nominal refresh โดยไม่เปิด window, ยืนยัน และตรวจ active display |
| `run1_rating_v_14.m` | Day 1 |
| `run4_experiment_v_12.m` | Day 2/3 |
| `run_display_preview_v_5.m` | ตรวจหน้าตาและ refresh |

ใช้ `ffs_error_popup.m` จาก V7 ต่อไป รวมถึง Run 0–3, Run 5 และ Practice Plot ที่ไม่ได้เปลี่ยน (ยกเว้น Run 1 ตามตารางข้างต้น) ไม่ต้องสร้างภาพ, database, order หรือ MAT ใหม่

## ลำดับใหม่

1. ตรวจ Parameter เบื้องต้น และเลือกจอจาก `screen_override` (`[]` = PTB screen index สูงสุด)
2. อ่าน `Screen('NominalFrameRate',screen)` และ `Screen('Rect',screen)` โดยไม่เปิด PTB window; หากไม่ผ่าน tolerance ให้แจ้ง Error ใน Command Window และ Popup
3. Popup Display settings: แสดงค่าที่ระบบรายงานและระบุชัดว่ายังไม่ได้วัด Flip timing กด Continue หรือ Cancel
4. Popup Subject & Progress (Preview เป็น confirmation ของ Preview); เตรียม order และข้อมูลตามโค้ดเดิม
5. ตรวจ nominal mode และ resolution ซ้ำกับจอที่ยืนยันไว้ แล้วเปิด PTB window เพียงครั้งเดียว
6. วัด PTB IFI และ consecutive flip intervals 60 ค่า หลัง warm-up (เกณฑ์เดิม V7) บน window ที่จะใช้ทดลองจริง หากไม่ผ่าน ปิด window และแจ้ง Error Popup พร้อม stack trace
7. หากผ่าน ให้ preload ภาพและแสดง Ready; ไม่ปิดเพื่อแสดง Success Popup อีก กด Space เริ่มตามโค้ดเดิม

`preflight_only=true` ของ Run 4 ข้ามการตรวจจอและไม่เปิด PTB ตามเดิม แต่ยังมี Subject confirmation ตามการตั้งค่าเดิม

## ค่าคงเดิม

- `expected_refresh_hz=60`, `refresh_tolerance_hz=.5` (59.94 Hz ผ่าน), `skip_sync_tests=1` ค่าเริ่มต้นเดิม
- Stimulus timing: Day 1 = 0.300 s, Day 2/3 = 2.000 s, ITI Run 4 = 0.8–1.2 s; scheduling/response/trigger code ไม่เปลี่ยน
- Geometry: 600 px / eccentricity 325 px / fixation 30 px, rating layout เดิม
- Trigger Run 4: 1–60, code เดิมทั้งหมด
- `p.refresh_check` ยังคง `ifi`, `ifi_hz`, `median_hz`, `mean_hz`, `interval_seconds`, `n_intervals`, `irregular_count`, `nominal_hz`, `nominal_hz_active`, `passed` และ field วัดจริงอื่น ๆ; เพิ่ม `nominal_preflight`, `nominal_hz_before_open`, `check_version='single_open_v1'`. ไม่มี `probe` ชุดแรกอีก เพราะไม่ได้เปิด window ทดสอบแยก ไม่มีการแก้ข้อมูลเก่า
- Run 5 V8 จาก V7 ใช้ต่อได้ (ไม่มีการอ้าง field `refresh_check.probe`)
- หากรัน Run รุ่น V7 กับ ffs ใหม่โดยไม่ส่ง preflight struct จะยังเปิดจอครั้งเดียว แต่ popup nominal อาจอยู่หลัง subject confirmation; ให้ใช้ entrypoint รุ่นใหม่เพื่อได้ลำดับที่ต้องการ

## ทดสอบบน Lab PC

1. `run_display_preview_v_5`: ตรวจว่า Display settings popup ขึ้นโดยยังไม่เปิด fullscreen, Continue, ยืนยัน Preview, เปิด PTB หนึ่งครั้ง แล้วดู Command Window ว่าผ่าน active check
2. ลอง Cancel ที่ Popup แรกและ Popup Subject (ต้องไม่เปิด window และไม่บันทึก block)
3. `run1_rating_v_14` และ `run4_experiment_v_12`: ทดสอบ practice 12 trials, EEG=0 สำหรับ Run 4
4. หากหน้าจอผิด mode ให้ตรวจ Windows Advanced display settings; Error ต้องออกทั้ง popup และ Command Window
5. ตรวจ `p.refresh_check` หลังจบ practice และ timing diagnostics เดิม

## ข้อจำกัด

ตรวจสอบจาก source/diff, dispatcher references และ ZIP integrity เท่านั้น ไม่ได้รัน MATLAB/PTB บนเครื่อง Lab; nominal mode เป็นค่าที่ระบบรายงาน ไม่ใช่ optical timing. การวัดจริงบน active window เป็น software check และยังต้องใช้ photodiode/EEG trigger validation ก่อนเก็บ EEG จริง โดยเฉพาะเมื่อ SkipSyncTests=1. จอและ refresh ที่เปลี่ยนหลัง confirmation จะถูกตรวจซ้ำก่อนเริ่ม; ไม่รับประกันการตรวจพบการเปลี่ยน setting ระหว่าง trial.
