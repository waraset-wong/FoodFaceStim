%% 01 | EDIT PARAMETER SUBJECT
% FoodFaceStim V11.6 | run4_food_experiment.m
% Food | Run one practice or EEG block
if exist('pendingBlockFile','var')
    error('Unsaved block in %s. Run its section 04 before starting another script.',pendingBlockFile);
end
clear; clc;
stepFile = 'run4_food_experiment';
subNum = 999;
day = 2; % 2 or 3
session = 1;
block = 1; % block within session
fasting_yes_no = 1; % 1 = Hungry, 2 = Full; opposite on the other day
fasting_duration_hr = 8.5; % hours since last caloric intake on arrival; SAME all blocks that day

%% 02 | EDIT PARAMETER SETTING PROGRAM
assert(exist('stepFile','var') && strcmp(stepFile,'run4_food_experiment'),'Run section 01 in this file first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
clear configuredStep;
EEG = 0;       % 1 = send BioSemi hardware triggers; 0 = no port required
practice_mode = 0; % 1 = practice only; 0 = main block
practice_n_trial = 12; % 12,24,36,48,60
practice_state_rating = 1; % 1 = pre/post state ratings in practice; 0 = skip
% Derived settings (normally do not edit)
sub = subNum;
test_mode = practice_mode; % legacy log field
pilot_mode = false; % no pilot folder
mini_screen = 0; % 1 = debug mini screen (practice only)
skip_sync_tests = 0; % 1 = bypass PTB sync checks (timing not validated); 0 = strict
expected_refresh_hz = 60; % required selected monitor mode
refresh_tolerance_hz = .5; % accepts e.g. 59.94 Hz
screen_override = [];
print_trial_live = false; % true ONLY in test mode: command window output may affect timing
preflight_only = false; % true: check order and image paths without opening PTB
image_size_px = 340;
eccentricity_px = 200; % Must be >= (image size + fixation diameter)/2.
display_settings = ffs('display_settings'); % edit shared display settings in ffs.m
fixation_size_px = display_settings.fixation_size_px;
% Keep identical geometry across all blocks of a main dataset.
% 600/325 is the current lab geometry.
stimulus_trigger_max = 60; % Unique sequential 1..60 within each main block.
stim_duration = 2;
response_duration = 2;
iti_min = .8;
iti_max = 1.2;
iti_seed = 2026;
break_duration = 60;
long_break_duration = 300;
confirm_before_start = true; % Popup Start / Cancel
if any(ismember(subNum,101:104))
    warning('Legacy IDs 101-104 were used for demos. Check archived data before reusing.');
end
configuredStep=stepFile;

%% 03 | CODE EXPERIMENT
assert(exist('configuredStep','var') && strcmp(configuredStep,'run4_food_experiment'),'Run sections 01 and 02 first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
try
    io=ffs('run4_helpers');
    assert(isfield(io,'phase'),'Install V11.6 ffs.m with Run 4 and clear ffs.');
    % Load order and check settings
    root=ffs('root');
    validateattributes(sub,{'numeric'},{'scalar','integer','positive','finite'});
    assert(ismember(day,[2 3]),'Invalid day');
    assert(isscalar(practice_state_rating) && ismember(practice_state_rating,[0 1]),'Invalid practice state setting');
    state_rating_enabled=~practice_mode || logical(practice_state_rating);
    if ~practice_mode
        assert(ismember(fasting_yes_no,[1 2]),'Invalid fasting code');
        validateattributes(fasting_duration_hr,{'numeric'},{'scalar','nonnegative','finite'});
    end
    assert(stim_duration==2 && response_duration==2 && iti_min==.8 && iti_max==1.2,'Expected fixed 2 s stimulus/rating and .8-1.2 s ITI');
    validateattributes(block,{'numeric'},{'scalar','integer','positive'});
    assert(ismember(EEG,[0 1]) && isscalar(EEG) && ismember(test_mode,[0 1]) && isscalar(test_mode),'EEG and test_mode must be 0 or 1');
    assert(~print_trial_live || test_mode,'Live trial printing is for test mode only.');
    assert(practice_mode || ~mini_screen,'Main collection requires fullscreen');
    assert(ismember(skip_sync_tests,[0 1]),'SkipSyncTests must be 0 or 1');
    validateattributes(image_size_px,{'numeric'},{'scalar','positive','finite'});
    validateattributes(eccentricity_px,{'numeric'},{'scalar','positive','finite'});
    assert(isequal(stimulus_trigger_max,60),'Stimulus trigger max must be 60.');
    min_ecc=(image_size_px+fixation_size_px)/2;
    assert(eccentricity_px>=min_ecc, ...
        'Invalid image geometry: eccentricity %g px must be at least %g px for image %g px and fixation %g px. Change the settings before opening PTB.', ...
        eccentricity_px,min_ecc,image_size_px,fixation_size_px);
    fprintf('[GEOMETRY] Image=%g px | Eccentricity=%g px | Fixation=%g px | Gap=%g px\n', ...
        image_size_px,eccentricity_px,fixation_size_px,2*eccentricity_px-image_size_px);
    if skip_sync_tests, fprintf(2,'WARNING: PTB sync checks bypassed. Timing is not independently validated.\n'); end
    if practice_mode && EEG, fprintf(2,'PRACTICE EEG: use a separate EEG recording, not the main recording.\n'); end

    if subNum==999
        assert(isfile(fullfile(root,'data','sub999','real_image_test_999.mat')),'Run run0_5_shared_999 first.');
    end
    subDir=fullfile(root,'data',sprintf('sub%d',sub)); folder=fullfile(subDir,sprintf('day%d',day));
    % Order-only preflight must remain usable without PTB or display checks.
    if ~preflight_only
        [display_ok,display_preflight]=ffs('display_preflight',screen_override,expected_refresh_hz,refresh_tolerance_hz,skip_sync_tests,mini_screen);
        if ~display_ok, return; end
    end
    [progress,records]=ffs('progress',root,sub,day);
    if practice_mode
        current=sprintf('Practice | %d trials (no main session/block)',practice_n_trial); fasting_text='Fasting: not recorded in practice';
    else
        current=sprintf('Main | Session %d / 2 | Block %d / 10',session,block); fasting_text=sprintf('Fasting=%g (1=Hungry, 2=Full) | %.2f h',fasting_yes_no,fasting_duration_hr);
        firstDay1=fullfile(subDir,'day1','day1_block01.mat');
        if isfile(firstDay1)
            try
                A=load(firstDay1,'p'); q=A.p;
                if q.subNum==sub && q.day==1 && q.block==1
                    fasting_text=sprintf('%s\nSex=%s | Hand=%s | Age=%g | Height=%g cm | Weight=%g kg | BMI=%.2f',fasting_text,q.sex,q.hand,q.age,q.tall,q.weight,q.bmi);
                end
            catch ME
                fprintf(2,'Day 1 summary unavailable: %s\n',ME.message);
            end
        end
    end
    summary=sprintf('Run 4 | Subject %d | Day %d\n%s\n%s\nState ratings=%d | EEG=%d | SkipSync=%d\n\n%s',sub,day,current,fasting_text,state_rating_enabled,EEG,skip_sync_tests,progress);
    summary=sprintf('%s\nStimulus trigger: sequential 1..%d (unique within block) | Image=%g px | Ecc=%g px',summary,stimulus_trigger_max,image_size_px,eccentricity_px);
    if ~practice_mode && skip_sync_tests, summary=sprintf('%s\n\nWARNING: Timing not independently validated.',summary); end
    if practice_mode && EEG, summary=sprintf('%s\nUse a separate practice EEG recording.',summary); end
    if ffs('is_test',subNum), idLabel='TEST SUBJECT'; else, idLabel='STUDY SUBJECT'; end
    if subNum==999 && ~practice_mode, idLabel='TEST 999 | REAL IMAGES | EXCLUDE FROM ANALYSIS'; end
    summary=sprintf('%s | ID %d\n%s',idLabel,subNum,summary);
    if ~ffs('confirm',confirm_before_start || (~practice_mode && skip_sync_tests),summary), return; end
    prep_clock=tic; fprintf('[PREPARE] Loading order and checking metadata...\n'); drawnow;
    if practice_mode
        p=ffs('get_practice',root,day,practice_n_trial);
        p.subNum=sub; p.day=day; p.session=0; p.block=0;
        p.n_session=1; p.n_block=1; p.simulated=ffs('is_test',sub);
        p.practice_mode=true;
    else
    orderFile=fullfile(folder,sprintf('day%d_experiment_order_sbj_%d.mat',day,sub));
    if subNum==999
        assert(isfile(orderFile),'Missing %s. Check existing Food data and run run0_5_shared_999 with install_food=true for an empty Food setup.',orderFile);
    else
        assert(isfile(orderFile),'Missing Run 3 order: %s',orderFile);
    end
    D=load(orderFile,'blocks','design','counts');
    assert(isfield(D.design,'version') && D.design.version==2,'Run 3 V2+ order required');
    assert(D.design.n_session==2 && D.design.n_block_per_session==10 && D.design.n_trial==60,'Expected 2 sessions x 10 blocks x 60 trials; use the latest order');
    validateattributes(session,{'numeric'},{'scalar','integer','positive'});
    assert(session<=D.design.n_session && block<=D.design.n_block_per_session,'Session/block out of range');
    p=D.blocks((session-1)*D.design.n_block_per_session+block);
    assert(p.subNum==sub && p.day==day && p.session==session && p.block==block,'Order mismatch');
    assert(logical(p.simulated)==ffs('is_test',sub),'Simulation flag mismatch');
    assert(all(p.condition==(double(p.image_type_food_object)-1)*6+(double(p.selected_valence_positive_neutral_negative)-1)*2+double(p.position_right_left)),'Condition mismatch');
    assert(all(accumarray(double(p.condition(:)),1,[12 1])==p.n_trial/12),'Unbalanced block');
    assert(all(p.trigger==100+p.condition),'Unexpected trigger map');
    p=ffs('attach_day1',p,fullfile(subDir,'day1'));
    assert(any(strcmp(p.day1_hand,{'r','l'})),'Hand must be r/l');
        assert(ismember(ffs('picture_set',p),{'demo','use'}),'New main collection requires V3 picture order');
        assert(strcmp(ffs('picture_set',p),'demo')==ffs('uses_demo',subNum),'Picture set/subject mismatch');
        p.practice_mode=false;
    end
    % Keep the immutable Run 3/Practice order codes; replace only the actual Run 4 stimulus codes.
    assert(all(contains(strrep(string(p.image_scramble_path),char(92),'/'),'/noise/')),'Old noise folder in order. Generate a fresh order.');
    assert(isfield(p,'noise_source_id') && all(p.noise_source_id~=p.image_global_id),'Old or invalid pairs. Rebuild orders in a fresh participant folder.');
    p=ffs('food_paths',p);
    if subNum==999 && ~practice_mode
        for field={'image_path','image_scramble_path'}
            paths=strrep(string(p.(field{1})),char(92),'/');
            assert(all(startsWith(paths,'picture/food_use/')),'999 requires food_use.');
            assert(all(isfile(fullfile(root,paths))),'Real Food pairs missing. Run run_setting_06_food_noise with picture_set=use.');
        end
    end
    p.order_trigger=double(p.trigger);
    p.stimulus_trigger_scheme='trial_sequence_modulo';
    p.stimulus_trigger_version=2;
    p.stimulus_trigger_max=stimulus_trigger_max;
    p.stimulus_trial_index=1:p.n_trial;
    [p.trigger,p.stimulus_trigger_cycle]=ffs('sequence_trigger',p.n_trial,stimulus_trigger_max);
    fprintf('[TRIGGER] Stimulus sequence: %s\n',mat2str(p.trigger));
    if p.n_trial>stimulus_trigger_max
        fprintf(2,'[TRIGGER] Codes repeat after trial %d; use block + stimulus_trial_index to decode.\n',stimulus_trigger_max);
    end
    if preflight_only
        for j=1:p.n_trial
            assert(isfile(fullfile(root,char(string(p.image_path(j))))),'Missing original: %s',char(string(p.image_path(j))));
            assert(isfile(fullfile(root,char(string(p.image_scramble_path(j))))),'Missing scramble: %s',char(string(p.image_scramble_path(j))));
        end
        fprintf('PASS: Day %d, session %d, block %d, %d trials, order and image paths.\n',day,session,block,p.n_trial); return;
    end
    if practice_mode
        out=folder; if ~isfolder(out), mkdir(out); end
        file=fullfile(out,sprintf('day%d_practice.mat',day));
        % Practice never updates daily fasting or demographic metadata.
        fasting_yes_no=NaN; fasting_duration_hr=NaN;
    else
    outSub=subDir;
    out=fullfile(outSub,sprintf('day%d',day)); file=fullfile(out,sprintf('day%d_session%02d_block%02d.mat',day,session,block));
    assert(~isfile(file),'Block already exists: %s',file);
    % Verify fasting metadata remains identical across blocks and opposite across days.
    % Unknown future-day metadata stays NaN until actually acquired.
    for d=[2 3]
        p.(sprintf('day%d_fasting_yes_no',d))=NaN;
        p.(sprintf('day%d_fasting_duration_hr',d))=NaN;
    end
    for d=[2 3]
        listing=dir(fullfile(outSub,sprintf('day%d',d),sprintf('day%d_*block*.mat',d)));
        for j=1:numel(listing)
            if d==day
                tok=regexp(listing(j).name,'^day[23]_session(\d+)_block(\d+)\.mat$','tokens','once');
                assert(~isempty(tok),'Unexpected main block filename'); ss=str2double(tok{1}); bb=str2double(tok{2});
                assert(ss>=1 && ss<=2 && bb>=1 && bb<=10 && ~isempty(records{ss,bb}),'Existing block needs review: %s',listing(j).name); old=records{ss,bb};
            else
                A=load(fullfile(listing(j).folder,listing(j).name),'p'); old=A.p;
            end
            assert(old.subNum==sub && old.day==d,'Existing block metadata mismatch');
            assert(~isfield(old,'EEG') || old.EEG==EEG,'EEG mode changed within this output dataset; use a separate test dataset');
            if EEG
                assert(isfield(old,'stimulus_trigger_scheme') && strcmp(old.stimulus_trigger_scheme,p.stimulus_trigger_scheme) && isfield(old,'stimulus_trigger_max') && old.stimulus_trigger_max==stimulus_trigger_max, ...
                    'Existing EEG block has different stimulus trigger scheme. Do not mix acquisition protocols within a dataset.');
                assert(isfield(old,'image_size_px') && isfield(old,'eccentricity_px') && old.image_size_px==image_size_px && old.eccentricity_px==eccentricity_px, ...
                    'Existing EEG block has different image geometry. Use one geometry per dataset.');
            end
            yf=sprintf('day%d_fasting_yes_no',d); hf=sprintf('day%d_fasting_duration_hr',d);
            assert(isnan(p.(yf)) || (p.(yf)==old.fasting_yes_no && abs(p.(hf)-old.fasting_duration_hr)<1e-9),'Existing fasting metadata inconsistent');
            p.(yf)=old.fasting_yes_no; p.(hf)=old.fasting_duration_hr;
            if d==day
                assert(old.fasting_yes_no==fasting_yes_no && abs(old.fasting_duration_hr-fasting_duration_hr)<1e-9,'Fasting settings must remain identical within day');
            else
                assert(old.fasting_yes_no~=fasting_yes_no,'Day 2 and 3 must have opposite fasting conditions');
            end
        end
    end
    if ~isfolder(out), mkdir(out); end
    % Demographics are sourced from Day 1, not entered again.
    for name={'sex','hand','age','tall','weight','bmi'}
        f=name{1}; p.(f)=p.(['day1_' f]);
    end
    p.(sprintf('day%d_fasting_yes_no',day))=fasting_yes_no;
    p.(sprintf('day%d_fasting_duration_hr',day))=fasting_duration_hr;
    end
    p.order_prepare_seconds=toc(prep_clock); clear records;
    fprintf('[PREPARE] Completed in %.2f s\n',p.order_prepare_seconds);
    p.state_rating_enabled=state_rating_enabled; p.practice_state_rating=logical(practice_state_rating);
    if subNum==999
        p.is_test_subject=true; p.test_real_images=~practice_mode;
        p.synthetic_day1=~practice_mode && ~isfield(p,'other_path');
    end
    p.test_mode = test_mode;
    p.EEG_enabled = EEG;
    p.print_trial_live = print_trial_live;
    p.fasting_yes_no=fasting_yes_no; p.fasting_duration_hr=fasting_duration_hr;
    p.pilot_mode=pilot_mode; p.mini_screen=mini_screen; p.skip_sync_tests=skip_sync_tests; p.EEG=EEG;
    p.image_size_px=image_size_px; p.eccentricity_px=eccentricity_px; p.fixation_size_px=fixation_size_px;
    p.display=display_settings; p.timing_unverified=logical(skip_sync_tests);
    p.background=128; p.stim_duration=stim_duration; p.response_duration=response_duration;
    p.iti_min=iti_min; p.iti_max=iti_max;
    rng(iti_seed+sub+day*100000+session*1000+block,'twister');
    p.iti_shuf=linspace(iti_min,iti_max,p.n_trial); p.iti_shuf=p.iti_shuf(randperm(p.n_trial));
    p.actual_iti=nan(1,p.n_trial); p.time_iti_onset=nan(1,p.n_trial);
    p.response_trigger=nan(1,p.n_trial); p.time_response_trigger=nan(1,p.n_trial);
    p.time_response_trigger_return=nan(1,p.n_trial);
    p.response_trigger_delay_ms=nan(1,p.n_trial); p.response_trigger_after_offset=false(1,p.n_trial);
    p.response_timeout=false(1,p.n_trial);
    p.break_duration=break_duration; p.long_break_duration=long_break_duration;
    if ~practice_mode, assert(isequaln(double(p.day1_rate_appealing),double(p.rate_appealing)),'Day 1 selection score mismatch'); end % retain selection score; EEG rating is a separate field
    p.rate_appealing=nan(1,p.n_trial); p.rt_appealing=nan(1,p.n_trial);
    p.actual_stim_duration=nan(1,p.n_trial); p.missed_flip=nan(1,p.n_trial);
    p.time_stim_onset=nan(1,p.n_trial); p.time_stim_offset=nan(1,p.n_trial);
    p.time_trigger=nan(1,p.n_trial); p.time_trigger_return=nan(1,p.n_trial);
    p.completed_trial=false(1,p.n_trial); p.completed_block=false;
    p.rate_label={'Hunger','Stress','Arousal','Mood'}; p.rate1=nan(1,4); p.rate2=nan(1,4);
    p.rt_rate1=nan(1,4); p.rt_rate2=nan(1,4); p.time_rate1_trigger=nan(1,4); p.time_rate2_trigger=nan(1,4);
    p.trigger_map=struct('stimulus',1:stimulus_trigger_max,'block_start',251,'block_end',252,'pre_state',241:244,'post_state',246:249,'response',[224 223 222 221 210 211 212 213 214]);
    p.trigger_note='Stimulus code = mod(trial index-1,max)+1. Condition remains separate. time_trigger is host call start, not hardware receipt; times relative to block clock';
    fprintf('Operator only: scores -4..4 map to W E R T SPACE U I O P.\n');
    % --- Screen setup (legacy style, no autosave or priority boost) ---
    if practice_mode
        fprintf('Subject %d | Day %d | Practice | EEG=%d | Practice=%d\n',sub,day,EEG,test_mode);
    else
        fprintf('Subject %d | Day %d | Session %d | Block %d | EEG=%d | Practice=%d\n',sub,day,session,block,EEG,test_mode);
    end
    fprintf('Loading %d image pairs; trial timestamps retained in MAT.\n',p.n_trial);
    SerialPort=[];
    queue_created=false; queue_started=false;
    try
        screen_clock=tic; fprintf('[SCREEN] Opening Psychtoolbox...\n'); drawnow;
        AssertOpenGL; KbName('UnifyKeyNames'); Screen('CloseAll');
        Screen('Preference','SkipSyncTests',skip_sync_tests);
        fprintf('Effective SkipSyncTests: %d\n',Screen('Preference','SkipSyncTests'));
        screen=display_preflight.screen;
        [refresh_ok,win,rect,p.refresh_check]=ffs('open_checked_display',screen,p.background,mini_screen,expected_refresh_hz,refresh_tolerance_hz,display_preflight);
        if ~refresh_ok, return; end
        clear inputGuard;
        inputGuard=ffs_input_guard(false);
        if mini_screen
            p.image_size_px=round(p.image_size_px/2); p.eccentricity_px=round(p.eccentricity_px/2);
        end
        p.screen_open_seconds=toc(screen_clock); fprintf('[SCREEN] Opened in %.2f s\n',p.screen_open_seconds);
        [cx,cy]=RectCenter(rect); p.screen_rect=rect;
        p=ffs('apply_display',win,p,mini_screen);
        ffs('draw_fixation',win,cx,cy,p); Screen('Flip',win);
        p.ifi=p.refresh_check.ifi; p.timing_schedule='seconds_deadline_v1';
        assert(isfinite(p.ifi) && p.ifi>0,'Invalid refresh interval');
        % No frame-count conversion; the experimental targets remain in seconds.
        p.flip_submit_guard_sec=.020; % stop polling early; drain queued events after offset
        p=ffs('check_geometry',win,p,true);
        ffs('draw_instruction',win,p,{'Loading images...','Please keep looking at the fixation.'},false);
        keys.rate=[KbName('w') KbName('e') KbName('r') KbName('t') KbName('space') KbName('u') KbName('i') KbName('o') KbName('p')];
        keys.space=KbName('space'); keys.enter=KbName('Return'); keys.esc=KbName('ESCAPE');
        if EEG, assert(exist('BioSemiSerialPort','class')==8 || exist('BioSemiSerialPort','file')~=0,'BioSemiSerialPort missing'); SerialPort=BioSemiSerialPort(); end
        L=CenterRectOnPointd([0 0 p.image_size_px p.image_size_px],cx-p.eccentricity_px,cy);
        R=CenterRectOnPointd([0 0 p.image_size_px p.image_size_px],cx+p.eccentricity_px,cy);
        % Preload before SPACE; no file IO during timed trials.
        [tex,p]=ffs('preload_images',win,root,p);
        % Cache static ITI/rating screen once before SPACE. No text layout work during trials.
        ratingTex=[];
        try
            ratingTex=Screen('OpenOffscreenWindow',win,p.background,rect);
            ffs('draw_rating',ratingTex,p,'Appeal rating',p.display.appeal_labels,true);
            Screen('DrawTexture',win,ratingTex); % verify the cache is drawable before starting
        catch cacheError
            if ~isempty(ratingTex), try, Screen('Close',ratingTex); catch, end, end
            ratingTex=[];
            fprintf(2,'[WARNING] Rating cache unavailable; drawing scale directly: %s\n',cacheError.message);
        end
        p.rating_cache_enabled=~isempty(ratingTex);
        io.release(keys);
        if practice_mode, label='Practice'; else, label=sprintf('Session %d / %d | Block %d / %d',session,p.n_session,block,p.n_block); end
        q=ffs('draw_instruction',win,p,{label,'Rate the image within 2 seconds.','Keep looking at the center fixation.','Press SPACE to start.'},false);
        io.answer(keys.space,q,keys); io.release(keys);
        origin=GetSecs;
        p.time_block_start_trigger=NaN; p.time_block_end_trigger=NaN;
        if EEG
            p.time_block_start_trigger = GetSecs-origin;
            io.send(SerialPort,EEG,251);
        end
        fprintf('Block start | trigger 251 | host time=%.6f | EEG=%d\n',p.time_block_start_trigger,EEG);
        % Main block only. Keep 251 and 252 around the complete sequence.
        p.block_phases=struct('enabled',~practice_mode);
        if ~practice_mode
            p.block_phases.still_before=io.phase(win,p,keys,origin,'still_before',[]);
        end
        if p.state_rating_enabled, fprintf('Pre-block state rating\n'); [p.rate1,p.rt_rate1,p.time_rate1_trigger]=io.state(win,p,keys,p.rate_label,SerialPort,EEG,241:244,origin); end
        io.release(keys);
        mask=zeros(1,256); mask([keys.rate keys.esc])=1;
        KbQueueCreate([],mask); queue_created=true;
        KbQueueStart; queue_started=true; KbQueueFlush([],3);
        % Scale remains visible in both phases; no extra fixation between trials.
        if practice_mode
            io.draw_trial_screen(win,p,ratingTex); f0=Screen('Flip',win);
        else
            [p.block_phases.ready,f0]=io.phase(win,p,keys,origin,'ready',ratingTex);
        end
        for j=1:p.n_trial
            p.time_iti_onset(j)=f0-origin;
            io.draw_trial_screen(win,p,ratingTex);
            if p.position_right_left(j)==1, a=R; b=L; else, a=L; b=R; end
            Screen('DrawTexture',win,tex(1,j),[],a); Screen('DrawTexture',win,tex(2,j),[],b);
            ffs('draw_fixation',win,cx,cy,p,false);
            [on,~,~,m1]=Screen('Flip',win,ffs('flip_deadline',f0,p.iti_shuf(j),p.ifi));
            p.actual_iti(j)=on-f0;
            if EEG
                p.time_trigger(j) = GetSecs-origin;
                io.send(SerialPort,EEG,p.trigger(j));
                p.time_trigger_return(j) = GetSecs-origin;
            end
            deadline=on+response_duration; flipwhen=ffs('flip_deadline',on,p.stim_duration,p.ifi);
            io.draw_trial_screen(win,p,ratingTex);
            while GetSecs<flipwhen-p.flip_submit_guard_sec
                p=io.readEvents(p,j,on,deadline,keys,SerialPort,EEG,origin);
                WaitSecs('YieldSecs',.001);
            end
            [off,~,~,m2]=Screen('Flip',win,flipwhen);
            % Catch queued presses during the final flip wait, but never after offset/deadline.
            p=io.readEvents(p,j,on,min(deadline,off),keys,SerialPort,EEG,origin);
            p.time_stim_onset(j)=on-origin; p.time_stim_offset(j)=off-origin;
            p.response_trigger_after_offset(j)=isfinite(p.time_response_trigger(j)) && p.time_response_trigger(j)>=p.time_stim_offset(j);
            p.actual_stim_duration(j)=off-on; p.missed_flip(j)=max(m1,m2);
            p.response_timeout(j)=isnan(p.rate_appealing(j)); p.completed_trial(j)=true;
            f0=off;
            % Optional live logging in test mode, after the stimulus offset.
            if print_trial_live
                io.printTrial(p,j,EEG);
            end
        end
        if ~print_trial_live
            % Do not print during a timed sequence in main collection.
            fprintf('\n--- TRIAL LOG (after timed sequence) ---\n');
            for j = 1:p.n_trial
                io.printTrial(p,j,EEG);
            end
        end
        if p.state_rating_enabled, fprintf('Post-block state rating\n'); end
        KbQueueStop; queue_started=false;
        KbQueueRelease; queue_created=false; Screen('Close',tex(:)'); if ~isempty(ratingTex), Screen('Close',ratingTex); end
        if p.state_rating_enabled, [p.rate2,p.rt_rate2,p.time_rate2_trigger]=io.state(win,p,keys,p.rate_label,SerialPort,EEG,246:249,origin); end
        if ~practice_mode
            p.block_phases.still_after=io.phase(win,p,keys,origin,'still_after',[]);
        end
        if EEG
            p.time_block_end_trigger = GetSecs-origin;
            io.send(SerialPort,EEG,252);
        end
        fprintf('Block end | trigger 252 | host time=%.6f | EEG=%d\n',p.time_block_end_trigger,EEG);
        % Close display before saving; release the serial object AFTER saving.
        fprintf('[COMPLETE] All responses collected; closing PTB screen.\n');
        Screen('CloseAll'); clear inputGuard; Priority(0);
        fprintf('[COMPLETE] Screen closed; preparing save.\n');
    catch ME
        if queue_started
            try, KbQueueStop; catch, end
        end
        if queue_created
            try, KbQueueRelease; catch, end
        end
        try, Screen('CloseAll'); catch, end
        clear inputGuard;
        try, Priority(0); catch, end
        clear SerialPort;
        rethrow(ME);
    end
    pendingBlockFile=stepFile;
    stepReady=true;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

%% 04 | SAVE
assert(exist('stepReady','var') && stepReady && strcmp(stepFile,'run4_food_experiment'),'No successful section 03 for this file.');
try
    p=ffs('timing_report',p);
    p.completed_block=true;
    p.is_test_subject=ffs('is_test',subNum);
    p=ffs('label_day',p,day);
    if practice_mode
        fprintf('Practice response rate: %.1f%% (%d/%d answered)\n',100*mean(~p.response_timeout),sum(~p.response_timeout),p.n_trial);
    end
    fprintf('[SAVE] Writing %s\n',file); drawnow; save_clock=tic;
    assert(strcmp(pendingBlockFile,stepFile) && all(p.completed_trial) && p.completed_block,'Incomplete block');
    if practice_mode, ffs('save_practice',file,p); else, assert(~isfile(file),'Main file already exists'); save(file,'p'); end
    fprintf('[SAVE] %.2f s\n',toc(save_clock));
    clear pendingBlockFile;
    fprintf('Saved: %s\n',file);
    clear SerialPort;
    fprintf('========== RUN 4 DONE ==========\n');
    if ~practice_mode && block<p.n_block
        fprintf('Rest %d s before next block.\n',break_duration);
    elseif ~practice_mode && session<p.n_session
        fprintf('Rest %d s before next session.\n',long_break_duration);
    end
    stepReady=false;
catch stepError
    clear SerialPort;
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

%% 05 | FUNCTION
% Run4 shared keyboard, rating and trigger functions use io = ffs('run4_helpers').
