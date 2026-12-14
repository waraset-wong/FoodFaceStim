    %% FoodFaceStim Run 4 v3 - Main EEG (one block per execution)
clear; clc; close all;
%% Participant / Settings (EDIT HERE)
sub = 101;
day = 2; % 2 or 3  
session = 1;
block = 1; % block within session
sex = 'm'; hand = 'r'; age = 20; tall = 170; weight = 60;
fasting_yes_no = 1; % 1 = Hungry, 2 = Full; opposite on the other day
fasting_duration_hr = 8.5; % hours since last caloric intake on arrival; SAME all blocks that day
pilot_mode = true;
mini_screen = 1;
skip_sync_tests = 1; % debug only
EEG = 0; % 1 = BioSemiSerialPort; 0 = no hardware
screen_override = [];
preflight_only = false; % true: check order and image paths without opening PTB
image_size_px = 300; eccentricity_px = 220; fixation_size_px = 12;
stim_duration = 2; response_duration = 2;
iti_min = .8; iti_max = 1.2;
iti_seed = 2026;
break_duration = 60; long_break_duration = 300;
%% Load order and check settings
root=fileparts(mfilename('fullpath'));
validateattributes(sub,{'numeric'},{'scalar','integer','positive','finite'});
assert(ismember(day,[2 3]) && ismember(fasting_yes_no,[1 2]),'Invalid day/fasting code');
validateattributes(fasting_duration_hr,{'numeric'},{'scalar','nonnegative','finite'});
assert(stim_duration==2 && response_duration==2 && iti_min==.8 && iti_max==1.2,'Expected fixed 2 s stimulus/rating and .8-1.2 s ITI');
validateattributes(block,{'numeric'},{'scalar','integer','positive'});
assert(any(strcmp(hand,{'r','l'})),'Hand must be r/l');
assert(pilot_mode || (~mini_screen && skip_sync_tests==0 && EEG==1 && sub~=101),'Real EEG requires full screen, sync checks, hardware and non-synthetic subject');
subDir=fullfile(root,'data',sprintf('sub%d',sub)); folder=fullfile(subDir,sprintf('day%d',day));
orderFile=fullfile(folder,sprintf('day%d_experiment_order_sbj_%d.mat',day,sub));
assert(isfile(orderFile),'Missing Run 3 order: %s',orderFile);
D=load(orderFile,'blocks','design','counts');
assert(isfield(D.design,'version') && D.design.version==2,'Run 3 V2 order required');
validateattributes(session,{'numeric'},{'scalar','integer','positive'});
assert(session<=D.design.n_session && block<=D.design.n_block_per_session,'Session/block out of range');
p=D.blocks((session-1)*D.design.n_block_per_session+block);
assert(p.subNum==sub && p.day==day && p.session==session && p.block==block,'Order mismatch');
assert(logical(p.simulated)==(sub==101),'Simulation flag mismatch');
assert(all(p.condition==(double(p.image_type_food_object)-1)*6+(double(p.selected_valence_positive_neutral_negative)-1)*2+double(p.position_right_left)),'Condition mismatch');
assert(all(accumarray(p.condition(:),1,[12 1])==p.n_trial/12),'Unbalanced block');
assert(all(p.trigger==100+p.condition),'Unexpected trigger map');
for j=1:p.n_trial
    assert(isfile(fullfile(root,char(string(p.image_path(j))))),'Missing original: %s',char(string(p.image_path(j))));
    assert(isfile(fullfile(root,char(string(p.image_scramble_path(j))))),'Missing scramble: %s',char(string(p.image_scramble_path(j))));
end
if preflight_only
    fprintf('PASS: Day %d, session %d, block %d, %d trials, order and image paths.\n',day,session,block,p.n_trial); return;
end
outSub=subDir; if pilot_mode, outSub=fullfile(root,'pilot_data',sprintf('sub%d',sub)); end
out=fullfile(outSub,sprintf('day%d',day)); file=fullfile(out,sprintf('day%d_session%02d_block%02d.mat',day,session,block));
assert(~isfile(file),'Block already exists: %s',file);
% Verify fasting metadata remains identical across blocks and opposite across days.
for d=[2 3]
    listing=dir(fullfile(outSub,sprintf('day%d',d),sprintf('day%d_*block*.mat',d)));
    for j=1:numel(listing)
        A=load(fullfile(listing(j).folder,listing(j).name),'p'); old=A.p;
        assert(old.subNum==sub && old.day==d,'Existing block metadata mismatch');
        if d==day
            assert(old.fasting_yes_no==fasting_yes_no && abs(old.fasting_duration_hr-fasting_duration_hr)<1e-9,'Fasting settings must remain identical within day');
        else
            assert(old.fasting_yes_no~=fasting_yes_no,'Day 2 and 3 must have opposite fasting conditions');
        end
    end
end
if ~isfolder(out), mkdir(out); end
p.sex=sex; p.hand=hand; p.age=age; p.tall=tall; p.weight=weight; p.bmi=weight/(tall/100)^2;
p.fasting_yes_no=fasting_yes_no; p.fasting_duration_hr=fasting_duration_hr;
p.pilot_mode=pilot_mode; p.mini_screen=mini_screen; p.skip_sync_tests=skip_sync_tests; p.EEG=EEG;
p.image_size_px=image_size_px; p.eccentricity_px=eccentricity_px; p.fixation_size_px=fixation_size_px;
p.background=128; p.stim_duration=stim_duration; p.response_duration=response_duration;
p.iti_min=iti_min; p.iti_max=iti_max;
rng(iti_seed+sub+day*100000+session*1000+block,'twister');
p.iti_shuf=linspace(iti_min,iti_max,p.n_trial); p.iti_shuf=p.iti_shuf(randperm(p.n_trial));
p.actual_iti=nan(1,p.n_trial); p.time_iti_onset=nan(1,p.n_trial);
p.response_trigger=nan(1,p.n_trial); p.time_response_trigger=nan(1,p.n_trial);
p.time_response_trigger_return=nan(1,p.n_trial);
p.response_timeout=false(1,p.n_trial);
p.break_duration=break_duration; p.long_break_duration=long_break_duration;
p.day1_rate_appealing=p.rate_appealing; % retain selection score; EEG rating is a separate field
p.rate_appealing=nan(1,p.n_trial); p.rt_appealing=nan(1,p.n_trial);
p.actual_stim_duration=nan(1,p.n_trial); p.missed_flip=nan(1,p.n_trial);
p.time_stim_onset=nan(1,p.n_trial); p.time_stim_offset=nan(1,p.n_trial);
p.time_trigger=nan(1,p.n_trial); p.time_trigger_return=nan(1,p.n_trial);
p.completed_trial=false(1,p.n_trial); p.completed_block=false;
p.rate_label={'Hunger','Stress','Arousal','Mood'}; p.rate1=nan(1,4); p.rate2=nan(1,4);
p.trigger_map=struct('stimulus',101:112,'block_start',251,'block_end',252,'pre_state',241:244,'post_state',246:249,'response',[224 223 222 221 210 211 212 213 214]);
p.trigger_note='time_trigger is host call start, not hardware receipt; times relative to block clock';
%% Screen setup (legacy style, no autosave or priority boost)
SerialPort=[];
try
    AssertOpenGL; KbName('UnifyKeyNames'); Screen('CloseAll');
    Screen('Preference','SkipSyncTests',skip_sync_tests);
    screen=max(Screen('Screens')); if ~isempty(screen_override), screen=screen_override; end
    if mini_screen
        sr=Screen('Rect',screen); [win,rect]=Screen('OpenWindow',screen,p.background,[0 0 floor(RectWidth(sr)/2) floor(RectHeight(sr)/2)]);
        p.image_size_px=round(image_size_px/2); p.eccentricity_px=round(eccentricity_px/2); p.fixation_size_px=round(fixation_size_px/2);
    else
        [win,rect]=Screen('OpenWindow',screen,p.background);
    end
    [cx,cy]=RectCenter(rect); p.screen_rect=rect; p.ifi=Screen('GetFlipInterval',win);
    assert(isfinite(p.ifi) && p.ifi>0,'Invalid refresh interval');
    assert(p.eccentricity_px>p.image_size_px/2 && p.eccentricity_px+p.image_size_px/2<=cx && p.image_size_px/2<=cy,'Invalid geometry');
    p.stim_frames=max(1,round(stim_duration/p.ifi)); p.iti_frames=max(1,round(p.iti_shuf/p.ifi));
    Screen('TextFont',win,'Arial'); Screen('TextSize',win,30-15*mini_screen); HideCursor;
    keys.rate=[KbName('w') KbName('e') KbName('r') KbName('t') KbName('space') KbName('u') KbName('i') KbName('o') KbName('p')];
    keys.space=KbName('space'); keys.esc=KbName('ESCAPE');
    if EEG, assert(exist('BioSemiSerialPort','class')==8 || exist('BioSemiSerialPort','file')~=0,'BioSemiSerialPort missing'); SerialPort=BioSemiSerialPort(); end
    L=CenterRectOnPointd([0 0 p.image_size_px p.image_size_px],cx-p.eccentricity_px,cy);
    R=CenterRectOnPointd([0 0 p.image_size_px p.image_size_px],cx+p.eccentricity_px,cy);
    %% Preload textures before timed trials (no network I/O during ITI/stimulus)
    % Downsample only for texture storage, using bilinear interpolation if available.
    tex=zeros(2,p.n_trial);
    for j=1:p.n_trial
        tex(1,j)=makeTex(win,root,p.image_path(j),p.image_size_px);
        tex(2,j)=makeTex(win,root,p.image_scramble_path(j),p.image_size_px);
    end
    release(keys); q=msg(win,sprintf('Session %d / %d | Block %d / %d\nRate the image within 2 seconds. Keep looking at the central cross.\nPress Space to begin.',session,p.n_session,block,p.n_block)); answer(keys.space,q,keys);
    origin=GetSecs; send(SerialPort,EEG,251);
    [p.rate1,p.rt_rate1,p.time_rate1_trigger]=state(win,keys,p.rate_label,SerialPort,EEG,241:244,origin);
    release(keys);
    mask=zeros(1,256); mask([keys.rate keys.esc])=1;
    KbQueueCreate([],mask); KbQueueStart; KbQueueFlush([],3);
    % Scale remains visible in both phases; no extra fixation between trials.
    trialdraw(win,cx,cy,p); f0=Screen('Flip',win);
    for j=1:p.n_trial
        p.time_iti_onset(j)=f0-origin;
        trialdraw(win,cx,cy,p);
        if p.position_right_left(j)==1, a=R; b=L; else, a=L; b=R; end
        Screen('DrawTexture',win,tex(1,j),[],a); Screen('DrawTexture',win,tex(2,j),[],b);
        [on,~,~,m1]=Screen('Flip',win,f0+(p.iti_frames(j)-.5)*p.ifi);
        p.actual_iti(j)=on-f0;
        if EEG
            p.time_trigger(j)=GetSecs-origin; send(SerialPort,EEG,p.trigger(j)); p.time_trigger_return(j)=GetSecs-origin;
        end
        deadline=on+response_duration; flipwhen=on+(p.stim_frames-.5)*p.ifi;
        trialdraw(win,cx,cy,p);
        while GetSecs<flipwhen
            p=readEvents(p,j,on,deadline,keys,SerialPort,EEG,origin);
            WaitSecs('YieldSecs',.001);
        end
        [off,~,~,m2]=Screen('Flip',win,flipwhen);
        % Catch queued presses during the final flip wait, but never after offset/deadline.
        p=readEvents(p,j,on,min(deadline,off),keys,SerialPort,EEG,origin);
        p.time_stim_onset(j)=on-origin; p.time_stim_offset(j)=off-origin;
        p.actual_stim_duration(j)=off-on; p.missed_flip(j)=max(m1,m2);
        p.response_timeout(j)=isnan(p.rate_appealing(j)); p.completed_trial(j)=true;
        f0=off;
    end
    KbQueueStop; KbQueueRelease; Screen('Close',tex(:)');
    [p.rate2,p.rt_rate2,p.time_rate2_trigger]=state(win,keys,p.rate_label,SerialPort,EEG,246:249,origin);
    send(SerialPort,EEG,252); p.completed_block=true;
    save(file,'p'); fprintf('Saved: %s\n',file);
    Screen('CloseAll'); ShowCursor; Priority(0); clear SerialPort;
catch ME
    try, KbQueueStop; KbQueueRelease; catch, end
    Screen('CloseAll'); ShowCursor; Priority(0); clear SerialPort;
    rethrow(ME);
end
if block<p.n_block
    fprintf('Rest %d s before next block.\n',break_duration);
elseif session<p.n_session
    fprintf('Rest %d s before next session.\n',long_break_duration);
end
%% Local functions
function send(port,enabled,code)
if enabled, port.sendTrigger(code); end
end
function [r,rt,tt]=state(w,keys,labels,port,enabled,codes,origin)
r=nan(1,4); rt=r; tt=r;
a={'Extremely full     Neutral     Extremely hungry','Extremely relaxed     Neutral     Extremely stressed','Extremely sleepy     Neutral     Extremely alert','Extremely negative     Neutral     Extremely positive'};
for j=1:4
    release(keys); q=msg(w,[labels{j} ' Rating' newline scaleText() newline a{j}]);
    if enabled, tt(j)=GetSecs-origin; send(port,enabled,codes(j)); end
    [k,rt(j)]=answer(keys.rate,q,keys); r(j)=k-5;
end
end
function s=scaleText
s=['W   E   R   T   Space   U   I   O   P' newline '-4  -3  -2  -1    0    1   2   3   4'];
end
function fixdraw(w,cx,cy,p)
Screen('FillRect',w,p.background); a=p.fixation_size_px/2;
Screen('DrawLines',w,[-a a 0 0;0 0 -a a],2,0,[cx cy]);
end
function q=msg(w,s)
DrawFormattedText(w,s,'center','center',0); q=Screen('Flip',w);
end
function release(keys)
while true
    [~,~,c]=KbCheck;
    if c(keys.esc), error('Run4:Abort','Aborted; unfinished block not saved.'); end
    if ~any(c(unique([keys.rate keys.space]))), return; end
    WaitSecs(.005);
end
end
function [k,rt]=answer(allowed,onset,keys)
while true
    [~,t,c]=KbCheck;
    if c(keys.esc), error('Run4:Abort','Aborted; unfinished block not saved.'); end
    hit=find(c(allowed)); if numel(hit)==1, k=hit; rt=max(0,t-onset); return; end
    WaitSecs(.005);
end
end

function tex=makeTex(w,root,path,sizepx)
im=imread(fullfile(root,char(string(path))));
if exist('imresize','file')==2, im=imresize(im,[sizepx sizepx],'bilinear','Antialiasing',true); end
tex=Screen('MakeTexture',w,im);
end
function trialdraw(w,cx,cy,p)
fixdraw(w,cx,cy,p);
% Centered scale below images; unchanged from ITI to stimulus.
y=cy+p.image_size_px/2+max(12,round(cy*.04));
DrawFormattedText(w,['Appeal rating' newline scaleText() newline 'Unappealing       Neutral       Appealing'],'center',y,0);
end
function p=readEvents(p,j,on,deadline,keys,port,enabled,origin)
while KbEventAvail
    e=KbEventGet;
    if isempty(e) || ~e.Pressed, continue; end
    if e.Keycode==keys.esc, error('Run4:Abort','Aborted; unfinished block not saved.'); end
    k=find(keys.rate==e.Keycode,1);
    if isempty(k) || ~isnan(p.rate_appealing(j)) || e.Time<on || e.Time>=deadline, continue; end
    p.rate_appealing(j)=k-5; p.rt_appealing(j)=e.Time-on;
    p.response_trigger(j)=p.trigger_map.response(k);
    if enabled, p.time_response_trigger(j)=GetSecs-origin; send(port,enabled,p.response_trigger(j)); p.time_response_trigger_return(j)=GetSecs-origin; end
end
end
