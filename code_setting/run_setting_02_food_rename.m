%% 01 | EDIT PARAMETER SUBJECT
% FoodFaceStim V11.9 | Food import only. No subject required.
if exist('pendingBlockFile','var'), error('Save the pending block first.'); end
clear; clc;
stepFile='run_setting_02_food_rename';

%% 02 | EDIT PARAMETER SETTING PROGRAM
assert(exist('stepFile','var') && strcmp(stepFile,'run_setting_02_food_rename'),'Run section 01 first.');
picture_set='practice'; % use / practice / demo
python_cmd='py -3'; % Windows. Alternative: 'python' or a quoted absolute python.exe path
target_size_px=1000;
pad_gray=128;
configuredStep=stepFile;

%% 03 | CODE EXPERIMENT
assert(exist('configuredStep','var') && strcmp(configuredStep,'run_setting_02_food_rename'),'Run 01 and 02 first.');
assert(~exist('pendingBlockFile','var'),'Save previous block first.');
readyImport=false;
assert(any(strcmp(picture_set,{'use','practice','demo'})));
groups={'food_positive','food_neutral','food_negative','object_positive','object_neutral','object_negative'};
[idx,ok]=listdlg('PromptString',['Check food_' picture_set ' / main'],'ListString',[{'ALL 6 GROUPS'},groups],...
    'SelectionMode','single','ListSize',[330 200]);
if ~ok, return; end
if idx>1, groups=groups(idx-1); end
root=setting_path();
helper=fullfile(root,'code_setting','food_import.py');
assert(isfile(helper),'Place food_import.py next to run_setting_02_food_rename.m');
job=struct('base',fullfile(root,'picture',['food_' picture_set]),'set',picture_set,...
    'groups',{groups},'size',target_size_px,'gray',pad_gray);
planFile=[tempname '.json'];
fprintf('Checking all files. Please wait...\n');
report=importCall(python_cmd,helper,'scan',planFile,job);
disp(report.message);
if ~report.allowed
    errordlg([report.message newline 'See Command Window for details. No changes made.'],'Check files');
    return
end
readyImport=true;
%% 04 | SAVE
assert(exist('readyImport','var') && readyImport && strcmp(stepFile,'run_setting_02_food_rename'),'Run section 03 first.');
readyImport=false;
if strcmp(questdlg([report.message newline 'Back up originals and convert now?'],'Food import','Convert','Cancel','Cancel'),'Convert')
    result=importCall(python_cmd,helper,'apply',planFile,job);
    disp(result.message);
    msgbox(result.message,'Food import complete');
else
    fprintf('Cancelled. Source files unchanged.\n');
end
if isfile(planFile), delete(planFile); end

%% 05 | FUNCTION
function out=importCall(cmd,helper,action,plan,job)
request=[tempname '.json']; response=[tempname '.json'];
cleanup=onCleanup(@()cleanTemp({request,response}));
fid=fopen(request,'w','n','UTF-8'); assert(fid>=0,'Cannot write temp request.');
fprintf(fid,'%s',jsonencode(job)); fclose(fid);
[status,msg]=system(sprintf('%s -X utf8 "%s" %s "%s" "%s" "%s"',cmd,helper,action,request,plan,response),'-echo');
if ~isfile(response)
    error('Check python_cmd and install Pillow 11.3 or newer. %s',msg);
end
fid=fopen(response,'r','n','UTF-8'); assert(fid>=0);
out=jsondecode(fscanf(fid,'%c')); fclose(fid);
if status~=0, error('%s',out.message); end
end
function cleanTemp(paths)
for k=1:numel(paths)
    if isfile(paths{k}), delete(paths{k}); end
end
end
