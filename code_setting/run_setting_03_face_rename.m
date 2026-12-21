%% 01 | EDIT PARAMETER SUBJECT
% FoodFaceStim V11.9 | Face import only. No subject required.
if exist('pendingBlockFile','var'), error('Save the pending block first.'); end
clear; clc;
stepFile='run_setting_03_face_rename';

%% 02 | EDIT PARAMETER SETTING PROGRAM
assert(exist('stepFile','var') && strcmp(stepFile,'run_setting_03_face_rename'),'Run section 01 first.');
picture_set='demo'; % use / practice / demo
if ispc, python_cmd='py -3'; else, python_cmd='python3'; end % Windows. Alternative: 'python' or a quoted absolute python.exe path
% Use all three emotions together to preserve identity numbering.
configuredStep=stepFile;

%% 03 | CODE EXPERIMENT
assert(exist('configuredStep','var') && strcmp(configuredStep,'run_setting_03_face_rename'),'Run 01 and 02 first.');
assert(~exist('pendingBlockFile','var'),'Save previous block first.');
readyImport=false;
assert(any(strcmp(picture_set,{'use','practice','demo'})));
root=setting_path();
job=struct('base',fullfile(root,'picture',['face_' picture_set]),'set',picture_set);
planFile=[tempname '.json'];
report=ffs_face_import(python_cmd,'scan',planFile,job);
if isfield(report,'verified') && report.verified
    msgbox(report.message,'Already prepared'); return
end
disp(report.message);
if ~report.allowed
    errordlg([report.message newline 'See Command Window for details. No changes made.'],'Check files');
    return
end
readyImport=true;
%% 04 | SAVE
assert(exist('readyImport','var') && readyImport && strcmp(stepFile,'run_setting_03_face_rename'),'Run section 03 first.');
readyImport=false;
if strcmp(questdlg([report.message newline 'Create renamed copies in prepared/upright?'],'Face import','Convert','Cancel','Cancel'),'Convert')
    result=ffs_face_import(python_cmd,'apply',planFile,job);
    disp(result.message);
    msgbox(result.message,'Face import complete');
else
    fprintf('Cancelled. Source files unchanged.\n');
end
if isfile(planFile), delete(planFile); end

