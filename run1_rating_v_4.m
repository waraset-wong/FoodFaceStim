function run1_rating_v_4
% Day 1 screening and rating. MATLAB R2020b + Psychtoolbox.
% Run0 Update v_1 contract: rating_order_sbj_<ID>.mat contains blocks.
% Practice uses a separate, prepared practice_order.mat (variable practice).
% Set pilot_skip_practice true only for technical testing.
%% Participant information (EDIT HERE)
sub = 3;
base.subNum = sub;
base.day = 1;
base.sex = 'm';             % example: m/f; edit before real experiment
base.hand = 'r';            % r/l
base.age = 20;              % example only
base.tall = 170;            % cm, example only
base.weight = 60;           % kg, example only
base.bmi = base.weight/(base.tall/100)^2;

%% Settings (EDIT HERE)
root = fileparts(mfilename('fullpath')); % place this file in FoodFaceStim root
mini_screen = 1;            % 1 = debug window, 0 = full screen
pilot_mode = true;          % separate output; never use for actual collection
pilot_skip_practice = true; % allowed only in pilot mode
preflight_only = false;     % true: check order and images without opening PTB
pilot_blocks = 1;           % pilot executes first block only by default
skip_sync_tests = 1;        % DEBUG ONLY; set 0 for real collection
screen_override = [];      % [] = highest screen ID; or specify 0, 1, ...
validateattributes(skip_sync_tests,{'numeric'},{'scalar','integer','>=',0,'<=',2});
assert(pilot_mode || (~pilot_skip_practice && ~mini_screen && ~skip_sync_tests), ...
    'Real collection requires practice, fullscreen and sync tests.');
validateattributes(sub,{'numeric'},{'scalar','integer','positive','finite'});
validateattributes(base.age,{'numeric'},{'scalar','positive','finite'});
validateattributes(base.tall,{'numeric'},{'scalar','positive','finite'});
validateattributes(base.weight,{'numeric'},{'scalar','positive','finite'});
assert(any(strcmp(base.hand,{'r','l'})),'Hand must be r/l');
orderDir = fullfile(root,'data',sprintf('sub%d',sub),'day1');
out = orderDir;
if pilot_mode, out = fullfile(root,'pilot_data',sprintf('sub%d',sub),'day1'); end
base.pilot_mode = pilot_mode;
base.pilot_skip_practice = pilot_skip_practice;
base.mini_screen = mini_screen;
base.skip_sync_tests = skip_sync_tests;
fprintf('Project root: %s\n',root);
orderFile=fullfile(orderDir,sprintf('rating_order_sbj_%d.mat',sub));
if ~isfile(orderFile)
    disp(dir(fullfile(orderDir,'*.mat')));
    error('Run1:MissingOrder','Missing order: %s. Check root and Run0.2 Subject setting.',orderFile);
end
fprintf('Loading order: %s\n',orderFile);
D = load(orderFile,'blocks');
assert(isfield(D,'blocks'),'Order requires blocks structure.');
assert(numel(D.blocks)==16,'Expected 16 blocks');
ids=[]; paths={};
for b=1:16
    validateOrder(D.blocks(b),96,8);
    assert(D.blocks(b).subNum==sub && D.blocks(b).day==1 && D.blocks(b).block==b,'Order subject/day/block mismatch');
    checkImages(D.blocks(b),root);
    ids=[ids D.blocks(b).image_global_id(:)']; %#ok<AGROW>
    paths=[paths cellstr(string(D.blocks(b).image_path(:)))']; %#ok<AGROW>
end
assert(isequal(sort(ids),1:1536) && numel(unique(paths))==1536,'Main images must be unique.');
if ~pilot_skip_practice
    practiceFile=fullfile(root,'practice_images','practice_order.mat');
    assert(isfile(practiceFile),'Missing separate practice order: %s. For technical pilot only, set pilot_skip_practice=true.',practiceFile);
    Q=load(practiceFile,'practice'); D.practice=Q.practice;
    validateOrder(D.practice,24,2);
    assert(isempty(intersect(lower(string(paths)),lower(string(D.practice.image_path(:))))),'Practice overlaps main images.');
    checkImages(D.practice,root);
end
fprintf('PASS: order, 16 blocks, 1536 unique IDs and image paths.\n');
if preflight_only, return; end
if ~isfolder(out), mkdir(out); end
assert(isempty(dir(fullfile(out,'block*.mat'))) && ~isfile(fullfile(out,'practice.mat')),'Existing data found. Inspect manually; no automatic resume.');
base.n_block=16; base.stim_duration=.3; base.fix_duration=1;
base.scramble_grid=10; base.break_duration=60; base.long_break_duration=300;
base.autosave_interval=24; base.rate_label={'Hunger','Stress','Arousal','Mood'};
base.state_scale=-4:4; % legacy FoodStim_r7 scale
base.image_size_px=300; base.eccentricity_px=220; % provisional center offset
base.background=128; base.fixation_size_px=12;
KbName('UnifyKeyNames'); AssertOpenGL;
Screen('CloseAll');
clear PsychImaging; % discard stale configuration after a failed OpenWindow
cleanup=onCleanup(@() closePTB());
oldSync = Screen('Preference','SkipSyncTests',skip_sync_tests);
syncCleanup = onCleanup(@() Screen('Preference','SkipSyncTests',oldSync));
screens = Screen('Screens');
screen = max(screens);
if ~isempty(screen_override), screen = screen_override; end
assert(ismember(screen,screens),'Invalid screen_override');
fprintf('RUN 1 V4 | source: %s\n',mfilename('fullpath'));
fprintf('PTB Screen: %s\n',which('Screen'));
fprintf('Screen IDs: %s | selected: %d | mini_screen: %d\n',mat2str(screens),screen,mini_screen);
actualSync = Screen('Preference','SkipSyncTests');
fprintf('Effective SkipSyncTests: %d | pilot_mode: %d\n',actualSync,pilot_mode);
assert(actualSync==skip_sync_tests,'SkipSyncTests preference mismatch');
if actualSync~=0
    warning('Run1:DebugTiming','DEBUG ONLY: synchronization is not validated. Do not use these data for research.');
end
% Direct Screen OpenWindow is sufficient for this task; no imaging tasks needed.
if mini_screen
    sr = Screen('Rect',screen);
    [w,rect]=Screen('OpenWindow',screen,base.background,[0 0 floor(sr(3)/2) floor(sr(4)/2)]);
else
    [w,rect]=Screen('OpenWindow',screen,base.background);
end
fprintf('PASS: Screen OpenWindow.\n');

ifi=Screen('GetFlipInterval',w); [cx,cy]=RectCenter(rect);
assert(isfinite(ifi) && ifi>0,'Invalid measured flip interval');
fprintf('Flip interval: %.3f ms (%.2f Hz)\n',ifi*1000,1/ifi);
if mini_screen
    base.image_size_px=round(base.image_size_px/2);
    base.eccentricity_px=round(base.eccentricity_px/2);
    base.fixation_size_px=round(base.fixation_size_px/2);
end
assert(cx-base.eccentricity_px-base.image_size_px/2>=0 && cy>=base.image_size_px/2,'Display too small');
base.ifi=ifi; base.screen_rect=rect;
Screen('TextFont',w,'Arial'); Screen('TextSize',w,26-10*mini_screen); Screen('TextColor',w,0); HideCursor; Priority(MaxPriority(w));
if ~pilot_skip_practice
message(w,'Look at the central cross.\nIdentify the intact image: T = Object, U = Food, Space = Unsure.\nRate appeal when asked: W E R T Space U I O P (-4 to +4).\nPress Space to begin practice.');
response(KbName('space'),GetSecs);
practiceRuns={};
while true
    p=initBlock(base,D.practice,0,24);
    p=runBlock(p,w,cx,cy,ifi,root,'',false);
    practiceRuns{end+1}=p; %#ok<AGROW>
    save(fullfile(out,'practice.mat'),'practiceRuns','p');
    message(w,'Practice complete. R = repeat, Space = start main task.');
    [k,~]=response([KbName('r') KbName('space')],GetSecs);
    if k==2, break; end
end
else
    message(w,'TECHNICAL PILOT ONLY: practice skipped. Press Space to start.');
    releaseKeys; response(KbName('space'),GetSecs);
end
nRun=16;
if pilot_mode, nRun=pilot_blocks; end
for b=1:nRun
    p=initBlock(base,D.blocks(b),b,96);
    file=fullfile(out,sprintf('block%02d.mat',b));
    p=runBlock(p,w,cx,cy,ifi,root,file,true);
    if b<nRun
        duration=base.break_duration;
        if mod(b,4)==0, duration=base.long_break_duration; end
        t=GetSecs;
        while GetSecs-t<duration
            message(w,sprintf('Rest\n%d seconds remaining',ceil(duration-(GetSecs-t))));
            checkEscape; WaitSecs(.1);
        end
        message(w,'Press Space when ready.'); response(KbName('space'),GetSecs);
    end
end
message(w,'Experiment complete. Thank you. Press Space.'); response(KbName('space'),GetSecs);
end

function validateOrder(s,n,count)
fields={'image_global_id','image_local_id','image_name','image_path','image_scramble_name','image_scramble_path','image_type_food_object','image_valence_positive_neutral_negative','position_right_left','condition'};
for i=1:numel(fields), assert(isfield(s,fields{i}) && numel(s.(fields{i}))==n,['Invalid field: ' fields{i}]); end
t=s.image_type_food_object(:); v=s.image_valence_positive_neutral_negative(:); r=s.position_right_left(:); c=s.condition(:);
assert(all(ismember(t,1:2)) && all(ismember(v,1:3)) && all(ismember(r,1:2)),'Invalid condition codes');
assert(all(c==(t-1)*6+(v-1)*2+r) && all(accumarray(c,1,[12 1])==count),'Unbalanced conditions');
end

function checkImages(s,root)
for i=1:numel(s.image_global_id)
    src=fullfile(root,char(string(s.image_path(i))));
    dst=fullfile(root,char(string(s.image_scramble_path(i))));
    assert(isfile(src),'Missing original image: %s',src);
    assert(isfile(dst),'Missing scrambled image: %s. Check Run0.1.',dst);
    assert(~strcmpi(src,dst),'Original and scramble paths must differ');
end
end

function p=initBlock(base,s,b,n)
p=s; f=fieldnames(base);
for i=1:numel(f), p.(f{i})=base.(f{i}); end
p.block=b; p.n_trial=n; p.trial=1:n;
f={'image_global_id','image_local_id','image_name','image_path','image_scramble_name','image_scramble_path','image_type_food_object','image_valence_positive_neutral_negative','position_right_left','condition'};
for i=1:numel(f), p.(f{i})=reshape(s.(f{i}),1,[]); end
% Response names retained from Master V1.1 pending rating_ naming confirmation.
f={'response_food_object_unsure','response_correct_incorrect_unsure','rt_categorization','rate_appealing','rt_appealing','actual_stim_duration','missed_flip'};
for i=1:numel(f), p.(f{i})=nan(1,n); end
p.completed_trial=false(1,n); p.completed_block=false; p.rate1=nan(1,4); p.rate2=nan(1,4);
end

function p=runBlock(p,w,cx,cy,ifi,root,file,main)
tex=zeros(p.n_trial,2);
for i=1:p.n_trial
    tex(i,1)=Screen('MakeTexture',w,imread(fullfile(root,char(string(p.image_path(i))))));
    tex(i,2)=Screen('MakeTexture',w,imread(fullfile(root,char(string(p.image_scramble_path(i))))));
end
if main, p.rate1=stateRating(w,p.rate_label); saveBlock(file,p); end
catKeys=[KbName('u') KbName('t') KbName('space')];
rateKeys=cellfun(@(x) KbName(x),{'w','e','r','t','space','u','i','o','p'});
L=CenterRectOnPointd([0 0 p.image_size_px p.image_size_px],cx-p.eccentricity_px,cy);
R=CenterRectOnPointd([0 0 p.image_size_px p.image_size_px],cx+p.eccentricity_px,cy);
try
    fixation(w,cx,cy,p); vbl=Screen('Flip',w);
    for i=1:p.n_trial
        checkEscape;
        fixation(w,cx,cy,p);
        if p.position_right_left(i)==1, dest=[R;L]'; else, dest=[L;R]'; end
        Screen('DrawTextures',w,tex(i,:),[],dest);
        [on,~,~,miss1]=Screen('Flip',w,vbl+(round(p.fix_duration/ifi)-.5)*ifi);
        fixation(w,cx,cy,p);
        [off,~,~,miss2]=Screen('Flip',w,on+(round(p.stim_duration/ifi)-.5)*ifi);
        p.actual_stim_duration(i)=off-on; p.missed_flip(i)=max(miss1,miss2);
        releaseKeys;
        DrawFormattedText(w,sprintf('What did you see?\n\nT: Object     U: Food     Space: Unsure'),'center','center',0);
        q=Screen('Flip',w,off+(round(p.fix_duration/ifi)-.5)*ifi);
        [k,rt]=response(catKeys,q); p.response_food_object_unsure(i)=k; p.rt_categorization(i)=rt;
        if k==3, result=3; elseif k==p.image_type_food_object(i), result=1; else, result=2; end
        p.response_correct_incorrect_unsure(i)=result;
        if result==1
            fixation(w,cx,cy,p); f=Screen('Flip',w); releaseKeys;
            DrawFormattedText(w,sprintf('How appealing was the image?\n\nW   E   R   T   Space   U   I   O   P\n-4  -3  -2  -1     0     1   2   3   4\n\nExtremely unappealing     Neutral     Extremely appealing'),'center','center',0);
            q=Screen('Flip',w,f+(round(p.fix_duration/ifi)-.5)*ifi);
            [k,rt]=response(rateKeys,q); p.rate_appealing(i)=k-5; p.rt_appealing(i)=rt;
        end
        fixation(w,cx,cy,p); vbl=Screen('Flip',w); p.completed_trial(i)=true;
        if main && mod(i,p.autosave_interval)==0
            WaitSecs('UntilTime',vbl+p.fix_duration); saveBlock(file,p);
            % Keep fixation displayed; next onset may be delayed by disk I/O.
            vbl=GetSecs-p.fix_duration;
        end
    end
    WaitSecs('UntilTime',vbl+p.fix_duration);
    if main, p.rate2=stateRating(w,p.rate_label); end
    p.completed_block=true;
    if main, saveBlock(file,p); end
catch ME
    if main, saveBlock(file,p); end
    rethrow(ME);
end
Screen('Close',tex(:));
end

function fixation(w,cx,cy,p)
Screen('FillRect',w,p.background); a=p.fixation_size_px/2;
Screen('DrawLines',w,[-a a 0 0;0 0 -a a],2,0,[cx cy]);
end
function r=stateRating(w,labels)
r=nan(1,4); keys=cellfun(@(x) KbName(x),{'w','e','r','t','space','u','i','o','p'});
anchors={'Extremely full | Extremely hungry','Extremely relaxed | Extremely stressed', ...
    'Extremely sleepy | Extremely alert','Extremely negative | Extremely positive'};
for i=1:4
    releaseKeys;
    message(w,sprintf('%s Rating\n\nW   E   R   T   Space   U   I   O   P\n-4  -3  -2  -1    0    1   2   3   4\n\n%s\n0 = Neutral',labels{i},anchors{i}));
    [k,~]=response(keys,GetSecs); r(i)=k-5;
end
end
function message(w,s)
DrawFormattedText(w,strrep(s,'\n',newline),'center','center',0); Screen('Flip',w);
end
function [k,rt]=response(keys,onset)
while true
    [down,t,c]=KbCheck;
    if c(KbName('ESCAPE')), error('Run1:Abort','Experiment aborted'); end
    hit=find(c(keys));
    if down && numel(hit)==1 && nnz(c)==1, k=hit; rt=max(0,t-onset); releaseKeys; return; end
    WaitSecs('YieldSecs',.001);
end
end
function releaseKeys
while true
    [down,~,c]=KbCheck;
    if c(KbName('ESCAPE')), error('Run1:Abort','Experiment aborted'); end
    if ~down, return; end
    WaitSecs('YieldSecs',.001);
end
end
function checkEscape
[~,~,c]=KbCheck; if c(KbName('ESCAPE')), error('Run1:Abort','Experiment aborted'); end
end
function saveBlock(file,p)
tmp=[file '.tmp.mat']; save(tmp,'p'); [ok,msg]=movefile(tmp,file,'f'); assert(ok,msg);
end
function closePTB
Priority(0); Screen('CloseAll'); ShowCursor;
end
