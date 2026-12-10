function run1_rating
% Day 1 screening and rating. MATLAB R2020b + Psychtoolbox.
% Order contract: rating_order.mat contains blocks (1x16 struct array)
% and practice (scalar struct), with stimulus fields listed in validateOrder.
root = fileparts(mfilename('fullpath'));
sub = input('Participant ID (numeric): ');
validateattributes(sub,{'numeric'},{'scalar','integer','positive','finite'});
out = fullfile(root,'data',sprintf('sub%d',sub),'day1');
D = load(fullfile(out,'rating_order.mat'));
assert(isfield(D,'blocks') && isfield(D,'practice'),'Order requires blocks and practice structures.');
assert(numel(D.blocks)==16,'Expected 16 blocks');
ids=[]; paths={};
for b=1:16
    validateOrder(D.blocks(b),96,8);
    ids=[ids D.blocks(b).order(:)']; %#ok<AGROW>
    paths=[paths cellstr(string(D.blocks(b).image_path(:)))']; %#ok<AGROW>
end
assert(isequal(sort(ids),1:1536) && numel(unique(paths))==1536,'Main images must be unique.');
validateOrder(D.practice,24,2);
assert(isempty(intersect(paths,cellstr(string(D.practice.image_path(:))))),'Practice overlaps main images.');
assert(isempty(dir(fullfile(out,'block*.mat'))) && ~isfile(fullfile(out,'practice.mat')),'Existing data found. Inspect manually; no automatic resume.');
base.subNum=sub; base.day=1;
base.age=input('Age: '); base.sex=input('Sex (text): ','s');
base.hand=lower(input('Hand (r/l): ','s'));
assert(ismember(base.hand,{'r','l'}),'Hand must be r or l');
base.tall=input('Height (cm): '); base.weight=input('Weight (kg): ');
validateattributes(base.age,{'numeric'},{'scalar','positive','finite'});
validateattributes(base.tall,{'numeric'},{'scalar','positive','finite'});
validateattributes(base.weight,{'numeric'},{'scalar','positive','finite'});
base.bmi=base.weight/(base.tall/100)^2;
base.n_block=16; base.stim_duration=.3; base.fix_duration=1;
base.scramble_grid=10; base.break_duration=60; base.long_break_duration=300;
base.autosave_interval=24; base.rate_label={'Hunger','Stress','Arousal','Mood'};
base.state_scale=0:9; % provisional
base.image_size_px=300; base.eccentricity_px=220; % provisional center offset
base.background=128; base.fixation_size_px=12;
% Precompute scrambled files and mappings before opening PTB.
for b=1:16, D.blocks(b)=prepareImages(D.blocks(b),root,base.scramble_grid); end
D.practice=prepareImages(D.practice,root,base.scramble_grid);
KbName('UnifyKeyNames'); AssertOpenGL;
cleanup=onCleanup(@() closePTB());
Screen('Preference','SkipSyncTests',0);
[w,rect]=Screen('OpenWindow',max(Screen('Screens')),base.background);
ifi=Screen('GetFlipInterval',w); [cx,cy]=RectCenter(rect);
assert(cx-base.eccentricity_px-base.image_size_px/2>=0 && cy>=base.image_size_px/2,'Display too small');
base.ifi=ifi; base.screen_rect=rect;
Screen('TextSize',w,26); HideCursor; Priority(MaxPriority(w));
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
for b=1:16
    p=initBlock(base,D.blocks(b),b,96);
    file=fullfile(out,sprintf('block%02d.mat',b));
    p=runBlock(p,w,cx,cy,ifi,root,file,true);
    if b<16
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
fields={'order','image_id','image_name','image_path','scramble_path','type_food_object','valence_positive_neutral_negative','position_right_left','condition'};
for i=1:numel(fields), assert(isfield(s,fields{i}) && numel(s.(fields{i}))==n,['Invalid field: ' fields{i}]); end
t=s.type_food_object(:); v=s.valence_positive_neutral_negative(:); r=s.position_right_left(:); c=s.condition(:);
assert(all(ismember(t,1:2)) && all(ismember(v,1:3)) && all(ismember(r,1:2)),'Invalid condition codes');
assert(all(c==(t-1)*6+(v-1)*2+r) && all(accumarray(c,1,[12 1])==count),'Unbalanced conditions');
end

function s=prepareImages(s,root,g)
s.scramble_path=cellstr(string(s.scramble_path));
for i=1:numel(s.order)
    src=fullfile(root,char(string(s.image_path(i))));
    dst=fullfile(root,s.scramble_path{i});
    assert(isfile(src),['Missing image: ' src]);
    assert(~strcmpi(src,dst),'Scramble path equals original');
    mapfile=[dst '.mat'];
    if isfile(dst) && isfile(mapfile), continue; end
    A=imread(src); [h,w,~]=size(A);
    assert(mod(h,g)==0 && mod(w,g)==0,'Image dimensions must be divisible by grid');
    B=A; mapping=randperm(g*g); th=h/g; tw=w/g;
    for j=1:g*g
        [r,c]=ind2sub([g g],j); [rr,cc]=ind2sub([g g],mapping(j));
        B((r-1)*th+1:r*th,(c-1)*tw+1:c*tw,:)=A((rr-1)*th+1:rr*th,(cc-1)*tw+1:cc*tw,:);
    end
    folder=fileparts(dst); if ~isfolder(folder), mkdir(folder); end
    imwrite(B,dst); save(mapfile,'mapping');
end
end

function p=initBlock(base,s,b,n)
p=base; p.block=b; p.n_trial=n; p.trial=1:n;
f={'order','image_id','image_name','image_path','scramble_path','type_food_object','valence_positive_neutral_negative','position_right_left','condition'};
for i=1:numel(f), p.(f{i})=reshape(s.(f{i}),1,[]); end
f={'response_food_object_unsure','response_correct_incorrect_unsure','rt_categorization','rate_appealing','rt_appealing','actual_stim_duration','missed_flip'};
for i=1:numel(f), p.(f{i})=nan(1,n); end
p.completed_trial=false(1,n); p.completed_block=false; p.rate1=nan(1,4); p.rate2=nan(1,4);
end

function p=runBlock(p,w,cx,cy,ifi,root,file,main)
tex=zeros(p.n_trial,2);
for i=1:p.n_trial
    tex(i,1)=Screen('MakeTexture',w,imread(fullfile(root,char(string(p.image_path(i))))));
    tex(i,2)=Screen('MakeTexture',w,imread(fullfile(root,char(string(p.scramble_path(i))))));
end
if main, p.rate1=stateRating(w,p.rate_label); saveBlock(file,p); end
catKeys=[KbName('u') KbName('t') KbName('space')];
rateKeys=cellfun(@KbName,{'w','e','r','t','space','u','i','o','p'});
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
        DrawFormattedText(w,sprintf('What did you see?\n\nT: Object     U: Food     Space: Unsure'),'center','center',255);
        q=Screen('Flip',w,off+(round(p.fix_duration/ifi)-.5)*ifi);
        [k,rt]=response(catKeys,q); p.response_food_object_unsure(i)=k; p.rt_categorization(i)=rt;
        if k==3, result=3; elseif k==p.type_food_object(i), result=1; else, result=2; end
        p.response_correct_incorrect_unsure(i)=result;
        if result==1
            fixation(w,cx,cy,p); f=Screen('Flip',w); releaseKeys;
            DrawFormattedText(w,sprintf('How appealing was the image?\n\nW   E   R   T   Space   U   I   O   P\n-4  -3  -2  -1     0     1   2   3   4\n\nExtremely unappealing     Neutral     Extremely appealing'),'center','center',255);
            q=Screen('Flip',w,f+(round(p.fix_duration/ifi)-.5)*ifi);
            [k,rt]=response(rateKeys,q); p.rate_appealing(i)=k-5; p.rt_appealing(i)=rt;
        end
        fixation(w,cx,cy,p); vbl=Screen('Flip',w); p.completed_trial(i)=true;
        if main && mod(i,p.autosave_interval)==0
            WaitSecs('UntilTime',vbl+p.fix_duration); saveBlock(file,p);
            % Save outside timed trial; next onset follows completed save.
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
Screen('DrawLines',w,[-a a 0 0;0 0 -a a],2,255,[cx cy]);
end
function r=stateRating(w,labels)
r=nan(1,4); keys=cellfun(@(x) KbName(x),{'0)','1!','2@','3#','4$','5%','6^','7&','8*','9('});
for i=1:4
    releaseKeys;
    if i==4, anchor='0 = Very negative, 9 = Very positive'; else, anchor='0 = Not at all, 9 = Extremely'; end
    message(w,sprintf('%s\n\n%s\nPress a number 0-9',labels{i},anchor));
    [k,~]=response(keys,GetSecs); r(i)=k-1;
end
end
function message(w,s)
DrawFormattedText(w,strrep(s,'\n',newline),'center','center',255); Screen('Flip',w);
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
