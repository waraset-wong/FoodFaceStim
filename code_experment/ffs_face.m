% FoodFaceStim V11.4 | HELPER | ffs_face.m | Do not run directly
function varargout=ffs_face(action,varargin)
switch action
    case 'catalog', fn=@face_catalog;
    case 'convert', fn=@convert_images;
    case 'invert', fn=@invert_images;
    case 'noise', fn=@noise_images;
    case 'check', fn=@verify_images;
    case 'orders', fn=@build_orders;
    otherwise, error('Unknown Face action: %s',action);
end
if nargout==0, fn(varargin{:}); else, [varargout{1:nargout}]=fn(varargin{:}); end
end

function [orders,catalog]=build_orders(root,subNum,seed,isPr)
% Shared planner. No files written here.
mode='control'; C=12;
if isPr, setName='face_practice'; else, setName=ffs('face_set',subNum); end
t=face_catalog(root,setName);
previous=rng; restore=onCleanup(@()rng(previous));
catalog=t;
rel=fullfile('picture',setName);
upright=fullfile(rel,'upright',t.stem+".png");
inverted=fullfile(rel,'inverted',t.stem+"_inv.png");
noise=fullfile(rel,'noise',t.stem+"_noise.png");
assert(all(isfile(fullfile(root,upright))) && all(isfile(fullfile(root,inverted))),'Run run_setting_07_face_noise for %s',setName);
if C==12, assert(all(isfile(fullfile(root,noise))),'Missing noise images'); end
rng(seed+double(~isPr)*subNum,'twister');
strata=t.gender;
if isPr
    % Two random ID subsets for coverage only, never stored as gender.
    allIDs=unique(t.identity); subset=allIDs(randperm(10,5));
    strata=1+ismember(t.identity,subset);
end
pool=cell(3,2); cursor=zeros(3,2);
for g=1:2
    group=unique(t.identity(strata==g)); group=group(randperm(numel(group)));
    if ~isPr && numel(group)<10, warning('Fewer than 10 identities for gender %d. Repetition within block.',g); end
    for e=1:3
        names=circshift(group,-2*(e-1));
        ix=find(strata==g & t.emotion==e);
        [ok,loc]=ismember(names,t.identity(ix)); assert(all(ok));
        pool{e,g}=ix(loc);
    end
end
for day=2:3
    donor=ffs_pair(t.emotion,seed+subNum+day*100000);
    total=zeros(C,2);
    for k=1:(20-19*isPr)
        q=struct(); q.subNum=subNum; q.day=day; q.mode=mode; q.picture_set=setName;
        if ~isPr && subNum==999, q.is_test_subject=true; end
        q.session=ceil(k/10); q.block=mod(k-1,10)+1;
        q.n_session=2; q.n_block=10; q.n_block_per_session=10; q.n_trial=60; q.trial=1:60;
        if isPr
            q.picture_set='practice'; q.subNum=0; q.session=0; q.block=0; q.n_session=1; q.n_block=1; q.n_block_per_session=1;
        end
        cond=repmat(1:C,1,60/C); gender=zeros(1,60); ids=gender;
        for j=1:60
            c=cond(j); r=ceil(j/C); e=ceil(c/(C/3));
            g=1+mod(c+r+k+day,2); gender(j)=g;
            a=pool{e,g}; ids(j)=a(1+mod(cursor(e,g),numel(a))); cursor(e,g)=cursor(e,g)+1;
        end
        if isPr
            z=[];
            for j=0:4, z=[z 12*j+randperm(12)]; end
        else
            for e=1:3
                for g=1:2
                    idx=find(ceil(cond/(C/3))==e & gender==g);
                    ids(idx)=ids(idx(randperm(numel(idx))));
                end
            end
            z=randperm(60);
        end
        ids=ids(z); q.condition=cond(z); q.gender=reshape(t.gender(ids),1,[]); q.image_global_id=ids;
        q.identity=reshape(t.identity(ids),1,[]);
        q.emotion=ceil(q.condition/(C/3)); q.position_right_left=1+mod(q.condition-1,2);
        assert(isequal(q.emotion,reshape(t.emotion(ids),1,[])) && isequal(q.gender,reshape(t.gender(ids),1,[])));
        q.image_path=reshape(upright(ids),1,[]); q.target_deg=zeros(1,60);
        q.target_deg=180*mod(floor((q.condition-1)/2),2);
        invertedMask=q.target_deg==180; q.image_path(invertedMask)=reshape(inverted(ids(invertedMask)),1,[]);
        q.noise_source_id=reshape(donor(ids),1,[]);
        q.other_path=reshape(noise(q.noise_source_id),1,[]); q.other_deg=zeros(1,60);
        assert(sum(invertedMask)==30 && sum(q.position_right_left==1)==30);
        q.trigger=100+q.condition;
        if isPr
            assert(all(q.gender==0) && all(accumarray(q.condition(:),1,[C 1])==60/C));
            q.practice_source='cartoon';
        else
            counts=accumarray([q.condition(:) q.gender(:)],1,[C 2]);
            assert(all(sum(counts,2)==60/C) && all(sum(counts)==30) && all(abs(diff(counts,1,2))<=1));
        end
        if isPr
            assert(numel(unique(q.identity(1:12)))==10 && all(accumarray(ids(:),1,[30 1])==2));
            practice(day-1)=q;
        else
            blocks(k)=q; total=total+counts;
            if mod(k,10)==0, assert(all(total(:)==300/C)); total(:)=0; end
        end
    end

    if ~isPr, orders{day-1}=blocks; end
end
if isPr, orders=practice; end
end

% Install the verified run_setting_03_face_rename output without re-resizing.
function convert_images(sets)
if nargin==0, sets={'face_practice','face_use'}; end
root=ffs('root');
for s=sets
    d=fullfile(root,'picture',s{1});
    t=face_catalog(root,s{1});
    src=fullfile(d,'prepared');
    ref=readtable(fullfile(src,'mapping.csv'),'TextType','string');
    assert(isequal(ref.source,t.source) && isequal(ref.stem,t.stem) && ...
        isequal(ref.emotion,t.emotion) && isequal(ref.gender,t.gender),'Face catalog mismatch');
    for i=1:height(t)
        y=imread(fullfile(src,'upright',t.stem(i)+".png"));
        assert(isa(y,'uint8') && size(y,1)==1000 && size(y,2)==1000);
        face_write(fullfile(d,'upright',t.stem(i)+".png"),y);
    end
    writetable(t,fullfile(d,'catalog_spiral.csv'));
    fprintf('%s: %d identities, %d images\n',s{1},height(t)/3,height(t));
end

end

% True 180 degree rotation, no interpolation.
function invert_images(sets)
if nargin==0, sets={'face_practice','face_use'}; end
root=ffs('root');
for s=sets
    d=fullfile(root,'picture',s{1}); t=face_catalog(root,s{1});
    for i=1:height(t)
        x=imread(fullfile(d,'upright',t.stem(i)+".png"));
        face_write(fullfile(d,'inverted',t.stem(i)+"_inv.png"),rot90(x,2));
    end
    fprintf('Inverted %d images in %s\n',height(t),s{1});
end

end

% Same spiral and hierarchical scrambling as Food.
function noise_images(sets)
if nargin==0, sets={'face_practice','face_use'}; end
root=ffs('root'); seed=2026;
for s=sets
    d=fullfile(root,'picture',s{1}); t=face_catalog(root,s{1});
    noise_seed=seed+(1:height(t));
    stage=tempname(d); mkdir(stage); meta=[tempname(d) '.mat'];
    try
        for i=1:height(t)
            x=imread(fullfile(d,'upright',t.stem(i)+".png"));
            face_write(fullfile(stage,t.stem(i)+"_noise.png"),ffs_spiral(x,noise_seed(i)));
        end
        save(meta,'t','seed','noise_seed');
        publish_noise(d,stage,meta,fullfile(d,'noise_spiral_map.mat'),true);
    catch ME
        if isfolder(stage), rmdir(stage,'s'); end
        if isfile(meta), delete(meta); end
        rethrow(ME);
    end
    fprintf('Created/verified %d noise images in %s\n',height(t),s{1});
end

end

% Check all generated pairs without opening a PTB window.
function verify_images(sets)
if nargin==0, sets={'face_practice','face_use'}; end
root=ffs('root');
for s=sets
    d=fullfile(root,'picture',s{1}); t=face_catalog(root,s{1});
    a=load(fullfile(d,'noise_spiral_map.mat'));
    assert(isequal(t,a.t),'Noise catalog mismatch');
    if strcmp(s{1},'face_practice'), practiceIDs=t.identity;
    elseif exist('practiceIDs','var'), assert(isempty(intersect(practiceIDs,t.identity)),'ID overlap'); end
    for i=1:height(t)
        n=t.stem(i);
        u=imread(fullfile(d,'upright',n+".png"));
        v=imread(fullfile(d,'inverted',n+"_inv.png"));
        w=imread(fullfile(d,'noise',n+"_noise.png"));
        assert(size(u,1)==1000 && size(u,2)==1000 && isequal(v,rot90(u,2)),'Rotation mismatch: %s',n);
        assert(isequal(w,ffs_spiral(u,a.noise_seed(i))),'Noise mismatch: %s',n);
    end
    fprintf('PASS %s | %d identities, %d triples\n',s{1},height(t)/3,height(t));
end

end

function t=face_catalog(root,setName)
assert(ismember(string(setName),["face_use","face_practice","face_demo"]));
d=fullfile(root,'picture',setName,'original');
a=dir(d); a=a(~[a.isdir]); a=a(~cellfun('isempty',regexpi({a.name},'\.(png|jpe?g|bmp|tiff?)$')));
assert(~isempty(a),'No face images in %s',d);
N=numel(a); id=strings(N,1); gender=zeros(N,1); emotion=gender; stem=id;
for k=1:N
    [~,n]=fileparts(a(k).name);
    if strcmp(setName,'face_practice')
        v=regexpi(n,'^(10|[1-9])_(happy|neutral|angry)$','tokens','once');
        assert(~isempty(v),'Cartoon practice only: expected 1_happy.jpeg to 10_angry.jpeg. Unexpected %s',a(k).name);
        id(k)=sprintf('C%02d',str2double(v{1}));
        emotion(k)=find(strcmpi(v{2},{'happy','neutral','angry'}));
        stem(k)=lower(string(n)); % gender stays 0 (unrecorded)
        continue
    end
    v=regexp(upper(n),'^(P?[0-9]+)([MF])_(HA|NE|AN)_C$','tokens','once');
    assert(~isempty(v),'Invalid file %s. Example 01F_HA_C.png or P01F_HA_C.png',a(k).name);
    id(k)=string(v{1})+string(v{2}); gender(k)=1+strcmp(v{2},'F');
    emotion(k)=find(strcmp(v{3},{'HA','NE','AN'})); stem(k)=upper(n);
end
assert(numel(unique(stem))==N,'Duplicate identity and emotion in %s',d);
ids=unique(id);
assert(N==3*numel(ids),'Every ID needs HA, NE and AN in %s',d);
if strcmp(setName,'face_practice')
    assert(N==30 && numel(ids)==10,'Need 10 cartoons, each with happy, neutral and angry');
else
    assert(all(ismember([1 2],gender)),'Both genders required');
end
t=table(id,gender,emotion,stem,string({a.name})','VariableNames',{'identity','gender','emotion','stem','source'});
t=sortrows(t,{'identity','emotion'});
[~,~,number]=unique(t.identity);
labels=["positive","neutral","negative"];
for j=1:height(t)
    t.stem(j)=compose("face_%03d_",number(j))+labels(t.emotion(j));
end
end

function face_write(path,im)
% Never silently replace prepared stimuli.
if isfile(path)
    assert(isequal(imread(path),im),'Conflicting stimulus: %s. Archive existing outputs before changing stimuli.',path); return
end
if ~isfolder(fileparts(path)), mkdir(fileparts(path)); end
tmp=[tempname(fileparts(path)) '.png'];
imwrite(im,tmp);
assert(isequal(imread(tmp),im),'Readback failed: %s',tmp);
assert(~isfile(path)); [ok,msg]=movefile(tmp,path); assert(ok,'%s',msg);
end
