%% 01 | EDIT PARAMETER SUBJECT
% FoodFaceStim V11.7 | run1_food_rating.m
% Food | Day 1 ratings
if exist('pendingBlockFile','var')
    error('Unsaved block in %s. Run its section 04 before starting another script.',pendingBlockFile);
end
clear; clc;
stepFile = 'run1_food_rating';
subNum = 1000 ;
p.subNum = subNum;
p.day = 1;
p.block = 1;                % choose 1 to 16 manually
p.sex = 'm';
p.hand = 'r';
p.age = 20;
p.tall = 170;
p.weight = 60;

% Optional Day 1 metadata; NaN = not collected (never assume hungry/full).
p.fasting_yes_no = NaN;       % 1 = Hungry/Yes, 2 = Full/No, NaN = unknown
p.fasting_duration_hr = NaN;  % hours on arrival, same across Day 1 blocks

%% 02 | EDIT PARAMETER SETTING PROGRAM
assert(exist('stepFile','var') && strcmp(stepFile,'run1_food_rating'),'Run section 01 in this file first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
clear configuredStep;
preflight_only =  0; % Check paths without PTB. Set 0 for screen test.
practice_mode = 0;         % 1 = practice only; 0 = main block
practice_n_trial = 12;      % 12,24,36,48,60; balanced prefixes
practice_state_rating = 1;  % 1 = Hunger/Stress/Arousal/Mood before AND after practice; 0 = skip
mini_screen = 0;            % 0 = fullscreen; 1 = debug mini screen (practice only)
skip_sync_tests = 0;        % 1 = bypass PTB sync checks (timing not validated); 0 = strict
expected_refresh_hz = 60; % required selected monitor mode
refresh_tolerance_hz = .5; % accepts e.g. 59.94 Hz
screen_override = []; % [] = highest PTB screen index
pilot_mode = false;         % legacy field; no pilot folder
skip_practice = true;       % practice is a separate execution
p.image_size_px = 600;
p.eccentricity_px = 325;
p.display = ffs('display_settings'); % edit shared settings in ffs.m
p.fixation_size_px = p.display.fixation_size_px;
p.background = 128;
p.stim_duration = .300;
p.fix_duration = 1;
p.break_duration = 60;
p.long_break_duration = 300;
p.rate_label = {'Hunger','Stress','Arousal','Mood'};
p.pilot_mode = pilot_mode;
p.mini_screen = mini_screen;
p.skip_sync_tests = skip_sync_tests;
p.pilot_skip_practice = skip_practice;
confirm_before_start = true; % Popup Start / Cancel
if any(ismember(subNum,101:104))
    warning('Legacy IDs 101-104 were used for demos. Check archived data before reusing.');
end
configuredStep=stepFile;

%% 03 | CODE EXPERIMENT
assert(exist('configuredStep','var') && strcmp(configuredStep,'run1_food_rating'),'Run sections 01 and 02 first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
try
    p.bmi = p.weight/(p.tall/100)^2;
    p.simulated = ffs('is_test',p.subNum);
    p.practice_mode=logical(practice_mode);
    assert(isscalar(practice_mode) && ismember(practice_mode,[0 1]),'Invalid practice mode');
    assert(isscalar(practice_state_rating) && ismember(practice_state_rating,[0 1]),'Invalid practice state setting');
    p.state_rating_enabled=~practice_mode || logical(practice_state_rating);
    p.practice_state_rating=logical(practice_state_rating);
    assert(isnan(p.fasting_yes_no) || ismember(p.fasting_yes_no,[1 2]),'Invalid fasting code');
    assert(isnan(p.fasting_duration_hr) || (isfinite(p.fasting_duration_hr) && p.fasting_duration_hr>=0),'Invalid fasting duration');
    assert(practice_mode || ~mini_screen,'Main collection requires fullscreen');
    assert(ismember(skip_sync_tests,[0 1]),'SkipSyncTests must be 0 or 1');
    p.timing_unverified=logical(skip_sync_tests);
    if skip_sync_tests, fprintf(2,'WARNING: PTB sync checks bypassed. Timing is not independently validated.\n'); end
    validateattributes(p.subNum,{'numeric'},{'scalar','positive','integer'});
    validateattributes(p.block,{'numeric'},{'scalar','integer','>=',1,'<=',16});
    assert(any(strcmp(p.hand,{'r','l'})),'Hand must be r/l');
    root = ffs('root');
    out=fullfile(root,'data',sprintf('sub%d',p.subNum),'day1');
    if ~preflight_only
    [display_ok,display_preflight]=ffs('display_preflight',screen_override,expected_refresh_hz,refresh_tolerance_hz,skip_sync_tests,mini_screen);
    if ~display_ok, return; end
    end
    [progress,records]=ffs('progress',root,p.subNum,1);
    if practice_mode, current=sprintf('Practice | %d trials (main Block %d not run)',practice_n_trial,p.block); else, current=sprintf('Main | Block %d / 16',p.block); end
    summary=sprintf('Run 1 | Subject %d | Day 1\n%s\nSex=%s | Hand=%s | Age=%g | Height=%g cm | Weight=%g kg | BMI=%.2f\nState ratings=%d | SkipSync=%d\n\n%s',p.subNum,current,p.sex,p.hand,p.age,p.tall,p.weight,p.bmi,p.state_rating_enabled,skip_sync_tests,progress);
    if ~practice_mode && skip_sync_tests, summary=sprintf('%s\n\nWARNING: Timing not independently validated.',summary); end
    if ffs('is_test',subNum), idLabel='TEST SUBJECT'; else, idLabel='STUDY SUBJECT'; end
    summary=sprintf('%s | ID %d\n%s',idLabel,subNum,summary);
    if ~ffs('confirm',confirm_before_start || (~practice_mode && skip_sync_tests),summary), return; end
    prep_clock=tic; fprintf('[PREPARE] Loading order and checking metadata...\n'); drawnow;
    if practice_mode
        s=ffs('get_practice',root,1,practice_n_trial);
        p.block=0; p=mergeBlock(p,s,practice_n_trial,practice_n_trial/12);
        p.practice_mode=true;
        file=fullfile(out,'day1_practice.mat');
    else
        orderDir=out;
    orderFile = fullfile(orderDir,sprintf('day0_rating_order_sbj_%d.mat',p.subNum));
    assert(isfile(orderFile),'Missing order: %s',orderFile);
    D = load(orderFile,'blocks');
    assert(numel(D.blocks)==16,'Expected 16 blocks');
    s = D.blocks(p.block);
    assert(s.subNum==p.subNum && s.day==1 && s.block==p.block,'Order mismatch');
    p = mergeBlock(p,s,96,8);
    assert(ismember(ffs('picture_set',p),{'demo','use'}),'New main collection requires V3 picture order');
    assert(strcmp(ffs('picture_set',p),'demo')==ffs('uses_demo',subNum),'Picture set/subject mismatch');
    file = fullfile(out,sprintf('day1_block%02d.mat',p.block));
    assert(~isfile(fullfile(out,sprintf('block%02d.mat',p.block))),'Legacy block exists; rename or archive it before continuing.');
    assert(~isfile(file),'Block already exists: %s. Main block will not be overwritten.',file);
    if ~isfolder(out), mkdir(out); end
    % Do not allow conflicting participant or fasting metadata across saved blocks.
    oldFiles=dir(fullfile(out,'day1_block*.mat'));
    for k=1:numel(oldFiles)
        tok=regexp(oldFiles(k).name,'^day1_block(\d+)\.mat$','tokens','once');
        assert(~isempty(tok),'Unexpected main block filename'); b=str2double(tok{1});
        assert(b>=1 && b<=16 && ~isempty(records{1,b}),'Existing block needs review: %s',oldFiles(k).name); old=records{1,b};
        for name={'sex','hand','age','tall','weight','fasting_yes_no','fasting_duration_hr'}
            f=name{1};
            if isfield(old,f), assert(isequaln(old.(f),p.(f)),'Day 1 metadata changed: %s',f);
            elseif startsWith(f,'fasting_'), assert(isnan(p.(f)),'Legacy Day 1 fasting is unknown; do not add a value mid-day'); end
        end
    end
    end
    if ~isfolder(out), mkdir(out); end
    if preflight_only
        p=ffs('food_paths',p);
        for j=1:p.n_trial
            assert(isfile(fullfile(root,string(p.image_path(j)))),'Missing stimulus %d',j);
            assert(isfile(fullfile(root,string(p.image_scramble_path(j)))),'Missing noise %d',j);
        end
        fprintf('PASS Run1 | sub%d | block %d | %d pairs. No trial data written.\n',subNum,p.block,p.n_trial);
        return
    end
    p.order_prepare_seconds=toc(prep_clock); clear records;
    fprintf('[PREPARE] Completed in %.2f s\n',p.order_prepare_seconds);
    fprintf('Subject %d | Block %d | Practice=%d\n',p.subNum,p.block,practice_mode);

    fprintf('Operator only: scores -4..4 map to W E R T SPACE U I O P.\n');
    fprintf('Operator only: T=Object, SPACE=Unsure, U=Food.\n');
    % --- Screen setup (legacy-style) ---
    try
        screen_clock=tic; fprintf('[SCREEN] Opening Psychtoolbox...\n'); drawnow;
        KbName('UnifyKeyNames'); AssertOpenGL;
        Screen('CloseAll');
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
        [cx,cy]=RectCenter(rect);
        p=ffs('apply_display',win,p,mini_screen);
        ffs('draw_fixation',win,cx,cy,p); Screen('Flip',win);
        p=ffs('check_geometry',win,p,false);
        ffs('draw_instruction',win,p,{'Loading images...','Please keep looking at the fixation.'},false);
        p.ifi=p.refresh_check.ifi; p.timing_schedule='seconds_deadline_v1'; p.screen_rect=rect;
        assert(isfinite(p.ifi) && p.ifi>0,'Invalid refresh interval');
        keys.cat=[KbName('u') KbName('t') KbName('space')];
        keys.rate=[KbName('w') KbName('e') KbName('r') KbName('t') KbName('space') KbName('u') KbName('i') KbName('o') KbName('p')];
        keys.esc=KbName('ESCAPE'); keys.space=KbName('space'); keys.enter=KbName('Return');
        [tex,p]=ffs('preload_images',win,root,p);
        if practice_mode
            heading='Practice';
        else
            heading=sprintf('Block %d / 16',p.block);
        end
        instruction(win,p,{heading,'Keep looking at the center fixation.', ...
            'Object                 Unsure                 Food','Press SPACE to start.'},keys);
        phaseOrigin=GetSecs;
        p.block_phases=struct('enabled',~practice_mode);
        if ~practice_mode
            io=ffs('run4_helpers');
            assert(isfield(io,'phase'),'Install V11.7 ffs.m');
            p.block_phases.still_before=io.phase(win,p,keys,phaseOrigin,'still_before',[]);
        end
        if p.state_rating_enabled, fprintf('Pre-block state rating\n'); p.rate1=state(win,p,keys,p.rate_label); end
        if ~practice_mode
            release(keys);
            p.block_phases.ready=io.phase(win,p,keys,phaseOrigin,'ready',[]);
        end
        p=task(p,win,cx,cy,tex,keys,phaseOrigin);
        Screen('Close',tex(:)');
        if p.state_rating_enabled, fprintf('Post-block state rating\n'); p.rate2=state(win,p,keys,p.rate_label); end
        if ~practice_mode
            p.block_phases.still_after=io.phase(win,p,keys,phaseOrigin,'still_after',[]);
        end
        p=ffs('timing_report',p);
        p.completed_block=true;
        % No final key wait. Release PTB before any network file operations.
        fprintf('[COMPLETE] All responses collected; closing PTB screen.\n');
        Screen('CloseAll'); clear inputGuard; Priority(0);
        fprintf('[COMPLETE] Screen closed; preparing save.\n');
    catch ME
        try, Screen('CloseAll'); catch, end
        clear inputGuard;
        try, Priority(0); catch, end
        rethrow(ME);
    end
    pendingBlockFile=stepFile;
    stepReady=true;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

%% 04 | SAVE
assert(exist('stepReady','var') && stepReady && strcmp(stepFile,'run1_food_rating'),'No successful section 03 for this file.');
try
    % Single save after all trials AND post-block ratings.
    p.is_test_subject=ffs('is_test',subNum);
    p=ffs('label_day',p,1);
    fprintf('[SAVE] Writing %s\n',file); drawnow; save_clock=tic;
    assert(strcmp(pendingBlockFile,stepFile) && all(p.completed_trial) && p.completed_block,'Incomplete block');
    if practice_mode, ffs('save_practice',file,p); else, assert(~isfile(file),'Main file already exists'); save(file,'p'); end
    fprintf('[SAVE] %.2f s\n',toc(save_clock));
    clear pendingBlockFile;
    fprintf('Saved: %s\n',file);
    if practice_mode
        fprintf('Practice accuracy: %.1f%% (%d/%d correct; unsure included in denominator)\n',100*mean(p.response_correct_incorrect_unsure==1),sum(p.response_correct_incorrect_unsure==1),p.n_trial);
    end
    fprintf('========== RUN 1 DONE ==========\n');
    if ~practice_mode && p.block<16
        if mod(p.block,4)==0, rest=p.long_break_duration; else, rest=p.break_duration; end
        fprintf('Rest %d seconds before starting block %d manually.\n',rest,p.block+1);
    end
    stepReady=false;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

%% 05 | FUNCTION
function p=mergeBlock(base,s,n,count)
p=s; f=fieldnames(base);
for j=1:numel(f), p.(f{j})=base.(f{j}); end
p.n_trial=n; p.trial=1:n;
f={'image_global_id','image_local_id','image_name','image_path','image_scramble_name','image_scramble_path','image_type_food_object','image_valence_positive_neutral_negative','position_right_left','condition'};
for j=1:numel(f)
    assert(isfield(s,f{j}) && numel(s.(f{j}))==n,'Invalid order field: %s',f{j});
    p.(f{j})=reshape(s.(f{j}),1,[]);
end
assert(all(contains(strrep(string(p.image_scramble_path),char(92),'/'),'/noise/')),'Old noise folder in order. Generate a fresh order.');
    assert(isfield(p,'noise_source_id') && all(p.noise_source_id~=p.image_global_id),'Old or invalid pairs. Rebuild orders in a fresh participant folder.');
    t=p.image_type_food_object; v=p.image_valence_positive_neutral_negative; r=p.position_right_left; c=p.condition;
assert(all(ismember(t,1:2)) && all(ismember(v,1:3)) && all(ismember(r,1:2)),'Invalid condition codes');
assert(all(double(c)==(double(t)-1)*6+(double(v)-1)*2+double(r)) && all(accumarray(double(c(:)),1,[12 1])==count),'Unbalanced block');
assert(numel(unique(p.image_global_id))==n,'Duplicate image IDs');
p=resetResponses(p);
p.rate1=nan(1,4); p.rate2=nan(1,4);
end
function p=resetResponses(p)
f={'response_food_object_unsure','response_correct_incorrect_unsure','rt_categorization','rate_appealing','rt_appealing','actual_stim_duration','missed_flip','time_stim_onset','time_stim_offset','actual_pre_fixation'};
for j=1:numel(f), p.(f{j})=nan(1,p.n_trial); end
p.completed_trial=false(1,p.n_trial); p.completed_block=false;
end
function p=task(p,w,cx,cy,tex,keys,phaseOrigin)
p=resetResponses(p);
L=CenterRectOnPointd([0 0 p.image_size_px p.image_size_px],cx-p.eccentricity_px,cy);
R=CenterRectOnPointd([0 0 p.image_size_px p.image_size_px],cx+p.eccentricity_px,cy);
% All textures loaded before SPACE; no file reads or texture creation in trials.
origin=GetSecs;
p.block_phases.task_origin_s=origin-phaseOrigin;
for j=1:p.n_trial
    release(keys);
    ffs('draw_fixation',w,cx,cy,p); fix_on=Screen('Flip',w);
    ffs('draw_fixation',w,cx,cy,p);
    if p.position_right_left(j)==1, a=R; b=L; else, a=L; b=R; end
    Screen('DrawTexture',w,tex(1,j),[],a); Screen('DrawTexture',w,tex(2,j),[],b);
    ffs('draw_fixation',w,cx,cy,p,false);
    [on,~,~,m1]=Screen('Flip',w,ffs('flip_deadline',fix_on,p.fix_duration,p.ifi));
    p.actual_pre_fixation(j)=on-fix_on;
    ffs('draw_fixation',w,cx,cy,p);
    % Schedule only the stimulus offset; no long chain of scheduled flips.
    [off,~,~,m2]=Screen('Flip',w,ffs('flip_deadline',on,p.stim_duration,p.ifi));
    p.time_stim_onset(j)=on-origin; p.time_stim_offset(j)=off-origin;
    p.actual_stim_duration(j)=off-on; p.missed_flip(j)=max(m1,m2);
    WaitSecs('UntilTime',off+p.fix_duration);
    release(keys);
    q=ffs('draw_instruction',w,p,{'What did you see?','Object                 Unsure                 Food'},true);
    [k,rt]=answer(keys.cat,q,keys);
    p.response_food_object_unsure(j)=k; p.rt_categorization(j)=rt;
    if k==3, result=3; elseif k==p.image_type_food_object(j), result=1; else, result=2; end
    p.response_correct_incorrect_unsure(j)=result;
    if result==1
        ffs('draw_fixation',w,cx,cy,p); Screen('Flip',w); WaitSecs(p.fix_duration);
        release(keys);
        ffs('draw_rating',w,p,'Appeal Rating',p.display.appeal_labels,false); q=Screen('Flip',w);
        [k,rt]=answer(keys.rate,q,keys); p.rate_appealing(j)=k-5; p.rt_appealing(j)=rt;
    end
    ffs('draw_fixation',w,cx,cy,p); Screen('Flip',w);
    p.completed_trial(j)=true;
end
WaitSecs(p.fix_duration);
fprintf('\n--- TRIAL LOG (after timed sequence) ---\n');
for j=1:p.n_trial
    fprintf('Trial %02d/%02d | ID=%d | condition=%d | category=%d | correct=%d | category RT=%.3f | appeal=%g | RT=%.3f | stimulus=%.4f s\n',j,p.n_trial,p.image_global_id(j),p.condition(j),p.response_food_object_unsure(j),p.response_correct_incorrect_unsure(j),p.rt_categorization(j),p.rate_appealing(j),p.rt_appealing(j),p.actual_stim_duration(j));
end
end
function r=state(w,p,keys,labels)
r=nan(1,4);
for j=1:4
    release(keys);
    ffs('draw_rating',w,p,[labels{j} ' Rating'],p.display.state_labels{j},false);
    q=Screen('Flip',w);
    [k,~]=answer(keys.rate,q,keys); r(j)=k-5;
    fprintf('  State %s = %d\n',labels{j},r(j));
end
end
function instruction(w,p,lines,keys)
release(keys); q=ffs('draw_instruction',w,p,lines,false);
answer(keys.space,q,keys); release(keys);
end
function release(keys)
while true
    [~,~,c]=KbCheck;
    if c(keys.esc), error('Run1:Abort','Experiment aborted; unfinished block not saved.'); end
    if ~any(c(unique([keys.cat keys.rate keys.space keys.enter]))), return; end
    WaitSecs(.005);
end
end
function [k,rt]=answer(allowed,onset,keys)
while true
    [~,t,c]=KbCheck;
    if c(keys.esc), error('Run1:Abort','Experiment aborted; unfinished block not saved.'); end
    hit=find(c(allowed));
    if numel(hit)==1, k=hit; rt=max(0,t-onset); return; end
    WaitSecs(.005);
end
end
