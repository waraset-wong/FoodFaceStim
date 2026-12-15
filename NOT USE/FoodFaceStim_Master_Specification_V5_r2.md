# FoodFaceStim — Master Specification

**ฉบับ r2 | Pipeline V5 + Test ID Patch 1001–1004**  
วันที่จัดทำ: 14 ธันวาคม 2026 | เอกสารอ้างอิงการออกแบบและการใช้งาน MATLAB/Psychtoolbox

เอกสารนี้เป็น Single Source of Truth สำหรับทบทวนการออกแบบ ส่งต่องาน และกลับมาพัฒนาโปรแกรมในภายหลัง โดยอ้างอิง Source Code V5 และ Compatibility Patch ล่าสุดเป็นหลัก ไม่ใช่ผลการทดลองหรือเอกสารรับรองความแม่นยำของระบบ EEG

## 1. ภาพรวมและขอบเขต

การทดลองศึกษาการตอบสนองต่อภาพอาหาร (Food) เทียบกับภาพสิ่งของที่ไม่ใช่อาหาร (Object) โดยพิจารณาระดับความดึงดูดของภาพ ตำแหน่งภาพซ้าย/ขวา และภาวะหิว/อิ่มของบุคคล จุดสำคัญคือใช้คะแนนความดึงดูดรายบุคคลจาก Day 1 เพื่อสร้างชุดภาพสำหรับ Day 2 และ Day 3 ที่มีจำนวนภาพและการกระจายคะแนนของ Food กับ Object เท่ากัน ภาพหลักปรากฏคู่กับภาพ Scrambled ของภาพเดียวกันที่อีกด้านของจุด Fixation เพื่อใช้ในการออกแบบการศึกษาการตอบสนองเชิงตำแหน่ง เช่น N2pc และ ERP

**ขอบเขตปัจจุบัน:** ชื่อโปรเจกต์ FoodFaceStim รองรับงานต่อยอด แต่โค้ดชุดนี้มีเฉพาะ Food และ Object × Positive/Neutral/Negative เท่านั้น ยังไม่มี Face Stimulus, Facial Emotion task หรือ EGG acquisition ใน Pipeline นี้ ไม่ควรระบุว่ามีการพัฒนาโมดูลเหล่านี้แล้ว

| วัน | หน้าที่ | โปรแกรมหลัก | ข้อมูลที่ได้ |
|---|---|---|---|
| Day 1 | จำแนกภาพและประเมิน Appeal | Run 0.2 → Run 1 | คะแนนและความถูกต้องรายภาพ |
| ระหว่างวัน | คัดภาพรายบุคคลและสร้าง Order | Run 2 → Run 3 | 600 ภาพที่คัดแล้ว; Order สองวัน |
| Day 2 | ทดลองภายใต้ Hungry หรือ Full | Run 4 | EEG trigger และคะแนนภายใน 2 s |
| Day 3 | ทดลองภาวะตรงข้ามกับ Day 2 | Run 4 | EEG trigger และคะแนนภายใน 2 s |
| หลังจบ | รวมข้อมูลรายบุคคล | Run 5 | MAT รวมทั้งสามวัน |

หลักการสำคัญ: วันทดลองคือเลขลำดับ 1–3 ไม่ใช่วันที่ตามปฏิทิน; แยกไฟล์ราย Block; ไม่สุ่ม Order ใหม่เมื่อเริ่มเก็บข้อมูลแล้ว; เก็บ Practice และข้อมูลจำลองแยกจากข้อมูลวิจัยจริงในเชิงตรรกะ แม้อยู่ภายใต้ data/ เดียวกัน

## 2. Experimental Design และจำนวน Trial

| รายการ | Day 1 | Day 2 | Day 3 |
|---|---:|---:|---:|
| จำนวน Session | ไม่แยก | 2 | 2 |
| Block ต่อ Session | 16 ต่อวัน | 10 | 10 |
| Block ต่อวัน | 16 | 20 | 20 |
| Trial ต่อ Block | 96 | 60 | 60 |
| Trial ต่อวัน | 1,536 | 1,200 | 1,200 |
| ภาพหลักไม่ซ้ำต่อวัน | 1,536 | 300 | 300 |
| จำนวน Trial ต่อ 1 condition / Block | 8 | 5 | 5 |
| จำนวน Trial ต่อ 1 condition / วัน | 128 | 100 | 100 |
| การปรากฏของภาพเดิมต่อวัน | 1 | 4 | 4 |
| Valence ที่ใช้จัด condition | Original | Selected | Selected |

รวม Main Experiment ต่อ Subject = 56 Blocks และ 3,936 Trials (ไม่รวม Practice) โดย Day 2–3 มี 2,400 Trials รวมกัน จาก 600 ภาพที่คัดจาก Day 1 แต่ละภาพปรากฏในเพียงหนึ่งวันของ Day 2–3 และปรากฏ 4 ครั้งในวันนั้น: Right และ Left อย่างละครั้งต่อ Session × 2 Sessions

Factorial structure ภายในวัน: Image Type (2) × Valence (3) × Position (2) = 12 conditions. สำหรับการเปรียบเทียบ Day 2–3 เพิ่ม Fasting Condition (2) เป็นปัจจัยภายในบุคคลในระดับวัน รวม 24 combinations; Session และ Block เป็นโครงสร้างการทำซ้ำ ไม่ใช่ Valence เพิ่มเติม

Day 1 มี Food/Object อย่างละ 768 ภาพ; Original Valence อย่างละ 512 ภาพเมื่อรวม Type. Day 2–3 แต่ละวันมี Food/Object อย่างละ 150 ภาพไม่ซ้ำ (600 Trials ต่อ Type), Selected Valence อย่างละ 100 ภาพไม่ซ้ำ (400 Trials), Right/Left อย่างละ 600 Trials.

ข้อควรตีความ: Day 1 และ Day 2–3 ใช้ Task และระยะเวลา Stimulus ต่างกัน จึงไม่ใช่การทดลอง 3 ระดับ Hunger ที่มีขั้นตอนเหมือนกันทั้งหมด; ชุดภาพสองวันไม่ซ้ำกัน แม้จับคู่ distribution คะแนน จึงไม่ใช่การเปรียบเทียบ Hungry/Full ของภาพเดียวกันราย Image ID.

## 3. Coding convention และ Condition ID

| ตัวแปร | 1 | 2 | 3 |
|---|---|---|---|
| image_type_food_object | Food | Object | — |
| image_valence_positive_neutral_negative | Positive | Neutral | Negative |
| selected_valence_positive_neutral_negative | Positive | Neutral | Negative |
| position_right_left | Right | Left | — |
| response_food_object_unsure | Food | Object | Unsure |
| response_correct_incorrect_unsure | Correct | Incorrect | Unsure |
| fasting_yes_no | Hungry / Yes | Full / No | — |

สูตร Condition = (Type − 1) × 6 + (Valence − 1) × 2 + Position. Day 1 ใช้ Original Valence; Day 2–3 ใช้ Selected Valence. ค่า Trigger 101–112 = 100 + Condition (Run 4 เท่านั้น)

| Type | Valence | Right ID / Trigger | Left ID / Trigger |
|---|---|---|---|
| Food | Positive | 1 / 101 | 2 / 102 |
| Food | Neutral | 3 / 103 | 4 / 104 |
| Food | Negative | 5 / 105 | 6 / 106 |
| Object | Positive | 7 / 107 | 8 / 108 |
| Object | Neutral | 9 / 109 | 10 / 110 |
| Object | Negative | 11 / 111 | 12 / 112 |

ค่า Logical/Flag ใช้ 0/1 (เช่น completed_trial, practice_mode, EEG); ไม่ใช่ coding ของ Fasting. Missing data ใช้ NaN ไม่ใช่ 0 เพราะ 0 เป็นคะแนน Neutral. เพศเก็บเป็นข้อความ เช่น 'm'/'f' ตาม convention; มือถนัด 'r'/'l'. ตำแหน่ง Right/Left คือด้านของภาพหลัก ไม่ใช่ด้านของภาพ Noise หรือปุ่มตอบ.

## 4. โครงสร้างโปรเจกต์และเวอร์ชันไฟล์

Root ตัวอย่างบนเครื่อง Lab: `Z:\EEG\FoodFaceStim` โปรแกรมหา Root จากตำแหน่งไฟล์ .m (`mfilename('fullpath')`) ไม่ขึ้นกับ Current Folder เป็นหลัก จึงควรวาง Run scripts และ ffs.m ไว้ด้วยกัน

| ไฟล์ MATLAB | หน้าที่ |
|---|---|
| setup_picture_folder_v_3.m | สร้าง Folder tree และเตรียม Practice Order |
| rename_picture_files_v_4.m | เลือกกลุ่มเดียว; เปลี่ยนชื่อ/ขนาดภาพ |
| run0_1_create_scramble_v_4.m | สร้าง Noise และ Image Database รายชุด |
| run0_2_set_order_v_6.m | สร้าง Day 1 Order ราย Subject |
| run1_rating_v_11.m | Day 1 Categorization และ Appeal |
| run2_select_group_v_8.m | Manual selection จากคะแนน Day 1 |
| run3_create_block_v_9.m | แบ่งชุดภาพและสร้าง Order Day 2–3 |
| run4_experiment_v_8.m | แสดงภาพ, Rating, ส่ง Trigger |
| run5_collect_subject_v_6.m | รวมข้อมูลสามวัน |
| run_practice_plot_v_2.m | QC และ Plot ผล Practice |
| run_display_preview_v_2.m | ตรวจหน้าตาโดยไม่บันทึกผล |
| ffs.m | Shared function dispatcher และ Settings |

Patch ล่าสุด 1001–1004 เปลี่ยน 8 ไฟล์: ffs.m, Run 0.2, 1, 2, 3, 4, 5 และ Practice Plot (ชื่อเวอร์ชันเดิม) จึงต้องใช้เนื้อหาไฟล์จาก Patch ไม่ใช่ดูเลขท้ายชื่ออย่างเดียว. ไฟล์ที่เหลือใช้จาก V5 Full ZIP. ไม่มีความจำเป็นต้องลง Helper ffs_*.m รุ่นเก่าเพื่อรัน V5.

สภาพแวดล้อมเป้าหมาย: MATLAB R2020b, Psychtoolbox 3, Windows, BioSemiSerialPort สำหรับ EEG=1; Image Processing Toolbox ใช้ imresize ในการเตรียมภาพและ preload. ต้องทดสอบความพร้อมบนเครื่องจริง โดยเฉพาะ Graphics Driver, Keyboard, Screen และการเชื่อมต่อ Serial.

## 5. Stimulus pool และการเตรียมภาพ (Setup / Rename)

| Picture set | ภาพต่อกลุ่ม | ภาพหลักทั้งหมด | Noise ทั้งหมด | ใช้สำหรับ |
|---|---:|---:|---:|---|
| demo | 256 | 1,536 | 1,536 | ทดสอบ Main ด้วย ID สงวน |
| use | 256 | 1,536 | 1,536 | วิจัยจริง |
| practice | 10 | 60 | 60 | ซ้อมทุก Subject |

6 กลุ่มภาพต่อชุด: food_positive, food_neutral, food_negative, object_positive, object_neutral, object_negative. แต่ละชุดมี main/ และ noise/ ที่แยก 6 กลุ่มเหมือนกัน รวม 36 leaf folders. ภาพมาตรฐานบน Disk คือ PNG ขนาด 1000 × 1000 px (RGB หรือ Grayscale, ไม่มี Alpha และไม่ใช่ Indexed Color). ภาพบนหน้าจอคือ 800 × 800 px ซึ่งเป็นคนละ Parameter กับขนาดไฟล์.

```text
picture/
  demo/ | use/ | practice/
    main/<group>/<set>_<group>_001.png
    noise/<group>/<set>_<group>_001_noise.png
    image_database.mat
```

ตัวอย่าง: `practice_food_positive_001.png` จับคู่กับ `practice_food_positive_001_noise.png`. Local ID เริ่ม 1 ในทุกกลุ่ม; Global ID เรียงกลุ่ม Food P/N/Neg แล้ว Object P/N/Neg, สูตร (groupIndex−1) × n_image + localID. Global ID เป็นเอกลักษณ์เฉพาะ Picture Set ไม่ใช่ทั้งโปรเจกต์; การเชื่อมข้อมูลข้าม Subject ควรใช้ picture_set ร่วมกับ ID.

ขั้นตอน Rename V4: วางภาพใน main ของกลุ่มที่ถูกต้อง → เปิด List Dialog → เลือกเพียงหนึ่งกลุ่ม → Natural Sort → ตั้งชื่อใหม่ 001 เป็นต้นไป → ปรับขนาด 1000 × 1000 → ยืนยันก่อนเขียนไฟล์. ค่าเริ่มต้น fit_pad รักษาสัดส่วนและเติมเทา 128; stretch เป็นทางเลือกที่อาจทำให้รูปทรงเพี้ยน. มี Backup ของภาพเดิมในโฟลเดอร์งานย่อย; ไม่บังคับจำนวนใน Rename แต่ Run 0.1 ต้องมีชื่อมาตรฐานครบตามจำนวนที่คาดหวัง.

ข้อควรตรวจ: Rename V4 รับหลาย extension และสามารถคง Alpha ของต้นฉบับได้ แต่ Run 0.1 ไม่รับ Alpha/Indexed PNG. จึงต้องตรวจ Format หลังแปลงและ flatten transparency บนพื้นหลังที่กำหนดหากจำเป็น ไม่ควรเปลี่ยนชื่อหลังสร้าง Noise หรือ Database. ห้ามเปลี่ยนภาพจริงใต้ชื่อเดิมเมื่อมี Order หรือข้อมูลที่อ้างถึงแล้ว.

## 6. Run 0.1 — Scrambled image และ Image Database

ตั้ง `picture_set = 'practice'` / `'demo'` / `'use'` ให้ตรงกับชุดที่เตรียม แล้วรัน `run0_1_create_scramble_v_4`. ขั้นตอนนี้เป็นงานร่วมทั้งชุด ไม่ต้องใส่ Subject ID.

1. ตรวจภาพต้นฉบับทุกไฟล์ที่คาดหวัง ชื่อ ขนาด และช่องสี ก่อนสร้าง Noise.
2. แบ่งภาพ 1000 × 1000 เป็น Grid 10 × 10 รวม 100 tiles ขนาด 100 × 100 px ต่อ tile.
3. สุ่ม permutation ของ tiles ด้วย RNG Twister seed 2026; ไม่หมุน ไม่กลับด้าน ไม่ตั้งใจเปลี่ยนสี. Destination tile j รับ source tile perm(j) แบบ row-major.
4. เขียน Noise ใน temporary folder แล้ว publish ไปยัง noise/; บันทึก Database หลังจากภาพถูกย้ายสำเร็จ.
5. หากมี Database เดิมที่ set ตรงและคู่ภาพยังอยู่ จะเก็บของเดิมไว้ ไม่สร้างใหม่; หากมี Noise แต่ไม่มี Database จะหยุดให้ตรวจสอบ mapping ก่อน.

| Database field (db) | ความหมาย |
|---|---|
| picture_set | ชุดภาพ |
| image_global_id / image_local_id | ID ทั้งชุด / ในกลุ่ม |
| image_type_food_object | Type 1/2 |
| image_valence_positive_neutral_negative | Original Valence 1/2/3 |
| image_name / image_path | ชื่อและ relative path ภาพหลัก |
| image_scramble_name / image_scramble_path | ชื่อและ relative path Noise |
| image_scramble_order | N × 100 permutation matrix |
| scramble_grid / scramble_seed | 10 / 2026 |
| rng_initial / rng_final | สถานะ RNG ก่อนและหลังสร้าง |

ผลลัพธ์ `picture/<set>/image_database.mat` มี db และ RNG records. สำหรับ practice เรียกเตรียม Practice Order ด้วยหากยังไม่มี. เมื่อใช้ Scramble คู่กับภาพจริง จะรักษาการกระจายพิกเซลของต้นฉบับก่อนการ resampling แต่ไม่ได้รับรองว่าสองภาพมีความเด่นเชิงการรับรู้หรือ spatial frequency เท่ากัน. ต้องตรวจด้วย Pilot หากประเด็นนี้สำคัญต่อ N2pc.

## 7. Run 0.2 — Day 1 Order และการสุ่มแบบสมดุล

ตั้ง Subject (scalar หรือ vector) และ picture_set. ตัวอย่างสำหรับรหัสทดสอบใหม่:

```matlab
Subject = 1001;
picture_set = 'demo';
n_block = 16; n_trial = 96;
n_image = 256; n_per_group = 16;
```

อัลกอริทึม: โหลด Database และตรวจ 1,536 คู่ภาพ → rng('shuffle') ราย Subject → สุ่ม permutation 256 ภาพภายในแต่ละกลุ่ม → แบ่งเป็น 16 Blocks กลุ่มละ 16 ภาพ/Block → สุ่ม Right 8 / Left 8 → สุ่มลำดับรวม 96 Trials. ไม่มีเงื่อนไขจำกัด streak ของ condition ในโค้ดปัจจุบัน.

| กลุ่มภาพ | Right / Block | Left / Block | รวม / Block |
|---|---:|---:|---:|
| Food Positive | 8 | 8 | 16 |
| Food Neutral | 8 | 8 | 16 |
| Food Negative | 8 | 8 | 16 |
| Object Positive | 8 | 8 | 16 |
| Object Neutral | 8 | 8 | 16 |
| Object Negative | 8 | 8 | 16 |
| รวม | 48 | 48 | 96 |

ภาพแต่ละภาพปรากฏครั้งเดียวใน Day 1. โปรแกรมตรวจ condition count และ unique ID ก่อน Save. Output: `data/subN/day1/day0_rating_order_sbj_N.mat` มี blocks (16 struct), counts (16 × 12), group_order, rng_initial, rng_final.

รันซ้ำเมื่อมี Order เดิมและ set ตรง: ข้าม ไม่สุ่มใหม่. หากพบ legacy filename ที่ตรงเงื่อนไข จะ rename โดยไม่สุ่มใหม่; หากมีผลทดลองแต่ไม่มี Order จะหยุดสร้างใหม่สำหรับ Subject นั้น. Practice ไม่ถูกนับเป็นผล Main. ต้องเก็บ Order เป็นหลักฐานสำคัญในการตรวจสอบ Day 1 และการคัดภาพ.

## 8. Run 1 — Day 1: Rating & Categorization

วัตถุประสงค์คือสร้างคะแนน Appeal รายภาพจากผู้เข้าร่วมเอง และตรวจว่ามองเห็น/จำแนก Type ได้ถูกต้องหรือไม่. Run 1 ไม่ส่ง BioSemi hardware trigger ในเวอร์ชันนี้. รันครั้งละหนึ่ง Block โดยเลือก p.block = 1–16 เอง.

```matlab
p.subNum = 1001; p.day = 1; p.block = 1;
p.sex = 'm'; p.hand = 'r'; p.age = 20;
p.tall = 170; p.weight = 60;
practice_mode = 0; practice_n_trial = 24;
practice_state_rating = 1;
```

ขั้นตอนต่อ Block: ตรวจ Progress → Popup ยืนยัน → โหลด Order และ Metadata → เปิดหน้าจอ/Preload → SPACE เริ่ม → Pre-state 4 ข้อ → Trial 96 ครั้ง → Post-state 4 ข้อ → ปิดหน้าจอ → Save. ค่าอายุ/ส่วนสูง/น้ำหนักตัวอย่างต้องเปลี่ยนเป็นค่าจริง; BMI คำนวณ kg/(m²). Day 1 fasting fields มีไว้แบบ optional; ค่าเริ่มต้น NaN, ไม่ถือว่าเป็น Hungry หรือ Full.

| ลำดับใน Trial | ระยะเวลา | การแสดงผล |
|---|---|---|
| 1. Pre-fixation | 1 s | จุดกลางอย่างเดียว |
| 2. Stimulus | 300 ms nominal | Original + Noise + Fixation |
| 3. Post-fixation | 1 s | จุดกลางอย่างเดียว |
| 4. Categorization | Self-paced | What did you see? / Object Unsure Food |
| 5. Fixation ก่อน Appeal | 1 s เฉพาะ Correct | จุดกลาง |
| 6. Appeal | Self-paced เฉพาะ Correct | คะแนน −4 ถึง 4 + Fixation |
| 7. จบ Trial | Flip เป็น Fixation | เข้าสู่ pre-fix ของ Trial ต่อไป |

หลัง Trial สุดท้ายมี WaitSecs(fix_duration) อีก 1 s. ไม่มี timeout สำหรับ categorization/appeal ของ Day 1. RT เริ่มจาก onset ของหน้าคำถามนั้น ไม่ใช่ onset ภาพ. Stimulus offset จัดตาม IFI ที่วัดโดย PTB และบันทึก duration ที่วัดได้.

Correct: ให้ Appeal; Incorrect หรือ Unsure: ข้าม Appeal, บันทึก rate_appealing และ rt_appealing เป็น NaN; ไม่แสดงข้อความเฉลยโดยตรง. มีผลเชิงพฤติกรรมจากการข้ามหน้าคำถามที่ผู้เข้าร่วมอาจสังเกตได้. ระยะเวลาจริงขึ้นกับ RT; ไม่มีการบังคับจบในเวลาเดียวกัน.

## 9. Keyboard, State Rating และการพัก

| หน้าจอ | ปุ่ม | ความหมาย |
|---|---|---|
| Start | Spacebar | เริ่มหลังเตรียมภาพเสร็จ |
| Categorization | T / Space / U | Object / Unsure / Food |
| Abort | Escape | ยกเลิก Block ที่ยังไม่สมบูรณ์ |

| คะแนน | -4 | -3 | -2 | -1 | 0 | 1 | 2 | 3 | 4 |
|---|---|---|---|---|---|---|---|---|---|
| Key | W | E | R | T | Space | U | I | O | P |

ใช้ mapping เดียวกันใน Appeal และ State. หน้าจอผู้เข้าร่วมไม่แสดงชื่อปุ่ม มีเพียงระดับคะแนน/ชื่อ Category; Mapping พิมพ์ใน Command Window สำหรับ Operator. ต้องอธิบายปุ่มในช่วงฝึก. มี key-release check ก่อนหน้าคำถามสำคัญเพื่อไม่รับปุ่มค้างข้ามหน้า. Run 4 ใช้ event queue สำหรับ Trial Rating.

| Index | State | -4 | 0 | +4 |
|---:|---|---|---|---|
| 1 | Hunger | Extremely full | Neutral | Extremely hungry |
| 2 | Stress | Extremely relaxed | Neutral | Extremely stressed |
| 3 | Arousal | Extremely sleepy | Neutral | Extremely alert |
| 4 | Mood | Extremely negative | Neutral | Extremely positive |

p.rate1 และ p.rate2 เป็น 1 × 4 ก่อน/หลัง Block. Main เปิด State เสมอ. Day 1 มี 32 ชุดประเมิน / 128 คะแนน; Day 2 และ Day 3 วันละ 40 ชุด / 160 คะแนน; รวม 112 ชุด / 448 คะแนนต่อ Subject. Practice เปิดปิดได้; ถ้าปิดจะเป็น NaN ทั้งชุด. Run 4 ยังเก็บ RT ของ State; Run 1 ไม่เก็บ State RT ในโค้ดปัจจุบัน.

Break: Day 1 แนะนำ 60 s ระหว่าง Block, 300 s หลัง Block 4/8/12; Day 2–3 แนะนำ 60 s ระหว่าง Block และ 300 s ระหว่าง Session. โปรแกรมพิมพ์คำแนะนำให้พัก ไม่ใช่ Countdown บังคับ. Operator เริ่ม Block ถัดไปด้วยตนเอง. ไม่มีพักที่บังคับหลัง Block สุดท้าย.

## 10. Run 2 — Manual Individualized Image Selection

Input: Day 1 Order และ 16 Block files ของ Subject เดียวกัน. โปรแกรมตรวจ ID, Type, Condition, Trial, Path, completion flags, simulation และ State ก่อนรวม 1,536 Trials. คัดเฉพาะ Correct ที่มี Appeal ใน −4..4; Incorrect/Unsure ไม่ใช้. ไม่คัดตาม Original Valence โดยอัตโนมัติ.

สำหรับแต่ละ score r ให้ A_food(r) และ A_object(r) เป็นจำนวนภาพที่ผ่านเกณฑ์. ความจุร่วม C(r) = min(A_food(r), A_object(r)). ผู้ทดลองกรอกตาราง quota 9 × 3: แถวคะแนน −4..4; คอลัมน์ Negative, Neutral, Positive. ผลรวมแถวต้องไม่เกิน C(r); ผลรวมแต่ละคอลัมน์ต้องเท่ากับ n_per_group = 100 (ค่าเริ่มต้น). ใช้ quota ชุดเดียวกันกับ Food และ Object จึงได้ 100 ภาพต่อ Type × Selected Valence = 600 ภาพ.

| Score | Negative | Neutral | Positive |
|---:|---:|---:|---:|
| -4 | 25 | 0 | 0 |
| -3 | 40 | 0 | 0 |
| -2 | 35 | 0 | 0 |
| -1 | 0 | 30 | 0 |
| 0 | 0 | 40 | 0 |
| 1 | 0 | 30 | 0 |
| 2 | 0 | 0 | 35 |
| 3 | 0 | 0 | 40 |
| 4 | 0 | 0 | 25 |
| Total / Type | 100 | 100 | 100 |

ตารางนี้เป็นตัวอย่างสำหรับ Subject 1002 ไม่ใช่ threshold บังคับของทุกคน. หากมีภาพไม่พอต้องปรับ quota ตามจำนวนจริง ไม่สร้างคะแนนแทนหรือรวม Practice. แม้ Run 2 ยอม n_per_group=0 เพื่อกำหนดจำนวนเท่ากันเองได้ แต่ Pipeline Main ปัจจุบัน Run 3/4/5 คาดหวัง 100 ภาพ/กลุ่มและ Design มาตรฐาน จึงไม่ควรเปลี่ยนจำนวนโดยไม่แก้และตรวจทั้ง Pipeline.

หลังยืนยัน quota ใช้ rng(2026,'twister') สุ่มภาพจาก pool ของแต่ละ Type/Score แบบไม่ซ้ำ แล้วกำหนด Selected Valence ตาม quota. UI เรียง Neg/Neu/Pos แต่ในข้อมูลจัด Pos/Neu/Neg (1/2/3). Original Valence ยังคงอยู่. Output: day1_selected_images.mat พร้อม provenance ของภาพ/คะแนน/Block/Trial ต้นทาง. กราฟ Available และ Selected distribution ใช้ตรวจความสมดุล; หากมี Selection เดิม Run 2 โหลดและ Plot เท่านั้น ไม่สุ่มหรือ Save ใหม่.

## 11. Run 3 — แบ่งภาพ Day 2 / Day 3 และสร้าง Blocks

Input คือ Selection 600 ภาพจาก Run 2 และ Day 1 ที่สมบูรณ์. ค่าเริ่มต้น n_image_per_group=100, n_session=2, n_block_per_session=10, selection_seed=2026. แบ่งแต่ละ Type × Selected Valence เป็น 50 ภาพต่อวัน; ชุดสองวันไม่ซ้ำกันและรวมกันครบ Selection.

วิธีแบ่งตามคะแนน: สำหรับ Selected Valence แต่ละกลุ่ม นับ quota ต่อ score ที่เท่ากันใน Food/Object. ให้ Day 2 เริ่ม floor(count/2) และแจกส่วนเกินจาก score ที่เป็นเลขคี่แบบสุ่มจนได้ 50; Day 3 รับจำนวนที่เหลือ. ใช้ quota แบ่งราย score ชุดเดียวกันใน Food/Object; เมื่อ count เป็นเลขคี่ จำนวน score นั้นระหว่างวันต่างกันไม่เกิน 1. สุ่ม ID ภายใน pool ด้วย seed ที่ผูกกับ Subject. จึง match distribution ภายในวัน แต่สองวันอาจไม่เท่ากันเป๊ะทุก score.

| หน่วย | จำนวนภาพ/Trial |
|---|---:|
| 1 Type × Selected Valence ต่อวัน | 50 ภาพ |
| รวมภาพต่อวัน | 300 ภาพ |
| ต่อ Session | 300 ภาพ × 2 ด้าน = 600 Trials |
| ต่อ Block | 12 conditions × 5 = 60 Trials |
| ต่อวัน | 2 × 10 × 60 = 1,200 Trials |

การจัด Block: สุ่มลำดับภาพฝั่ง Right ภายในกลุ่ม จากนั้นสร้าง Left โดย circular shift เป็นจำนวนเต็ม Block (1–9 Blocks) เพื่อให้ภาพเดียวกันไม่อยู่ทั้งสองฝั่งใน Block เดียว. แบ่งกลุ่มละ 5 ภาพต่อด้านต่อ Block, รวม 12 conditions แล้วสุ่ม Trial order. Session ใหม่สุ่มการจัดใหม่. ทุก Session มีแต่ละภาพครบหนึ่งครั้งต่อด้าน.

Output สองไฟล์ `day2_experiment_order_sbj_N.mat` และ `day3_experiment_order_sbj_N.mat` ประกอบด้วย blocks 20 structs, counts 20 × 12, design (version=2), RNG states. design เก็บ daily_ids, selected_ids, split_counts, repeat_per_image, condition_per_block และขนาด Design. ตรวจความไม่ซ้ำใน Block, ความสมดุลและ side coverage ก่อน Save. หากมี Order เดิมจะตรวจความตรงกันและคงไว้; ไม่สร้างทับ Order ที่ต่างกันหรือสร้างใหม่เมื่อมีผล EEG แล้ว.

## 12. Run 4 — Main EEG/Behavioral Experiment

ใช้สคริปต์เดียวทั้ง Day 2 และ 3 ต่างกันที่ Subject, Day, Session, Block และ Fasting metadata. ตั้ง EEG=0 สำหรับทดสอบ Behavior ไม่มีการเปิด SerialPort; EEG=1 สำหรับส่ง Trigger ผ่าน BioSemiSerialPort. Run 4 ตรวจ Day 1 metadata, Order, selected valence, balance, fasting และไฟล์ที่มีอยู่ ก่อนเริ่ม. preflight_only=true ใช้ตรวจ Order/Path โดยไม่เปิด PTB (ยังมี Popup); ไม่ใช่การทดสอบ Hardware timing.

```matlab
subNum = 1003; day = 2; session = 1; block = 1;
fasting_yes_no = 1; fasting_duration_hr = 8.5;
EEG = 0; practice_mode = 0;
preflight_only = false; skip_sync_tests = 1;
```

| Phase | เวลา / หลักการ | หน้าจอ |
|---|---|---|
| Pre-state | Self-paced 4 ข้อ | State + Fixation |
| ITI | 800–1,200 ms | Fixation + Appeal scale |
| Stimulus | 2,000 ms fixed | Original + Noise + Fixation + Scale |
| Rating response | ภายในช่วง 2 s เดียวกับภาพ | กดครั้งแรกที่ valid |
| Trial ถัดไป | ITI เริ่มทันทีหลัง offset | ไม่มี fixation interval เพิ่ม |
| Post-state | Self-paced 4 ข้อ | State + Fixation |

ITI ใช้ linspace(.8,1.2,n_trial) แล้ว shuffle ด้วย seed 2026 + subject + day×100000 + session×1000 + block. ไม่ได้สุ่ม uniform แบบ independent ทุก Trial. เวลาแสดงภาพ/ITI ถูกแปลงเป็นจำนวน Frame โดย round(duration/ifi). ภาพยังคงอยู่ครบ 2 s แม้ตอบเร็ว; รับเฉพาะ key press แรกที่อยู่ในหน้าต่างเวลาที่กำหนด, ไม่รับ key ระหว่าง ITI หรือหลัง deadline. ไม่มี Category task ใน Run 4; คะแนน Appeal ไม่มีคำตอบถูก/ผิด. ถ้าไม่ตอบ rate_appealing, RT และ response_trigger เป็น NaN และ response_timeout=true.

เวลา nominal สำหรับ 60 Trials = 60 × (2+1) s = 180 s/Block; 20 Blocks ≈ 60 นาที/วัน เฉพาะ timed trials. หากพัก 18 ช่วง × 1 นาที และพักระหว่าง Session 5 นาที จะเพิ่ม 23 นาที/วัน ยังไม่รวม State Rating, Setup, Preload, Instruction, Save และ Practice.

## 13. Fasting, Counterbalancing และ Metadata

Fasting condition เป็นตัวแปรระดับวัน ไม่ใช่ Condition ID 1–12. เลข 1 = Hungry (fasting Yes), 2 = Full (fasting No). Day 2 และ Day 3 ต้องตรงข้ามกัน. ไม่ผูกว่า Day 2 ต้อง Hungry เสมอ. โปรแกรมตรวจค่าคงที่ภายในวันและตรงข้ามระหว่างวันที่มีข้อมูลแล้ว แต่ไม่สุ่มหรือจัด counterbalance ให้เอง.

| ตัวอย่าง assignment | Day 2 | Day 3 |
|---|---|---|
| Sequence A | 1 Hungry | 2 Full |
| Sequence B | 2 Full | 1 Hungry |

Operator ต้องกำหนดลำดับตามแผนที่อนุมัติและบันทึกไว้ภายนอกโปรแกรมก่อนเริ่มเก็บข้อมูล; จำนวนในแต่ละ sequence และเกณฑ์อดอาหาร/อาหารมื้อควบคุมยังไม่ได้กำหนดในโค้ดนี้. ค่า 8.5 h เป็นตัวอย่าง ไม่ใช่ข้อกำหนดการอดอาหาร. fasting_duration_hr หมายถึงเวลาตั้งแต่ได้รับพลังงานล่าสุดถึงมาถึงห้องทดลอง ใช้ค่าเดียวทุก Block ของวัน ไม่เพิ่มตามเวลาที่อยู่ใน Lab.

ข้อมูล demographic กรอก Day 1: subNum, sex, hand, age (ปี), tall (cm), weight (kg), bmi. Run 4 โหลดจาก Day 1 และเก็บ day1_ prefixes; ไม่กรอก demographic ซ้ำ. Day 1 fasting เป็น optional NaN; Day 2–3 main ต้องระบุ. Practice Run 4 ไม่ต้องมี Day 1 และไม่ใช้ fasting metadata; fasting ถูกตั้ง NaN. ไม่บันทึกวัน/เวลาปฏิทินในการเก็บหลัก; GetSecs และ timestamp สัมพัทธ์ใช้เพื่อ Timing QC เท่านั้น.

ก่อนเก็บจริงควรตรวจ hunger rating ว่าสอดคล้องกับ manipulation, ความหิวเปลี่ยนภายในวันหรือไม่ และกำหนดวิธีวิเคราะห์ order/session effect ล่วงหน้า. ไม่ตีความ fasting code เป็นผลการยืนยันสภาวะทางสรีรวิทยาโดยอัตโนมัติ.

## 14. EEG Trigger Dictionary และ Timing

Trigger สำหรับ Stimulus = 100 + condition ตามตารางข้อ 3. ไม่มีการเพิ่ม trigger ตาม fasting, session หรือ block; ใช้ metadata เชื่อมภายหลัง. ทุก Block มี marker เริ่ม/จบและ State onset เมื่อ EEG=1.

| Event | Trigger code | จุดที่ส่ง |
|---|---|---|
| Block start | 251 | หลัง SPACE และตั้ง block clock, ก่อน Pre-state |
| Pre Hunger / Stress / Arousal / Mood | 241 / 242 / 243 / 244 | หลัง Flip ของแต่ละคำถาม |
| Stimulus onset | 101–112 | หลัง Flip แสดงภาพ |
| Response -4 / -3 / -2 / -1 | 224 / 223 / 222 / 221 | เมื่อพบ valid first key event |
| Response 0 / +1 / +2 / +3 / +4 | 210 / 211 / 212 / 213 / 214 | เมื่อพบ valid first key event |
| Post Hunger / Stress / Arousal / Mood | 246 / 247 / 248 / 249 | หลัง Flip ของแต่ละคำถาม |
| Block end | 252 | หลัง Post-state ก่อนปิดหน้าจอ |

ที่ EEG=0: ไม่ส่ง hardware trigger แต่ยังเก็บ planned stimulus/response codes, trigger timestamps เป็น NaN. Run 4 บันทึก time_stim_onset, time_stim_offset, time_iti_onset จาก PTB เทียบกับ block clock; time_trigger และ time_response_trigger คือเวลาเริ่มเรียกส่งที่ Host, *_return คือเวลาหลังฟังก์ชันส่งคืน. ไม่ใช่เวลา TTL ถึง EEG recorder. State trigger เป็น onset คำถาม ไม่ใช่คะแนนที่ตอบ.

ระบบไม่ได้กำหนด serial pulse width, reset code, latency ของ hardware ใน Run 4 โดยตรง; ขึ้นกับ BioSemiSerialPort และอุปกรณ์. ก่อนเก็บจริงต้องตรวจ BDF/Status channel, marker sequence, response codes และ photodiode เทียบ onset/offset; เก็บ Practice EEG แยก recording. Run 5 ไม่อ่านหรือรวม BDF. Day 1 ไม่มีการส่ง trigger.

## 15. Shared Display Settings, Geometry และ UI

ค่าปัจจุบันใน Run 1, Run 4 และ Preview: background=128, image_size_px=800, eccentricity_px=430 (ระยะจาก center fixation ถึง center ของภาพแต่ละด้าน ไม่ใช่ระยะระหว่างภาพสองภาพ), fixation เป็น dot diameter 30 px, สีดำ. รูปคู่ห่าง center-to-center 860 px; gap ระหว่างขอบภาพ 60 px. Fixation อยู่กลาง gap เหลือช่องข้างละ 15 px. สำหรับหน้าจอ 1920 × 1080: fixation (960,540), ภาพซ้าย x=130–930, ภาพขวา x=990–1790, ทั้งสอง y=140–940, เหลือ 140 px ด้านล่าง.

```matlab
ui.fixation_shape='dot'; ui.fixation_size_px=30;
ui.fixation_line_px=3; ui.fixation_color=0;
ui.font_name='Arial'; ui.font_size_px=30;
ui.font_style=1; ui.text_color=0;
ui.rating_title_size_px=30;
ui.rating_score_size_px=30;
ui.rating_label_size_px=24;
ui.trial_rating_auto_fit=true;
```

`ffs.m` → ffs_display_settings() ปรับ UI ทั้งชุด; 'cross' หรือ 'dot', line_px มีผลกับ cross เท่านั้น. Font style 0 normal, 1 bold. ข้อความ score ใช้ -4 ถึง 4 ไม่มีชื่อปุ่ม. Appeal anchors: Extremely unappealing / Neutral / Extremely appealing.

| Layout field | ค่าเริ่มต้น (X,Y แบบ normalized) |
|---|---|
| rating_xy | [.50 .30; .50 .39; .50 .60] |
| trial_rating_xy | [.50 .88; .50 .925; .50 .965] (manual fallback) |
| instruction_xy | [.50 .15; .50 .25; .50 .35; .50 .64; .50 .74] |
| category_xy | [.50 .34; .50 .60] |

X เป็นจุดกึ่งกลางแนวนอนของข้อความ, Y เป็นตำแหน่งด้านบนตามระบบวางข้อความ. Run 4 auto-fit scale ใต้ภาพจาก text bounds จริง; manual layout ใช้เมื่อ auto_fit=false. Geometry guard ตรวจภาพและ scale ไม่ให้ล้น; main ไม่ย่ออัตโนมัติ. mini_screen=1 ใช้เฉพาะ Practice (ครึ่งหน้าจอ/ครึ่งขนาด). Fixation อยู่ทุก PTB-drawn frame ที่เตรียมไว้ รวม Loading, Instruction, State, Category, Appeal, ITI, Stimulus; ไม่ครอบคลุม OS popup หรือช่วงเปิด/ปิด window. Preview 5 หน้ากด Space เลื่อนไปหน้าใหม่ Escape ออก.

Visual angle ยังไม่สามารถสรุปจาก pixel อย่างเดียว ต้องวัดขนาดพื้นที่แสดงผลจริงและ viewing distance. V5 ขยายจาก 300 px เป็น 800 px; ห้ามรวมข้อมูลสอง geometry โดยไม่พิจารณา protocol.

## 16. Practice และการทดสอบผู้เข้าร่วม

Practice เป็น execution แยก ไม่ต้อง Run 0.2, Run 2 หรือ Run 3 ราย Subject ก่อน. ต้องมีภาพ practice/main + noise ครบ และ Database ของ Practice. shared order `data/practice_order.mat` มี 3 orders (Day 1, 2, 3) สร้างล่วงหน้าจากชื่อไฟล์มาตรฐาน. แต่ละวันใช้ 60 ภาพไม่ซ้ำจาก pool เดียวกัน (pool นำกลับมาใช้ในวันอื่นได้), ทุกช่วง 12 Trials ตามกลุ่มย่อยที่สร้างมีครบ 12 conditions. เลือก prefix 12, 24, 36, 48 หรือ 60 Trials; default 24. Practice Run 4 ใช้ nominal valence ของภาพเป็น selected valence สำหรับฝึกเท่านั้น ไม่ได้มาจากคะแนนบุคคล.

```matlab
practice_mode = 1;
practice_n_trial = 24;
practice_state_rating = 1;  % 0 = skip pre/post state
```

Day 1 ใช้ Run 1 เหมือน task จริง (300 ms, Category, Appeal เฉพาะ correct). Day 2/3 ใช้ Run 4 (2 s rating window, ITI). Practice ใช้ p.block=0; Run 4 session=0 ด้วย. Run 1 ยังตรวจ p.block ที่กรอกก่อนเปลี่ยนเป็น 0 และมี demographic ตัวอย่าง; Run 4 ไม่ต้องโหลด Day 1. EEG=0 เป็นค่าแนะนำสำหรับ Practice ปกติ.

ไฟล์ `data/subN/dayD/dayD_practice.mat` บันทึกเฉพาะ Practice ที่ทำครบ; ทำซ้ำจะแทนที่ล่าสุดของวันนั้นเท่านั้น. ถ้ายกเลิกไม่เซฟผลที่ทำไม่ครบและไม่เขียนทับ Practice เดิม. ไม่มี pilot_data/ แยก.

Practice QC: `run_practice_plot_v_2`, ตั้ง subNum, day, save_plot=0 หรือ 1. Day 1 accuracy = Correct / ทุก Trial (รวม Unsure ในตัวหาร), confusion matrix 2 × 3; Day 2/3 ใช้ response rate ภายใน 2 s ไม่ใช่ accuracy. รายงาน by condition, by type/side, median RT, mean stimulus duration, missed flip count, rating distribution และ mean ITI ถ้ามี. save_plot=1 เขียน MAT/FIG/PNG ของกราฟหลัก QC; ไม่เปลี่ยนผล Practice. Confusion figure แสดงแยกแต่โค้ดไม่ได้ export แยก. QC นี้ไม่สามารถยืนยันการจ้อง Fixation (ไม่มี eye tracking).

## 17. Operator workflow, Progress และประสิทธิภาพ

แต่ละ Run มีส่วน 01 EDIT PARAMETER SUBJECT, 02 EDIT PARAMETER SETTING PROGRAM, 03 CODE EXPERIMENT, 04 SAVE, 05 FUNCTION ตามรูปแบบหลัก. ffs.m รวม shared functions (display, confirmation, draw, attach/load Day 1, practice, progress, preload) ผ่าน ffs('action',...). สำรอง ffs.m ก่อน Patch หากมี Layout ที่ปรับเอง.

Run 1/4: เมื่อเปิดโปรแกรมจะแสดง Progress ของวันจากไฟล์ Main จริง. Done = metadata/จำนวน Trial/completion flags ผ่านการตรวจขั้นต้น; Pending = ไม่พบไฟล์; Review = พบแต่โหลดไม่ได้หรือไม่ตรงเงื่อนไข. First pending เป็นคำแนะนำ ไม่เปลี่ยน Block อัตโนมัติ; Practice indicator บอกว่ามีไฟล์หรือไม่เท่านั้น. Popup แสดง Subject, Day, Block/Session, Mode, state, EEG/fasting ตามที่เกี่ยวข้อง; Start/Cancel ค่า default Cancel. Run 2 มี Popup เพิ่มหลังกรอก quota. ผู้เข้าร่วมกด SPACE หลัง Preload เสร็จ ไม่ใช่ Enter. Escape ยกเลิกในช่วงที่ code poll key.

V5 โหลด image pairs ทั้ง Block ก่อนเริ่ม (อ่าน PNG → resize texture ถ้ามี imresize → MakeTexture → PreloadTextures). ไม่มีอ่านไฟล์ภาพใน timed trial loop. Run 4 พยายาม cache scale/fixation เป็น offscreen texture; ถ้าไม่ได้จะวาด scale ใหม่. GPU residency เป็น request ไม่ใช่การรับประกันว่าไม่มี jitter.

| จำนวน Trial | RGBA texture payload ที่ 800 px (2 ภาพ/Trial) |
|---|---:|
| Practice 24 | ~117 MiB |
| Run 4 60 | ~293 MiB |
| Run 1 96 | ~469 MiB |

ยังไม่รวม Driver overhead; หาก imresize ไม่มีจะใช้ texture ขนาดต้นฉบับและ memory อาจเพิ่ม. Log: [PROGRESS], [PREPARE], [SCREEN], [LOAD IMAGES], [READY], [SAVE]. หากช้าที่ Z: ให้ตรวจเวลาในแต่ละขั้นและทดลองบน Local copy ที่เหมือนกัน. ไม่เปลี่ยนภาพ/Order เพื่อแก้ช้า. Trial log ส่วนใหญ่พิมพ์หลัง timed sequence; print_trial_live ใช้ Run 4 Practice เท่านั้น. ความเร็วจริงยังไม่ถูก benchmark.

## 18. Data storage, การป้องกันข้อมูล และ File tree

```text
FoodFaceStim/
  *.m                       (12 MATLAB files)
  picture/<set>/...         (shared database, main, noise)
  data/practice_order.mat
  data/subN/
    day1/
      day0_rating_order_sbj_N.mat
      day1_practice.mat     (optional)
      day1_block01.mat ... day1_block16.mat
      day1_selected_images.mat
    day2/
      day2_experiment_order_sbj_N.mat
      day2_practice.mat     (optional)
      day2_session01_block01.mat ... session02_block10.mat
    day3/
      day3_experiment_order_sbj_N.mat
      day3_practice.mat     (optional)
      day3_session01_block01.mat ... session02_block10.mat
    subject_N_all_data.mat  (Run 5 derived output)
```

Main block MAT เก็บ struct p และเขียนหลังครบ Trial/State ทั้งหมด. ปิด PTB ก่อน Save และไม่รอ Space หลังจบ. ไม่อนุญาตเขียนทับ Main block. ไม่มี autosave ทุก 24 Trials และไม่มี automatic resume ในเวอร์ชันปัจจุบัน (ต่างจาก Specification r1). หากหยุดก่อนจบจะไม่มีผล Main ใหม่สำหรับ Block นั้น; EEG recording ที่ไม่ครบต้องแยกเก็บ/ทำเครื่องหมาย. Main save ใช้ save(file,'p') โดยตรง ยังไม่ใช้ local recovery mechanism เหมือน Practice.

Practice save: สร้าง local temporary MAT → copy ไป stage ใน data/ → ตรวจ byte size และ MAT variable p → movefile แทนที่ไฟล์ล่าสุด → ลบ local temp เมื่อสำเร็จ. ถ้า copy/replace ล้มเหลวเก็บ recovery MAT เพื่อกู้. ไม่ถือว่าการ recovery คือการ resume. ห้ามลบหรือสร้าง Order ใหม่เพื่อข้าม error โดยไม่ได้ตรวจข้อมูลที่อ้างถึง. Backup ข้อมูลดิบและ BDF ตามแผน Lab แยกจากไฟล์ derived.

Path ใน Order เป็น relative path เพื่อย้าย Root ได้โดยรักษาโครงสร้าง. ไม่มี raw EEG signal ใน MAT ของ Run 4; โปรแกรมบันทึก behavior, planned/host trigger times และ metadata เพื่อเชื่อมกับไฟล์ EEG ภายนอก.

## 19. Data dictionary — ตัวแปรหลักและการเชื่อม Day 1

ชื่อ field ตามโค้ดจริง ใช้ `p.` นำหน้าเมื่ออ่าน Block. เวกเตอร์ Trial โดยทั่วไป 1 × n_trial; Run 5 แปลงเป็นคอลัมน์ table. ไม่ใช้ชื่อย่อจาก Specification รุ่นแรกแทนชื่อจริง.

| Field | Scope / ความหมาย |
|---|---|
| subNum, day, block | ID, วัน, Block ในวัน/Session |
| session, block_global | Day 2/3; session 1–2; global block 1–20 |
| n_trial, trial | จำนวน Trial และ index ภายใน Block |
| n_block, n_session | จำนวน Block (Day 2/3 ต่อ Session), Session |
| sex, hand, age, tall, weight, bmi | demographic; Day 2/3 โหลดจาก Day 1 |
| fasting_yes_no, fasting_duration_hr | metadata ระดับวัน |
| picture_set, simulated, practice_mode | ชุดภาพและ flags แยกข้อมูลทดสอบ |
| image_global_id, image_local_id | Trial image IDs |
| image_name, image_path | ภาพหลัก |
| image_scramble_name, image_scramble_path | ภาพ Noise |
| image_type_food_object | Type code |
| image_valence_positive_neutral_negative | Original label |
| selected_valence_positive_neutral_negative | Selected label (Run 2/3/4) |
| position_right_left, condition | ด้านของภาพหลัก, combined ID |
| rate1, rate2, rate_label | State ก่อน/หลัง, ลำดับชื่อ 4 ข้อ |
| completed_trial, completed_block | Completion flags |
| response_food_object_unsure | Day 1: category response |
| response_correct_incorrect_unsure | Day 1: outcome code |
| rt_categorization | Day 1: RT จากหน้าคำถาม (s) |
| rate_appealing, rt_appealing | คะแนน/RT ของ Run ปัจจุบัน |
| response_timeout | Run 4: ไม่ตอบใน 2 s |

Run 2 เก็บ rating_source_block, rating_source_trial, rating_position_right_left, rating_original_condition เพื่อ trace ย้อนหลัง. Shared attach_day1 เชื่อมโดย subject + picture_set + image_global_id ไม่ใช่ trial index ปัจจุบัน. Prefix day1_ เช่น day1_rate_appealing, day1_rt_appealing, day1_block, day1_trial, day1_condition, day1_position_right_left, day1_response_* เก็บข้อมูลต้นทางที่ align กับภาพใน Run 4. day1_state_pre/post เป็น matrix 16 × 4 ของทั้งวัน. Run 4 reset rate_appealing เป็น NaN ก่อนเก็บใหม่ จึงไม่ทับคะแนน Day 1 ที่อยู่ใน day1_rate_appealing.

## 20. Data dictionary — Timing, Trigger และ Diagnostics

| Field | ความหมาย / หน่วย |
|---|---|
| stim_duration, response_duration | ระยะเป้าหมาย s (response_duration ใน Run 4) |
| fix_duration | Day 1 fixation 1 s |
| iti_min, iti_max, iti_shuf | Run 4 ITI nominal s และเวกเตอร์ที่ shuffle |
| ifi, stim_frames, iti_frames | Refresh interval s และจำนวน Frame (สอง field หลังใน Run 4) |
| actual_stim_duration, actual_iti | เวลาวัดจาก PTB s (ITI ใน Run 4) |
| missed_flip | max ของ missed flag/value จาก onset/offset Flip; ค่า >0 ใช้ตรวจ QC |
| time_stim_onset, time_stim_offset | Run 4 เวลา relative to block clock s |
| time_iti_onset | Run 4 ITI onset relative s |
| trigger, response_trigger | planned stimulus/response code |
| time_trigger, time_trigger_return | เวลาเริ่ม/จบ host stimulus trigger call s |
| time_response_trigger, time_response_trigger_return | เวลาเริ่ม/จบ host response trigger call s |
| time_block_start_trigger, time_block_end_trigger | host block marker timestamps |
| rt_rate1, rt_rate2 | Run 4 RT state s, 1 × 4 |
| time_rate1_trigger, time_rate2_trigger | host state marker timestamp 1 × 4 |
| EEG, EEG_enabled | เปิด/ปิด hardware ใน Run 4 |
| skip_sync_tests, timing_unverified | PTB bypass setting / flag |
| order_prepare_seconds | เวลาเตรียม Order/Metadata s |
| screen_open_seconds | เวลาเปิดหน้าจอ s |
| image_preload_seconds | เวลา preload รวม s |
| image_preload_pair_seconds | เวลาโหลดแต่ละคู่ s |
| image_texture_resident | ผล request GPU preload (NaN หากตรวจไม่ได้) |
| rating_cache_enabled | Run 4 offscreen rating cache flag |
| display, screen_rect | UI settings และหน้าจอที่ใช้จริง |
| image_size_px, eccentricity_px, fixation_size_px | geometry จริงใน run |
| state_rating_enabled, practice_state_rating | เปิด state และ setting practice |

Day 1 บันทึก actual_stim_duration, missed_flip และ RT แต่ไม่เก็บ timestamp stimulus/trigger แบบ Run 4. `timing_unverified=1` หมายถึง bypass sync checks ไม่ใช่การวัดว่า delay เป็นเท่าไร; ค่า 0 หมายถึงไม่ได้ bypass ไม่ใช่หลักฐาน photodiode validation. ไม่ควรใช้ field นี้อย่างเดียวรับรอง timing.

## 21. Run 5 — Aggregate Data และการใช้งานต่อ

ตั้ง subNum=1004, require_complete=1 (default). โหลด Day 1 ทั้ง 16 Blocks, Selection, Day 1 Order และ Day 2/3 Order. ตรวจ Subject, picture set, selected IDs, correct trials, fasting consistency, completion, simulation, order match (ID, condition, side, selected valence, trigger), และ daily sets ไม่ทับกัน. เก็บ Database mapping ถ้ามีไฟล์. ไม่แก้ไข raw Block หรือ Selection.

| Output field | โครงสร้างเมื่อครบ |
|---|---|
| p.day1_trials | table 1,536 rows; มี is_selected และ selected valence |
| p.day2_trials, p.day3_trials | table วันละ 1,200 rows |
| p.day1_blocks | cell 1 × 16 ของ raw structs |
| p.day2_blocks, p.day3_blocks | cell 1 × 20 ของ raw structs |
| p.day1_order, p.day2_order, p.day3_order | Order records |
| p.day1_selection, p.day1_selection_record | Selection พร้อม provenance |
| p.dayD_rate1, p.dayD_rate2 | matrix 16×4 หรือ 20×4 |
| p.dayD_completed_blocks, p.dayD_expected_blocks | จำนวน Block สำเร็จ / คาดหวัง |
| p.day2_missing_blocks, p.day3_missing_blocks | global block indices ที่ยังขาด |
| p.dayD_fasting_yes_no, p.dayD_fasting_duration_hr | fasting รายวัน |
| p.day2_EEG, p.day3_EEG | EEG mode รายวัน |
| p.complete, p.simulated, p.schema_version | completion, synthetic flag, schema=1 |

เพิ่ม convenience aliases เช่น p.day2_rate_appealing เป็น column vector ตลอดวัน. Trial tables เก็บ day/session/block/global block, fasting, EEG, timing flag, ID, labels, RT, paths และ event fields ตามวัน; diagnostics บางตัวอยู่ใน raw structs ไม่ได้ flatten ทุก field เป็น table. หากต้องวิเคราะห์ preload หรือ geometry ใช้ p.dayD_blocks.

Output `data/subN/subject_N_all_data.mat` (MAT -v7.3, เขียน temp แล้ว replace derived file). require_complete=0 อนุญาต Day 2/3 ไม่ครบและระบุ p.complete=false แต่ยังต้องมี Day 1 ครบ, Selection และ Order ทั้งสองวัน; ไม่ข้ามไฟล์เสีย. Practice ไม่ถูกนำมารวม. Run 5 ไม่ทำสถิติ, ERP preprocessing, BDF import หรือ plot วิจัยทั้งหมดโดยอัตโนมัติ; เป็นขั้นรวมข้อมูลเพื่อวิเคราะห์ต่อ.

## 22. Test Subjects 1001–1004 และการติดตั้ง

ใช้ V5 Full/Patch ร่วมกับ `FoodFaceStim_V5_test_subjects_1001_1004.zip` ล่าสุด. สำรอง scripts ที่ปรับเองและโฟลเดอร์ Subject ทดสอบเก่าก่อน. คัดลอก 8 scripts ใน compatibility_patch ไป Root และ data/sub1002–1004 ไป data/. ไม่ทับ picture/, practice_order.mat หรือข้อมูลจริง. 1001 ไม่มีข้อมูลตั้งต้น.

| ID | Day 1 blocks | Selection | Day 2/3 orders | Day 2/3 blocks | MAT | เริ่มทดสอบ |
|---|---:|---|---|---:|---:|---|
| 1001 | 0 | ไม่มี | ไม่มี | 0 | 0 | Run 0.1/0.2 แล้ว Run 1 |
| 1002 | 16 | ไม่มี | ไม่มี | 0 | 17 | Run 2 แล้ว Run 3 ได้ |
| 1003 | 16 | มี | มี | 0 | 20 | Run 4 |
| 1004 | 16 | มี | มี | 40 | 60 | Run 5 |

97 MAT files รวมทั้งสามชุดที่เตรียม; ไม่มี Aggregate ของ 1004 ล่วงหน้า. 1002 ใช้ quota ตัวอย่างข้อ 10; 1003 ตั้ง Day 2 Session 1 Block 1, fasting=1, EEG=0, practice_mode=0; ต้องมี Demo images/noise จริงครบเพื่อเปิด Task. 1004 คาดได้ 56 Blocks, 3,936 rows รวมสาม table. 1001 สร้าง Order ด้วย demo. รหัสเก่า 101–104 ยังสงวนเพื่อไม่ปะปนเป็นข้อมูลวิจัย.

Whitelist ปัจจุบัน `ismember(...,[101:104 1001:1004])`. ID สงวนใช้ demo; ID อื่นใช้ use สำหรับ Main. Practice ใช้ pool practice ทุก ID. ข้อมูลจำลองดัดแปลงจากต้นแบบเดียวโดย remap Image ID ภายในกลุ่มอย่างสอดคล้องกัน ไม่ใช่ผู้เข้าร่วมอิสระหรือผลที่วัดจากเครื่อง. ห้ามรวมในสถิติวิจัย. ไม่มี stimulus PNG หรือ EEG BDF ในชุด Test MAT.

## 23. Quality assurance และขั้นตอนก่อนเก็บจริง

| ขั้น | เกณฑ์ตรวจสอบ |
|---|---|
| Prepare | ภาพ 1000×1000 PNG RGB/Gray ไม่มี alpha/index, จำนวนครบ, matching noise |
| Order | Day 1 ครบ 1536 unique; 8/condition/block; Day 2/3 disjoint, 5/condition/block |
| Display | Preview ครบ 5 หน้า; Fixation ไม่หาย; Scale ไม่ทับภาพ; ไม่มี clipping |
| Practice | Day 1 12 หรือ 24 Trials; ถูก/ผิด/Unsure; State on/off; Save และ QC plot |
| Run 4 Test | 2 s fixed, ITI 0.8–1.2 s nominal, first valid response, timeout, correct codes |
| Trigger hardware | ตรวจ marker ใน EEG recorder และ photodiode onset/offset จริง |
| Metadata | รหัส subject/day/session/block, fasting, demographics และ geometry ตรงแผน |
| Recovery | ทดลอง Cancel/Escape ก่อนจบ; ไม่ทับ Main; Practice เก่ายังคงอยู่ |
| Run 5 | ทดสอบ 1004; 56 blocks และ 3936 rows; filter synthetic/Practice |

skip_sync_tests=1 เป็นค่าเริ่มต้นของ V5 เพราะเครื่องเดิมมีปัญหาเปิด Screen ใน strict mode. เป็นการ bypass บาง sync checks ไม่ได้แก้ต้นเหตุ. สำหรับ EEG จริงควรแก้ Graphics/Refresh synchronization และทดสอบ skip_sync_tests=0 หรือทำ independent timing validation ที่มีหลักฐานเพียงพอ. ตรวจ distribution duration/ITI, missed flips, host trigger call delays และ photodiode-to-EEG offsets. กำหนดเกณฑ์ยอมรับตามวัตถุประสงค์ ERP/N2pc ก่อนเก็บ. ห้ามสรุปความแม่นยำจาก log nominal อย่างเดียว.

ข้อจำกัดที่ต้องตัดสินใจเพิ่มเติม: วิธี counterbalance ที่อนุมัติ, เกณฑ์ fasting และ standardized meal, จำนวนอาสาสมัคร, viewing distance/visual angle, หลักเกณฑ์คัด Trial/Participant, การแก้ quota เมื่อภาพไม่พอ, วิธีบันทึก EEG/photodiode และ preprocessing/analysis plan. ปัจจุบันไม่มี eye tracking เพื่อยืนยันการจ้องจุดกลาง; การเปลี่ยนภาพ 800 px และ eccentricity 430 px ต้อง pilot ใหม่. ความเด่นของ Scrambled vs Original และการล้าจากจำนวน Trial ต้องตรวจเชิงทดลอง.

## 24. แผนวิเคราะห์ต่อยอด (ข้อเสนอ ไม่ใช่ผลหรือโมดูลที่เสร็จแล้ว)

Behavior Day 1: รายงาน categorization accuracy, incorrect/unsure, RT และ distribution ของ Appeal แยก Type × Original Valence × Side; ตรวจ selection feasibility และ score matching. Day 2/3: วิเคราะห์ Appeal, RT, timeout, State pre/post แยก fasting × Type × Selected Valence × Side; พิจารณา session/block/order, คะแนนต้นทาง Day 1 และ repeated image. อย่าแทน NaN ด้วย 0; อย่าถือ Trial เป็น independent participant.

EEG: เชื่อม Status trigger 101–112 กับ Block metadata และ BDF ที่ตรงกัน; ตรวจ marker count, onset latency และ trial retention ก่อน epoch. การวิเคราะห์ N2pc ต้อง re-code contralateral/ipsilateral ตามตำแหน่งภาพหลัก (Right stimulus → left posterior contralateral; Left stimulus → right posterior contralateral) และกำหนด electrode ROI/time window จากแผนวิเคราะห์หรือหลักฐานที่เกี่ยวข้อง ไม่ได้กำหนดใน V5. ERP amplitude/latency, การอ้างอิง, filtering, ICA, artifact rejection และ statistics ต้องอยู่ใน analysis pipeline แยก. หลีกเลี่ยงการนำ data จาก geometry ที่ต่างกัน หรือ timing ที่ไม่ผ่าน validation มาปะปนโดยไม่มีเกณฑ์.

## 25. แหล่งอ้างอิงภายในและสถานะเอกสาร

หลักฐานที่ใช้จัดทำ: Source Code ใน `FoodFaceStim_pipeline_v5/` (12 scripts และ README_pipeline_v5.md); 8 scripts ใน `FoodFaceStim_V5_test_subjects_1001_1004/compatibility_patch/` และ README_test_subjects_1001_1004.md; เอกสารเดิม FoodFaceStim_Master_Specification_r1.md และ FoodFaceStim_Run0_Update_v_1.md ใช้ตรวจประวัติเท่านั้น เมื่อขัดกับ Source Code ให้ใช้ V5 + Patch เป็นหลัก.

สิ่งที่เปลี่ยนจาก Specification เก่า: ขนาดภาพ/ตำแหน่งและ Fixation กำหนดแล้ว; Practice มี pool และ order แยก; State ใช้คะแนน −4..4; Run 2 กำหนด manual quota 100/กลุ่ม; Run 3–4 กำหนด 2×10×60; มี Trigger map; ไม่ทำ periodic autosave; Run 5 เป็น aggregation; Test ID หลัก 1001–1004. เอกสารฉบับนี้ไม่ได้แก้ Source Code หรือสร้างข้อมูลใหม่.

สถานะ: ตรวจสอบจากไฟล์ Source Code และเอกสารที่มีใน Project ไม่ได้ Execute MATLAB/Psychtoolbox หรือวัด Hardware timing บนเครื่อง Lab. ผลทดสอบ runtime ต้องบันทึกแยก. หากมีการแก้ Parameter บนเครื่องจริงหลัง Patch ให้ถือว่า local version ต้องตรวจ diff กับเอกสารฉบับนี้ก่อนใช้เป็น protocol.
