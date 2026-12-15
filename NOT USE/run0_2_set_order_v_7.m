%% FoodFaceStim - Run 0.2 v7 (day0 filename convention)
% Reconstructed from Run0 Update v1; existing orders are renamed, never shuffled again.
clear; clc;
try % Catch runtime errors from settings, preparation, execution and saving.
fprintf('\n========== RUN 0.2 START ==========\n');
%% 01 | EDIT PARAMETER SUBJECT
Subject = 1001; % scalar or vector, e.g. 1:100
%% 02 | EDIT PARAMETER SETTING PROGRAM
picture_set = 'demo'; % use for research, demo for IDs 1001-1004 (legacy 101-104 also reserved) only
n_block = 16;
n_trial = 96;
n_image = 256;
n_per_group = 16;
confirm_before_start = true; % Popup Start / Cancel
%% 03 | CODE EXPERIMENT
if ~ffs('confirm',confirm_before_start,sprintf('Run 0.2 | subjects=%s | set=%s | %d blocks x %d trials',mat2str(Subject),picture_set,n_block,n_trial)), return; end
root = fileparts(mfilename('fullpath'));
validateattributes(Subject,{'numeric'},{'vector','nonempty','integer','positive','finite'});
Subject = unique(Subject(:)','stable');
assert(ismember(picture_set,{'demo','use'}),'Choose demo or use');
assert(all(ismember(Subject,[101:104 1001:1004])==strcmp(picture_set,'demo')),'Demo requires reserved IDs 1001-1004 (legacy 101-104 also reserved); use requires other IDs');
fields = {'image_global_id','image_local_id','image_name','image_path', ...
    'image_scramble_name','image_scramble_path','image_type_food_object', ...
    'image_valence_positive_neutral_negative'};
created=[]; renamed=[]; skipped=[];
for sub = Subject
    fprintf('Preparing subject %d\n',sub);
    out=fullfile(root,'data',sprintf('sub%d',sub),'day1');
    target=fullfile(out,sprintf('day0_rating_order_sbj_%d.mat',sub));
    legacy=fullfile(out,sprintf('rating_order_sbj_%d.mat',sub));
    if isfile(target)
        A=load(target,'blocks'); assert(strcmp(ffs('picture_set',A.blocks(1)),picture_set),'Existing order uses different or legacy picture set; do not overwrite');
        fprintf('SKIP subject %d: new order exists.\n',sub); skipped(end+1)=sub; continue;
    end
    if isfile(legacy)
        S=load(legacy,'blocks');
        verifyOrder(S.blocks,sub);
        assert(strcmp(ffs('picture_set',S.blocks(1)),picture_set),'Legacy order has no matching picture set; do not relabel automatically');
        [ok,msg]=movefile(legacy,target); assert(ok,'%s',msg);
        fprintf('RENAMED (no randomization): %s\n',target); renamed(end+1)=sub; continue;
    end
    if hasResults(out)
        fprintf('SKIP subject %d: existing results without order.\n',sub); skipped(end+1)=sub; continue;
    end
    if ~exist('db','var')
        D=load(fullfile(root,'picture',picture_set,'image_database.mat'),'db'); db=D.db; assert(strcmp(db.picture_set,picture_set),'Database set mismatch');
        % Accept scalar struct of vectors or struct array of image records.
        if numel(db)>1
            a=db; db=struct();
            for k=1:numel(fields)
                f=fields{k};
                if isnumeric(a(1).(f)), db.(f)=[a.(f)]; else, db.(f)=string({a.(f)}); end
            end
        end
        for k=1:numel(fields)
            f=fields{k}; assert(isfield(db,f),'Missing database field: %s',f);
            x=db.(f); assert(numel(x)==1536,'Invalid database field: %s',f);
            db.(f)=reshape(x,1,[]);
        end
        assert(isequal(sort(double(db.image_global_id)),1:1536),'Invalid database IDs');
        for j=1:1536
            assert(isfile(fullfile(root,char(string(db.image_path(j))))),'Missing original image');
            assert(isfile(fullfile(root,char(string(db.image_scramble_path(j))))),'Missing scrambled image');
        end
    end
    rng('shuffle'); rng_initial=rng;
    group_order=cell(1,6);
    for g=1:6
        idx=find(db.image_type_food_object==ceil(g/3) & db.image_valence_positive_neutral_negative==mod(g-1,3)+1);
        assert(numel(idx)==n_image,'Invalid group size');
        group_order{g}=idx(randperm(n_image));
    end
    clear blocks
    counts=zeros(n_block,12);
    for b=1:n_block
        idx=[]; pos=[];
        for g=1:6
            idx=[idx group_order{g}((b-1)*n_per_group+(1:n_per_group))]; %#ok<AGROW>
            r=[ones(1,8) 2*ones(1,8)]; pos=[pos r(randperm(16))]; %#ok<AGROW>
        end
        sh=randperm(n_trial); idx=idx(sh); pos=pos(sh);
        p=struct('subNum',sub,'day',1,'block',b,'trial',1:n_trial,'n_block',n_block,'n_trial',n_trial,'scramble_grid',10);
        for k=1:numel(fields), f=fields{k}; x=db.(f); p.(f)=x(idx); end
        p.picture_set=picture_set; p.position_right_left=pos;
        p.condition=(double(p.image_type_food_object)-1)*6+(double(p.image_valence_positive_neutral_negative)-1)*2+pos;
        counts(b,:)=accumarray(double(p.condition(:)),1,[12 1])'; blocks(b)=p; %#ok<SAGROW>
    end
    rng_final=rng; verifyOrder(blocks,sub);
    if ~isfolder(out), mkdir(out); end
    %% 04 | SAVE
    save(target,'blocks','rng_initial','rng_final','counts','group_order');
    fprintf('Saved: %s\n',target); disp(counts); created(end+1)=sub;
end
fprintf('Created: %s | Renamed: %s | Skipped: %s\n',mat2str(created),mat2str(renamed),mat2str(skipped));

catch ME_outer
    ffs_error_popup(ME_outer,'Run 0.2');
    rethrow(ME_outer);
end

%% 05 | FUNCTION
function yes=hasResults(folder)
yes=~isempty(dir(fullfile(folder,'block*.mat'))) || ~isempty(dir(fullfile(folder,'day1_block*.mat')));
end
function verifyOrder(blocks,sub)
assert(numel(blocks)==16,'Expected 16 blocks');
for b=1:16
    p=blocks(b); assert(p.subNum==sub && p.day==1 && p.block==b,'Order metadata mismatch');
    assert(numel(p.image_global_id)==96 && numel(p.condition)==96,'Invalid trial count');
    assert(all(p.condition==(double(p.image_type_food_object)-1)*6+(double(p.image_valence_positive_neutral_negative)-1)*2+double(p.position_right_left)),'Condition mismatch');
    assert(all(accumarray(double(p.condition(:)),1,[12 1])==8),'Unbalanced order');
end
assert(isequal(sort(double([blocks.image_global_id])),1:1536),'Invalid or duplicate global IDs');
end
