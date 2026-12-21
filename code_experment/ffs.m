% FoodFaceStim V11.7 | HELPER | ffs.m | Do not run directly
function varargout = ffs(action,varargin)
% Usage: ffs('confirm',...), p=ffs('attach_day1',p,...), etc.
% Edit DISPLAY SETTINGS below to change both Run 1 and Run 4 together.
switch char(action)
    case 'attach_day1', fn=@ffs_attach_day1;
    case 'draw_fixation', fn=@ffs_draw_fixation;
    case 'get_practice', fn=@ffs_get_practice;
    case 'label_day', fn=@ffs_label_day;
    case 'load_day1', fn=@ffs_load_day1;
    case 'picture_set', fn=@ffs_picture_set;
    case 'prepare_practice', fn=@ffs_prepare_practice;
    case 'save_practice', fn=@ffs_save_practice;
    case 'confirm', fn=@ffs_confirm;
    case 'display_preflight', fn=@ffs_display_preflight;
    case 'open_checked_display', fn=@ffs_open_checked_display;
    case 'flip_deadline', fn=@ffs_flip_deadline;
    case 'timing_report', fn=@ffs_timing_report;
    case 'display_settings', fn=@ffs_display_settings;
    case 'apply_display', fn=@ffs_apply_display;
    case 'draw_lines', fn=@ffs_draw_lines;
    case 'draw_rating', fn=@ffs_draw_rating;
    case 'draw_instruction', fn=@ffs_draw_instruction;
    case 'progress', fn=@ffs_progress;
    case 'preload_images', fn=@ffs_preload_images;
    case 'check_geometry', fn=@ffs_check_geometry;
    case 'sequence_trigger', fn=@ffs_sequence_trigger;
    case 'validate_stimulus_trigger', fn=@ffs_validate_stimulus_trigger;
    case 'face_set', fn=@face_set;
    case 'uses_demo', fn=@uses_demo;
    case 'is_test', fn=@is_test_subject;
    case 'root', fn=@project_root;
    case 'error_popup', fn=@ffs_error_popup;
    case 'tiles', fn=@ffs_tiles;
    case 'food_paths', fn=@food_paths;
    case 'migrate', fn=@migrate_picture_folder;
    case 'run4_helpers', fn=@run4_helpers;
    otherwise, error('Unknown FFS action: %s',char(action));
end
if nargout==0
    fn(varargin{:});
else
    [varargout{1:nargout}]=fn(varargin{:});
end
end

%% ========================================================================
%  EDIT PARAMETER SETTING PROGRAM | SHARED DISPLAY SETTINGS (RUN 1 / RUN 4)
%  Coordinates are [x y] fractions of the window. y = top of each line.
%  0.5 means center horizontally. Font sizes are pixels at full screen.
%  Set style=0 for normal, 1 for bold, 2 for italic (PTB text style flags).
% ========================================================================
function ui=ffs_display_settings()
ui.fixation_shape='dot';  % 'cross' or 'dot'
ui.fixation_size_px=10;     % cross total span OR dot diameter
ui.fixation_line_px=3;      % cross thickness (ignored for dot)
ui.fixation_color=0;        % black (0..255), or RGB [r g b]
ui.font_name='Arial';
ui.font_size_px=30;
ui.font_style=1;            % 0=normal, 1=bold
ui.text_color=0;
ui.rating_title_size_px=30;
ui.rating_score_size_px=30;
ui.rating_label_size_px=24;
% Day 1 appeal and state screens; edit Y positions (X fixed at fixation center).
ui.rating_xy=[.50 .30; .50 .39; .50 .60]; % title / scores / endpoints
% Day 2/3 scale below image pair; X fixed, Y automatic or manual.
ui.trial_rating_xy=[.50 .88; .50 .925; .50 .965];
ui.trial_rating_auto_fit=true; % fit all 3 lines below image; false = manual positions above
ui.trial_rating_gap_px=6;
% Instruction/category text: each line's horizontal center and vertical top.
ui.instruction_xy=[.50 .15; .50 .25; .50 .35; .50 .64; .50 .74];
ui.category_xy=[.50 .34; .50 .60];
% Fixed score anchors: x = fixation center + score * step * window width.
% End labels are centered exactly under -4 / 0 / +4.
ui.rating_score_step_fraction=.075; % 144 px at 1920; adjust for label width
ui.score_values=-4:4;
ui.score_text='-4      -3      -2      -1      0      1      2      3      4'; % reference only; never drawn as a single string
ui.appeal_labels={'Extremely unappealing','Neutral','Extremely appealing'};
ui.state_labels={{'Extremely full','Neutral','Extremely hungry'}, ...
    {'Extremely relaxed','Neutral','Extremely stressed'}, ...
    {'Extremely sleepy','Neutral','Extremely alert'}, ...
    {'Extremely negative','Neutral','Extremely positive'}};
end

%% SHARED | Operator confirmation (popup, default Cancel)
function yes=ffs_confirm(enabled,summary)
yes=true;
if ~enabled, return; end
fprintf('\n---------- CONFIRM SETTINGS ----------\n%s\n',summary);
reply=questdlg(regexp(summary,'\n','split'),'FoodFaceStim | Confirm settings','Start','Cancel','Cancel');
yes=strcmp(reply,'Start');
if ~yes, fprintf('Cancelled. No new data saved.\n'); end
end

%% SHARED | Display setup and line-by-line text layout
function p=ffs_apply_display(w,p,mini_screen)
ui=p.display;
assert(ismember(ui.fixation_shape,{'cross','dot'}),'Fixation shape must be cross or dot');
validateattributes(ui.fixation_size_px,{'numeric'},{'scalar','positive','finite'});
validateattributes(ui.fixation_line_px,{'numeric'},{'scalar','positive','finite','<=',ui.fixation_size_px});
ui.scale=1-.5*logical(mini_screen);
p.fixation_size_px=max(1,round(ui.fixation_size_px*ui.scale));
p.fixation_line_px=max(1,round(ui.fixation_line_px*ui.scale));
p.fixation_shape=ui.fixation_shape;
p.display=ui;
Screen('TextFont',w,ui.font_name);
Screen('TextSize',w,max(1,round(ui.font_size_px*ui.scale)));
Screen('TextStyle',w,ui.font_style);
Screen('TextColor',w,ui.text_color);
end

function ffs_draw_lines(w,p,lines,xy,sizes)
% Draw each line independently at its configured window-relative position.
ui=p.display; rect=Screen('Rect',w); width=RectWidth(rect); height=RectHeight(rect);
assert(size(xy,2)==2 && size(xy,1)>=numel(lines),'Not enough text layout rows');
assert(all(isfinite(xy(:))) && all(xy(:)>=0 & xy(:)<=1),'Text layout coordinates must be in [0,1]');
if isscalar(sizes), sizes=repmat(sizes,1,numel(lines)); end
for k=1:numel(lines)
    line=char(lines{k}); if isempty(line), continue; end
    Screen('TextFont',w,ui.font_name);
    Screen('TextStyle',w,ui.font_style);
    Screen('TextSize',w,max(1,round(sizes(k)*ui.scale)));
    [bounds,offset]=Screen('TextBounds',w,line,0,0,0);
    x=rect(1)+xy(k,1)*width-RectWidth(bounds)/2-offset(1);
    y=rect(2)+xy(k,2)*height-offset(2);
    % Explicit top-of-text coordinates (not baseline); preserve literal spaces.
    Screen('DrawText',w,line,x,y,ui.text_color,[],0);
end
end

function ffs_draw_rating(w,p,title,labels,trial_phase)
ui=p.display;
if trial_phase, xy=ui.trial_rating_xy; else, xy=ui.rating_xy; end
Screen('FillRect',w,p.background);
ffs_rating_row(w,p,{title},0,xy(1,2),ui.rating_title_size_px,true);
scores=arrayfun(@num2str,ui.score_values,'UniformOutput',false);
ffs_rating_row(w,p,scores,ui.score_values,xy(2,2),ui.rating_score_size_px,true);
ffs_rating_row(w,p,labels,[-4 0 4],xy(3,2),ui.rating_label_size_px,true);
[cx,cy]=RectCenter(Screen('Rect',w)); ffs_draw_fixation(w,cx,cy,p,false);
end

function h=ffs_rating_row(w,p,labels,anchors,y_frac,font_size,draw)
% Center each visible glyph/word on a fixed x anchor. All share one baseline.
% Use actual offset bounds from PTB, not the width of space-padded strings.
ui=p.display; rect=Screen('Rect',w); [cx,~]=RectCenter(rect);
width=RectWidth(rect); height=RectHeight(rect);
assert(iscell(labels) && numel(labels)==numel(anchors),'Invalid rating labels');
assert(isscalar(ui.rating_score_step_fraction) && isfinite(ui.rating_score_step_fraction) && ui.rating_score_step_fraction>0,'Invalid rating spacing');
Screen('TextFont',w,ui.font_name); Screen('TextStyle',w,ui.font_style);
font_size=max(1,round(font_size*ui.scale)); Screen('TextSize',w,font_size);
B=zeros(numel(labels),4);
for j=1:numel(labels)
    [~,bounds]=Screen('TextBounds',w,char(labels{j}),0,0,1);
    B(j,:)=bounds;
end
x=cx+anchors(:)*ui.rating_score_step_fraction*width;
origin_x=x-(B(:,1)+B(:,3))/2;
left=origin_x+B(:,1); right=origin_x+B(:,3);
assert(all(left>=rect(1) & right<=rect(3)),'Rating text outside screen: adjust rating_score_step_fraction or font size');
assert(all(right(1:end-1)<=left(2:end)),'Rating labels overlap: adjust rating_score_step_fraction or font size');
% Use font-wide reference bounds so different words share the SAME baseline
% across Hunger/Stress/Arousal/Mood/Appeal, not just within one page.
[~,ref]=Screen('TextBounds',w,'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-+',0,0,1);
top=ref(2); bottom=max([ref(4); B(:,4)]);
assert(all(B(:,2)>=top-.5),'Rating text exceeds reference font ascent; update the reference glyphs.');
h=max(font_size,ceil(bottom-top));
if draw
    y=rect(2)+y_frac*height-top;
    assert(y_frac>=0 && y_frac*height+h<=height,'Rating row outside screen');
    for j=1:numel(labels)
        Screen('DrawText',w,char(labels{j}),origin_x(j),y,ui.text_color,[],1);
    end
end
end

function q=ffs_draw_instruction(w,p,lines,category)
if category, xy=p.display.category_xy; else, xy=p.display.instruction_xy; end
Screen('FillRect',w,p.background);
ffs_draw_lines(w,p,lines,xy,p.display.font_size_px);
[cx,cy]=RectCenter(Screen('Rect',w)); ffs_draw_fixation(w,cx,cy,p,false);
q=Screen('Flip',w);
end

%% SHARED | ATTACH_DAY1
function p=ffs_attach_day1(p,source)
% Align Day 1 trial data to current images by ID, not trial order.
if ~isstruct(source), source=ffs_load_day1(source,p.subNum); end
assert(source.subNum==p.subNum,'Day 1 subject mismatch');
assert(strcmp(ffs_picture_set(p),source.picture_set),'Day 1 picture set mismatch');
p.picture_set=source.picture_set;
[found,idx]=ismember(double(p.image_global_id),source.image_global_id);
assert(all(found),'Cannot link images to Day 1');
for name={'sex','hand','age','tall','weight','bmi','fasting_yes_no','fasting_duration_hr'}
    f=name{1}; p.(['day1_' f])=source.(f);
end
for name={'image_global_id','trial','block','position_right_left','condition','rate_appealing','rt_appealing','response_food_object_unsure','response_correct_incorrect_unsure','rt_categorization','actual_stim_duration','missed_flip','completed_trial'}
    f=name{1}; x=source.(f); p.(['day1_' f])=x(idx);
end
p.day1_state_pre=source.rate1; p.day1_state_post=source.rate2;
p.day1_rate_label={'Hunger','Stress','Arousal','Mood'};
end


%% SHARED | DRAW_FIXATION
function ffs_draw_fixation(w,cx,cy,p,clear_background)
% Optional overlay mode keeps text and image textures in the back buffer.
if nargin<5, clear_background=true; end
if clear_background, Screen('FillRect',w,p.background); end
a=p.fixation_size_px/2; color=p.display.fixation_color;
if strcmp(p.fixation_shape,'dot')
    Screen('FillOval',w,color,[cx-a cy-a cx+a cy+a]);
else
    % Filled rectangles allow explicit cross thickness on all PTB drivers.
    t=p.fixation_line_px/2;
    Screen('FillRect',w,color,[cx-a cy-t cx+a cy+t]);
    Screen('FillRect',w,color,[cx-t cy-a cx+t cy+a]);
end
end


%% SHARED | GET_PRACTICE
function p=ffs_get_practice(root,day,n)
% Load only the shared practice order. Never load a participant's main order.
assert(isscalar(day) && ismember(day,1:3),'Invalid practice day');
assert(isscalar(n) && ismember(n,12:12:60),'Practice trials must be 12,24,36,48 or 60');
file=fullfile(root,'data','food_practice_noise.mat');
assert(isfile(file),'Missing practice order: run run_setting_06_food_noise for practice');
A=load(file,'orders'); p=A.orders(day);
assert(p.day==day && strcmp(p.picture_set,'practice') && p.n_trial==60,'Invalid practice order');
fields={'trial','noise_source_id','image_global_id','image_local_id','image_type_food_object','image_valence_positive_neutral_negative','selected_valence_positive_neutral_negative','position_right_left','condition','trigger','image_name','image_path','image_scramble_name','image_scramble_path'};
for k=1:numel(fields), f=fields{k}; assert(numel(p.(f))==60,'Invalid practice field: %s',f); x=p.(f); p.(f)=reshape(x(1:n),1,[]); end
p.n_trial=n;
assert(numel(unique(p.image_global_id))==n && all(accumarray(double(p.condition(:)),1,[12 1])==n/12),'Practice order not balanced');
assert(all(p.condition==(double(p.image_type_food_object)-1)*6+(double(p.image_valence_positive_neutral_negative)-1)*2+double(p.position_right_left)),'Practice condition mismatch');
assert(all(p.trigger==100+p.condition),'Practice trigger mismatch');
% The database must describe the actual generated noise pairs.
D=load(fullfile(root,'picture','food_practice','image_database_noise.mat'),'db'); db=D.db;
assert(strcmp(db.picture_set,'practice') && numel(db.image_global_id)==60,'Invalid practice database');
[ok,ix]=ismember(p.image_global_id,db.image_global_id); assert(all(ok),'Practice IDs not in database');
[ok,ni]=ismember(p.noise_source_id,db.image_global_id);
assert(all(ok) && all(ni~=ix) && all(ceil(ni/10)==ceil(ix/10)));
for k=1:n
    assert(strcmp(p.image_name{k},db.image_name{ix(k)}) && strcmp(p.image_scramble_name{k},db.image_scramble_name{ni(k)}),'Practice database name mismatch');
    for f={'image_path','image_scramble_path'}
        key=f{1}; paths=db.(key); planned=p.(key); src=ix(k); if strcmp(key,'image_scramble_path'), src=ni(k); end
        assert(strcmp(strrep(planned{k},'\','/'),strrep(paths{src},'\','/')),'Practice database path mismatch');
    end
end
fprintf('Practice order | Day %d | %d trials | %d per condition\n',day,n,n/12);
end


%% SHARED | LABEL_DAY
function p=ffs_label_day(p,day)
% Keep legacy fields and add day-specific aliases, never prefix other days.
prefix=sprintf('day%d_',day); names=fieldnames(p);
for j=1:numel(names)
    f=names{j};
    if ~isempty(regexp(f,'^day[123]_','once')), continue; end
    p.([prefix f])=p.(f);
end
p.schema_version=1;
end


%% SHARED | LOAD_DAY1
function source=ffs_load_day1(folder,subNum)
% Load actual Day 1 data, not defaults in Run 4. Require complete Day 1.
source=struct(); source.subNum=subNum; source.blocks=cell(1,16);
fields={'sex','hand','age','tall','weight','bmi','fasting_yes_no','fasting_duration_hr'};
trialFields={'image_global_id','trial','position_right_left','condition','rate_appealing','rt_appealing','response_food_object_unsure','response_correct_incorrect_unsure','rt_categorization','actual_stim_duration','missed_flip','completed_trial'};
for k=1:numel(trialFields), source.(trialFields{k})=[]; end
source.block=[]; source.rate1=nan(16,4); source.rate2=nan(16,4);
for b=1:16
    f=fullfile(folder,sprintf('day1_block%02d.mat',b)); assert(isfile(f),'Missing Day 1 block: %s',f);
    fprintf('  Day 1 source block %02d/16\n',b);
    A=load(f,'p'); q=A.p;
    assert(q.subNum==subNum && q.day==1 && q.block==b && q.n_trial==96 && q.completed_block && all(q.completed_trial),'Invalid Day 1 block %d',b);
    assert(~isfield(q,'pilot_mode') || ~q.pilot_mode,'Day 1 pilot data not accepted for selection');
    assert(~isfield(q,'practice_mode') || ~q.practice_mode,'Practice data not allowed');
    if b==1, source.picture_set=ffs_picture_set(q); else, assert(strcmp(source.picture_set,ffs_picture_set(q)),'Picture set mismatch'); end
    assert(~strcmp(source.picture_set,'practice'),'Practice cannot enter main data');
    if ~strcmp(source.picture_set,'legacy'), assert(strcmp(source.picture_set,'demo')==uses_demo(subNum),'Picture set/subject mismatch'); end
    assert((isfield(q,'simulated') && logical(q.simulated))==ffs('is_test',subNum),'Day 1 simulation flag mismatch');
    for k=1:numel(fields)
        n=fields{k};
        if isfield(q,n), x=q.(n); elseif startsWith(n,'fasting_'), x=NaN; else, error('Missing Day 1 field: %s',n); end
        if b==1, source.(n)=x; else, assert(isequaln(source.(n),x),'Inconsistent Day 1 metadata: %s',n); end
    end
    for k=1:numel(trialFields)
        n=trialFields{k}; x=reshape(q.(n),1,[]); assert(numel(x)==96,'Invalid Day 1 field: %s',n);
        source.(n)=[source.(n) double(x)];
    end
    source.block=[source.block repmat(b,1,96)]; source.rate1(b,:)=q.rate1; source.rate2(b,:)=q.rate2;
    source.blocks{b}=q;
end
assert(isequal(sort(source.image_global_id),1:1536),'Day 1 global ID mismatch');
end


%% SHARED | PICTURE_SET
function name=ffs_picture_set(p)
% Read explicit dataset provenance. Older MAT files have no set identifier.
if isfield(p,'picture_set')
    name=char(string(p.picture_set));
else
    name='legacy';
end
assert(ismember(name,{'demo','use','practice','legacy'}),'Unknown picture_set');
end


%% SHARED | PREPARE_PRACTICE
function ffs_prepare_practice(root)
% Prepare one shared, reproducible order for each of the three days.
% The planned filenames are fixed; no image files are required to make the order.
% Every consecutive 12 trials has all 12 Type x Valence x Side conditions.
folder=fullfile(root,'data'); if ~isfolder(folder), mkdir(folder); end
file=fullfile(folder,'food_practice_noise.mat');
if isfile(file)
    A=load(file,'orders'); assert(numel(A.orders)==3,'Invalid practice order');
    fprintf('Existing practice order retained: %s\n',file); return;
end
old=rng; clean=onCleanup(@()rng(old)); %#ok<NASGU>
groups={'food_positive','food_neutral','food_negative','object_positive','object_neutral','object_negative'};
for day=1:3
    rng(31000+day,'twister');
    id=zeros(1,60); condition=id; pos=id;
    groupPerm=zeros(6,10);
    for g=1:6, groupPerm(g,:)=randperm(10); end
    for b=1:5
        base=(b-1)*12; cc=randperm(12);
        for j=1:12
            c=cc(j); g=ceil(c/2); side=2-mod(c,2);
            id(base+j)=(g-1)*10+groupPerm(g,(b-1)*2+side);
            condition(base+j)=c; pos(base+j)=side;
        end
    end
    q=struct(); q.picture_set='practice'; q.day=day; q.n_trial=60; q.trial=1:60;
    q.image_global_id=id; q.image_local_id=mod(id-1,10)+1;
    gg=ceil(id/10); q.image_type_food_object=ceil(gg/3);
    q.image_valence_positive_neutral_negative=mod(gg-1,3)+1;
    q.selected_valence_positive_neutral_negative=q.image_valence_positive_neutral_negative;
    q.position_right_left=pos; q.condition=condition; q.trigger=100+condition;
    q.image_name=cell(1,60); q.image_path=cell(1,60);
    q.image_scramble_name=cell(1,60); q.image_scramble_path=cell(1,60);
    for j=1:60
        group=groups{gg(j)}; stem=sprintf('practice_%s_%03d',group,q.image_local_id(j));
        q.image_name{j}=[stem '.png']; q.image_scramble_name{j}=[stem '_noise.png'];
        q.image_path{j}=fullfile('picture','food_practice','main',group,q.image_name{j});
        q.image_scramble_path{j}=fullfile('picture','food_practice','noise',group,q.image_scramble_name{j});
    end
    donor=ffs_pair(gg,41000+day);
    q.noise_source_id=id(donor);
    q.image_scramble_path=q.image_scramble_path(donor);
    q.image_scramble_name=q.image_scramble_name(donor);
    assert(numel(unique(id))==60,'Duplicate practice image');
    if day==1, orders=repmat(q,1,3); end
    orders(day)=q;
end
save(file,'orders'); fprintf('Saved shared practice order: %s\n',file);
end


%% SHARED | SAVE_PRACTICE
function ffs_save_practice(file,p)
% Replace only a fully completed practice file. Keep recovery MAT on failure.
[folder,name,ext]=fileparts(file);
assert(strcmp(ext,'.mat') && ~isempty(regexp(name,'^day[123]_practice$','once')),'Refusing to overwrite non-practice file');
assert(p.practice_mode && strcmp(p.picture_set,'practice') && p.completed_block && all(p.completed_trial),'Practice not complete');
assert(strcmp(name,sprintf('day%d_practice',p.day)),'Practice day mismatch');
% First save locally, then copy to destination; useful with a network drive.
tmp=[tempname '.mat'];
fprintf('[SAVE 1/3] Writing recovery MAT: %s\n',tmp); drawnow;
save(tmp,'p');
fprintf('[SAVE 2/3] Copying to destination: %s\n',folder); drawnow;
stage=[tempname(folder) '.mat'];
[ok,msg]=copyfile(tmp,stage); assert(ok,'Copy failed: %s. Recovery MAT: %s',msg,tmp);
a=dir(tmp); b=dir(stage);
assert(~isempty(b) && a.bytes==b.bytes,'Staged file size mismatch. Recovery MAT: %s',tmp);
assert(~isempty(whos('-file',stage,'p')),'Staged MAT missing p. Recovery MAT: %s',tmp);
fprintf('[SAVE 3/3] Replacing practice file: %s\n',file); drawnow;
[ok,msg]=movefile(stage,file,'f'); assert(ok,'Replace failed: %s. Recovery MAT: %s',msg,tmp);
delete(tmp);
fprintf('Practice result saved (main files untouched).\n');
end


%% SHARED | CHECK GEOMETRY / FIT RATING BELOW IMAGE
function p=ffs_check_geometry(w,p,show_trial_rating)
rect=Screen('Rect',w); width=RectWidth(rect); height=RectHeight(rect);
half=p.image_size_px/2; ecc=p.eccentricity_px; radius=p.fixation_size_px/2;
assert(ecc+half<=width/2 && half<=height/2 && ecc-half>=radius, ...
    'Screen %dx%d cannot fit images %d px, eccentricity %d px, fixation %d px. Use a larger display or change the settings (do not silently shrink main stimuli).', ...
    width,height,p.image_size_px,ecc,p.fixation_size_px);
ui=p.display;
% Validate the standalone appeal and all four state-rating pages before trials.
scores=arrayfun(@num2str,ui.score_values,'UniformOutput',false);
sets=[{ui.appeal_labels} ui.state_labels];
titles={'Appeal Rating','Hunger Rating','Stress Rating','Arousal Rating','Mood Rating'};
for j=1:numel(sets)
    hh=[ffs_rating_row(w,p,titles(j),0,0,ui.rating_title_size_px,false), ...
        ffs_rating_row(w,p,scores,ui.score_values,0,ui.rating_score_size_px,false), ...
        ffs_rating_row(w,p,sets{j},[-4 0 4],0,ui.rating_label_size_px,false)];
    y=ui.rating_xy(:,2)'*height;
    assert(all(y>=0 & y+hh<=height) && all(y(2:3)>=y(1:2)+hh(1:2)), 'Standalone rating rows overlap or exceed screen');
    assert(all(y+hh<=height/2-radius | y>=height/2+radius), 'Standalone rating row overlaps fixation: adjust rating_xy');
end
if ~show_trial_rating, return; end
% Measure the same anchored rows used by the renderer.
heights=[ffs_rating_row(w,p,{'Appeal rating'},0,0,ui.rating_title_size_px,false), ...
    ffs_rating_row(w,p,scores,ui.score_values,0,ui.rating_score_size_px,false), ...
    ffs_rating_row(w,p,ui.appeal_labels,[-4 0 4],0,ui.rating_label_size_px,false)];
bottom=height/2+half; gap=max(2,round(ui.trial_rating_gap_px*ui.scale));
if ui.trial_rating_auto_fit
    assert(height-bottom>=sum(heights)+4*gap,'Not enough space below images for the rating scale. Use a taller display or reduce font sizes/image size.');
    top=bottom+gap+(height-bottom-sum(heights)-4*gap)/2;
    ui.trial_rating_xy(:,2)=[top; top+heights(1)+gap; top+heights(1)+heights(2)+2*gap]/height;
else
    top=ui.trial_rating_xy(:,2)'*height;
    assert(all(top>=bottom) && all(top+heights<=height) && all(top(2:3)>=top(1:2)+heights(1:2)), ...
        'Manual trial_rating_xy overlaps images, another line, or the screen edge.');
end
p.display=ui;
fprintf('Display: %dx%d | images=%d | eccentricity=%d | fixation=%d | scale Y=%s\n',width,height,p.image_size_px,ecc,p.fixation_size_px,mat2str(ui.trial_rating_xy(:,2)',3));
end

%% SHARED | PROGRESS (read completed main block records only)
function [summary,records]=ffs_progress(root,sub,day,varargin)
% No main data required for practice. Missing or invalid files are never marked complete.
if day==1, ns=1; nb=16; nt=96; else, ns=2; nb=10; nt=60; end
folder=fullfile(root,'data',sprintf('sub%d',sub),sprintf('day%d',day));
if ~isempty(varargin), folder=varargin{1}; end
records=cell(ns,nb); status=zeros(ns,nb); % 0 missing, 1 complete, 2 review
clock=tic; fprintf('[PROGRESS] Checking saved main blocks for subject %d, day %d...\n',sub,day); drawnow;
listing=dir(fullfile(folder,'*.mat')); names={listing.name};
for sess=1:ns
    for b=1:nb
        if day==1, name=sprintf('day1_block%02d.mat',b); else, name=sprintf('day%d_session%02d_block%02d.mat',day,sess,b); end
        if ~any(strcmpi(names,name)), continue; end
        status(sess,b)=2;
        try
            A=load(fullfile(folder,name),'p'); q=A.p;
            assert(q.subNum==sub && q.day==day && q.block==b && q.n_trial==nt && q.completed_block && numel(q.completed_trial)==nt && all(q.completed_trial(:)));
            assert(~isfield(q,'practice_mode') || ~q.practice_mode);
            if day~=1, assert(q.session==sess); end
            status(sess,b)=1; records{sess,b}=q;
        catch ME
            fprintf(2,'[REVIEW] %s: %s\n',name,ME.message);
        end
    end
end
summary=sprintf('Day %d main progress: %d/%d completed',day,nnz(status==1),ns*nb);
for sess=1:ns
    if day==1, label='Day 1'; else, label=sprintf('Session %d',sess); end
    summary=sprintf('%s\n%s | Done: %s\nPending: %s | Review: %s',summary,label, ...
        mat2str(find(status(sess,:)==1)),mat2str(find(status(sess,:)==0)),mat2str(find(status(sess,:)==2)));
end
% First missing block (not auto-selected); invalid files require operator review.
[nextBlock,nextSession]=find(status'==0,1,'first'); % transpose: block varies first
if isempty(nextBlock), next='None'; elseif day==1, next=sprintf('Block %d',nextBlock); else, next=sprintf('Session %d / Block %d',nextSession,nextBlock); end
summary=sprintf('%s\nFirst pending: %s',summary,next);
if any(status(:)==2), summary=sprintf('%s\nReview files are not counted as completed. Do not overwrite them.',summary); end
if day==1 && any(~cellfun('isempty',regexpi(names,'^block[0-9]+\.mat$','once'))), summary=sprintf('%s\nLegacy block filenames found: not counted.',summary); end
practice='No saved file';
if any(strcmpi(names,sprintf('day%d_practice.mat',day)))
    practice='Saved file exists (not checked)';
end
summary=sprintf('%s\nPractice: %s',summary,practice);
fprintf('[PROGRESS] %.2f s\n%s\n',toc(clock),summary); drawnow;
end

%% SHARED | PRELOAD STIMULUS PAIRS (no disk IO inside trials)
function [tex,p]=ffs_preload_images(w,root,p)
clock=tic; n=p.n_trial; tex=zeros(2,n); p.image_preload_pair_seconds=nan(1,n);
assert(p.image_size_px==round(p.image_size_px),'Image size must be integral');
fprintf('[LOAD IMAGES] %d pairs | estimated RGBA texture payload %.1f MiB (driver overhead extra)\n',n,2*n*p.image_size_px^2*4/1024^2); drawnow;
if isfield(p,'other_path')
    paths={p.image_path,p.other_path};
else
    p=food_paths(p);
    paths={p.image_path,p.image_scramble_path};
end
resize_available=exist('imresize','file')==2;
if ~resize_available, fprintf(2,'[WARNING] imresize unavailable; using full source textures (more GPU memory).\n'); end
for j=1:n
    [~,~,code]=KbCheck;
    if code(KbName('ESCAPE')), error('FFS:Abort','Aborted during preload; no new data saved.'); end
    pairclock=tic;
    for k=1:2
        path=fullfile(root,char(string(paths{k}(j))));
        assert(isfile(path),'Missing image: %s',path);
        [im,map,alpha]=imread(path);
        assert(isempty(map) && isempty(alpha) && (ismatrix(im) || size(im,3)==3),'Invalid stimulus format: %s',path);
        if resize_available && (size(im,1)~=p.image_size_px || size(im,2)~=p.image_size_px)
            im=imresize(im,[p.image_size_px p.image_size_px],'bilinear','Antialiasing',true);
        end
        tex(k,j)=Screen('MakeTexture',w,im);
    end
    p.image_preload_pair_seconds(j)=toc(pairclock);
    if mod(j,6)==0 || j==n || j==1
        fprintf('[LOAD IMAGES] %d/%d pairs | elapsed %.2f s\n',j,n,toc(clock)); drawnow;
    end
end
fprintf('[LOAD IMAGES] Requesting GPU texture residency...\n'); drawnow;
p.image_texture_resident=NaN;
try
    resident=Screen('PreloadTextures',w,tex(:)'); p.image_texture_resident=double(resident);
    if ~resident, fprintf(2,'[WARNING] Not all textures are GPU-resident; check missed flips and GPU memory.\n'); end
catch ME
    fprintf(2,'[WARNING] GPU residency check unavailable: %s\n',ME.message);
end
p.image_preload_seconds=toc(clock);
fprintf('[READY] Images loaded in %.2f s; slowest pair %.2f s.\n',p.image_preload_seconds,max(p.image_preload_pair_seconds)); drawnow;
end

%% SHARED | Run 4 stimulus code by displayed trial index (not condition)
function [codes,cycle]=ffs_sequence_trigger(n,max_code)
validateattributes(n,{'numeric'},{'scalar','integer','positive','finite'});
validateattributes(max_code,{'numeric'},{'scalar','integer','>=',1,'<=',200,'finite'});
seq=1:n; codes=mod(seq-1,max_code)+1; cycle=floor((seq-1)/max_code)+1;
end

%% SHARED | Validate old and new Run 4 blocks against original Run 3 order
function [version,max_code,cycle]=ffs_validate_stimulus_trigger(q,o)
% Preserve raw legacy markers, and validate the new sequence independently.
assert(numel(q.trigger)==q.n_trial && q.n_trial==o.n_trial,'Invalid stimulus trigger length');
assert(isequal(double(o.trigger(:)),100+double(o.condition(:))),'Unexpected legacy Run 3 order code');
assert(isequal(double(q.trial(:)),(1:q.n_trial)'),'Trial index mismatch');
if ~isfield(q,'stimulus_trigger_scheme')
    version=1; max_code=NaN; cycle=nan(1,q.n_trial);
    assert(isequal(double(q.trigger(:)),double(o.trigger(:))),'Legacy stimulus trigger mismatch');
else
    assert(strcmp(q.stimulus_trigger_scheme,'trial_sequence_modulo'),'Unknown stimulus trigger scheme');
    version=2; max_code=double(q.stimulus_trigger_max);
    if isfield(q,'stimulus_trigger_version'), assert(q.stimulus_trigger_version==version,'Stimulus trigger version mismatch'); end
    [codes,cycle]=ffs_sequence_trigger(q.n_trial,max_code);
    assert(isequal(double(q.trigger(:)),codes(:)),'Sequential stimulus trigger mismatch');
    assert(isequal(double(q.order_trigger(:)),double(o.trigger(:))),'Original order trigger mismatch');
    assert(isequal(double(q.stimulus_trigger_cycle(:)),cycle(:)),'Stimulus trigger cycle mismatch');
    assert(isequal(double(q.stimulus_trial_index(:)),(1:q.n_trial)'),'Stimulus trial index mismatch');
end
end


%% SHARED | Display mode confirmation WITHOUT opening a PTB window.
function [ok,info]=ffs_display_preflight(screen_override,expected_hz,tolerance_hz,skip_sync_tests,mini_screen)
validateattributes(expected_hz,{'numeric'},{'scalar','finite','positive'});
validateattributes(tolerance_hz,{'numeric'},{'scalar','finite','positive','<',expected_hz});
assert(isscalar(skip_sync_tests) && ismember(skip_sync_tests,[0 1]),'SkipSyncTests must be 0 or 1');
assert(isscalar(mini_screen) && ismember(mini_screen,[0 1]),'mini_screen must be 0 or 1');
AssertOpenGL;
screens=Screen('Screens');
assert(~isempty(screens),'No display detected by Psychtoolbox.');
screen=max(screens);
if ~isempty(screen_override)
    validateattributes(screen_override,{'numeric'},{'scalar','finite','integer','nonnegative'});
    screen=screen_override;
end
assert(ismember(screen,screens),'Selected screen does not exist: %g',screen);
nominal=ffs_check_nominal_refresh(screen,expected_hz,tolerance_hz);
sr=Screen('Rect',screen);
info=struct('screen',screen,'nominal_hz',nominal,'expected_hz',expected_hz, ...
    'tolerance_hz',tolerance_hz,'width',RectWidth(sr),'height',RectHeight(sr), ...
    'screen_rect',sr,'skip_sync_tests',skip_sync_tests,'mini_screen',logical(mini_screen), ...
    'nominal_passed',true,'operator_confirmed',false);
if mini_screen, mode='Debug mini window'; else, mode='Fullscreen'; end
summary=sprintf(['Screen: %d | Resolution: %d x %d px\n' ...
    'Required refresh: %.1f +/- %.2f Hz\nReported display mode: %.3f Hz\n' ...
    'Mode: %s | SkipSyncTests: %d\n\n' ...
    'PASS: Reported display mode is within tolerance.\n' ...
    'PTB flip timing has NOT yet been measured.\n' ...
    'The experiment will open PTB once and check 60 consecutive flip intervals.\n' ...
    'This is not independent optical timing validation.'], ...
    screen,info.width,info.height,expected_hz,tolerance_hz,nominal,mode,skip_sync_tests);
fprintf('[REFRESH] %s\n',summary);
reply=questdlg(regexp(summary,'\n','split'),'FoodFaceStim | Display settings','Continue','Cancel','Cancel');
ok=strcmp(reply,'Continue'); info.operator_confirmed=ok;
if ~ok, fprintf('Cancelled at display settings. No new data saved.\n'); end
end

function nominal=ffs_check_nominal_refresh(screen,expected_hz,tolerance_hz)
assert(ismember(screen,Screen('Screens')),'Selected screen does not exist: %g',screen);
nominal=Screen('NominalFrameRate',screen);
fprintf('[REFRESH] Screen %d | OS nominal %.3f Hz | target %.3f +/- %.3f Hz\n',screen,nominal,expected_hz,tolerance_hz);
assert(isscalar(nominal) && isfinite(nominal) && nominal>0 && abs(nominal-expected_hz)<=tolerance_hz, ...
    'Display refresh setting is %.3f Hz (0 = unavailable). Set the selected display to %.0f Hz in Windows Advanced display settings and retry.',nominal,expected_hz);
end

%% SHARED | Open the confirmed display ONCE, measure on that same window.
function [ok,w,rect,info]=ffs_open_checked_display(screen,bg,mini_screen,expected_hz,tolerance_hz,preflight)
ok=false; w=[]; rect=[]; info=struct();
% Backward-compatible call for older scripts: nominal popup before opening.
if nargin<6
    [confirmed,preflight]=ffs_display_preflight(screen,expected_hz,tolerance_hz,Screen('Preference','SkipSyncTests'),mini_screen);
    if ~confirmed, return; end
end
assert(preflight.operator_confirmed && preflight.nominal_passed && preflight.screen==screen && ...
    preflight.expected_hz==expected_hz && preflight.tolerance_hz==tolerance_hz && ...
    preflight.mini_screen==logical(mini_screen) && preflight.skip_sync_tests==Screen('Preference','SkipSyncTests'), ...
    'Display settings changed after confirmation. Restart the program.');
% Recheck the exact selected monitor after any operator/preparation delay.
nominal_before_open=ffs_check_nominal_refresh(screen,expected_hz,tolerance_hz);
assert(isequal(Screen('Rect',screen),preflight.screen_rect),'Display resolution changed after confirmation. Restart the program.');
try
    [w,rect]=ffs_open_window(screen,bg,mini_screen);
    active=ffs_measure_refresh(w,bg,expected_hz,tolerance_hz);
    nominal_active=ffs_check_nominal_refresh(screen,expected_hz,tolerance_hz);
    % In fullscreen, also ensure the actual window fits the confirmed dimensions.
    if ~mini_screen
        assert(active.width==preflight.width && active.height==preflight.height, ...
            'Fullscreen dimensions changed after display confirmation.');
    end
    info=active;
    info.nominal_preflight=preflight;
    info.nominal_hz=preflight.nominal_hz;
    info.nominal_hz_before_open=nominal_before_open;
    info.nominal_hz_active=nominal_active;
    info.expected_hz=expected_hz; info.tolerance_hz=tolerance_hz; info.screen=screen;
    info.check_version='single_open_v1'; info.passed=true; ok=true;
    fprintf('[REFRESH] Active display verified: OS %.3f Hz | PTB %.3f Hz | observed %.3f Hz (median)\n',nominal_active,active.ifi_hz,active.median_hz);
catch ME
    % No modal popup over fullscreen. Caller reports the original error after cleanup.
    try, Screen('CloseAll'); catch, end
    try, ShowCursor; catch, end
    rethrow(ME);
end
end

function [w,rect]=ffs_open_window(screen,bg,mini_screen)
if mini_screen
    sr=Screen('Rect',screen);
    [w,rect]=Screen('OpenWindow',screen,bg,[0 0 floor(RectWidth(sr)/2) floor(RectHeight(sr)/2)]);
else
    [w,rect]=Screen('OpenWindow',screen,bg);
end
end

function info=ffs_measure_refresh(w,bg,target,tol)
ifi=Screen('GetFlipInterval',w);
assert(isfinite(ifi) && ifi>0,'PTB returned an invalid refresh interval.');
% Consecutive software-observed VBL timestamps, not inferred from OS alone.
r=Screen('Rect',w); [cx,cy]=RectCenter(r); ui=ffs_display_settings();
% Keep the fixation visible during the refresh probe as well.
p=struct('background',bg,'display',ui,'fixation_size_px',ui.fixation_size_px,'fixation_line_px',ui.fixation_line_px,'fixation_shape',ui.fixation_shape);
t=nan(1,66);
for j=1:numel(t)
    ffs_draw_fixation(w,cx,cy,p);
    t(j)=Screen('Flip',w);
end
d=diff(t(6:end)); % discard initial warm-up flips
assert(all(isfinite(d)) && all(d>0),'Invalid consecutive flip timestamps.');
med=median(d); m=mean(d); irregular=sum(abs(d-med)>0.25/target);
info=struct('ifi',ifi,'ifi_hz',1/ifi,'median_hz',1/med,'mean_hz',1/m, ...
    'interval_seconds',d,'n_intervals',numel(d),'irregular_count',irregular, ...
    'width',RectWidth(r),'height',RectHeight(r));
fprintf('[REFRESH] PTB %.3f Hz | observed median %.3f Hz | mean %.3f Hz | irregular %d/%d\n',info.ifi_hz,info.median_hz,info.mean_hz,irregular,numel(d));
assert(all(abs([info.ifi_hz info.median_hz info.mean_hz]-target)<=tol) && irregular==0, ...
    'Refresh preflight failed: target %.1f Hz; PTB %.3f Hz; observed median %.3f Hz, mean %.3f Hz; irregular intervals %d/%d. Check display settings, compositor, and GPU load.',target,info.ifi_hz,info.median_hz,info.mean_hz,irregular,numel(d));
end

%% SHARED | Duration defined in seconds. Half IFI is scheduling slack only.
function when=ffs_flip_deadline(onset,seconds,ifi)
when=onset+seconds-0.5*ifi;
end

%% SHARED | Report timing diagnostics after the block, never during timed trials.
function p=ffs_timing_report(p)
p.stim_duration_error=p.actual_stim_duration-p.stim_duration;
p.stim_duration_error_ms=1000*p.stim_duration_error;
p.timing_outlier=abs(p.stim_duration_error)>p.ifi/2+.002;
if isfield(p,'actual_iti') && isfield(p,'iti_shuf')
    p.iti_duration_error=p.actual_iti-p.iti_shuf;
    p.iti_duration_error_ms=1000*p.iti_duration_error;
    p.iti_timing_outlier=abs(p.iti_duration_error)>p.ifi/2+.002;
end
fprintf('[TIMING] Stimulus target %.3f s | observed min %.4f / mean %.4f / max %.4f s | outliers %d/%d | missed flips %d\n', ...
    p.stim_duration,min(p.actual_stim_duration),mean(p.actual_stim_duration),max(p.actual_stim_duration),sum(p.timing_outlier),p.n_trial,sum(p.missed_flip>0));
if isfield(p,'iti_duration_error_ms')
    fprintf('[TIMING] ITI error min %.2f / mean %.2f / max %.2f ms | outliers %d/%d\n',min(p.iti_duration_error_ms),mean(p.iti_duration_error_ms),max(p.iti_duration_error_ms),sum(p.iti_timing_outlier),p.n_trial);
end
end

function ffs_error_popup(ME,program)
% Report uncaught runtime errors after display/queue cleanup. No data changes.
% Keep original stack in Command Window; popup remains dismissible.
fprintf(2,'\n========== %s | ERROR ==========\n%s\n',program,getReport(ME,'extended','hyperlinks','off'));
try
    if endsWith(ME.identifier,':Abort')
        msgbox(ME.message,[program ' | Aborted'],'warn','modal');
    else
        location='';
        if ~isempty(ME.stack), location=sprintf('\n\nFile: %s (line %d)',ME.stack(1).name,ME.stack(1).line); end
        lines=regexp(sprintf('%s%s\n\nSee Command Window for the full error stack.',ME.message,location),'\n','split');
        errordlg(lines,[program ' | Error'],'modal');
    end
    drawnow;
catch popupError
    fprintf(2,'[POPUP UNAVAILABLE] %s\n',popupError.message);
end
end

function output = ffs_tiles(im,grid,perm)
% Destination tile j receives source tile perm(j); row-major indexing.
h = size(im,1)/grid; w = size(im,2)/grid;
output = zeros(size(im),'like',im);
for j = 1:grid^2
    dr = floor((j-1)/grid); dc = mod(j-1,grid);
    sr = floor((perm(j)-1)/grid); sc = mod(perm(j)-1,grid);
    output(dr*h+(1:h),dc*w+(1:w),:) = im(sr*h+(1:h),sc*w+(1:w),:);
end
end

function p=food_paths(p)
% Convert only relative Food paths in memory. Preserve container types.
for j=1:numel(p)
    for key={'image_path','image_scramble_path'}
        f=key{1}; v=p(j).(f);
        v=strrep(v,char(92),'/');
        for kind={'demo','use','practice'}
            v=strrep(v,['picture/' kind{1} '/'],['picture/food_' kind{1} '/']);
        end
        p(j).(f)=strrep(v,'/',filesep);
    end
end
end

function migrate_picture_folder(root)
% Stage a new copy. No recursive deletion or overwrite of existing datasets.
if nargin==0, root=ffs('root'); end
pic=fullfile(root,'picture'); data=fullfile(root,'data');
if ~isfolder(pic), mkdir(pic); end
if ~isfolder(data), mkdir(data); end
for k={'demo','use','practice'}
    old=fullfile(pic,k{1}); dest=fullfile(pic,['food_' k{1}]);
    if ~isfolder(old), continue; end
    if isfolder(dest)
        fprintf('Keeping existing %s. Legacy source not merged.\n',dest); continue
    end
    tmp=tempname(pic); fprintf('Copying %s to staging %s\n',old,tmp);
    [ok,msg]=copyfile(old,tmp); assert(ok,'%s',msg);
    file=fullfile(tmp,'image_database.mat');
    if isfile(file)
        a=load(file,'db'); db=food_paths(a.db);
        assert(strcmp(db.picture_set,k{1}),'Wrong set in %s',file);
        for f={'image_path','image_scramble_path'}
            paths=string(db.(f{1}));
            for i=1:numel(paths)
                prefix=[fullfile('picture',['food_' k{1}]) filesep];
                assert(startsWith(paths(i),prefix) && isfile(fullfile(tmp,extractAfter(paths(i),strlength(prefix)))),'Missing %s',paths(i));
            end
        end
        save(file,'db','-append');
    end
    assert(~isfolder(dest)); [ok,msg]=movefile(tmp,dest); assert(ok,'%s',msg);
end
src=fullfile(data,'practice_order.mat'); dest=fullfile(data,'food_practice_order.mat');
if isfile(src) && ~isfile(dest)
    a=load(src,'orders'); orders=food_paths(a.orders); save(dest,'orders');
end
src=fullfile(pic,'faces'); dest=fullfile(pic,'face_use','original');
if ~isfolder(dest), mkdir(dest); end
if isfolder(src)
    list=dir(fullfile(src,'*.png'));
    for i=1:numel(list)
        n=list(i).name;
        if isempty(regexpi(n,'^[0-9]+[FM]_(AN|HA|NE)_C\.png$','once')), warning('Skipped %s',n); continue; end
        target=fullfile(dest,n);
        if ~isfile(target)
            [ok,msg]=copyfile(fullfile(src,n),target); assert(ok,'%s',msg);
        else
            assert(isequal(imread(fullfile(src,n)),imread(target)),'Different image already exists: %s',n);
        end
    end
end
end

function h=run4_helpers()
h.send=@send;
h.state=@state;
h.phase=@run4_phase;
h.release=@release;
h.answer=@answer;
h.draw_trial_screen=@draw_trial_screen;
h.readEvents=@readEvents;
h.printTrial=@printTrial;
end
function [phase,off]=run4_phase(w,p,keys,origin,label,ratingTex)
% Main only. Offset of Ready is also the first ITI onset.
isReady=strcmp(label,'ready');
if isReady
    seconds=3; message='Ready';
else
    assert(ismember(string(label),["still_before","still_after"]));
    seconds=10; message='Please keep still.';
end
[cx,cy]=RectCenter(Screen('Rect',w));
ffs_draw_fixation(w,cx,cy,p);
ffs_draw_lines(w,p,{message},[.50 .34],p.display.font_size_px);
on=Screen('Flip',w);
if isReady && p.day~=1
    draw_trial_screen(w,p,ratingTex);
else
    ffs_draw_fixation(w,cx,cy,p);
end
when=ffs_flip_deadline(on,seconds,p.ifi);
while GetSecs < when-2*p.ifi
    [~,~,c]=KbCheck;
    if c(keys.esc), error('Run4:Abort','Aborted during %s. Unfinished block not saved.',label); end
    WaitSecs('YieldSecs',.003);
end
[off,~,~,missed]=Screen('Flip',w,when);
phase=struct('target_s',seconds,'onset_s',on-origin,'offset_s',off-origin,...
    'actual_s',off-on,'missed_flip',missed);
end

function send(port,enabled,code)
% Keep console output outside this time-critical function.
if enabled
    port.sendTrigger(code);
end
end
function [r,rt,tt]=state(w,p,keys,labels,port,enabled,codes,origin)
r=nan(1,4); rt=r; tt=r;
for j=1:4
    release(keys);
    ffs('draw_rating',w,p,[labels{j} ' Rating'],p.display.state_labels{j},false);
    q=Screen('Flip',w);
    if enabled, tt(j)=GetSecs-origin; send(port,enabled,codes(j)); end
    [k,rt(j)]=answer(keys.rate,q,keys); r(j)=k-5;
    fprintf('State %s | trigger=%d | host time=%.6f | rating=%d | EEG=%d\n',labels{j},codes(j),tt(j),r(j),enabled);
end
end
function release(keys)
while true
    [~,~,c]=KbCheck;
    if c(keys.esc), error('Run4:Abort','Aborted; unfinished block not saved.'); end
    if ~any(c(unique([keys.rate keys.space keys.enter]))), return; end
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

function draw_trial_screen(w,p,ratingTex)
if isempty(ratingTex)
    ffs('draw_rating',w,p,'Appeal rating',p.display.appeal_labels,true);
else
    Screen('DrawTexture',w,ratingTex);
    [cx,cy]=RectCenter(Screen('Rect',w)); ffs('draw_fixation',w,cx,cy,p,false);
end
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
    if enabled
        p.time_response_trigger(j) = GetSecs-origin;
        p.response_trigger_delay_ms(j)=1000*(p.time_response_trigger(j)-(e.Time-origin));
        send(port,enabled,p.response_trigger(j));
        p.time_response_trigger_return(j) = GetSecs-origin;
    end
end
end

function printTrial(p,j,enabled)
% Planned code remains available even when hardware is disabled.
if enabled
    mode = 'PORT ON';
else
    mode = 'PLANNED ONLY';
end
fprintf(['Trial %02d/%02d | ID=%d | cond=%d | %s | stimulus trigger=%d | ' ...
    'host time=%.6f | response trigger=%g | response host time=%.6f | ' ...
    'rating=%g | RT=%.3f s | ITI=%.4f s | stimulus=%.4f s\n'], ...
    j,p.n_trial,p.image_global_id(j),p.condition(j),mode,p.trigger(j), ...
    p.time_trigger(j),p.response_trigger(j),p.time_response_trigger(j), ...
    p.rate_appealing(j),p.rt_appealing(j),p.actual_iti(j),p.actual_stim_duration(j));
end

function root=project_root()
root=fileparts(fileparts(mfilename('fullpath')));
assert(isfile(fullfile(root,'code_experment','run1_food_rating.m')),'Set Current Folder to FoodFaceStim/code_experment');
end

function tf=is_test_subject(id)
% One rule for all new subject IDs. Practice status is independent.
validateattributes(id,{'numeric'},{'vector','nonempty','integer','positive','finite','real'});
tf=id>=999;
end

function name=face_set(subNum)
if uses_demo(subNum), name='face_demo'; else, name='face_use'; end
end

function tf=uses_demo(id)
is_test_subject(id); % validate IDs
tf=id>=1000;
end
