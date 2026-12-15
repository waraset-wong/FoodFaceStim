%% 01 | EDIT PARAMETER SUBJECT
% FoodFaceStim V11.4.2 | Reserve 999 for real-image equipment tests only
if exist('pendingBlockFile','var'), error('Save section 04 first'); end
clear; clc;
subNum=999;
%% 02 | EDIT PARAMETER SETTING PROGRAM
prepare_face=true;
install_food=false; % installs synthetic ratings and orders, no Food images required
seed=2026;
%% 03 | CODE EXPERIMENT
ready999=false;
assert(exist('subNum','var')==1 && isequal(subNum,999),'Run sections 01 and 02 first. This script requires subNum=999.');
clear ffs ffs_face
rehash
codeDir=fileparts(mfilename('fullpath'));
if isempty(codeDir), codeDir=fileparts(which('run0_5_shared_999')); end
assert(~isempty(codeDir),'Open code_experment and run the full script.');
for helperName={'ffs','ffs_face'}
    expectedFile=fullfile(codeDir,[helperName{1} '.m']);
    loadedFile=which(helperName{1});
    fprintf('[999] %s -> %s\n',helperName{1},loadedFile);
    if ~isfile(expectedFile) || ~strcmpi(loadedFile,expectedFile)
        error('Expected %s. Set Current Folder to %s and install the matching helpers there.',expectedFile,codeDir);
    end
end
assert(ffs('is_test',999),'Loaded %s does not classify 999 as TEST. Replace both helpers from the 999 package.',which('ffs'));
assert(~ffs('uses_demo',999),'Loaded %s selects demo images for 999. Update ffs.m.',which('ffs'));
assert(strcmp(ffs('face_set',999),'face_use'),'Expected face_use for 999. Check %s.',which('ffs'));
fprintf('[999] TEST | face_use | real images\n');
root=ffs('root'); dest=fullfile(root,'data','sub999');
marker=fullfile(dest,'real_image_test_999.mat');
if isfolder(dest) && ~isfile(marker)
    items=dir(fullfile(dest,'**','*'));
    assert(~any(~[items.isdir]),'Existing sub999 is not tagged as test. No files replaced.');
end
if isfile(marker)
    tag=load(marker); assert(tag.subNum==999 && tag.is_test_subject);
end
archive=fullfile(root,'code_experment','food_999_inputs.zip');
if install_food, assert(isfile(archive),'Missing food_999_inputs.zip'); end
if ~ffs('confirm',true,sprintf('TEST 999 | Real images | Face=%d | Synthetic Food Day 1=%d',prepare_face,install_food)), return; end
newFace=false;
if prepare_face
    dirs=cell(1,2); files=dirs;
    for day=2:3
        dirs{day-1}=fullfile(dest,'face',sprintf('day%d',day));
        files{day-1}=fullfile(dirs{day-1},'face_noise_order.mat');
    end
    missing=~cellfun(@isfile,files);
    if ~any(missing)
        fprintf('Existing face orders retained.\n');
    else
        for i=find(missing(:))'
            existing=dir(fullfile(dirs{i},'**','*'));
            assert(~any(~[existing.isdir]),'Missing order but day folder contains files. Review %s first.',dirs{i});
        end
        base=fullfile(root,'picture','face_use');
        for k={'original','upright','inverted','noise'}
            pathName=fullfile(base,k{1}); if ~isfolder(pathName), mkdir(pathName); end
        end
        t=ffs_face('catalog',root,'face_use');
        if ~all(isfile(fullfile(base,'upright',t.stem+".png"))), ffs_face('convert',{'face_use'}); end
        if ~all(isfile(fullfile(base,'inverted',t.stem+"_inv.png"))), ffs_face('invert',{'face_use'}); end
        if ~all(isfile(fullfile(base,'noise',t.stem+"_noise.png")))
            assert(~isfile(fullfile(base,'noise_map.mat')),'Existing noise map with missing files. Review before rebuilding.');
            ffs_face('noise',{'face_use'});
        end
        [orders,catalog]=ffs_face('orders',root,999,seed,false);
        for i=find(~missing(:))'
            old=load(files{i});
            assert(isequaln(old.blocks,orders{i}) && isequaln(old.catalog,catalog) && old.seed==seed,'Existing order differs. No order replaced.');
        end
        newFace=true;
        fprintf('Real Face | %d identities | 40 blocks ready\n',height(t)/3);
    end
end
ready999=true;
%% 04 | SAVE
assert(exist('ready999','var') && ready999 && subNum==999,'Run sections 01-03 first');
ready999=false;
if ~isfolder(dest), mkdir(dest); end
is_test_subject=true; mode='control'; C=12;
if ~isfile(marker), save(marker,'subNum','is_test_subject'); end
if newFace
    for i=find(missing(:))'
        if ~isfolder(dirs{i}), mkdir(dirs{i}); end
        blocks=orders{i}; assert(numel(blocks)==20 && ~isfile(files{i}));
        save(files{i},'blocks','catalog','seed','mode','C','is_test_subject');
    end
end
if prepare_face
    for i=1:2
        check=load(files{i});
        assert(strcmp(check.mode,'control') && check.C==12 && numel(check.blocks)==20 && ...
            all([check.blocks.subNum]==999) && all([check.blocks.day]==i+1) && ...
            all([check.blocks.n_trial]==60),'Invalid order in %s',files{i});
        fprintf('[PASS] Day %d | 20 blocks x 60 | %s\n',i+1,files{i});
    end
end
if install_food, installFood999(archive,dest); end
fprintf('TEST 999 | Ready. No Run4 responses generated.\n');
%% 05 | FUNCTION
function installFood999(archive,dest)
for d=1:3
    folder=fullfile(dest,sprintf('day%d',d));
    contents=dir(fullfile(folder,'**','*'));
    if any(~[contents.isdir]), fprintf('Food data present. Skipping all Food inputs.\n'); return; end
end
tmp=tempname; mkdir(tmp); clean=onCleanup(@()rmdir(tmp,'s'));
unzip(archive,tmp);
assert(numel(dir(fullfile(tmp,'day1','day1_block*.mat')))==16);
for d=2:3
    D=load(fullfile(tmp,sprintf('day%d',d),sprintf('day%d_experiment_order_sbj_999.mat',d)));
    assert(D.design.subNum==999 && D.design.day==d && numel(D.blocks)==20);
end
for d=1:3
    dayName=sprintf('day%d',d);
    [ok,msg]=copyfile(fullfile(tmp,dayName),fullfile(dest,dayName)); assert(ok,'%s',msg);
end
fprintf('Food 999 | Synthetic ratings and real-image paths installed.\n');
end
