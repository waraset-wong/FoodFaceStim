%% FoodFaceStim V3 | Setup folder system and shared practice order
clear; clc;
try % Catch runtime errors from settings, preparation, execution and saving.
%% 01 | EDIT PARAMETER SUBJECT
% Shared setup; no subject input.
%% 02 | EDIT PARAMETER SETTING PROGRAM
root=fileparts(mfilename('fullpath'));
sets={'demo','use','practice'}; versions={'main','noise'};
groups={'food_positive','food_neutral','food_negative','object_positive','object_neutral','object_negative'};
confirm_before_start = true; % Popup Start / Cancel
%% 03 | CODE EXPERIMENT
if ~ffs('confirm',confirm_before_start,sprintf('Setup picture folders | project=%s',root)), return; end
for i=1:numel(sets)
    for j=1:numel(versions)
        for k=1:numel(groups)
            folder=fullfile(root,'picture',sets{i},versions{j},groups{k});
            if ~isfolder(folder), [ok,msg]=mkdir(folder); assert(ok,'%s',msg); fprintf('[CREATED] %s\n',folder);
            else, fprintf('[EXISTS] %s\n',folder); end
        end
    end
end
%% 04 | SAVE
ffs('prepare_practice',root);
fprintf('Setup complete. Add original PNGs, then run Run 0.1 for each required picture set.\n');
catch ME_outer
    ffs_error_popup(ME_outer,'Setup folders');
    rethrow(ME_outer);
end

%% 05 | FUNCTION
% Shared helper: ffs.m (prepare_practice)
