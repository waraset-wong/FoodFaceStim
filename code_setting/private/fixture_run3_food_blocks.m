function fixture_run3_food_blocks(subNum,outputRoot)
% Private V3.1 simulation copy. No experiment scripts are edited.
%% 01 | EDIT PARAMETER SUBJECT
% FoodFaceStim V11.3 | run3_food_blocks.m
% Food | Build Day 2 and 3 orders from the saved selection
if exist('pendingBlockFile','var')
    error('Unsaved block in %s. Run its section 04 before starting another script.',pendingBlockFile);
end

stepFile = 'run3_food_blocks';
assert(ismember(subNum,999:1010) && ffs('is_test',subNum),'Test only');

%% 02 | EDIT PARAMETER SETTING PROGRAM
assert(exist('stepFile','var') && strcmp(stepFile,'run3_food_blocks'),'Run section 01 in this file first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
clear configuredStep;
n_image_per_group = 100; % Run 2 must contain exactly this many per group
n_session = 2;           % each session presents every daily image once per side
n_block_per_session = 10; % must divide 50 (images per group per day)
selection_seed = 2026;
confirm_before_start=false; % Popup Start / Cancel
if any(ismember(subNum,101:104))
    warning('Legacy IDs 101-104 were used for demos. Check archived data before reusing.');
end
configuredStep=stepFile;

%% 03 | CODE EXPERIMENT
assert(exist('configuredStep','var') && strcmp(configuredStep,'run3_food_blocks'),'Run sections 01 and 02 first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
try
    if ~ffs('confirm',confirm_before_start,sprintf('Run 3 | subject=%d | images/group=%d | %d sessions x %d blocks',subNum,n_image_per_group,n_session,n_block_per_session)), return; end
    % Load selection
    root=ffs('root');
    validateattributes(subNum,{'numeric'},{'scalar','integer','positive','finite'});
    validateattributes(n_image_per_group,{'numeric'},{'scalar','integer','positive'});
    validateattributes(n_session,{'numeric'},{'scalar','integer','positive'});
    validateattributes(n_block_per_session,{'numeric'},{'scalar','integer','positive'});
    G=n_image_per_group; H=G/2; B=n_block_per_session;
    assert(mod(G,2)==0,"n_image_per_group must be even");
    assert(mod(H,B)==0,'n_block_per_session must divide images per group per day (%d)',H);
    kSide=H/B; n_trial=12*kSide;
    subDir=fullfile(outputRoot,'data',sprintf('sub%d',subNum));
    S=load(fullfile(subDir,'day1','day1_selected_images.mat'),'p'); p=S.p;
    assert(logical(p.simulated)==ffs('is_test',subNum),'Selection test flag mismatch');
    assert(p.subNum==subNum && p.day==1 && p.n_per_group==G && p.n_image==6*G,'Run 2 selection must contain %d images per group',G);
    meta={'image_global_id','image_local_id','image_name','image_path','image_scramble_name','image_scramble_path','image_type_food_object','image_valence_positive_neutral_negative','selected_valence_positive_neutral_negative','rate_appealing','rating_source_block','rating_source_trial','rating_position_right_left','rating_original_condition'};
    for k=1:numel(meta), assert(isfield(p,meta{k}) && numel(p.(meta{k}))==6*G,'Invalid field: %s',meta{k}); p.(meta{k})=reshape(p.(meta{k}),1,[]); end
    assert(numel(unique(p.image_global_id))==6*G && all(ismember(p.image_global_id,1:1536)),'Invalid image IDs');
    t=p.image_type_food_object; v=p.selected_valence_positive_neutral_negative; r=p.rate_appealing;
    assert(all(ismember(t,1:2)) && all(ismember(v,1:3)) && all(ismember(r,-4:4)),'Invalid labels/ratings');
    rng(selection_seed+subNum,'twister'); rng_initial=rng;
    % --- Split each selected group by rating, with identical score quotas for Food/Object ---
    sets=cell(2,3,2); split_counts=zeros(3,9,2);
    for g=1:3
        a=arrayfun(@(x)sum(t==1 & v==g & r==x),-4:4);
        z=arrayfun(@(x)sum(t==2 & v==g & r==x),-4:4);
        assert(sum(a)==G && isequal(a,z),'Run 2 group %d is not score-matched',g);
        q=floor(a/2); odd=find(mod(a,2)); extra=H-sum(q);
        if extra>0, odd=odd(randperm(numel(odd))); q(odd(1:extra))=q(odd(1:extra))+1; end
        split_counts(g,:,1)=q; split_counts(g,:,2)=a-q;
        for ty=1:2
            for j=1:9
                ix=find(t==ty & v==g & r==j-5); ix=ix(randperm(numel(ix)));
                sets{ty,g,1}=[sets{ty,g,1} ix(1:q(j))]; sets{ty,g,2}=[sets{ty,g,2} ix(q(j)+1:end)];
            end
            assert(numel(sets{ty,g,1})==H && numel(sets{ty,g,2})==H,'Split error');
        end
    end
    ix2=[sets{1,:,1} sets{2,:,1}]; ix3=[sets{1,:,2} sets{2,:,2}];
    assert(isempty(intersect(ix2,ix3)) && numel(unique([ix2 ix3]))==6*G,'Daily sets overlap or omit images');
    % --- Build both days in memory before writing anything ---
    orders=cell(1,2);
    day1Folder=fullfile(subDir,'day1');
    % Load complete Day 1 once. Selected images are linked by global ID.
    source=ffs('load_day1',day1Folder,subNum);
    Dnoise=load(fullfile(root,'picture',['food_' ffs('picture_set',p)],'image_database_noise.mat'),'db');
    db=Dnoise.db;
    assert(isequal(db.image_global_id,1:1536) && all(db.image_type_food_object(p.image_global_id)==t),'Noise database mismatch');
    for d=1:2
        day=d+1; rng(selection_seed+subNum+day*100000,'twister'); day_rng_initial=rng;
        pool=[sets{1,:,d} sets{2,:,d}];
        donor=zeros(size(t));
        donor(pool)=pool(ffs_pair(3*double(t(pool))+double(v(pool)),selection_seed+subNum+day*100000+70000));
        blocks=struct([]); counts=zeros(n_session*B,12);
        for s=1:n_session
            fprintf('Generating Day %d | Session %d/%d\n',day,s,n_session);
            buckets=cell(B,12);
            for ty=1:2, for g=1:3
                a=sets{ty,g,d}; right=a(randperm(H)); left=right;
                % Keep the two presentations of an image in different blocks.
                if B>1, left=circshift(left,[0 kSide*randi(B-1)]); end
                for b=1:B
                    j=(b-1)*kSide+(1:kSide); c=(ty-1)*6+(g-1)*2;
                    buckets{b,c+1}=right(j); buckets{b,c+2}=left(j);
                end
            end, end
            for b=1:B
                k=(s-1)*B+b; ix=[buckets{b,:}]; cond=repelem(1:12,kSide); pos=2-mod(cond,2);
                z=randperm(n_trial); ix=ix(z); cond=cond(z); pos=pos(z);
                q=struct(); for m=1:numel(meta), q.(meta{m})=p.(meta{m})(ix); end
                q.noise_source_id=p.image_global_id(donor(ix));
                q.image_scramble_path=db.image_scramble_path(q.noise_source_id);
                q.image_scramble_name=db.image_scramble_name(q.noise_source_id);
                q.subNum=subNum; q.day=day; q.session=s; q.block=b; q.block_global=k;
                q.n_session=n_session; q.n_block_per_session=B; q.n_block=B; q.n_trial=n_trial; q.trial=1:n_trial;
                q.position_right_left=pos; q.condition=cond; q.simulated=p.simulated;
                q.picture_set=ffs('picture_set',p);
                q.repeat_per_image=2*n_session; q.trigger=100+cond;
                q=ffs('attach_day1',q,source);
                counts(k,:)=accumarray(cond(:),1,[12 1])';
                assert(all(cond==(double(q.image_type_food_object)-1)*6+(double(q.selected_valence_positive_neutral_negative)-1)*2+double(pos)),'Condition mismatch');
                if B>1, assert(numel(unique(q.image_global_id))==n_trial,'Image repeated within block'); end
                % Initialize the structure array from the first actual block.
                if k==1
                    blocks=repmat(q,1,n_session*B);
                end
                blocks(k)=q;
                fprintf('  Block %02d/%02d | %d trials | %d per condition\n',b,B,n_trial,kSide);
            end
            bb=blocks((s-1)*B+(1:B)); ids=[bb.image_global_id]; sides=[bb.position_right_left];
            daily=p.image_global_id([sets{1,:,d} sets{2,:,d}]);
            assert(isequal(sort(ids(sides==1)),sort(daily)) && isequal(sort(ids(sides==2)),sort(daily)),'Session side coverage error');
        end
        assert(all(counts(:)==kSide),'Condition balance error');
        design=struct('version',2,'subNum',subNum,'day',day,'n_session',n_session,'n_block_per_session',B,'n_trial',n_trial,'n_per_group',G,'n_image_per_group_day',H,'repeat_per_image',2*n_session,'selection_seed',selection_seed,'selected_ids',p.image_global_id,'daily_ids',sort(daily),'condition_per_block',kSide,'split_counts',split_counts);
        rng_final=rng;
        orders{d}=struct('blocks',blocks,'counts',counts,'design',design,'rng_initial',rng_initial,'day_rng_initial',day_rng_initial,'rng_final',rng_final);
    end
    stepReady=true;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

%% 04 | SAVE
assert(exist('stepReady','var') && stepReady && strcmp(stepFile,'run3_food_blocks'),'No successful section 03 for this file.');
try
    % Protect existing orders and EEG data; V1 orders must be archived manually
    for d=1:2
        day=d+1; folder=fullfile(subDir,sprintf('day%d',day));
        file=fullfile(folder,sprintf('day%d_experiment_order_sbj_%d.mat',day,subNum));
        if isfile(file)
            old=load(file,'design','blocks');
            assert(isequaln(old.design,orders{d}.design) && compatibleBlocks(old.blocks,orders{d}.blocks),'Existing order differs: archive old order AND any dependent EEG data before changing design: %s',file);
        else
            for base={subDir}
                dd=fullfile(base{1},sprintf('day%d',day));
                assert(isempty(dir(fullfile(dd,sprintf('day%d_*block*.mat',day)))),'Existing EEG data: do not regenerate order');
            end
        end
    end
    for d=1:2
        day=d+1; folder=fullfile(subDir,sprintf('day%d',day));
        file=fullfile(folder,sprintf('day%d_experiment_order_sbj_%d.mat',day,subNum));
        if ~isfolder(folder), mkdir(folder); end
        if ~isfile(file), A=orders{d}; save(file,'-struct','A'); else, fprintf('Existing order retained.\n'); end
        fprintf('Day %d | %d sessions x %d blocks x %d trials = %d | %d unique images\n%s\n',day,n_session,B,n_trial,n_session*B*n_trial,6*H,file);
    end
    fprintf('PASS: disjoint daily sets; each session covers every daily image once per side.\n');
    stepReady=false;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

end
%% 05 | FUNCTION
function ok=compatibleBlocks(old,new)
% V5 orders can be retained when all original fields are exactly identical.
ok=false; if numel(old)~=numel(new), return; end
f=fieldnames(old); if ~all(isfield(new,f)), return; end
for k=1:numel(f)
    for b=1:numel(old)
        if ~isequaln(old(b).(f{k}),new(b).(f{k})), return; end
    end
end
ok=true;
end
