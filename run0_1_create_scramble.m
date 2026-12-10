%% RUN 0.1 - Create scrambled images and master image database
% MATLAB R2020b; no additional toolbox required.
clear; clc;

%% 1. Settings
root = fileparts(mfilename('fullpath'));
n_image = 256;
image_size = [1000 1000]; % [height width]
scramble_grid = 10;
scramble_seed = 2026;
overwrite = false;
folders = {'demo_food_positive','demo_food_neutral','demo_food_negative', ...
           'demo_object_positive','demo_object_neutral','demo_object_negative'};

%% 2. Prepare database (stable global IDs)
N = numel(folders)*n_image;
assert(all(mod(image_size,scramble_grid)==0),'Image size must be divisible by grid.');
db_file = fullfile(root,'image_database.mat');
scramble_root = fullfile(root,'scrambled_images');
% Never silently regenerate a stimulus set used by existing orders.
if overwrite
    assert(isempty(dir(fullfile(root,'data','**','rating_order*.mat'))) && ...
           isempty(dir(fullfile(root,'data','**','block*.mat'))) && ...
           isempty(dir(fullfile(root,'data','**','experiment_order*.mat'))), ...
           'Existing experiment data/order found. Use a separate project for a new stimulus set.');
end
if ~overwrite && exist(db_file,'file')
    error('Database already exists. Keep the existing stimuli and run Run 0.2.');
end
if ~overwrite && exist(scramble_root,'dir')
    assert(isempty(dir(fullfile(scramble_root,'**','*.png'))), ...
        'Existing scrambled PNGs found without a new database. Inspect/archive them before restarting.');
end
db.image_global_id = 1:N;
db.image_local_id = repmat(1:n_image,1,6);
db.image_type_food_object = repelem(1:2,3*n_image);
db.image_valence_positive_neutral_negative = repmat(repelem(1:3,n_image),1,2);
db.image_name = cell(1,N);
db.image_path = cell(1,N);
db.image_scramble_name = cell(1,N);
db.image_scramble_path = cell(1,N);
db.image_scramble_order = zeros(N,scramble_grid^2);
for g = 1:6
    for k = 1:n_image
        id = (g-1)*n_image+k;
        db.image_name{id} = sprintf('%s_%03d.png',folders{g},k);
        db.image_path{id} = fullfile(folders{g},db.image_name{id});
        db.image_scramble_name{id} = sprintf('%s_%03d_scrambled.png',folders{g},k);
        db.image_scramble_path{id} = fullfile('scrambled_images',folders{g},db.image_scramble_name{id});
        src = fullfile(root,db.image_path{id});
        assert(exist(src,'file')==2,'Missing image: %s',src);
        info = imfinfo(src);
        assert(isequal([info.Height info.Width],image_size),'Unexpected image size: %s',src);
    end
end

%% 3. Create scrambled images in a temporary folder
% Mapping convention: destination tile j receives source tile perm(j).
% Tiles numbered row by row, left to right, top to bottom.
rng(scramble_seed,'twister');
rng_initial = rng;
tile_h = image_size(1)/scramble_grid;
tile_w = image_size(2)/scramble_grid;
n_tile = scramble_grid^2;
stage = tempname(root); mkdir(stage);
try
    for g = 1:6
        mkdir(fullfile(stage,folders{g}));
        for k = 1:n_image
            id = (g-1)*n_image+k;
            [im,map,alpha] = imread(fullfile(root,db.image_path{id}));
            assert(isempty(map) && isempty(alpha), ...
                'Indexed or transparent PNG not supported: %s',db.image_path{id});
            perm = randperm(n_tile);
            db.image_scramble_order(id,:) = perm;
            out = zeros(size(im),'like',im);
            for j = 1:n_tile
                src = perm(j);
                sr = floor((src-1)/scramble_grid)*tile_h+(1:tile_h);
                sc = mod(src-1,scramble_grid)*tile_w+(1:tile_w);
                dr = floor((j-1)/scramble_grid)*tile_h+(1:tile_h);
                dc = mod(j-1,scramble_grid)*tile_w+(1:tile_w);
                out(dr,dc,:) = im(sr,sc,:);
            end
            imwrite(out,fullfile(stage,folders{g},db.image_scramble_name{id}));
        end
        fprintf('Completed %s (%d images)\n',folders{g},n_image);
    end
    assert(all(all(sort(db.image_scramble_order,2)==repmat(1:n_tile,N,1))), ...
        'Invalid tile mapping.');
    rng_final = rng;
    save(fullfile(stage,'image_database.mat'),'db','folders','n_image', ...
        'image_size','scramble_grid','scramble_seed','rng_initial','rng_final');
    % Publish PNGs first, database last. Existing folders are preserved.
    for g = 1:6
        dest = fullfile(scramble_root,folders{g});
        if ~exist(dest,'dir'), mkdir(dest); end
        [ok,msg] = movefile(fullfile(stage,folders{g},'*.png'),dest,'f');
        assert(ok,'%s',msg);
    end
    [ok,msg] = movefile(fullfile(stage,'image_database.mat'),db_file,'f');
    assert(ok,'%s',msg);
    rmdir(stage,'s');
catch ME
    fprintf(2,'Run 0.1 stopped. Inspect temporary folder: %s\n',stage);
    rethrow(ME);
end
fprintf('\nRUN 0.1 COMPLETE: %d images\nDatabase: %s\n',N,db_file);
