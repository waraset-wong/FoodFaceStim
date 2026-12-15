# FoodFaceStim 11.5

ตั้ง Current Folder ที่ code_experment ข้าง picture และ data ใช้ which ffs -all ตรวจว่าโหลด ffs.m ที่นี่ หลีกเลี่ยง addpath(genpath(...)) ในโครงการที่มีโค้ดเก่า
รัน F5 หรือทำ section 01–04 ตามลำดับ ส่วน 05 เป็นฟังก์ชัน ตรวจ subNum ทุกครั้งเพราะค่าเริ่มต้นต่างกันตามขั้นทดสอบ
อย่าเริ่มไฟล์ใหม่หากยังไม่ได้บันทึก section 04

## ทดสอบ 999 ด้วยรูปจริง

- เปิด run0_5_shared_999.m ตั้ง prepare_face=true แล้วรันทั้งไฟล์ ตรวจ PASS วัน 2 และ 3 หากพบข้อมูลบางส่วนให้ตรวจไฟล์ก่อน ห้ามลบข้อมูลผลการทดลองเพื่อบังคับให้ผ่าน
- เปิด run4_face_experiment.m ตั้ง subNum=999, day=2, session=1, block=1 หรือเลือก block ที่ยังว่าง ตั้ง practice_mode=0 และ EEG=0 ใช้ preflight_only=true เพื่อตรวจไฟล์ จากนั้นเปลี่ยนเป็น false เพื่อเปิดจอ
- Food ใช้ run0_1_food_setting.m ตั้ง picture_set='use' หลังเตรียมภาพจริง 6 กลุ่ม กลุ่มละ 256 ภาพใน picture/food_use/main จากนั้นตั้ง install_food=true ใน Run 0.5 เพื่อใช้ข้อมูลจำลองจาก food_999_inputs.zip โดยไม่ต้องแตกเอง หากมีข้อมูล Food อยู่แล้วระบบจะข้ามการติดตั้งทั้งหมด ตรวจ order ก่อนเปิด run4_food_experiment.m
- แยก 999 และรหัสตั้งแต่ 1000 ออกจากผลวิจัย ระวังรหัสเก่า 101–104 ที่เคยใช้ทดสอบ

## ลำดับสำหรับอาสาสมัคร

1. Run 0.0 สร้างโฟลเดอร์เมื่อจำเป็น ใช้ run0_0_shared_setup.m
2. Food ใช้ Run 0.1 เตรียมภาพ → 0.3 สร้าง order → 1 ให้คะแนน → 2 คัดภาพ → 3 Food สร้างบล็อก → 4 Food ทดลอง → 5 Food รวมผล
3. Face ใช้ Run 0.2 เตรียมภาพ → 3 Face สร้างบล็อก → 4 Face ทดลอง → 5 Face รวมผล ภาพหลักปกติหรือหมุน 180 องศาคู่กับ noise
4. ฝึกด้วย practice_mode=1 ใช้ภาพฝึกแยกจากภาพจริง วางการ์ตูนใน picture/face_practice/original ใช้เลข 1 ถึง 10 แต่ละคนมี 3 ไฟล์ เช่น 1_happy.jpeg, 1_neutral.jpeg, 1_angry.jpeg
5. ใช้ tool_shared_selftest ตรวจระบบ, tool_shared_preview ดูตัวอย่าง, tool_shared_practice_plot ดูผลซ้อม และ tool_food_rename จัดชื่อรูปอาหารเมื่อจำเป็น

## ทดสอบด้วย Demo ที่มีอยู่แล้ว

ไม่มีตัวติดตั้ง Run 0.4 ในชุดนี้ ข้อมูลเดิมใน data และ picture ยังใช้ได้ เลือกรหัสให้ตรงกับขั้นตอน ตารางนี้ใช้กับชุดจำลองเดิมเท่านั้น
| ID | โปรแกรม | ผลที่ตรวจ |
|---|---|---|
| 1000 | Run0.3 Food | สร้าง Day 1 order จาก demo |
| 1001 | Run1 Food | เริ่มจาก order อย่างเดียว เซฟ block 1 ได้และกันเขียนทับ |
| 1002 | Run2 Food | คัด 600 ภาพจาก 16 blocks |
| 1003 | Run3 Food | สร้าง order 2 วัน วันละ 300 ภาพไม่ซ้ำระหว่างวัน |
| 1004 | Run4 Food | เริ่มจาก order ตรวจการแสดงและตอบ |
| 1005 | Run5 Food | รวม 56 blocks ได้ 3,936 trials |
| 1006 | Run3 Face | สร้าง order จาก face_demo วันละ 20 blocks |
| 1007 | Run4 Face | ภาพกับ noise, ซ้าย/ขวา 30 ครั้งต่อฝั่ง |
| 1008 | Run5 Face | รวม 40 blocks ได้ 2,400 trials |
| 1009 | Run4 Food | เปลี่ยนรหัสเองและเปิด EEG เมื่อพร้อม |
| 1010 | Run4 Face | เปลี่ยนรหัสเองและเปิด EEG เมื่อพร้อม |

Run2 สำหรับ 1002 ใส่จำนวน 30,40,30 ในแถวคะแนน −4,−3,−2 ของ Negative ตามลำดับ ในแถว −1,0,1 ของ Neutral และแถว 2,3,4 ของ Positive ช่องอื่นเป็น 0 รวมคอลัมน์ละ 100
Run4 ตรวจ preflight_only=true ก่อน จากนั้นตั้ง false ทดสอบ 60 trials ดู missed flip, RT และ timeout ทดสอบวันที่สองและสามด้วยภาวะตรงข้ามกัน เมื่อทดสอบ hardware ตรวจไฟล์เครื่องรับว่าได้ 251, pre-state 241–244, stimulus 1–60, response ตามการตอบ, post-state 246–249 และ 252 ตรวจว่า ESC หรือ Cancel ไม่สร้าง block ที่อ้างว่าเสร็จสมบูรณ์
