%% 01 | EDIT PARAMETER SUBJECT
% FoodFaceStim V11.3 | run_setting_06_food_noise.m
% Food | Prepare one picture set. Run separately for practice and use/demo.
if exist('pendingBlockFile','var')
    error('Unsaved block in %s. Run its section 04 before starting another script.',pendingBlockFile);
end
clear; clc; setting_path();
stepFile = 'run_setting_06_food_noise';
% Not applicable: the same database is used by every participant.

%% 02 | EDIT PARAMETER SETTING PROGRAM
assert(exist('stepFile','var') && strcmp(stepFile,'run_setting_06_food_noise'),'Run section 01 in this file first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
clear configuredStep;
picture_set = 'practice';  % demo / use / practice; run once for each populated set
n_image = 256; if strcmp(picture_set,'practice'), n_image=10; end
image_size = [1000 1000];  % [height width] in pixels
scramble_grid = 10;        % 10 x 10 tiles, no rotation or color change
scramble_seed = 2026;
rebuild_noise = false; % true to replace a previously generated V3 set with backup
groups = {'food_positive','food_neutral','food_negative', ...
          'object_positive','object_neutral','object_negative'};

confirm_before_start = true; % Popup Start / Cancel
configuredStep=stepFile;

%% 03 | CODE EXPERIMENT
assert(exist('configuredStep','var') && strcmp(configuredStep,'run_setting_06_food_noise'),'Run sections 01 and 02 first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
try
    if ~ffs('confirm',confirm_before_start,sprintf('Run 0.1 | set=%s | %d images/group | size=%dx%d',picture_set,n_image,image_size(1),image_size(2))), return; end
    root = ffs('root');
    assert(ismember(picture_set,{'demo','use','practice'}),'Invalid picture_set');
    setDir=fullfile(root,'picture',['food_' picture_set]);
    dbFile=fullfile(setDir,'image_database_noise.mat');

    if isfile(dbFile) && ~rebuild_noise
        A=load(dbFile,'db'); assert(strcmp(A.db.picture_set,picture_set),'Database set mismatch');
        for j=1:numel(A.db.image_global_id)
            assert(isfile(fullfile(root,A.db.image_path{j})) && isfile(fullfile(root,A.db.image_scramble_path{j})),'Existing image pair missing. Set rebuild_noise=true in section 02');
        end
        if strcmp(picture_set,'practice'), ffs('prepare_practice',root); end
        fprintf('Existing database retained: %s\n',dbFile); return;
    end
    assert(scramble_grid==10 && isequal(image_size,[1000 1000]),'Expected 1000x1000 and 10x10 tiles');
    assert(isfolder(fullfile(setDir,'main')),'Create picture folders and add originals first');
    N = n_image*numel(groups);
    db = struct(); db.picture_set=picture_set;
    db.image_global_id = 1:N;
    db.image_local_id = repmat(1:n_image,1,numel(groups));
    db.image_type_food_object = repelem([1 1 1 2 2 2],n_image);
    db.image_valence_positive_neutral_negative = repelem([1 2 3 1 2 3],n_image);
    db.image_name = cell(1,N);
    db.image_path = cell(1,N);
    db.image_scramble_name = cell(1,N);
    db.image_scramble_path = cell(1,N);
    db.noise_method='spiral13_r500_main10_sub5';
    db.noise_seed=scramble_seed+(1:N);
    db.scramble_grid = scramble_grid;
    db.scramble_seed = scramble_seed;
    % Preflight all originals before creating anything.
    for g = 1:numel(groups)
        fprintf('Preflight group %d/%d: %s\n',g,numel(groups),groups{g});
        for j = 1:n_image
            k = (g-1)*n_image+j;
            name = sprintf('%s_%s_%03d.png',picture_set,groups{g},j);
            scrambleName = sprintf('%s_%s_%03d_noise.png',picture_set,groups{g},j);
            db.image_name{k} = name;
            db.image_path{k} = fullfile('picture',['food_' picture_set],'main',groups{g},name);
            db.image_scramble_name{k} = scrambleName;
            db.image_scramble_path{k} = fullfile('picture',['food_' picture_set],'noise',groups{g},scrambleName);
            file = fullfile(root,db.image_path{k});
            assert(isfile(file),'Missing image: %s',file);
            info = imfinfo(file);
            assert(isequal([info.Height info.Width],image_size),'Invalid image size: %s',file);
            [im,map,alpha] = imread(file);
            assert(isempty(map) && isempty(alpha) && (size(im,3)==1 || size(im,3)==3), ...
                'Expected grayscale/RGB PNG without alpha or indexed color: %s',file);
        end
    end
    fprintf('PASS: %d originals. Creating scrambled pairs.\n',N);
    rng(scramble_seed,'twister'); rng_initial = rng;
    tmpDir = tempname(setDir); mkdir(tmpDir);
    tmpDb = [tempname(setDir) '.mat'];
    try
        for g = 1:numel(groups)
            mkdir(fullfile(tmpDir,groups{g}));
            for j = 1:n_image
                k = (g-1)*n_image+j;
                im = imread(fullfile(root,db.image_path{k}));
                scrambled = ffs_spiral(im,db.noise_seed(k));
                outFile=fullfile(tmpDir,groups{g},db.image_scramble_name{k});
                imwrite(scrambled,outFile);
                assert(isequal(imread(outFile),scrambled),'Readback failed: %s',outFile);
                fprintf('Image %04d/%04d | %s\n',k,N,db.image_scramble_name{k});
            end
        end
        rng_final = rng;
        db.rng_initial = rng_initial;
        db.rng_final = rng_final;
    catch ME
        if isfolder(tmpDir), rmdir(tmpDir,'s'); end
        if isfile(tmpDb), delete(tmpDb); end
        % If publishing the database failed after moving the images, do not remove
        % published images automatically. Inspect them before retrying.
        rethrow(ME);
    end
    stepReady=true;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

%% 04 | SAVE
assert(exist('stepReady','var') && stepReady && strcmp(stepFile,'run_setting_06_food_noise'),'No successful section 03 for this file.');
try
    try
        % Write temporary MAT, publish images first and publish database last.
        save(tmpDb,'db','rng_initial','rng_final');
        publish_noise(setDir,tmpDir,tmpDb,dbFile,rebuild_noise);
        fprintf('Saved %d image pairs and %s\n',N,dbFile);
    catch ME
        if isfolder(tmpDir), rmdir(tmpDir,'s'); end
        if isfile(tmpDb), delete(tmpDb); end
        % If publishing the database failed after moving the images, do not remove
        % published images automatically. Inspect them before retrying.
        rethrow(ME);
    end
    if strcmp(picture_set,'practice'), ffs('prepare_practice',root); end
    fprintf('========== RUN 0.1 COMPLETE ==========\n');
    stepReady=false;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

%% 05 | FUNCTION

% Shared functions are in ffs.m. No local functions required.
