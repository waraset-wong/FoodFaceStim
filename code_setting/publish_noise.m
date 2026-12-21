function publish_noise(base,stage,meta,db,allowReplace)
% Only switch after all staged files have passed readback.
target=fullfile(base,'noise');
assert(isfolder(stage) && isfile(meta),'Staged noise or metadata missing');
assert(allowReplace || ~isfile(db),'Database appeared while generating. Stop.');
archive=fullfile(base,'_noise_backup');
if ~isfolder(archive), mkdir(archive); end
backup=tempname(archive); mkdir(backup);
oldDir=fullfile(backup,'noise');
[~,n,e]=fileparts(db); oldDB=fullfile(backup,[n e]);
fprintf('Previous noise backup: %s\n',backup);
moved=false;
try
    if isfolder(target), relocate(target,oldDir); end
    if isfile(db), relocate(db,oldDB); end
    relocate(stage,target); moved=true;
    relocate(meta,db);
catch ME
    if moved, relocate(target,stage); end
    if isfolder(oldDir), relocate(oldDir,target); end
    if isfile(oldDB), relocate(oldDB,db); end
    rethrow(ME);
end
end
function relocate(src,dst)
assert(~isfolder(dst) && ~isfile(dst),'Unexpected destination: %s',dst);
[ok,msg]=movefile(src,dst); assert(ok,'%s',msg);
end
