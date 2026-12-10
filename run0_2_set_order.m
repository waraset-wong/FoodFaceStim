%% RUN 0.2 - FoodFaceStim Experiment 2: Balanced rating order
% MATLAB R2020b; no additional toolbox required.
clear; clc;

%% 1. Settings
root = fileparts(mfilename('fullpath'));
Subject = 1; % Example: 1, [1:100], or [1 5 10]
subject_list = Subject;
validateattributes(subject_list, {'numeric'}, ...
    {'vector','nonempty','real','integer','positive','finite'});
subject_list = unique(subject_list(:).','stable');
n_block = 16;
n_trial = 96;
n_image = 256;
n_per_group = 16;
%% 2. Load master image database from Run 0.1
D = load(fullfile(root,'image_database.mat'),'db','n_image','scramble_grid');
db = D.db;
N = 6*n_image;
assert(D.n_image==n_image && n_block*n_per_group==n_image && ...
    n_trial==6*n_per_group && mod(n_per_group,2)==0,'Inconsistent settings.');
assert(isequal(db.image_global_id,1:N),'Invalid global IDs.');
assert(isequal(db.image_local_id,repmat(1:n_image,1,6)) && ...
    isequal(db.image_type_food_object,repelem(1:2,3*n_image)) && ...
    isequal(db.image_valence_positive_neutral_negative, ...
    repmat(repelem(1:3,n_image),1,2)),'Invalid category labels.');
for id = 1:N
    assert(exist(fullfile(root,db.image_path{id}),'file')==2, ...
        'Missing original: %s',db.image_path{id});
    assert(exist(fullfile(root,db.image_scramble_path{id}),'file')==2, ...
        'Missing scrambled image: %s',db.image_scramble_path{id});
end
% Tile mapping stays in the master database, not in participant files.
fields = setdiff(fieldnames(db),{'image_scramble_order'},'stable');
for f = 1:numel(fields)
    assert(isrow(db.(fields{f})) && numel(db.(fields{f}))==N, ...
        'Invalid per-image field: %s',fields{f});
end

%% 3. Generate an independent order for each participant
rng('shuffle','twister');
saved_ids = [];
skipped_ids = [];
for subNum = subject_list
    output_dir = fullfile(root,'data',sprintf('sub%d',subNum),'day1');
    output_file = fullfile(output_dir,sprintf('rating_order_sbj_%d.mat',subNum));
    % Also protect legacy order files and existing experimental data.
    if ~isempty(dir(fullfile(output_dir,'rating_order*.mat'))) || ...
       ~isempty(dir(fullfile(output_dir,'block*.mat'))) || ...
       exist(fullfile(output_dir,'practice.mat'),'file')
        fprintf('SKIPPED subject %d: existing order or data found.\n',subNum);
        skipped_ids(end+1) = subNum; %#ok<SAGROW>
        continue;
    end
    clear blocks;
%% Randomize images within each group
    rng_initial = rng;
    group_order = zeros(6,n_image);
    for g = 1:6
        group_order(g,:) = (g-1)*n_image + randperm(n_image);
    end

    %% 4. Allocate balanced blocks
    for b = 1:n_block
        ids = zeros(1,n_trial);
        positions = zeros(1,n_trial);
        for g = 1:6
            ix = (g-1)*n_per_group + (1:n_per_group);
            ids(ix) = group_order(g,(b-1)*n_per_group+(1:n_per_group));
            % Right = 1; Left = 2. Random assignment within each group.
            side = [ones(1,n_per_group/2),2*ones(1,n_per_group/2)];
            positions(ix) = side(randperm(n_per_group));
        end
        shuffle = randperm(n_trial);
        ids = ids(shuffle);
        p = struct();
        p.subNum = subNum;
        p.day = 1;
        p.block = b;
        p.n_trial = n_trial;
        p.n_block = n_block;
        p.trial = 1:n_trial;
        p.scramble_grid = D.scramble_grid;
        for f = 1:numel(fields)
            field = fields{f};
            values = db.(field);
            p.(field) = values(ids);
        end
        p.position_right_left = positions(shuffle);
        p.condition = (p.image_type_food_object-1)*6 + ...
            (p.image_valence_positive_neutral_negative-1)*2 + p.position_right_left;
        blocks(b) = p; %#ok<SAGROW>
    end
    rng_final = rng;

    %% 5. Validate before saving
    counts = zeros(n_block,12);
    for b = 1:n_block
        p = blocks(b);
        counts(b,:) = accumarray(p.condition(:),1,[12 1])';
        assert(all(counts(b,:)==n_per_group/2),'Block %d: condition imbalance.',b);
        assert(numel(unique(p.image_global_id))==n_trial,'Block %d: duplicate images.',b);
    end
    all_ids = [blocks.image_global_id];
    assert(isequal(sort(all_ids),1:N),'Missing or repeated global image IDs.');
    assert(all(sum(counts,1)==n_block*n_per_group/2),'Overall condition imbalance.');

    %% 6. Save order for Run 1 (never overwrite existing order)
    if ~exist(output_dir,'dir'), mkdir(output_dir); end
    if exist(output_file,'file'), error('Order already exists: %s',output_file); end
    save(output_file,'blocks','rng_initial','rng_final','counts','group_order');

    %% 7. Summary
    fprintf('\n===== RUN 0 COMPLETE =====\n');
    fprintf('Participant: %d | Blocks: %d | Trials: %d\n',subNum,n_block,numel(all_ids));
    fprintf('Unique images: %d\n',numel(unique(all_ids)));
    fprintf('Condition counts (rows = blocks, columns = conditions 1-12):\n');
    disp(counts);
    fprintf('Saved: %s\n',output_file);
    saved_ids(end+1) = subNum; %#ok<SAGROW>
end

%% 8. Batch summary
fprintf('\n===== BATCH SUMMARY =====\n');
fprintf('Requested: %d | Saved: %d | Skipped: %d\n', ...
    numel(subject_list),numel(saved_ids),numel(skipped_ids));
fprintf('Saved IDs: %s\n',mat2str(saved_ids));
fprintf('Skipped IDs: %s\n',mat2str(skipped_ids));
