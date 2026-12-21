function fixture_run2_food_select(subNum,outputRoot)
% Private V3.1 simulation copy. No experiment scripts are edited.
%% 01 | EDIT PARAMETER SUBJECT
% FoodFaceStim V11.3 | run2_food_select.m
% Food | Select images after all Day 1 ratings
if exist('pendingBlockFile','var')
    error('Unsaved block in %s. Run its section 04 before starting another script.',pendingBlockFile);
end

stepFile = 'run2_food_select';
assert(ismember(subNum,999:1010) && ffs('is_test',subNum),'Test only');

%% 02 | EDIT PARAMETER SETTING PROGRAM
assert(exist('stepFile','var') && strcmp(stepFile,'run2_food_select'),'Run section 01 in this file first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
clear configuredStep;
% Test ID policy is centralized in ffs.m.
simulated_mode = ffs('is_test',subNum);
n_per_group = 100; % 0 = choose equal positive group totals manually; e.g. 100 = require 100 each
selection_seed = 2026;
show_plot = false;
confirm_before_start=false; % Popup Start / Cancel
if any(ismember(subNum,101:104))
    warning('Legacy IDs 101-104 were used for demos. Check archived data before reusing.');
end
configuredStep=stepFile;

%% 03 | CODE EXPERIMENT
assert(exist('configuredStep','var') && strcmp(configuredStep,'run2_food_select'),'Run sections 01 and 02 first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
try
    if ~ffs('confirm',confirm_before_start,sprintf('Run 2 | subject=%d | target/group=%d | saved selection will be retained',subNum,n_per_group)), return; end
    root = ffs('root');
    validateattributes(subNum,{'numeric'},{'scalar','integer','positive','finite'});
    validateattributes(n_per_group,{'numeric'},{'scalar','integer','nonnegative','finite'});
    folder=fullfile(outputRoot,'data',sprintf('sub%d',subNum),'day1');
    orderFile=fullfile(folder,sprintf('day0_rating_order_sbj_%d.mat',subNum));
    outFile=fullfile(folder,'day1_selected_images.mat');
    assert(isfile(orderFile),'Missing order: %s',orderFile);
    D=load(orderFile,'blocks'); assert(numel(D.blocks)==16,'Expected 16 order blocks');
    picture_set=ffs('picture_set',D.blocks(1)); assert(~strcmp(picture_set,'practice'),'Practice is not selection input');
    % --- Load and validate all 16 blocks (Run 1 v6 fields) ---
    meta={'image_global_id','noise_source_id','image_local_id','image_name','image_path','image_scramble_name','image_scramble_path','image_type_food_object','image_valence_positive_neutral_negative','position_right_left','condition','trial'};
    resp={'response_food_object_unsure','response_correct_incorrect_unsure','rt_categorization','rate_appealing','rt_appealing','actual_stim_duration','missed_flip','completed_trial'};
    fields=[meta resp]; all_trials=struct();
    for k=1:numel(fields), all_trials.(fields{k})=[]; end
    all_trials.block=[]; state_pre=nan(16,4); state_post=nan(16,4);
    for b=1:16
        f=fullfile(folder,sprintf('day1_block%02d.mat',b));
        fprintf('Loading Day 1 block %02d/16\n',b);
        assert(isfile(f),'Missing block: %s',f); S=load(f,'p'); q=S.p; o=D.blocks(b);
        assert(q.subNum==subNum && q.day==1 && q.block==b && q.n_trial==96,'Block metadata mismatch: %d',b);
        assert(o.subNum==subNum && o.day==1 && o.block==b,'Order metadata mismatch');
        assert(q.completed_block==1 && all(q.completed_trial==1),'Incomplete block %d',b);
        assert(strcmp(ffs('picture_set',q),picture_set) && strcmp(ffs('picture_set',o),picture_set),'Picture set mismatch');
        assert(~isfield(q,'practice_mode') || ~q.practice_mode,'Practice cannot enter selection');
        assert(simulated_mode == (isfield(q,'simulated') && q.simulated==1),'Simulation flag mismatch');
        if isfield(q,'pilot_mode'), assert(~q.pilot_mode,'Pilot data not accepted'); end
        for k=1:numel(fields)
            name=fields{k}; x=reshape(q.(name),1,[]); assert(numel(x)==96,'Invalid field %s in block %d',name,b);
            if ismember(name,meta)
                y=reshape(o.(name),1,[]);
                if isnumeric(x) || islogical(x), assert(isequal(double(x),double(y)),'Order mismatch: %s',name);
                else, x=cellstr(string(x)); assert(isequal(x,cellstr(string(y))),'Order mismatch: %s',name); end
            end
            if isnumeric(x) || islogical(x)
                x = double(x);
            end
            if b == 1
                all_trials.(name) = x;
            else
                all_trials.(name) = [all_trials.(name) x];
            end
        end
        assert(numel(q.rate1)==4 && numel(q.rate2)==4 && all(ismember(q.rate1,-4:4)) && all(ismember(q.rate2,-4:4)),'Invalid state rating');
        state_pre(b,:)=q.rate1; state_post(b,:)=q.rate2;
        all_trials.block=[all_trials.block repmat(b,1,96)];
    end
    assert(isequal(sort(all_trials.image_global_id),1:1536),'Invalid or duplicate global IDs');
    t=all_trials.image_type_food_object; v=all_trials.image_valence_positive_neutral_negative; r=all_trials.rate_appealing;
    assert(all(ismember(t,1:2)) && all(ismember(v,1:3)),'Invalid image labels');
    a=all_trials.response_food_object_unsure; c=all_trials.response_correct_incorrect_unsure;
    assert(all(ismember(a,1:3)) && all(ismember(c,1:3)),'Invalid response codes');
    expected=2*ones(size(a)); expected(a==t)=1; expected(a==3)=3;
    assert(isequal(double(c),expected),'Inconsistent correctness codes');
    assert(all(isnan(r(c~=1))) && all(isnan(all_trials.rt_appealing(c~=1))),'Incorrect/unsure must have NaN appeal and RT');
    assert(all(ismember(r(c==1),-4:4)),'Correct trials must have valid ratings');
    valid=c==1 & ismember(r,-4:4);
    all_trials.selected_valence_positive_neutral_negative=nan(size(r));
    % --- Plot available ratings BEFORE manual selection ---
    ratings=-4:4; available=zeros(2,9);
    for ty=1:2
        for j=1:9, available(ty,j)=sum(valid & t==ty & r==ratings(j)); end
    end
    capacity=min(available,[],1);
    if show_plot, plotDistributions(subNum,ratings,available,[]); end
    % --- Existing selection: plot only, never overwrite or reselect ---
    if isfile(outFile)
        S=load(outFile,'p'); p=S.p;
        assert(p.subNum==subNum && p.day==1,'Saved selection subject/day mismatch');
        assert(strcmp(ffs('picture_set',p),picture_set),'Saved selection picture set mismatch');
        [found,idx]=ismember(p.image_global_id,all_trials.image_global_id);
        assert(all(found) && numel(unique(idx))==numel(idx),'Invalid saved image IDs');
        st=reshape(p.image_type_food_object,1,[]);
        sr=reshape(p.rate_appealing,1,[]);
        sv=reshape(p.selected_valence_positive_neutral_negative,1,[]);
        assert(isequal(double(st),double(t(idx))) && isequal(double(sr),double(r(idx))) && all(valid(idx)),'Saved selection does not match current Day 1 data');
        assert(all(ismember(sv,1:3)),'Invalid selected valence codes');
        selected_by_group=zeros(2,9,3);
        for ty=1:2
            for j=1:9
                for g=1:3
                    selected_by_group(ty,j,g)=sum(st==ty & sr==ratings(j) & sv==g);
                end
            end
        end
        if show_plot, plotDistributions(subNum,ratings,available,selected_by_group); end
        p=ffs('attach_day1',p,folder); % in memory only; keep existing selection file
        fprintf('Loaded existing selection: %s\n',outFile);
        fprintf('Plot only: no new input, randomization or save.\n');
        return;
    end

    % --- Manual input: rows = rating -4:4; columns = Negative, Neutral, Positive ---
    % The SAME quota is applied to Food and Object, as in FoodStim_r7.
    % No automatic score thresholds. Each image may only be selected once.
    quota_ui=kron(eye(3),[33;34;33]);
    assert(all(sum(quota_ui,2)<=capacity(:)),'Insufficient simulated ratings');
    if isempty(quota_ui), disp('Selection cancelled. No file saved.'); return; end
    fprintf('Quota (Negative / Neutral / Positive):\n'); disp(quota_ui);
    if ~ffs('confirm',confirm_before_start,'Confirm manual quota and save selection?'), return; end
    % UI order is Neg/Neu/Pos; keep saved quota and valence codes in Pos/Neu/Neg order.
    quota=quota_ui(:,[3 2 1]);
    n_per_group=sum(quota(:,1));
    score_sets={ratings(quota(:,1)>0),ratings(quota(:,2)>0),ratings(quota(:,3)>0)};
    rng(selection_seed,'twister'); rng_initial=rng; chosen=[];
    selected_counts=zeros(2,9); selected_by_group=zeros(2,9,3);
    for j=1:9
        n=sum(quota(j,:));
        for ty=1:2
            idx=find(valid & t==ty & r==ratings(j));
            idx=idx(randperm(numel(idx),n)); offset=0;
            for g=1:3
                k=quota(j,g); take=idx(offset+(1:k)); offset=offset+k;
                all_trials.selected_valence_positive_neutral_negative(take)=g;
                chosen=[chosen take]; selected_by_group(ty,j,g)=k;
            end
            selected_counts(ty,j)=n;
        end
    end
    rng_final=rng;
    % Sort by type, selected valence, global ID; preserve all original metadata.
    [~,ix]=sortrows([t(chosen)' all_trials.selected_valence_positive_neutral_negative(chosen)' all_trials.image_global_id(chosen)']);
    chosen=chosen(ix); all_trials.is_selected=false(1,1536); all_trials.is_selected(chosen)=true;
    p=struct(); names=fieldnames(all_trials);
    for k=1:numel(names), name=names{k}; x=all_trials.(name); p.(name)=x(chosen); end
    p.subNum=subNum; p.day=1; p.picture_set=picture_set; p.simulated=simulated_mode; p.is_test_subject=simulated_mode; p.n_image=numel(chosen);
    p.rating_source_block=p.block; p.rating_source_trial=p.trial; p.rating_position_right_left=p.position_right_left; p.rating_original_condition=p.condition;
    % Run 3 must assign NEW position and condition for EEG, not reuse Day 1.
    p=rmfield(p,{'block','trial','position_right_left','condition'});
    p.n_per_group=n_per_group; p.score_sets=score_sets; p.selection_quota=quota; p.selection_quota_labels={'Positive','Neutral','Negative'};
    p.selection_quota_ui=quota_ui; p.selection_quota_ui_labels={'Negative','Neutral','Positive'};
    counts=zeros(2,3);
    for ty=1:2
        for g=1:3, counts(ty,g)=sum(p.image_type_food_object==ty & p.selected_valence_positive_neutral_negative==g); end
    end
    assert(all(counts(:)==n_per_group) && isequal(selected_counts(1,:),selected_counts(2,:)),'Selection balance error');
    assert(numel(unique(p.image_global_id))==p.n_image,'Duplicate selected images');
    summary=struct('available_by_score',available,'selected_by_score',selected_counts,'matched_capacity_by_score',capacity,'selection_quota',quota,'selected_by_group',selected_by_group,'selected_counts',counts,'n_correct',sum(c==1),'n_incorrect',sum(c==2),'n_unsure',sum(c==3),'state_pre',state_pre,'state_post',state_post,'ratings',ratings);
    p=ffs('attach_day1',p,folder);
    p.day1_selection_quota=p.selection_quota;
    p.day1_state_pre=state_pre; p.day1_state_post=state_post;
    stepReady=true;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

%% 04 | SAVE
assert(exist('stepReady','var') && stepReady && strcmp(stepFile,'run2_food_select'),'No successful section 03 for this file.');
try
    assert(~isfile(outFile),'Selection already exists');
    save(outFile,'p','all_trials','summary','rng_initial','rng_final','selection_seed','quota');
    fprintf('subNum %d | simulated=%d | Correct %d | Incorrect %d | Unsure %d\n',subNum,simulated_mode,summary.n_correct,summary.n_incorrect,summary.n_unsure);
    disp('Available by score (-4 to +4), Food / Object:'); disp(available);
    disp('Selected counts (Food / Object x Positive / Neutral / Negative):'); disp(counts);
    fprintf('Saved %d images: %s\n',p.n_image,outFile);
    if show_plot, plotDistributions(subNum,ratings,available,selected_by_group); end
    stepReady=false;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

end
%% 05 | FUNCTION
function quota=manualInputGrid(available,target)
quota=[]; cap=min(available,[],1)';
fig=uifigure('Name','Run 2 - Manual image selection','Position',[150 100 800 560]);
grid=uigridlayout(fig,[13 7]);
grid.RowHeight=[{32,32},repmat({32},1,9),{36,42}];
grid.ColumnWidth={65,85,85,85,'1x','1x','1x'};
msg=uilabel(grid,'Text','Enter counts per TYPE. Food and Object use the same quotas.','FontWeight','bold');
msg.Layout.Row=1; msg.Layout.Column=[1 7];
headers={'Rating','Food','Object','Max shared','Negative','Neutral','Positive'};
for j=1:7
    h=uilabel(grid,'Text',headers{j},'HorizontalAlignment','center','FontWeight','bold'); h.Layout.Row=2; h.Layout.Column=j;
end
fields=cell(9,3); totals=cell(1,3);
for r=1:9
    vals=[r-5,available(1,r),available(2,r),cap(r)];
    for j=1:4
        h=uilabel(grid,'Text',num2str(vals(j)),'HorizontalAlignment','center'); h.Layout.Row=r+2; h.Layout.Column=j;
    end
    for g=1:3
        h=uieditfield(grid,'numeric','Value',0,'Limits',[0 Inf]); h.Layout.Row=r+2; h.Layout.Column=g+4;
        h.ValueChangedFcn=@updateTotals; fields{r,g}=h;
    end
end
h=uilabel(grid,'Text','Total per group (per type)','FontWeight','bold'); h.Layout.Row=12; h.Layout.Column=[1 4];
for g=1:3
    h=uilabel(grid,'Text','0','HorizontalAlignment','center','FontWeight','bold'); h.Layout.Row=12; h.Layout.Column=g+4; totals{g}=h;
end
h=uibutton(grid,'Text','Cancel','ButtonPushedFcn',@cancel); h.Layout.Row=13; h.Layout.Column=[1 3];
h=uibutton(grid,'Text','Submit selection','ButtonPushedFcn',@submit); h.Layout.Row=13; h.Layout.Column=[4 7];
fig.CloseRequestFcn=@cancel;
uiwait(fig);
if isvalid(fig), delete(fig); end
    function x=readGrid()
        x=zeros(9,3);
        for i=1:9, for k=1:3, x(i,k)=fields{i,k}.Value; end, end
    end
    function updateTotals(~,~)
        try
            x=readGrid(); z=sum(x,1);
            for k=1:3, totals{k}.Text=num2str(z(k)); end
        catch ME
            gridError(fig,getReport(ME,'extended','hyperlinks','off'),'Grid error');
        end
    end
    function submit(~,~)
        try
        x=readGrid(); z=sum(x,1);
        if any(~isfinite(x(:)) | x(:)<0 | x(:)~=fix(x(:)))
            gridError(fig,'Enter nonnegative whole numbers only.','Invalid counts'); return;
        end
        bad=find(sum(x,2)>cap,1);
        if ~isempty(bad)
            gridError(fig,sprintf('Rating %d: requested %d, maximum shared %d.',bad-5,sum(x(bad,:)),cap(bad)),'Not enough images'); return;
        end
        if any(z<=0) || any(z~=z(1))
            gridError(fig,'Positive, Neutral and Negative must have the same nonzero total.','Unbalanced groups'); return;
        end
        if target>0 && any(z~=target)
            gridError(fig,sprintf('Each group must total %d.',target),'Invalid total'); return;
        end
        quota=x; uiresume(fig);
        catch ME
            gridError(fig,getReport(ME,'extended','hyperlinks','off'),'Selection error');
        end
    end
    function cancel(~,~)
        quota=[]; uiresume(fig);
    end
end

function plotDistributions(subject,ratings,available,selected)
labels={'Food','Object'};
if isempty(selected), phase='Day 1 Rating Distribution'; else, phase='Selected Rating Distribution'; end
figure('Name',sprintf('subNum %d - %s',subject,phase),'NumberTitle','off','Color','w','Position',[100 100 1000 750]);
% Same axes limits for Food and Object within each figure.
if isempty(selected), ymax=max(available(:)); else, ymax=max(selected(:)); end
colors=[0.82 0.20 0.20; 0.18 0.42 0.80; 0.18 0.63 0.32]; % Neg, Neu, Pos
styles={'-','--'};
for ty=1:2
    subplot(2,1,ty);
    if isempty(selected)
        vals=available(ty,:)';
        b=bar(ratings,vals,0.75,'FaceColor',[0.72 0.72 0.72], ...
            'EdgeColor',[0.20 0.20 0.20],'LineStyle',styles{ty},'LineWidth',1.5);
    else
        vals=reshape(selected(ty,:,[3 2 1]),9,3);
        b=bar(ratings,vals,'grouped');
        for k=1:3
            set(b(k),'FaceColor',colors(k,:),'EdgeColor',[0.20 0.20 0.20], ...
                'LineStyle',styles{ty},'LineWidth',1.2);
        end
        legend(b,{'Negative','Neutral','Positive'},'Location','best');
    end
    for k=1:numel(b)
        for j=1:9
            if vals(j,k)>0
                text(b(k).XEndPoints(j),vals(j,k),num2str(vals(j,k)), ...
                    'HorizontalAlignment','center','VerticalAlignment','bottom');
            end
        end
    end
    xlabel('Appeal rating'); ylabel('Number of images'); xticks(ratings); xlim([-4.6 4.6]);
    ylim([0 max(1,ymax*1.22)]); grid on; box on;
    title(sprintf('%s - %s | subNum %d',labels{ty},phase,subject));
end
end

function gridError(fig,message,titleText)
fprintf(2,'[RUN 2 INPUT ERROR] %s: %s\n',titleText,message);
uialert(fig,message,titleText,'Icon','error');
end
