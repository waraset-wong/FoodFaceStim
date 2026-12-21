%% 01 | EDIT PARAMETER SUBJECT
% FoodFaceStim V11.4 | run_setting_09_food_rating_order.m
% Food | Create subject-specific Day 1 schedules.
if exist('pendingBlockFile','var')
    error('Unsaved block in %s. Run its section 04 before starting another script.',pendingBlockFile);
end
clear; clc; setting_path();
stepFile = 'run_setting_09_food_rating_order';
subNum = 1; % scalar or vector, e.g. 1:100

%% 02 | EDIT PARAMETER SETTING PROGRAM
assert(exist('stepFile','var') && strcmp(stepFile,'run_setting_09_food_rating_order'),'Run section 01 in this file first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
clear configuredStep;
testFlags=ffs('is_test',subNum);
assert(all(testFlags) || ~any(testFlags),'Separate test and study IDs into two runs.');
demoFlags=ffs('uses_demo',subNum);
assert(all(demoFlags) || ~any(demoFlags),'Separate ID 999 from demo IDs');
if all(demoFlags), picture_set='demo'; else, picture_set='use'; end
n_block = 16;
n_trial = 96;
n_image = 256;
n_per_group = 16;
confirm_before_start = true; % Popup Start / Cancel
if any(ismember(subNum,101:104))
    warning('Legacy IDs 101-104 were used for demos. Check archived data before reusing.');
end
configuredStep=stepFile;

%% 03 | CODE EXPERIMENT
assert(exist('configuredStep','var') && strcmp(configuredStep,'run_setting_09_food_rating_order'),'Run sections 01 and 02 first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
try
    if ~ffs('confirm',confirm_before_start,sprintf('Run 0.3 | subjects=%s | set=%s | %d blocks x %d trials',mat2str(subNum),picture_set,n_block,n_trial)), return; end
    root = ffs('root');
    validateattributes(subNum,{'numeric'},{'vector','nonempty','integer','positive','finite'});
    subNum = unique(subNum(:)','stable');
    assert(ismember(picture_set,{'demo','use'}),'Choose demo or use');
    assert(all(ffs('uses_demo',subNum)==strcmp(picture_set,'demo')),'Food picture set does not match test ID');
    fields = {'image_global_id','image_local_id','image_name','image_path', ...
        'image_scramble_name','image_scramble_path','image_type_food_object', ...
        'image_valence_positive_neutral_negative'};
    pending={}; clear db; created=[]; renamed=[]; skipped=[];
    for sub = subNum
        fprintf('Preparing subject %d\n',sub);
        out=fullfile(root,'data',sprintf('sub%d',sub),'day1');
        target=fullfile(out,sprintf('day0_rating_order_sbj_%d.mat',sub));
        legacy=fullfile(out,sprintf('rating_order_sbj_%d.mat',sub));
        if isfile(target)
            A=load(target,'blocks'); assert(strcmp(ffs('picture_set',A.blocks(1)),picture_set),'Existing order uses different or legacy picture set; do not overwrite');
            assert(all(contains(strrep(string(A.blocks(1).image_scramble_path),char(92),'/'),'/noise/')),'Use fresh orders for the noise folder.');
            assert(isfield(A.blocks,'noise_source_id'),'Old order retained. Use a fresh participant folder.');
            fprintf('SKIP subject %d: new order exists.\n',sub); skipped(end+1)=sub; continue;
        end
        if isfile(legacy)
            S=load(legacy,'blocks');
            assert(all(contains(strrep(string(S.blocks(1).image_scramble_path),char(92),'/'),'/noise/')),'Use fresh orders for the noise folder.');
            assert(isfield(S.blocks,'noise_source_id'),'Old rating order. Use a fresh participant folder.');
            verifyOrder(S.blocks,sub);
            assert(strcmp(ffs('picture_set',S.blocks(1)),picture_set),'Legacy order has no matching picture set; do not relabel automatically');
            pending{end+1}=struct('target',target,'legacy',legacy);
            fprintf('QUEUED (no randomization): %s\n',target); renamed(end+1)=sub; continue;
        end
        if hasResults(out)
            fprintf('SKIP subject %d: existing results without order.\n',sub); skipped(end+1)=sub; continue;
        end
        if ~exist('db','var')
            D=load(fullfile(root,'picture',['food_' picture_set],'image_database_noise.mat'),'db'); db=D.db; assert(strcmp(db.picture_set,picture_set),'Database set mismatch');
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
        donor=ffs_pair(3*double(db.image_type_food_object)+double(db.image_valence_positive_neutral_negative),randi(2^31-1));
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
            p.noise_source_id=db.image_global_id(donor(idx));
            p.image_scramble_path=db.image_scramble_path(donor(idx));
            p.image_scramble_name=db.image_scramble_name(donor(idx));
            p.is_test_subject=ffs('is_test',sub); p.picture_set=picture_set; p.position_right_left=pos;
            p.condition=(double(p.image_type_food_object)-1)*6+(double(p.image_valence_positive_neutral_negative)-1)*2+pos;
            counts(b,:)=accumarray(double(p.condition(:)),1,[12 1])'; blocks(b)=p; %#ok<SAGROW>
        end
        rng_final=rng; verifyOrder(blocks,sub);

        entry=struct('target',target,'legacy','','sub',sub);
        entry.payload=struct();
        entry.payload.blocks=blocks; entry.payload.counts=counts;
        entry.payload.rng_initial=rng_initial; entry.payload.rng_final=rng_final;
        entry.payload.group_order=group_order; pending{end+1}=entry;
    end
    stepReady=true;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

%% 04 | SAVE
assert(exist('stepReady','var') && stepReady && strcmp(stepFile,'run_setting_09_food_rating_order'),'No successful section 03 for this file.');
try
    for j=1:numel(pending)
        item=pending{j}; target=item.target; out=fileparts(target);
        assert(~isfile(target) && ~hasResults(out),'Target or results already exist: %s',target);
        if ~isfolder(out), mkdir(out); end
        if ~isempty(item.legacy)
            [ok,msg]=movefile(item.legacy,target); assert(ok,'%s',msg);
        else
            payload=item.payload; save(target,'-struct','payload');
            created(end+1)=item.sub;
        end
    end
    fprintf('Created: %s | Renamed: %s | Skipped: %s\n',mat2str(created),mat2str(renamed),mat2str(skipped));
    stepReady=false;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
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
