%% Check Food and Face outputs after rename. No subject or PTB needed.
if ispc, python_cmd='py -3'; else, python_cmd='python3'; end
checkFolder=fileparts(mfilename('fullpath'));
checkHelper=fullfile(checkFolder,'check_rename.py');
assert(isfile(checkHelper),'Copy check_rename.py beside run_setting_04_check_rename.m.');
[checkStatus,checkLog]=system(sprintf('%s -X utf8 -u "%s" "%s"',python_cmd,checkHelper,fileparts(checkFolder)),'-echo');
if checkStatus~=0
    error('Check Python and Pillow or report folder permissions. %s',checkLog)
end
