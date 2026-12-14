%% FoodFaceStim - Run 1 v6 (one block per run)
% Simplified legacy-style workflow. No autosave or automatic resume.
clear; clc; close all;

%% Participant information / Settings (EDIT HERE)
p.subNum = 5;
p.day = 1;
p.block = 1;                % choose 1 to 16 manually
p.sex = 'm';
p.hand = 'r';
p.age = 20;
p.tall = 170;
p.weight = 60;
p.bmi = p.weight/(p.tall/100)^2;
mini_screen = 1;
pilot_mode = true;          % outputs go to pilot_data
skip_sync_tests = 1;        % debug only; use 0 for real collection
skip_practice = true;       % debug only; practice required before real block 1
p.image_size_px = 300;
p.eccentricity_px = 220;
p.fixation_size_px = 12;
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
assert(pilot_mode || (~mini_screen && skip_sync_tests==0 && ~skip_practice), ...
    'Real collection requires fullscreen, sync tests and practice.');
validateattributes(p.subNum,{'numeric'},{'scalar','positive','integer'});
validateattributes(p.block,{'numeric'},{'scalar','integer','>=',1,'<=',16});
assert(any(strcmp(p.hand,{'r','l'})),'Hand must be r/l');
root = fileparts(mfilename('fullpath'));
orderDir = fullfile(root,'data',sprintf('sub%d',p.subNum),'day1');
out = orderDir;
if pilot_mode, out = fullfile(root,'pilot_data',sprintf('sub%d',p.subNum),'day1'); end
orderFile = fullfile(orderDir,sprintf('day0_rating_order_sbj_%d.mat',p.subNum));
assert(isfile(orderFile),'Missing order: %s',orderFile);
D = load(orderFile,'blocks');
assert(numel(D.blocks)==16,'Expected 16 blocks');
s = D.blocks(p.block);
assert(s.subNum==p.subNum && s.day==1 && s.block==p.block,'Order mismatch');
p = mergeBlock(p,s,96,8,root);
file = fullfile(out,sprintf('day1_block%02d.mat',p.block));
assert(~isfile(fullfile(out,sprintf('block%02d.mat',p.block))),'Legacy block exists; rename or archive it before continuing.');
assert(~isfile(file),'Block already exists: %s. Move old pilot file before repeating.',file);
if ~isfolder(out), mkdir(out); end
practiceFile = fullfile(out,'day1_practice.mat');
assert(~isfile(fullfile(out,'practice.mat')) || isfile(practiceFile) || skip_practice, 'Rename legacy practice.mat to day1_practice.mat first.');
if ~skip_practice && p.block==1 && ~isfile(practiceFile)
    Q = load(fullfile(root,'practice_images','practice_order.mat'),'practice');
    practice = mergeBlock(p,Q.practice,24,2,root);
    practice.block=0;
    allPaths = strings(0,1);
    for b=1:16, allPaths=[allPaths; string(D.blocks(b).image_path(:))]; end
    assert(isempty(intersect(lower(allPaths),lower(string(practice.image_path(:))))),'Practice overlaps main images');
elseif ~skip_practice
    assert(isfile(practiceFile),'Complete practice with block 1 first');
end
fprintf('Subject %d | Block %d | %s\n',p.subNum,p.block,orderFile);
fprintf('PASS: selected block order and image paths.\n');

%% Screen setup (legacy-style)
try
    KbName('UnifyKeyNames'); AssertOpenGL;
    Screen('CloseAll');
    Screen('Preference','SkipSyncTests',skip_sync_tests);
    fprintf('Effective SkipSyncTests: %d\n',Screen('Preference','SkipSyncTests'));
    screen = max(Screen('Screens'));
    if mini_screen
        sr=Screen('Rect',screen);
        [win,rect]=Screen('OpenWindow',screen,p.background,[0 0 floor(sr(3)/2) floor(sr(4)/2)]);
        p.image_size_px=round(p.image_size_px/2);
        p.eccentricity_px=round(p.eccentricity_px/2);
        p.fixation_size_px=round(p.fixation_size_px/2);
    else
        [win,rect]=Screen('OpenWindow',screen,p.background);
    end
    fprintf('PASS: screen opened.\n');
    [cx,cy]=RectCenter(rect);
    assert(p.eccentricity_px+p.image_size_px/2<=cx && p.image_size_px/2<=cy && p.eccentricity_px>p.image_size_px/2,'Invalid image geometry');
    Screen('TextFont',win,'Arial');
    Screen('TextSize',win,30-15*mini_screen);
    Screen('TextColor',win,0);
    HideCursor;
    p.ifi=Screen('GetFlipInterval',win); p.screen_rect=rect;
    keys.cat=[KbName('u') KbName('t') KbName('space')];
    keys.rate=[KbName('w') KbName('e') KbName('r') KbName('t') KbName('space') KbName('u') KbName('i') KbName('o') KbName('p')];
    keys.esc=KbName('ESCAPE'); keys.space=KbName('space');
    if exist('practice','var')
        practice.image_size_px=p.image_size_px; practice.eccentricity_px=p.eccentricity_px;
        practice.fixation_size_px=p.fixation_size_px; practice.ifi=p.ifi; practice.screen_rect=rect;
        instruction(win,'Practice: look at the cross. T = Object, U = Food, Space = Unsure.\nPress Space to begin.',keys);
        practiceRuns={};
        while true
            practice=task(practice,win,cx,cy,root,keys);
            practiceRuns{end+1}=practice; %#ok<SAGROW>
            release(keys);
            q=msg(win,'Practice complete. R = repeat, Space = continue.');
            [k,~]=answer([KbName('r') keys.space],q,keys);
            if k==2, break; end
        end
        save(practiceFile,'practice','practiceRuns');
    end
    instruction(win,sprintf('Block %d / 16\nLook at the central cross.\nT = Object     U = Food     Space = Unsure\nPress Space to begin.',p.block),keys);
    p.rate1=state(win,keys,p.rate_label);
    p=task(p,win,cx,cy,root,keys);
    p.rate2=state(win,keys,p.rate_label);
    p.completed_block=true;
    % Single save after all trials AND post-block ratings.
    save(file,'p');
    fprintf('Saved: %s\n',file);
    instruction(win,'Block complete. Press Space to exit.',keys);
    Screen('CloseAll'); ShowCursor; Priority(0);
catch ME
    Screen('CloseAll'); ShowCursor; Priority(0);
    rethrow(ME);
end
if p.block<16
    if mod(p.block,4)==0, rest=p.long_break_duration; else, rest=p.break_duration; end
    fprintf('Rest %d seconds before starting block %d manually.\n',rest,p.block+1);
end

%% Local functions
function p=mergeBlock(base,s,n,count,root)
p=s; f=fieldnames(base);
for j=1:numel(f), p.(f{j})=base.(f{j}); end
p.n_trial=n; p.trial=1:n;
f={'image_global_id','image_local_id','image_name','image_path','image_scramble_name','image_scramble_path','image_type_food_object','image_valence_positive_neutral_negative','position_right_left','condition'};
for j=1:numel(f)
    assert(isfield(s,f{j}) && numel(s.(f{j}))==n,'Invalid order field: %s',f{j});
    p.(f{j})=reshape(s.(f{j}),1,[]);
end
t=p.image_type_food_object; v=p.image_valence_positive_neutral_negative; r=p.position_right_left; c=p.condition;
assert(all(ismember(t,1:2)) && all(ismember(v,1:3)) && all(ismember(r,1:2)),'Invalid condition codes');
assert(all(c==(t-1)*6+(v-1)*2+r) && all(accumarray(c(:),1,[12 1])==count),'Unbalanced block');
assert(numel(unique(p.image_global_id))==n,'Duplicate image IDs');
for j=1:n
    assert(isfile(fullfile(root,char(string(p.image_path(j))))),'Missing original: %s',char(string(p.image_path(j))));
    assert(isfile(fullfile(root,char(string(p.image_scramble_path(j))))),'Missing scramble: %s',char(string(p.image_scramble_path(j))));
end
p=resetResponses(p);
p.rate1=nan(1,4); p.rate2=nan(1,4);
end
function p=resetResponses(p)
f={'response_food_object_unsure','response_correct_incorrect_unsure','rt_categorization','rate_appealing','rt_appealing','actual_stim_duration','missed_flip'};
for j=1:numel(f), p.(f{j})=nan(1,p.n_trial); end
p.completed_trial=false(1,p.n_trial); p.completed_block=false;
end
function p=task(p,w,cx,cy,root,keys)
p=resetResponses(p);
L=CenterRectOnPointd([0 0 p.image_size_px p.image_size_px],cx-p.eccentricity_px,cy);
R=CenterRectOnPointd([0 0 p.image_size_px p.image_size_px],cx+p.eccentricity_px,cy);
% One image pair at a time: avoid keeping 192 full-size textures in GPU memory.
for j=1:p.n_trial
    fprintf('Trial %d / %d\n',j,p.n_trial);
    tex1=Screen('MakeTexture',w,imread(fullfile(root,char(string(p.image_path(j))))));
    tex2=Screen('MakeTexture',w,imread(fullfile(root,char(string(p.image_scramble_path(j))))));
    fixdraw(w,cx,cy,p); Screen('Flip',w); WaitSecs(p.fix_duration);
    release(keys);
    fixdraw(w,cx,cy,p);
    if p.position_right_left(j)==1, a=R; b=L; else, a=L; b=R; end
    Screen('DrawTexture',w,tex1,[],a); Screen('DrawTexture',w,tex2,[],b);
    [on,~,~,m1]=Screen('Flip',w);
    fixdraw(w,cx,cy,p);
    % Schedule only the stimulus offset; no long chain of scheduled flips.
    [off,~,~,m2]=Screen('Flip',w,on+(round(p.stim_duration/p.ifi)-.5)*p.ifi);
    p.actual_stim_duration(j)=off-on; p.missed_flip(j)=max(m1,m2);
    Screen('Close',[tex1 tex2]);
    WaitSecs('UntilTime',off+p.fix_duration);
    release(keys);
    q=msg(w,'What did you see?\n\nT: Object     Space: Unsure     U: Food');
    [k,rt]=answer(keys.cat,q,keys);
    p.response_food_object_unsure(j)=k; p.rt_categorization(j)=rt;
    if k==3, result=3; elseif k==p.image_type_food_object(j), result=1; else, result=2; end
    p.response_correct_incorrect_unsure(j)=result;
    if result==1
        fixdraw(w,cx,cy,p); Screen('Flip',w); WaitSecs(p.fix_duration);
        release(keys);
        q=msg(w,['Appeal Rating\n\n' scaleText() '\nExtremely unappealing     Neutral     Extremely appealing']);
        [k,rt]=answer(keys.rate,q,keys); p.rate_appealing(j)=k-5; p.rt_appealing(j)=rt;
    end
    fixdraw(w,cx,cy,p); Screen('Flip',w);
    p.completed_trial(j)=true;
    % Next iteration loads images during fixation, then shows 1 s fixation.
end
WaitSecs(p.fix_duration);
end
function r=state(w,keys,labels)
r=nan(1,4);
a={'Extremely full     Neutral     Extremely hungry','Extremely relaxed     Neutral     Extremely stressed','Extremely sleepy     Neutral     Extremely alert','Extremely negative     Neutral     Extremely positive'};
for j=1:4
    release(keys);
    q=msg(w,[labels{j} ' Rating\n\n' scaleText() '\n' a{j}]);
    [k,~]=answer(keys.rate,q,keys); r(j)=k-5;
end
end
function s=scaleText
s='W   E   R   T   Space   U   I   O   P\n-4  -3  -2  -1    0    1   2   3   4\n';
end
function fixdraw(w,cx,cy,p)
Screen('FillRect',w,p.background); a=p.fixation_size_px/2;
Screen('DrawLines',w,[-a a 0 0;0 0 -a a],2,0,[cx cy]);
end
function q=msg(w,s)
DrawFormattedText(w,strrep(s,'\n',newline),'center','center',0); q=Screen('Flip',w);
end
function instruction(w,s,keys)
release(keys); q=msg(w,s); answer(keys.space,q,keys);
end
function release(keys)
while true
    [~,~,c]=KbCheck;
    if c(keys.esc), error('Run1:Abort','Experiment aborted; unfinished block not saved.'); end
    if ~any(c(unique([keys.cat keys.rate keys.space]))), return; end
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
