%% 01 | EDIT PARAMETER SUBJECT
% FoodFaceStim V11.3 | tool_food_rename.m
% Food | Optional manual import for one group. Originals are backed up.
if exist('pendingBlockFile','var')
    error('Unsaved block in %s. Run its section 04 before starting another script.',pendingBlockFile);
end
clear; clc;
stepFile = 'tool_food_rename';
% Shared picture sets only.

%% 02 | EDIT PARAMETER SETTING PROGRAM
assert(exist('stepFile','var') && strcmp(stepFile,'tool_food_rename'),'Run section 01 in this file first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
clear configuredStep;
target_size_px=1000;
resize_mode='fit_pad';
pad_gray=128;
configuredStep=stepFile;

%% 03 | CODE EXPERIMENT
assert(exist('configuredStep','var') && strcmp(configuredStep,'tool_food_rename'),'Run sections 01 and 02 first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
try
    rename_picture_files(target_size_px,resize_mode,pad_gray);
    stepReady=true;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

%% 04 | SAVE
assert(exist('stepReady','var') && stepReady && strcmp(stepFile,'tool_food_rename'),'No successful section 03 for this file.');
try
    fprintf('Food import dialog closed. Changes are written during section 03 if confirmed.\n');
    stepReady=false;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

%% 05 | FUNCTION
function rename_picture_files(target_size_px,resize_mode,pad_gray)
% - Select one picture folder from a list.
% - Rename files to the pipeline format, e.g. practice_food_positive_001.png
% - Standardize image size to 1000 x 1000 px in the same step.
% - Keeps a backup of original files before replacing them.
%
% Recommended use:
%   1) Put original images into picture/food_<set>/main/<group>/
%   2) Run this function
%   3) Run run0_1_food_setting

clc;
try

% =====================================================
%  01 | EDIT PARAMETER SUBJECT
% ======================================================
% Not applicable: shared stimulus images only.

% =====================================================
%  02 | EDIT PARAMETER SETTING PROGRAM
% ======================================================
root = ffs('root');
picture_root = fullfile(root,'picture');

% Available folders in the pipeline
sets = {'demo','use','practice'};
groups = {'food_negative','food_neutral','food_positive', ...
          'object_negative','object_neutral','object_positive'};

default_set = 'practice';

keep_backup = true;             % Keep original files in a backup folder.

% Accepted source image types. Output will always be PNG.
valid_ext = {'.png','.jpg','.jpeg','.bmp','.tif','.tiff'};

% =====================================================
%  03 | CODE EXPERIMENT
% ======================================================
fprintf('\n========== RENAME + RESIZE PICTURE FILES ==========' );
fprintf('\nTarget size : %d x %d px\n', target_size_px, target_size_px);
fprintf('Resize mode : %s\n', resize_mode);

% Build one combined list so the user only selects one item.
options = cell(numel(sets) * numel(groups), 1);
meta = struct('setName',{},'groupName',{},'folder',{});
idx = 0;
for s = 1:numel(sets)
    for g = 1:numel(groups)
        idx = idx + 1;
        options{idx} = sprintf('%s  |  %s', sets{s}, groups{g});
        meta(idx).setName = sets{s}; %#ok<*AGROW>
        meta(idx).groupName = groups{g};
        meta(idx).folder = fullfile(picture_root, ['food_' sets{s}], 'main', groups{g});
    end
end

initial_index = find(startsWith(options, [default_set '  |']), 1);
if isempty(initial_index), initial_index = 1; end

[i,ok] = listdlg( ...
    'PromptString','Select ONE folder to rename and resize:', ...
    'SelectionMode','single', ...
    'ListString',options, ...
    'InitialValue',initial_index, ...
    'ListSize',[360 300]);

if ~ok
    fprintf('Cancelled.\n');
    return;
end

setName   = meta(i).setName;
groupName = meta(i).groupName;
folder    = meta(i).folder;
setDir    = fullfile(picture_root, ['food_' setName]);

assert(isfolder(folder), 'Folder not found: %s', folder);
assert(~isfile(fullfile(setDir,'image_database.mat')), ...
    'Image database exists. Do not rename/resize a prepared stimulus set.');

noise = dir(fullfile(setDir,'noise','**','*'));
noise = noise(~[noise.isdir]);
noise_names = {noise.name};
noise_png = ~cellfun('isempty', regexpi(noise_names, '\.png$', 'once'));
assert(~any(noise_png), ...
    'Noise images already exist. Do not rename/resize a prepared stimulus set.');

% Read files from the selected folder.
files = dir(folder);
files = files(~[files.isdir]);
all_names = {files.name};
keep = false(size(all_names));
for k = 1:numel(all_names)
    [~,~,ext] = fileparts(all_names{k});
    keep(k) = any(strcmpi(ext, valid_ext));
end
names = all_names(keep);
assert(~isempty(names), 'No supported image files found in: %s', folder);

% Natural sort so image2 comes before image10.
keys = cellfun(@natural_key, names, 'UniformOutput', false);
[~,order] = sort(keys);
names = names(order);

N = numel(names);
newNames = cell(1,N);
for k = 1:N
    newNames{k} = sprintf('%s_%s_%03d.png', setName, groupName, k);
end

fprintf('Selected folder : %s\n', folder);
fprintf('Input images    : %d\n', N);

n_need_rename = 0;
n_need_resize = 0;
for k = 1:N
    src = fullfile(folder, names{k});
    info = imfinfo(src);
    if ~strcmpi(names{k}, newNames{k})
        n_need_rename = n_need_rename + 1;
    end
    if info(1).Width ~= target_size_px || info(1).Height ~= target_size_px
        n_need_resize = n_need_resize + 1;
    end
end

for k = 1:N
    fprintf('%s --> %s\n', names{k}, newNames{k});
end

if n_need_rename == 0 && n_need_resize == 0
    fprintf('Already correctly named and already %d x %d px.\n', target_size_px, target_size_px);
    return;
end

preview = sprintf([ ...
    'Folder:\n%s\n\n' ...
    'Images: %d\n' ...
    'Need rename: %d\n' ...
    'Need resize: %d\n\n' ...
    'Example:\n%s -> %s\n%s -> %s\n\n' ...
    'Output will be PNG, %d x %d px.'], ...
    folder, N, n_need_rename, n_need_resize, ...
    names{1}, newNames{1}, names{end}, newNames{end}, ...
    target_size_px, target_size_px);

choice = questdlg(preview, 'Confirm rename + resize', 'Process', 'Cancel', 'Cancel');
if ~strcmp(choice, 'Process')
    fprintf('Cancelled. No changes.\n');
    return;
end

% =====================================================
%  04 | SAVE / PROCESS
% ======================================================
% Strategy:
%   1) Read each image, standardize size, write processed PNG to temp/new/
%   2) Move original files to a backup folder
%   3) Move processed files into the selected folder
% This avoids overwrite collisions and keeps original files safe.

timestamp = datestr(now, 'yyyymmdd_HHMMSS');
workRoot = fullfile(folder, ['__rename_resize_work_' timestamp]);
newRoot = fullfile(workRoot, 'new');
backupRoot = fullfile(workRoot, 'backup_originals');
[ok,msg] = mkdir(newRoot); assert(ok, '%s', msg);
[ok,msg] = mkdir(backupRoot); assert(ok, '%s', msg);

fprintf('\nProcessing images...\n');

try
    % Step 1: Create processed images in a temporary folder.
    for k = 1:N
        src = fullfile(folder, names{k});
        [img, alpha] = read_any_image(src);
        img2 = standardize_image_size(img, target_size_px, resize_mode, pad_gray);

        if ~isempty(alpha)
            alpha2 = standardize_image_size(alpha, target_size_px, resize_mode, 0);
            alpha2 = uint8(alpha2);
            imwrite(img2, fullfile(newRoot, newNames{k}), 'png', 'Alpha', alpha2);
        else
            imwrite(img2, fullfile(newRoot, newNames{k}), 'png');
        end

        fprintf('[%03d/%03d] Prepared -> %s\n', k, N, newNames{k});
    end

    % Step 2: Move originals to backup.
    fprintf('\nCreating backup...\n');
    for k = 1:N
        checked_move(fullfile(folder, names{k}), fullfile(backupRoot, names{k}));
    end

    % Step 3: Publish processed files.
    fprintf('Publishing processed files...\n');
    for k = 1:N
        checked_move(fullfile(newRoot, newNames{k}), fullfile(folder, newNames{k}));
        fprintf('[RENAMED+RESIZED] %s -> %s\n', names{k}, newNames{k});
    end

    % Cleanup or keep backup depending on setting.
    if keep_backup
        if exist(newRoot, 'dir'), rmdir(newRoot, 's'); end
        fprintf('\nBackup kept at:\n%s\n', backupRoot);
        fprintf('Temporary work folder kept at:\n%s\n', workRoot);
    else
        if exist(workRoot, 'dir'), rmdir(workRoot, 's'); end
        fprintf('\nTemporary files removed.\n');
    end

catch ME
    fprintf('\n[ERROR] Processing failed: %s\n', ME.message);
    fprintf('Original files should still be available in either the source folder or backup folder.\n');
    rethrow(ME);
end

fprintf('========== DONE: %d IMAGES ==========' , N);
fprintf('\n');

% =====================================================
%  05 | FUNCTION
% ======================================================
catch ME_outer
    ffs('error_popup',ME_outer,'Rename + resize');
    rethrow(ME_outer);
end

end

function key = natural_key(name)
% Create a sortable text key with natural number order.
parts = regexp(lower(name), '\d+|\D+', 'match');
for j = 1:numel(parts)
    if all(isstrprop(parts{j}, 'digit'))
        s = regexprep(parts{j}, '^0+(?=\d)', '');
        if isempty(s), s = '0'; end
        parts{j} = sprintf('%010d_%s', numel(s), s);
    end
end
key = [parts{:} '|' lower(name)];
end

function checked_move(src, dst)
assert(~isfile(dst) && ~isfolder(dst), 'Destination exists: %s', dst);
[ok,msg] = movefile(src, dst);
assert(ok, '%s', msg);
end

function [img, alpha] = read_any_image(src)
% Read RGB/grayscale images. Preserve alpha channel when available.
alpha = [];
[img, ~, a] = imread(src);
if ~isempty(a)
    alpha = a;
end
if ndims(img) == 2
    img = repmat(img, [1 1 3]);
end
if isa(img, 'logical')
    img = uint8(img) * 255;
end
end

function out = standardize_image_size(img, target_size_px, resize_mode, pad_gray)
% Convert image to target_size_px x target_size_px.
% resize_mode:
%   'fit_pad'  = preserve aspect ratio, fit inside square, pad remaining area.
%   'stretch'  = direct resize to square.

H = size(img,1);
W = size(img,2);
C = size(img,3);

if H == target_size_px && W == target_size_px
    out = img;
    return;
end

switch lower(resize_mode)
    case 'stretch'
        out = imresize(img, [target_size_px target_size_px], 'bicubic');

    case 'fit_pad'
        scale = min(target_size_px / H, target_size_px / W);
        newH = max(1, round(H * scale));
        newW = max(1, round(W * scale));
        resized = imresize(img, [newH newW], 'bicubic');

        if isfloat(resized)
            canvas = ones(target_size_px, target_size_px, C, 'like', resized) * (double(pad_gray) / 255);
        else
            canvas = cast(ones(target_size_px, target_size_px, C) * pad_gray, 'like', resized);
        end

        r0 = floor((target_size_px - newH) / 2) + 1;
        c0 = floor((target_size_px - newW) / 2) + 1;
        canvas(r0:r0+newH-1, c0:c0+newW-1, :) = resized;
        out = canvas;

    otherwise
        error('Unknown resize_mode: %s', resize_mode);
end

% Ensure output is suitable for PNG writing.
if isfloat(out)
    out = im2uint8(out);
end
end
