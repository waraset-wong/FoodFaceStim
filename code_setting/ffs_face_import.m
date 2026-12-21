function out=ffs_face_import(cmd,action,plan,job)
helper=fullfile(fileparts(mfilename('fullpath')),'face_import.py');
assert(isfile(helper),'Missing face_import.py');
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
