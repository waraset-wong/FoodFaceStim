%% FoodFaceStim - Run 0.1 v5 | Shared scrambled-image database
% Reconstructed from Run0 Update v1 (original .m not supplied).
clear; clc;
try % Catch runtime errors from settings, preparation, execution and saving.
fprintf('\n========== RUN 0.1 START ==========\n');

%% 01 | EDIT PARAMETER SUBJECT
% Not applicable: the same database is used by every participant.

%% 02 | EDIT PARAMETER SETTING PROGRAM
picture_set = 'practice';  % demo / use / practice; run once for each populated set
n_image = 256; if strcmp(picture_set,'practice'), n_image=10; end
image_size = [1000 1000];  % [height width] in pixels
scramble_grid = 10;        % 10 x 10 tiles, no rotation or color change
scramble_seed = 2026;
groups = {'food_positive','food_neutral','food_negative', ...
          'object_positive','object_neutral','object_negative'};

confirm_before_start = true; % Popup Start / Cancel
%% 03 | CODE EXPERIMENT
if ~ffs('confirm',confirm_before_start,sprintf('Run 0.1 | set=%s | %d images/group | size=%dx%d',picture_set,n_image,image_size(1),image_size(2))), return; end
root = fileparts(mfilename('fullpath'));
assert(ismember(picture_set,{'demo','use','practice'}),'Invalid picture_set');
setDir=fullfile(root,'picture',picture_set);
dbFile=fullfile(setDir,'image_database.mat');
finalDir=fullfile(setDir,'noise');
if isfile(dbFile)
    A=load(dbFile,'db'); assert(strcmp(A.db.picture_set,picture_set),'Database set mismatch');
    for j=1:numel(A.db.image_global_id)
        assert(isfile(fullfile(root,A.db.image_path{j})) && isfile(fullfile(root,A.db.image_scramble_path{j})),'Existing image pair missing');
    end
    if strcmp(picture_set,'practice'), ffs('prepare_practice',root); end
    fprintf('Existing database retained: %s\n',dbFile); return;
end
assert(scramble_grid==10 && isequal(image_size,[1000 1000]),'Expected 1000x1000 and 10x10 tiles');
assert(isfolder(fullfile(setDir,'main')),'Create picture folders and add originals first');
if isfolder(finalDir)
    assert(isempty(dir(fullfile(finalDir,'**','*.png'))),'Existing noise PNGs without database: archive or recover original mapping first');
end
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
db.image_scramble_order = zeros(N,scramble_grid^2);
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
        db.image_path{k} = fullfile('picture',picture_set,'main',groups{g},name);
        db.image_scramble_name{k} = scrambleName;
        db.image_scramble_path{k} = fullfile('picture',picture_set,'noise',groups{g},scrambleName);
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
tmpDir = tempname(root); mkdir(tmpDir);
tmpDb = [tempname(root) '.mat'];
try
    for g = 1:numel(groups)
        mkdir(fullfile(tmpDir,groups{g}));
        for j = 1:n_image
            k = (g-1)*n_image+j;
            im = imread(fullfile(root,db.image_path{k}));
            perm = randperm(scramble_grid^2);
            db.image_scramble_order(k,:) = perm;
            scrambled = scrambleTiles(im,scramble_grid,perm);
            imwrite(scrambled,fullfile(tmpDir,groups{g},db.image_scramble_name{k}));
            fprintf('Image %04d/%04d | %s\n',k,N,db.image_scramble_name{k});
        end
    end
    rng_final = rng;
    db.rng_initial = rng_initial;
    db.rng_final = rng_final;

    %% 04 | SAVE
    % Write temporary MAT, publish images first and publish database last.
    save(tmpDb,'db','rng_initial','rng_final');
    assert(~isfile(dbFile),'Database appeared during preparation. Stop.');
    if isfolder(finalDir)
        assert(isempty(dir(fullfile(finalDir,'**','*.png'))),'Noise appeared during preparation. Stop.');
        % Folder setup creates empty leaves; move each generated file into its leaf.
        for g=1:numel(groups)
            dest=fullfile(finalDir,groups{g}); if ~isfolder(dest), mkdir(dest); end
            [ok,msg]=movefile(fullfile(tmpDir,groups{g},'*.png'),dest); assert(ok,'%s',msg);
        end
        rmdir(tmpDir,'s');
    else
        [ok,msg] = movefile(tmpDir,finalDir); assert(ok,'%s',msg);
    end
    [ok,msg] = movefile(tmpDb,dbFile); assert(ok,'%s',msg);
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

catch ME_outer
    ffs_error_popup(ME_outer,'Run 0.1');
    rethrow(ME_outer);
end

%% 05 | FUNCTION
function output = scrambleTiles(im,grid,perm)
% Destination tile j receives source tile perm(j); row-major indexing.
h = size(im,1)/grid; w = size(im,2)/grid;
output = zeros(size(im),'like',im);
for j = 1:grid^2
    dr = floor((j-1)/grid); dc = mod(j-1,grid);
    sr = floor((perm(j)-1)/grid); sc = mod(perm(j)-1,grid);
    output(dr*h+(1:h),dc*w+(1:w),:) = im(sr*h+(1:h),sc*w+(1:w),:);
end
end
