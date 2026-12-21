%% 01 | EDIT PARAMETER SUBJECT
% FoodFaceStim V11.3 | run_setting_01_shared_setup.m
% Shared | Create folders and optionally copy legacy pictures.
if exist('pendingBlockFile','var')
    error('Unsaved block in %s. Run its section 04 before starting another script.',pendingBlockFile);
end
clear; clc; setting_path();
stepFile = 'run_setting_01_shared_setup';
% Shared setup; no subject input.

%% 02 | EDIT PARAMETER SETTING PROGRAM
assert(exist('stepFile','var') && strcmp(stepFile,'run_setting_01_shared_setup'),'Run section 01 in this file first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
clear configuredStep;
root=setting_path();
sets={'demo','use','practice'}; versions={'main','noise'};
groups={'food_positive','food_neutral','food_negative','object_positive','object_neutral','object_negative'};
confirm_before_start = true; % Popup Start / Cancel
copy_legacy=true;
configuredStep=stepFile;

%% 03 | CODE EXPERIMENT
assert(exist('configuredStep','var') && strcmp(configuredStep,'run_setting_01_shared_setup'),'Run sections 01 and 02 first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
try
    if ~ffs('confirm',confirm_before_start,sprintf('Setup picture folders | project=%s',root)), return; end
    if copy_legacy, ffs('migrate',root); end
    for t={'face_use','face_practice','face_demo'}
        for v={'original','upright','inverted','noise'}
            d=fullfile(root,'picture',t{1},v{1});
            if ~isfolder(d), mkdir(d); end
        end
    end
    for i=1:numel(sets)
        for j=1:numel(versions)
            for k=1:numel(groups)
                folder=fullfile(root,'picture',['food_' sets{i}],versions{j},groups{k});
                if ~isfolder(folder), [ok,msg]=mkdir(folder); assert(ok,'%s',msg); fprintf('[CREATED] %s\n',folder);
                else, fprintf('[EXISTS] %s\n',folder); end
            end
        end
    end
    stepReady=true;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

%% 04 | SAVE
assert(exist('stepReady','var') && stepReady && strcmp(stepFile,'run_setting_01_shared_setup'),'No successful section 03 for this file.');
try
    ffs('prepare_practice',root);
    fprintf('Setup complete. Original folders retained.\n');
    stepReady=false;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

%% 05 | FUNCTION

% Shared functions are in ffs.m. No local functions required.
