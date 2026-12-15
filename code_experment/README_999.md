# 999 • ทดสอบภาพจริงสำหรับ V11.3
สำรองโค้ดเดิมที่แก้เอง นำไฟล์ใน code_experment ไปวางทับที่เดิม ไม่ต้องแตก food_999_inputs.zip เอง
1. ตรวจภาพใน picture/face_use/original ครบ 3 อารมณ์ต่อคน เช่น 01F_HA_C.png, 01F_NE_C.png, 01F_AN_C.png
2. รัน run0_5_shared_999 กด Start เตรียมภาพที่ขาด สร้าง Face order จากรายชื่อภาพในเครื่อง และติดตั้ง Food Day 1 จำลองกับ order Day 2–3 โดยไม่ต้องมีภาพอาหารก่อน ไม่ทับข้อมูลเดิมที่ไม่ได้ติดป้ายทดสอบ 999
3. รัน run4_face_experiment ค่าเริ่มต้น subNum=999, day=2, session=1, block=1, practice_mode=0, preflight_only=false, EEG=0 หลังบันทึกแล้วเปลี่ยน block ก่อนรันใหม่
4. เมื่อต้องการลอง Food เตรียมภาพต้นฉบับ 6 กลุ่ม กลุ่มละ 256 ใน picture/food_use/main เช่น use_food_positive_001.png แล้วรัน run0_1_food_setting ตั้ง picture_set='use' หากยังไม่มีฐานภาพและ noise จากนั้นรัน run4_food_experiment ไม่ต้องทำ Run1–3 ซ้ำ
999 เป็นรหัสทดสอบภาพจริง คะแนนจำลองผูกกับเลขภาพเท่านั้น ต้องตัดออกจากการวิเคราะห์เสมอ รหัสตั้งแต่ 1000 ใช้ demo ต่อไป รอบฝึกใช้ practice ตามเดิม หากต้องการตรวจ path อย่างเดียวตั้ง preflight_only=true
