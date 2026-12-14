%% FoodFaceStim Run 2 v1 - individual rating-based image selection
clear; clc; close all;
%% Settings (EDIT HERE)
Subject = 101;
simulated_mode = true; % false for real data in data/sub<ID>/day1
positive_scores = 2:4;
neutral_scores = -1:1;
negative_scores = -4:-2;
n_per_group = 0; % 0 = largest feasible equal count across all six groups
selection_seed = 2026;
show_plot = true;
root = fileparts(mfilename('fullpath'));
validateattributes(Subject,{'numeric'},{'scalar','integer','positive','finite'});
validateattributes(n_per_group,{'numeric'},{'scalar','integer','nonnegative','finite'});
score_sets = {positive_scores,neutral_scores,negative_scores};
assert(isequal(sort([score_sets{:}]),-4:4),'Score sets must partition -4:4.');



if simulated_mode, source='data'; else, source='data'; end
folder=fullfile(root,source,sprintf('sub%d',Subject),'day1');
orderFile=fullfile(folder,sprintf('day0_rating_order_sbj_%d.mat',Subject));
outFile=fullfile(folder,'day1_selected_images.mat');
assert(isfile(orderFile),'Missing order: %s',orderFile);
assert(~isfile(outFile),'Selection already exists: %s. Archive before reselecting.',outFile);
D=load(orderFile,'blocks'); assert(numel(D.blocks)==16,'Expected 16 order blocks');
%% Load and validate all 16 blocks (Run 1 v6 fields)
meta={'image_global_id','image_local_id','image_name','image_path','image_scramble_name','image_scramble_path','image_type_food_object','image_valence_positive_neutral_negative','position_right_left','condition','trial'};
resp={'response_food_object_unsure','response_correct_incorrect_unsure','rt_categorization','rate_appealing','rt_appealing','actual_stim_duration','missed_flip','completed_trial'};
fields=[meta resp]; all_trials=struct();
for k=1:numel(fields), all_trials.(fields{k})=[]; end
all_trials.block=[]; state_pre=nan(16,4); state_post=nan(16,4);
for b=1:16
    f=fullfile(folder,sprintf('day1_block%02d.mat',b));
    assert(isfile(f),'Missing block: %s',f); S=load(f,'p'); q=S.p; o=D.blocks(b);
    assert(q.subNum==Subject && q.day==1 && q.block==b && q.n_trial==96,'Block metadata mismatch: %d',b);
    assert(o.subNum==Subject && o.day==1 && o.block==b,'Order metadata mismatch');
    assert(q.completed_block==1 && all(q.completed_trial==1),'Incomplete block %d',b);
    assert(simulated_mode == (isfield(q,'simulated') && q.simulated==1),'Simulation flag mismatch');
    if isfield(q,'pilot_mode'), assert(~q.pilot_mode,'Pilot data not accepted'); end
    for k=1:numel(fields)
        name=fields{k}; x=reshape(q.(name),1,[]); assert(numel(x)==96,'Invalid field %s in block %d',name,b);
        if ismember(name,meta)
            y=reshape(o.(name),1,[]);
            if isnumeric(x), assert(isequal(double(x),double(y)),'Order mismatch: %s',name);
            else, x=cellstr(string(x)); assert(isequal(x,cellstr(string(y))),'Order mismatch: %s',name); end
        end
        all_trials.(name)=[all_trials.(name) x];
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
for g=1:3, all_trials.selected_valence_positive_neutral_negative(valid & ismember(r,score_sets{g}))=g; end
%% Count ratings and match Food / Object by exact score
ratings=-4:4; available=zeros(2,9);
for ty=1:2
    for j=1:9, available(ty,j)=sum(valid & t==ty & r==ratings(j)); end
end
capacity=min(available,[],1); group_capacity=zeros(1,3);
for g=1:3, group_capacity(g)=sum(capacity(ismember(ratings,score_sets{g}))); end
if n_per_group==0, n_per_group=min(group_capacity); end
assert(n_per_group>0 && all(group_capacity>=n_per_group),'Insufficient matched images. Capacity P/N/Neg: %s',mat2str(group_capacity));
rng(selection_seed,'twister'); rng_initial=rng; chosen=[]; selected_counts=zeros(2,9);
for g=1:3
    slots=[];
    for j=find(ismember(ratings,score_sets{g})), slots=[slots repmat(j,1,capacity(j))]; end
    slots=slots(randperm(numel(slots),n_per_group));
    for j=unique(slots)
        n=sum(slots==j);
        for ty=1:2
            idx=find(valid & t==ty & r==ratings(j));
            chosen=[chosen idx(randperm(numel(idx),n))]; selected_counts(ty,j)=n;
        end
    end
end
rng_final=rng;
% Sort by type, selected valence, global ID; preserve all original metadata.
[~,ix]=sortrows([t(chosen)' all_trials.selected_valence_positive_neutral_negative(chosen)' all_trials.image_global_id(chosen)']);
chosen=chosen(ix); all_trials.is_selected=false(1,1536); all_trials.is_selected(chosen)=true;
p=struct(); names=fieldnames(all_trials);
for k=1:numel(names), name=names{k}; x=all_trials.(name); p.(name)=x(chosen); end
p.subNum=Subject; p.day=1; p.simulated=simulated_mode; p.n_image=numel(chosen);
p.rating_source_block=p.block; p.rating_source_trial=p.trial; p.rating_position_right_left=p.position_right_left; p.rating_original_condition=p.condition;
% Run 3 must assign NEW position and condition for EEG, not reuse Day 1.
p=rmfield(p,{'block','trial','position_right_left','condition'});
p.n_per_group=n_per_group; p.score_sets=score_sets;
counts=zeros(2,3);
for ty=1:2
    for g=1:3, counts(ty,g)=sum(p.image_type_food_object==ty & p.selected_valence_positive_neutral_negative==g); end
end
assert(all(counts(:)==n_per_group) && isequal(selected_counts(1,:),selected_counts(2,:)),'Selection balance error');
assert(numel(unique(p.image_global_id))==p.n_image,'Duplicate selected images');
summary=struct('available_by_score',available,'selected_by_score',selected_counts,'group_capacity',group_capacity,'selected_counts',counts,'n_correct',sum(c==1),'n_incorrect',sum(c==2),'n_unsure',sum(c==3),'state_pre',state_pre,'state_post',state_post,'ratings',ratings);
save(outFile,'p','all_trials','summary','rng_initial','rng_final','selection_seed');
fprintf('Subject %d | simulated=%d | Correct %d | Incorrect %d | Unsure %d\n',Subject,simulated_mode,summary.n_correct,summary.n_incorrect,summary.n_unsure);
disp('Available by score (-4 to +4), Food / Object:'); disp(available);
disp('Selected counts (Food / Object x Positive / Neutral / Negative):'); disp(counts);
fprintf('Saved %d images: %s\n',p.n_image,outFile);
if show_plot
    figure('Name',sprintf('Subject %d - Run 2 (simulated=%d)',Subject,simulated_mode));
    for ty=1:2
        subplot(2,1,ty); bar(ratings,[available(ty,:)' selected_counts(ty,:)']); xlabel('Appeal rating'); ylabel('Images'); legend('Available','Selected'); xticks(ratings);
        if ty==1, title('Food'); else, title('Object'); end
    end
end
