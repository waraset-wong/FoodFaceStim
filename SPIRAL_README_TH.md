# FoodFaceStim • Spiral 10×10 / 5×5
อ้างอิง waraset-wong/FoodFaceStim main db0082150c66afc207b569009b904727afb1c4a5

1. สำรองโปรเจกต์แล้ววาง code_experment ทับโฟลเดอร์ชื่อเดียวกันในสำเนา GitHub ใช้โฟลเดอร์ข้อมูลผู้เข้าร่วมใหม่ อย่าลบไฟล์เก็บจริงหรือเปลี่ยน protocol กลางการทดลอง
2. ตั้ง Current Folder ใน MATLAB เป็น code_experment แล้วสั่ง clear functions และ tool_spiral_check เพื่อตรวจสูตรกับ noise_test ของ GitHub โดยไม่เปิดจอ PTB
3. รัน run0_0_shared_setup แล้ว run0_1_food_setting ทีละชุด practice, use และ demo ถ้าจะใช้ สร้าง noise_spiral และ image_database_spiral.mat ใหม่ เก็บคลังเก่าไว้
4. Face ใช้ Python 3.10+ และ Pillow เช่นเดียวกับ Food บน Windows ติดตั้งด้วย py -3 -m pip install "Pillow>=11.3" ตั้ง python_cmd ในทั้งสองสคริปต์ให้ตรงกัน
   - เก็บภาพดิบใน picture/face_use/original, picture/face_practice/original และ picture/face_demo/original ตามชุดที่ใช้ ไม่ต้องโหลด Faces1000.zip
   - ชื่อภาพจริงและ Demo เช่น 01F_HA_C.png, 01F_NE_C.png, 01F_AN_C.png ส่วน Practice ใช้ 1_happy.jpeg, 1_neutral.jpeg, 1_angry.jpeg ถึงหมายเลข 10 โปรแกรมอ่านตัวตนและอารมณ์จากชื่อ หากชื่อไม่ตรงให้ตรวจต้นทางก่อนเปลี่ยนชื่อ
   - เปิด tool_face_rename.m ตั้ง picture_set='use' หรือ 'practice' หรือ 'demo' ทีละชุด รัน 01–03 เพื่อตรวจและดูรายการชื่อใน Command Window แล้วรัน 04 เลือก Convert ถ้าขึ้น Already prepared ให้ข้าม 04
   - โปรแกรมเก็บ original ไว้ สร้าง prepared/upright และ prepared/mapping.csv พร้อม manifest.json สำหรับตรวจความเปลี่ยนแปลง หากเปลี่ยนชุดภาพให้เก็บชุดเดิมพร้อม order และผลเก่าแยกไว้ แล้วเริ่มจากสำเนาโปรเจกต์สะอาด ห้ามผสมภาพที่เตรียมด้วยเวอร์ชันเก่า
   - รัน run0_2_face_setting.m ตั้ง picture_set='both' เมื่อเตรียมทั้ง practice และ use แล้ว หรือเลือกทีละชุด โปรแกรมตรวจไฟล์อีกครั้งก่อนติดตั้งภาพ สร้าง inverted, noise และตรวจความถูกต้อง ทำ demo แยกถ้าใช้งาน
5. สร้าง order ใหม่ตามปกติด้วย run0_3_food_rating_order → run1 → run2 → run3_food_blocks และ run3_face_blocks ตรวจ preflight ก่อนรันจริง ห้ามใช้ order เก่าที่ไม่มี noise_source_id
6. Food Day 1 สุ่มในหมวดต้นฉบับ Type × Valence ส่วน Day 2–3 ใช้ Type × selected_valence จากคะแนนของผู้เข้าร่วมภายในคลังของวันนั้น ชื่อโฟลเดอร์ valence เดิมจึงอาจต่างกัน Day 2 กับ 3 ยังคงแยกชุด Main ตามเดิม สุ่มหนึ่งต่อหนึ่งโดยห้ามจับตัวเอง คงคู่ทุกครั้งที่แสดงซ้ำในวันนั้น ข้ามวันสุ่มอิสระจึงอาจบังเอิญซ้ำได้ Practice ใช้ order กลางแยกวัน
7. Face จับคู่คนละคนในอารมณ์เดียวกัน รหัส face_001_positive / neutral / negative ใช้เลขเดียวกันต่อคนภายในแต่ละชุด ดู prepared/mapping.csv และ catalog_spiral.csv ภาพคงสัดส่วน เติมสีเทา 128 ด้านที่ขาด
8. p.noise_source_id อ้างอิง image_global_id ในฐาน Food หรือแถว catalog ของ Face ดูไฟล์ที่ใช้จริงใน image_scramble_path หรือ other_path
9. ใช้ค่า noise_test เริ่มต้น Spiral 1 รอบ strength 13 ศูนย์กลาง (500.5,500.5) รัศมี 500 px แล้วแบ่ง 10×10 ช่องใหญ่ สลับ 5×5 ช่องย่อยภายในแต่ละช่องใหญ่เท่านั้น ไม่เปลี่ยนขนาดแสดงบนจอหรือเวลานำเสนอ
