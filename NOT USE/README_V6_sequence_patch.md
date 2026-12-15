# FoodFaceStim — Lab Patch (V6 sequence)

ฐานโค้ด: Pipeline V5 + Test ID 1001–1004 Patch + Run 4 v9.

## ติดตั้ง
สำรอง `ffs.m` และการตั้งค่าเฉพาะเครื่อง แล้วคัดลอกไฟล์ MATLAB 5 ไฟล์ในชุดนี้ลงใน project root เดิม ไม่ต้องสร้าง Image Database, Noise, Practice Order, Selection หรือ Main Order ใหม่ ไม่แก้ไฟล์ MAT เดิม

| File | Change |
|---|---|
| `ffs.m` | Fixed rating anchors, same baseline across rating screens, geometry validation, sequence trigger generator/validator |
| `run1_rating_v_12.m` | New geometry and shared rating display |
| `run4_experiment_v_10.m` | New geometry and sequential stimulus markers, legacy order retained |
| `run5_collect_subject_v_7.m` | Aggregate and validate old condition markers and new sequential markers |
| `run_display_preview_v_3.m` | 9 preview pages, including all four state ratings |

## Geometry
ทั้ง Run 1 / Run 4 / Preview: 600 x 600 px, eccentricity 325 px, fixation dot 30 px. On 1920 x 1080: left image x=335..935, right x=985..1585; center y=540, image y=240..840. Gap=50 px; clearance from fixation edge=10 px each side. Rating scale in Run 4 stays below images.

## Rating scale
`ui.rating_score_step_fraction = .075` gives 144 px between scores on a 1920 px window. Each score is drawn independently with the same baseline; 0 and Neutral are horizontally aligned to fixation center (different vertical rows to avoid overlap). Each endpoint label is centered under -4/+4. State labels and Appeal labels are now cell arrays of 3 strings; edit in `ffs_display_settings`. Do not use spaces to control positions. X values in old rating_xy/trial_rating_xy are retained for compatibility but the rating renderer uses fixed anchors; Y remains editable. No key mapping or rating codes changed. Run 2 is an image selection tool and does not display these participant rating screens.

## Run 4 stimulus marker
`stimulus_trigger_max = 50` (default as requested). Planned stimulus marker is `mod(j-1,stimulus_trigger_max)+1`, where j is the actual display sequence within a block. Practice 12 -> 1..12. Main block remains 60 trials: 1..50, then 1..10. Codes repeat on trials 51..60; raw trigger alone does NOT uniquely identify trial in a 60-trial block. For unique trial markers, recommended `stimulus_trigger_max = 60` before any real data collection. Do not change marker protocol within a dataset.

| MAT field | Meaning |
|---|---|
| `p.trigger` | actual planned stimulus marker code (sent only when EEG=1) |
| `p.order_trigger` | original Run 3 / practice order marker 101–112, not sent in V10 |
| `p.condition` | original 1–12 experimental condition, unchanged |
| `p.stimulus_trial_index` | actual presentation order, 1..n_trial |
| `p.stimulus_trigger_cycle` | 1 for first cycle, 2 after rollover |
| `p.stimulus_trigger_max` | marker range maximum |
| `p.stimulus_trigger_version` | 2 for sequential protocol; Run 5 assigns 1 for legacy blocks |
| `p.stimulus_trigger_scheme` | trial_sequence_modulo |

No changes to response markers (210–214, 221–224), pre-state (241–244), post-state (246–249), block start (251), block end (252), conditions or trial order. No change in 2 s stimulus window or ITI. Run 5 retains raw codes and adds columns to the output, including legacy original order codes and version. V10 blocks mixed trigger/geometry protocols in existing EEG-enabled main datasets. Existing non-EEG tests can still use the new protocol.

## Test on lab PC
1. `run_display_preview_v_3`: Space = next, Esc = exit. Confirm the scores and labels on all four state screens and Appeal.
2. `run4_experiment_v_10`: defaults to Subject 1003, Day 2, practice 12, EEG=0. Verify log and MAT before enabling EEG.
3. For a hardware test, set EEG=1 and use a separate practice recording. Check stimulus marker count/order, marker return/reset, and photodiode onset vs trigger.
4. Choose marker max 50 or 60 and geometry before collecting real subjects. If using 50, align EEG by block boundaries and ordered stimulus events, not trigger number alone.
5. `run5_collect_subject_v_7` can aggregate legacy test subject 1004 without regenerating data.

`skip_sync_tests=1` remains unchanged; timing is NOT independently validated. A new lab PC requires its own timing validation. No MATLAB/PTB/hardware execution was available here. Python checked sequence arithmetic for practice lengths and 60 trials, and checked legacy trigger/order matching on all 40 synthetic main blocks of Subject 1004. The visual alignment must be verified with Preview on the actual display/renderer.
