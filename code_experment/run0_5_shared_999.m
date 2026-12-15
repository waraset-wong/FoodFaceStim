%% 01 | EDIT PARAMETER SUBJECT
% FoodFaceStim V11.4 | Reserve 999 for real-image equipment tests only
if exist('pendingBlockFile','var'), error('Save section 04 first'); end
clear; clc;
subNum=999;
%% 02 | EDIT PARAMETER SETTING PROGRAM
prepare_face=true;
install_food=true; % installs synthetic ratings and orders, no Food images required
seed=2026;
%% 03 | CODE EXPERIMENT
ready999=false;
assert(subNum==999 && ffs('is_test',999) && ~ffs('uses_demo',999));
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
    if all(cellfun(@isfile,files))
        fprintf('Existing face orders retained.\n');
    else
        assert(~any(cellfun(@isfile,files)) && isempty(dir(fullfile(dest,'face','**','*block*.mat'))),'Partial face data detected. No order replaced.');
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
    for i=1:2
        if ~isfolder(dirs{i}), mkdir(dirs{i}); end
        blocks=orders{i}; assert(numel(blocks)==20 && ~isfile(files{i}));
        save(files{i},'blocks','catalog','seed','mode','C','is_test_subject');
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
