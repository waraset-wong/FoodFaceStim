# FoodFaceStim V3.1 — code_setting

เปลี่ยนโฟลเดอร์ code_setting และ code_experment พร้อมกัน เก็บโฟลเดอร์เก่าไว้นอก MATLAB path การเปลี่ยนชื่อจาก V3 อย่างเดียวไม่ต้องสร้างภาพหรือ Order ซ้ำ

1. `run_setting_01_shared_setup.m` — สร้างโฟลเดอร์
2. `run_setting_02_food_rename.m` — จัดชื่อภาพอาหารและวัตถุ
3. `run_setting_03_face_rename.m` — จัดชื่อภาพใบหน้า
4. `run_setting_04_check_rename.m` — ตรวจผล Rename ทั้ง 6 ชุด
5. `run_setting_05_spiral_check.m` — ตรวจสูตร Spiral
6. `run_setting_06_food_noise.m` — สร้าง Noise อาหารและวัตถุ
7. `run_setting_07_face_noise.m` — สร้างภาพกลับหัวและ Noise ใบหน้า
8. `run_setting_08_check_noise.m` — ตรวจ Noise ทั้ง 6 ชุด
9. `run_setting_09_food_rating_order.m` — สร้างลำดับภาพ Day 1 รายคน
10. `run_setting_10_selftest.m` — ทดสอบระบบโดยไม่เปิด PTB
11. `run_setting_11_preview.m` — ดูหน้าจอทดลอง
12. `run_setting_12_practice_plot.m` — ดูผลหลังทำ Practice

ขั้น 02–03 ข้ามได้หากภาพพร้อมแล้ว ขั้น 10–12 เป็นเครื่องมือเสริม ขั้น 12 ใช้หลังมีผล Practice

# FoodFaceStim V3 • การเตรียมและตรวจภาพ
อ้างอิง GitHub waraset-wong/FoodFaceStim main db0082150c66afc207b569009b904727afb1c4a5 และการแก้ไข FaceTool v2 พร้อม RenameCheck

## ติดตั้ง
1. สำรองโปรเจกต์ก่อน ใช้สำเนาใหม่หากมีผู้เข้าร่วมที่ยังเก็บข้อมูลไม่จบ ปิดสคริปต์และบันทึกงานก่อนเปลี่ยนเวอร์ชัน
2. ย้ายโฟลเดอร์โค้ดเก่าไปเก็บนอกโปรเจกต์และ MATLAB path เพื่อไม่ให้ไฟล์เก่าซ้ำกัน แตก ZIP ให้ code_setting และ code_experment อยู่ข้าง picture, data และ noise_test เดิม คงการสะกด code_experment ตาม GitHub ห้ามลบ picture หรือ data
3. เปิด MATLAB ใหม่ ตั้ง Current Folder เป็น code_setting โปรแกรมจะเพิ่ม path ของ code_experment ให้เอง คง Python และ Pillow ชุดเดิมที่ใช้ Rename ถ้าใช้คำสั่ง Python เฉพาะเครื่องให้ตั้ง python_cmd ในสคริปต์ที่เรียก Python

## เตรียมภาพ
- รัน run_setting_01_shared_setup.m แล้ว run_setting_04_check_rename.m หากภาพพร้อมแล้วไม่ต้อง Rename ซ้ำ หากมี REVIEW ให้เปิด issues.csv ดูไฟล์ที่เกิน ชื่อที่ไม่อยู่ในรายการจะไม่ถูกใช้สร้าง Noise
- ถ้าจำเป็นต้องแปลงต้นฉบับ ให้ใช้ run_setting_02_food_rename.m หรือ run_setting_03_face_rename.m ทีละชุด Run 01–04 แล้วกด Convert ทาง Food ล็อกการแปลงหากมีคลังที่เตรียมแล้ว ให้เปลี่ยนชุดในสำเนาแยกเท่านั้น
- รัน run_setting_05_spiral_check.m เพื่อตรวจสูตรกับ noise_test เดิม
- รัน run_setting_06_food_noise.m ครบทุก Section ทีละ picture_set ได้แก่ practice, demo และ use ถ้ามี image_database_noise.mat อยู่แล้วจะใช้ซ้ำ ถ้าตรวจไม่ผ่านให้ตั้ง rebuild_noise=true แล้วรันใหม่เฉพาะชุดที่ต้องการ
- รัน run_setting_07_face_noise.m เลือก both (practice และ use) แล้วทำ demo แยกอีกครั้ง ใช้ operations เดิมครบทุกขั้น
- ทั้งสองโปรแกรมสร้างภาพใหม่ในพื้นที่ชั่วคราว ตรวจอ่านกลับ แล้วเก็บโฟลเดอร์ noise เดิมไว้ใน _noise_backup ใต้ชุดภาพนั้นก่อนติดตั้งชุดใหม่ เตรียมพื้นที่ดิสก์ให้พอสำหรับชุดใหม่ด้วย โฟลเดอร์ noise_spiral และฐานข้อมูลเก่าจะถูกเก็บไว้โดยไม่เขียนทับ ห้ามรันพร้อมกันหลายหน้าต่าง
- Food ใช้ picture/food_<set>/noise/<group> และ image_database_noise.mat ส่วน Face ใช้ picture/face_<set>/noise และ noise_spiral_map.mat
- รัน run_setting_08_check_noise.m จาก code_setting ครั้งเดียว ใช้เวลาตรวจทุกภาพเพราะคำนวณ Spiral strength 13 รัศมี 500 ตามด้วย Main 10×10 และ Sub 5×5 แล้วเทียบแบบพิกเซลต่อพิกเซลโดยใช้ seed ที่บันทึกไว้ ไม่เปิด PTB และไม่แก้รูป
- เปิด noise_reports/<เวลา>/summary.csv, groups.csv และ issues.csv เป้าหมาย Food 1536 + 1536 + 60 และ Face 60 + 72 + 30 รวม 3294 ภาพ PASS คือครบและตรงสูตร REVIEW คือมีไฟล์เกิน FAIL คือข้อมูลขาดหรือไม่ตรง หากฐานข้อมูลหายจะยืนยันสูตรไม่ได้และ Verified เป็น 0 แม้มี PNG อยู่
- ตรวจการจับคู่ใน order แยกจากการตรวจไฟล์ภาพ ตัวตรวจ Noise เทียบกับภาพต้นทางของ Noise เอง ส่วนการทดลองสุ่มจับคู่คนละภาพในกลุ่มเดียวกันตามเวอร์ชันก่อนหน้า

## ใช้งาน
สร้าง order สำหรับรหัสใหม่ด้วย run_setting_09_food_rating_order.m ใน code_setting จากนั้นเปลี่ยน Current Folder เป็น code_experment สำหรับ Run 1–5 รักษาข้อมูลที่บันทึกแล้วไว้กับเวอร์ชันเดิม ไม่ใช้ order ที่ยังอ้างถึง noise_spiral กับรอบใหม่ ใช้ preflight และทดสอบกับชุด Demo ก่อนเก็บจริง
