%% 01 | EDIT PARAMETER SUBJECT
% FoodFaceStim V11.3 | Install test fixtures only. Existing subjects are skipped.
if exist('pendingBlockFile','var'), error('Save pending block first'); end
clear; clc;
subNum=1000:1010;
%% 02 | EDIT PARAMETER SETTING PROGRAM
install_demo_images=true;
preview_only=false; % true lists destinations without writing anything
%% 03 | CODE EXPERIMENT
installReady=false;
root=ffs('root');
assert(isvector(subNum) && ~isempty(subNum) && all(ismember(subNum,1000:1010)),'Only bundled test subjects 1000..1010 allowed');
archive=fullfile(root,'code_experment','test_inputs.zip');
assert(isfile(archive),'Missing test_inputs.zip');
targets={};
if install_demo_images
    targets={fullfile('picture','food_demo'),fullfile('picture','face_demo')};
end
for id=unique(subNum(:))'
    targets{end+1}=fullfile('data',sprintf('sub%d',id));
end
for i=1:numel(targets)
    d=fullfile(root,targets{i});
    if occupied(d), status='SKIP existing'; else, status='INSTALL'; end
    fprintf('%s | %s\n',status,d);
end
if preview_only, return; end
installReady=ffs('confirm',true,sprintf('Install test fixtures in %s? Existing datasets will be skipped.',root));
if ~installReady, return; end
%% 04 | SAVE
assert(exist('installReady','var') && installReady,'Run 01-03 and confirm first');
installReady=false;
installTargets(root,archive,targets);
%% 05 | FUNCTION
function yes=occupied(d)
yes=isfile(d);
if isfolder(d)
    entries=dir(fullfile(d,'**','*'));
    yes=any(~[entries.isdir]);
end
end
function installTargets(root,archive,targets)
tmp=tempname; mkdir(tmp);
cleanup=onCleanup(@()rmdir(tmp,'s'));
unzip(archive,tmp);
for j=1:numel(targets)
    rel=targets{j}; src=fullfile(tmp,rel); dst=fullfile(root,rel);
    if occupied(dst), fprintf('SKIP existing | %s\n',dst); continue; end
    if ~isfolder(src)
        assert(any(strcmp(rel,{fullfile('data','sub1000'),fullfile('data','sub1006')})),'Incomplete archive: %s',rel);
        mkdir(src);
    end
    parent=fileparts(dst); if ~isfolder(parent), mkdir(parent); end
    [ok,msg]=copyfile(src,dst); assert(ok,'%s',msg);
    files=dir(fullfile(src,'**','*')); files=files(~[files.isdir]);
    for k=1:numel(files)
        from=fullfile(files(k).folder,files(k).name);
        to=fullfile(dst,from(numel(src)+2:end)); info=dir(to);
        assert(isscalar(info) && info.bytes==files(k).bytes,'Copy check failed: %s',to);
    end
    fprintf('INSTALLED | %s | %d files\n',dst,numel(files));
end
end
