# FoodFaceStim V7 — Timing and Error Popup Patch

ฐาน: V6 sequence patch + V5 reserved test IDs 1001–1004. คัดลอก .m ทั้ง 13 ไฟล์ไปไว้ที่ root ของโปรเจกต์เดิม ไม่ต้องสร้าง order, noise หรือเปลี่ยนข้อมูลเก่า ไฟล์นี้ไม่รวมภาพหรือข้อมูล MAT. สำรอง ffs.m และค่าที่แก้เองก่อนแทนที่; ใช้ entrypoints รุ่นใหม่ในตารางเท่านั้น.

| Entry point | Version |
|---|---|
| Folder setup | setup_picture_folder_v_4.m |
| Rename + resize | rename_picture_files_v_5.m |
| Run 0.1 | run0_1_create_scramble_v_5.m |
| Run 0.2 | run0_2_set_order_v_7.m |
| Run 1 | run1_rating_v_13.m |
| Run 2 | run2_select_group_v_9.m |
| Run 3 | run3_create_block_v_10.m |
| Run 4 | run4_experiment_v_11.m |
| Run 5 | run5_collect_subject_v_8.m |
| Preview | run_display_preview_v_4.m |
| Practice QC | run_practice_plot_v_3.m |
| Helpers | ffs.m, ffs_error_popup.m |

## Display and timing
- Run 1: fixation target 1 s, stimulus 0.300 s, post-stimulus fixation at least 1 s; response phases still self-paced. Correct categorization only permits appeal. No change to trial count or order.
- Run 4: stimulus and response window 2.000 s; ITI 0.8–1.2 s using existing shuffled schedule. No response-dependent early image offset. No conversion of target durations to integer frame counts. Screen Flip deadline uses previous VBL timestamp + seconds - 0.5 * measured IFI; half IFI is scheduling slack to target nearest refresh, not duration calculation. Physical LCD changes still occur on refresh boundaries. Actual duration is derived from PTB VBL timestamps, not photodiode measurement.
- Run 4 starts Flip call earlier by ending event polling 20 ms before requested flip deadline. Queued keyboard presses are drained after offset, accepted only within original 2 s window and before actual offset. RT based on keyboard event timestamp; hardware response trigger near offset can be sent late. response_trigger_delay_ms and response_trigger_after_offset record this. Serial port blocking may still delay a flip.
- 600 px images, 325 px eccentricity, 30 px fixation. Main 60 trials, unique sequential stimulus markers 1–60; practice prefix, condition separate. Old raw data and old trigger protocols are not rewritten; Run 5 supports prior data.
- Before displaying trials, check nominal OS refresh and actual 60 consecutive PTB flip intervals after warm-up; tolerance ±0.5 Hz (59.94 accepted); fail if irregular interval (> 25% of expected IFI from median). Close probe window before Continue/Cancel popup. Reopen and measure again. No popup during trials. Extra startup time expected. If SkipSyncTests=1 software checks are NOT independent optical timing validation; validate with photodiode and EEG trigger before real data. Default remains 1; try 0 on Lab PC.
- Timing diagnostics after completed trials: actual_stim_duration, stim_duration_error_ms, timing_outlier (> half IFI + 2 ms); Run 4 also actual_iti, iti_duration_error_ms, iti_timing_outlier. Run 1 actual_pre_fixation and time_stim_onset/offset relative to start of trial sequence. Run 4 timestamps remain relative to block origin. p.refresh_check stores nominal and measured rates, samples, and both probe and active measurement. Run 5 new optional columns return NaN on older blocks; raw structs keep all fields.

## Errors
Every entrypoint catches runtime errors including parameter, file, geometry, metadata, save, and display errors. Full stack in Command Window, modal popup, original exception rethrown. PTB cleanup occurs before popup and keyboard queue flags prevent cleanup errors. Run 2 grid rejects invalid quotas using uialert and console output. Syntax/parse errors, MATLAB crashes, Ctrl+C or unavailable GUI cannot be guaranteed to produce a popup. Existing handled warnings are not promoted to fatal errors. No dialogs in timed trial loop.

## Test
1. run_display_preview_v_4, confirm 60 Hz popup and correct display.
2. run1_rating_v_13: practice_mode=1, practice_n_trial=12; verify actual stimulus duration and saved MAT.
3. run4_experiment_v_11: subject 1003, practice_mode=1, EEG=0, practice_n_trial=12; check duration and ITI logs. Test EEG on a separate recording after verifying timing. Do not mix main blocks with conflicting EEG/trigger/geometry settings.
4. To check error popup, temporarily set image_size_px=600, eccentricity_px=200 in Run 4 (geometry error), then restore 325. For Run 2 choose incorrect quota. No existing data should change.
5. run5_collect_subject_v_8 on test Subject 1004.

Validation: source/dispatcher references and ZIP integrity checked, no MATLAB/PTB runtime or physical lab display available for execution. Preserve raw data. Existing Run 3 planned condition trigger remains intentional; Run 4 replaces with sequential output codes.

PTB docs: https://psychtoolbox.org/docs/Screen-Flip ; https://psychtoolbox.org/docs/Screen-GetFlipInterval ; https://psychtoolbox.org/docs/Screen-FrameRate
