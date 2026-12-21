%% 01 | EDIT PARAMETER SUBJECT
% FoodFaceStim V11.3 | run_setting_07_face_noise.m
% Face | One run for conversion, inversion, noise, QC and cartoon order.
if exist('pendingBlockFile','var')
    error('Unsaved block in %s. Run its section 04 before starting another script.',pendingBlockFile);
end
clear; clc; setting_path();
stepFile = 'run_setting_07_face_noise';
% No subject needed. Shared practice uses a fixed seed.

%% 02 | EDIT PARAMETER SETTING PROGRAM
assert(exist('stepFile','var') && strcmp(stepFile,'run_setting_07_face_noise'),'Run section 01 in this file first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
clear configuredStep;
picture_set='demo'; % practice | use | both | demo
% Run run_setting_03_face_rename for each set before this script.
if ispc, python_cmd='py -3'; else, python_cmd='python3'; end
operations={'convert','invert','noise','check'}; % Or select a single operation
make_practice_order=true; % Only applies if practice is selected
seed=2026;
configuredStep=stepFile;

%% 03 | CODE EXPERIMENT
assert(exist('configuredStep','var') && strcmp(configuredStep,'run_setting_07_face_noise'),'Run sections 01 and 02 first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
try
    root=setting_path();
    switch picture_set
        case 'practice', sets={'face_practice'};
        case 'use', sets={'face_use'};
        case 'demo', sets={'face_demo'};
        case 'both', sets={'face_practice','face_use'};
        otherwise, error('Select practice, use, demo or both.');
    end
    assert(iscell(operations) && all(ismember(operations,{'convert','invert','noise','check'})));
    for item=sets
        job=struct('base',fullfile(root,'picture',item{1}),'set',item{1}(6:end));
        plan=[tempname '.json'];
        report=ffs_face_import(python_cmd,'scan',plan,job);
        if isfile(plan), delete(plan); end
        assert(isfield(report,'verified') && report.verified, ...
            'Run run_setting_03_face_rename for %s first. %s',item{1},report.message);
    end
    for k=1:numel(operations)
        fprintf('FACE | %s | %s\n',picture_set,operations{k});
        ffs_face(operations{k},sets);
    end
    saveOrder=make_practice_order && any(strcmp(sets,'face_practice'));
    if saveOrder
        mode='control'; C=12;
        [practice,catalog]=ffs_face('orders',root,0,seed,true);
        prFile=fullfile(root,'data','face_cartoon_spiral_order.mat');
    end
    stepReady=true;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

%% 04 | SAVE
assert(exist('stepReady','var') && stepReady && strcmp(stepFile,'run_setting_07_face_noise'),'No successful section 03 for this file.');
try
    if saveOrder
        if ~isfolder(fileparts(prFile)), mkdir(fileparts(prFile)); end
        if isfile(prFile)
            old=load(prFile);
            assert(isequal(old.practice,practice) && isequal(old.catalog,catalog),'Practice order differs. Review existing order.');
            fprintf('Existing order retained.\n');
        else
            save(prFile,'practice','catalog','seed','C','mode');
        end
        fprintf('Practice ready: %s\n',prFile);
    else
        fprintf('Image operations complete. No practice order requested.\n');
    end
    stepReady=false;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

%% 05 | FUNCTION
% See ffs_face.m for image operations and schedule generation.
