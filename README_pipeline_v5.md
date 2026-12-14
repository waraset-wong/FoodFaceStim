# FoodFaceStim Pipeline V5 — Display, start confirmation and preload update

## Upgrade an existing project (recommended)

Use the **patch ZIP** (4 MATLAB files plus this README). Copy into `Z:\EEG\FoodFaceStim` beside the current Run scripts. Replace `ffs.m` after backing up the V4 copy. Run the new filenames, not the older Run 1/Run 4/Preview. Do not overwrite existing `data/` or `picture/`. Do not recreate the image database, scramble images, or order just for this update.

The full V5 ZIP contains the entire V4-compatible pipeline, empty picture folders and the original prebuilt practice order. It is intended for a new project. It does not contain actual stimulus images or participant data.

| File | Change |
|---|---|
| `ffs.m` | Shared display, popup, progress, geometry check and image preload |
| `run1_rating_v_11.m` | Day 1, persistent fixation, SPACE start, preloaded textures, optional practice state |
| `run4_experiment_v_8.m` | Day 2/3, persistent fixation, SPACE start, optional practice state, cached rating scale |
| `run_display_preview_v_2.m` | Preview new geometry and text; SPACE advances; Escape exits |

Other V4 Run scripts remain compatible with the new `ffs.m`. Their `ffs('confirm',...)` calls now display a Start/Cancel popup. Their selection, randomization, and aggregation algorithms are unchanged. In the full ZIP only their confirmation comments have been updated. Existing Run 5 retains the new fields in the raw block structures; the trial table schema is unchanged.

## Settings

Both display scripts use `image_size_px = 800`, `eccentricity_px = 430` (center-to-center horizontal distance). Day 1 uses the `p.` settings directly; Run 4 assigns the corresponding scalar settings to `p`. Preview has the same geometry. The default fixation settings in `ffs.m` are:

```matlab
ui.fixation_shape='dot';
ui.fixation_size_px=30;
ui.fixation_line_px=3;
ui.score_text='-4      -3      -2      -1      0      1      2      3      4';
ui.appeal_labels='Extremely unappealing                 Neutral                 Extremely appealing';
```

All PTB-drawn screens in Run 1 and Run 4 contain fixation from the first prepared frame until screen closure. This includes loading, instruction, pre/post state rating, fixation-only, stimulus, categorization, appeal rating, and ITI. OS popup and PTB screen initialization/shutdown are outside the experimental display. The Day 1 category labels show `Object                 Unsure                 Food`, without key names. The mapping stays T=Object, SPACE=Unsure, U=Food; rating mapping stays W E R T SPACE U I O P = -4..4. Operator mappings are printed in the command window.

The new 800 px images would overlap the old Run 4 rating layout. By default the scale is fitted below the image pair using actual text bounds. For manual control:

```matlab
ui.trial_rating_auto_fit=false;
ui.trial_rating_xy=[.50 .88; .50 .925; .50 .965];
```

Coordinates are [horizontal center, vertical top] fractions. `ui.rating_xy`, `ui.instruction_xy`, `ui.category_xy`, font name/style/sizes and fixation are still configurable in `ffs.m`. Geometry is checked; main stimuli are not silently shrunk. At 1920x1080 the image rectangles are x=130..930 and x=990..1790, y=140..940; the central gap is 60 px, and there are 140 px below the images. 1660 px is the minimum width for the image pair alone; height also needs space for the rating scale. Debug mini-screen scales geometry and fonts by half.

## Operator and participant flow

1. Edit subject/day/session/block and practice settings as usual.
2. Start Run 1 v11 or Run 4 v8. Progress is read from saved blocks on the selected day; missing/invalid/incomplete main files are not counted as done. The popup shows subject, mode, requested block/session, completed and pending blocks, files needing review, first pending block and whether a practice file exists. The practice file indicator only reports existence, not QC. Day 1 has 16 blocks (no separate session index); Day 2/3 have two sessions of 10 blocks. No automatic block selection or main overwrite.
3. Click Start or Cancel in the operator popup. For Run 4 practice, no Day 1 metadata/order is required. Main Run 4 shows Day 1 demographics when available and validates them later as usual.
4. Preparation checks order and metadata, opens PTB, loads textures and shows the instruction screen. The participant presses a fresh SPACE to begin; Escape aborts. The key must be released before subsequent questions.
5. Complete pre/post state ratings (if enabled) and trials. The window closes before a single end-of-block save. Practice replaces the latest completed practice only. Main blocks are protected from existing-file overwrite.

## Practice state ratings

```matlab
practice_mode = 1;
practice_n_trial = 12;     % 12,24,36,48,60
practice_state_rating = 1; % 1=Hunger/Stress/Arousal/Mood pre and post; 0=skip
```

Default is ON, in both Run 1 and Run 4. Main state ratings always run. Values are stored in `p.rate1`, `p.rate2` (NaN if disabled); flags are `p.state_rating_enabled`, `p.practice_state_rating`. Run 4 keeps existing state trigger codes if EEG=1. Keep practice EEG in a separate recording.

## Load performance and diagnostics

Day 1 previously decoded images and created textures during the trial loop. Both V5 runs prepare all pairs before the participant presses SPACE; no image disk reads in timed trials. Run 4 tries to render the static rating/fixation screen once as an offscreen texture; if unavailable it logs a warning and draws the scale directly. Both request GPU texture residency via Screen('PreloadTextures') and record the result. Actual driver support/residency is not guaranteed. Fullscreen 800x800 RGBA estimates: Day 1 192 textures ~469 MiB; Day 2/3 120 textures ~293 MiB; additional driver memory applies. If Image Processing Toolbox is unavailable, source images are used at full texture resolution and memory may increase. Use a capable GPU and a local copy of the unchanged project/images for diagnosis if Z: is slow. Do not relabel/reorder prepared images.

Logs distinguish `[PROGRESS]`, `[PREPARE]`, `[SCREEN]`, `[LOAD IMAGES]`, `[READY]`, `[SAVE]`; image loading progress appears every six pairs (plus first/last). In the saved block `p.order_prepare_seconds`, `p.screen_open_seconds`, `p.image_preload_seconds`, `p.image_preload_pair_seconds`, `p.image_texture_resident` and Run 4 `p.rating_cache_enabled` help diagnose slowdown. Practice save retains the existing local recovery mechanism. Timed trial logs are deferred by default. No automatic resume or new autosave.

## Test before main collection

1. Run `run_display_preview_v_2` with full screen. Check all five screens and fixation, text spacing and clipping. Press SPACE to advance.
2. Run `run1_rating_v_11` with `practice_n_trial=12`, `practice_state_rating=1`. Complete all eight state ratings and trials. Check `data/subN/day1/day1_practice.mat` and Run Practice Plot.
3. Repeat with `practice_state_rating=0`; state values should be NaN. Only the latest completed practice is replaced.
4. Run `run4_experiment_v_8` with `EEG=0`, day=2, practice 12. Check 2 s stimulus, ITI and data save. Repeat day 3 if needed.
5. Check `actual_stim_duration`, `missed_flip`, Run 4 `actual_iti`, and GPU preload status. `skip_sync_tests=1` remains the default; this bypasses PTB synchronization checks, not independent timing validation. Validate display/trigger with photodiode before EEG collection.

## Validation scope and limitations

Static review of modified MATLAB source, function dispatch, display flip paths, preservation of order and trigger mappings, and ZIP integrity. MATLAB R2020b/Psychtoolbox, graphics hardware, actual images and network drive were not available for execution here; no claim of runtime timing or speed improvement measurement. Geometry and text rendering must be verified on the lab display. Do not mix 300 px V4 and 800 px V5 stimuli within an experimental dataset without an explicit protocol decision, as visual angle and display conditions have changed.
