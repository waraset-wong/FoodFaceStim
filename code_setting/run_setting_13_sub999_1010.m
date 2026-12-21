function outputRoot=run_setting_13_sub999_1010(ids)
% V3.1 | Build a separate copy of the GitHub test layout, never overwrite data.
if nargin==0, ids=999:1010; end
assert(isnumeric(ids) && isvector(ids) && ~isempty(ids) && all(ismember(ids,999:1010)));
ids=unique(ids(:)');
root=setting_path(); here=fullfile(fileparts(mfilename('fullpath')),'private');
assert(strcmpi(root,ffs('root')),'Check MATLAB path');
old=rng; restore=onCleanup(@()rng(old));
layout=splitlines(strtrim(string(fileread(fullfile(here,'layout.txt')))));
parent=fullfile(root,'simulation_v31');
if ~isfolder(parent), mkdir(parent); end
outputRoot=tempname(parent); mkdir(outputRoot); mkdir(fullfile(outputRoot,'data'));
fprintf('SIMULATION ONLY | %s\n',outputRoot);
expected=0;
for id=ids
    name=sprintf('sub%d',id); src=fullfile(here,'fixtures',name);
    dest=fullfile(outputRoot,'data',name); mkdir(dest);
    rng(id,'twister'); fprintf('Preparing %s ...\n',name);
    if isfolder(fullfile(src,'day1'))
        createDay1(root,src,dest,id);
        if id==1001
            p=ffs('get_practice',root,1,12); p.subNum=id; p.block=0;
            p.practice_mode=true; p.simulated=true; p.is_test_subject=true; p.completed_block=true;
            p.completed_trial=true(1,12); p.response_food_object_unsure=p.image_type_food_object;
            p.response_food_object_unsure(1)=3; p.response_food_object_unsure(2)=3-p.image_type_food_object(2);
            p.response_correct_incorrect_unsure=[3 2 ones(1,10)];
            p.rt_categorization=.3+.6*rand(1,12);
            p.rate_appealing=[NaN NaN randi(9,1,10)-5]; p.rt_appealing=[NaN NaN .3+rand(1,10)];
            p.actual_stim_duration=.3*ones(1,12); p.missed_flip=zeros(1,12);
            p.rate1=zeros(1,4); p.rate2=zeros(1,4); p=ffs('label_day',p,1);
            save(fullfile(dest,'day1','day1_practice.mat'),'p');
        end
        if ~ismember(id,[1000 1001])
            fixture_run2_food_select(id,outputRoot);
            if id~=1002
                fixture_run3_food_blocks(id,outputRoot);
                checkOrders(dest,src,id,false);
            end
        end
    end
    if isfile(fullfile(src,'face_seed.mat'))
        fixture_run3_face_blocks(id,outputRoot);
        checkOrders(dest,src,id,true);
    end
    if id==999
        subNum=id; is_test_subject=true; test_real_images=true; synthetic_day1=true; simulated=true;
        save(fullfile(dest,'real_image_test_999.mat'),'subNum','is_test_subject','test_real_images','synthetic_day1','simulated');
    elseif id==1005
        fixture_run5_food_collect(id,outputRoot);
        A=load(fullfile(dest,'subject_1005_all_data.mat'),'p');
        assert(A.p.complete && height(A.p.day1_trials)==1536 && height(A.p.day2_trials)==1200 && height(A.p.day3_trials)==1200);
    elseif id==1008
        fixture_run5_face_collect(id,outputRoot);
        F=load(fullfile(dest,'face','face_sub1008_40blocks.mat'),'trials','complete');
        assert(F.complete && height(F.trials)==2400);
    end
    paths=layout(startsWith(layout,"data/"+string(name)+"/"));
    assert(~isempty(paths) && all(isfile(fullfile(outputRoot,replace(paths,'/',filesep)))),'Missing expected files in %s',name);
    actual=dir(fullfile(dest,'**','*')); assert(sum(~[actual.isdir])==numel(paths),'Unexpected file count in %s',name);
    expected=expected+numel(paths); fprintf('PASS %s | %d files\n',name,numel(paths));
end
fid=fopen(fullfile(outputRoot,'SIMULATED_ONLY.txt'),'w'); assert(fid>=0);
fprintf(fid,'Synthetic tests for V3.1. Exclude from research. IDs %s. Files %d.\n',mat2str(ids),expected); fclose(fid);
fprintf('PASS | %d test subjects | %d files | %s\n',numel(ids),expected,fullfile(outputRoot,'data'));
end

function createDay1(root,src,dest,id)
setName='demo'; if id==999, setName='use'; end
D=load(fullfile(root,'picture',['food_' setName],'image_database_noise.mat'),'db');
db=ffs('food_paths',D.db);
assert(strcmp(db.picture_set,setName) && isequal(db.image_global_id,1:1536));
assert(all(isfile(fullfile(root,string(db.image_path)))) && all(isfile(fullfile(root,string(db.image_scramble_path)))),'Run setting 06 for %s',setName);
folder=fullfile(dest,'day1'); mkdir(folder);
file=sprintf('day0_rating_order_sbj_%d.mat',id); A=load(fullfile(src,'day1',file));
blocks=A.blocks; counts=A.counts; assert(numel(blocks)==16 && all(counts(:)==8));
for b=1:16
    q=ffs('food_paths',blocks(b)); main=q.image_global_id; other=q.noise_source_id;
    assert(q.subNum==id && all(main~=other) && all(ceil(main/256)==ceil(other/256)));
    assert(isequal(q.image_path,db.image_path(main)) && isequal(q.image_scramble_path,db.image_scramble_path(other)),'Image paths differ from V3.1');
    blocks(b)=q;
    if ismember(id,[1000 1001]), continue; end
    fn=sprintf('day1_block%02d.mat',b); z=load(fullfile(src,'day1',fn),'p'); p=ffs('food_paths',z.p);
    assert(isequal(p.image_global_id,main) && isequal(p.noise_source_id,other));
    p.synthetic_day1=true; p=ffs('label_day',p,1); save(fullfile(folder,fn),'p');
end
simulated=true; save(fullfile(folder,file),'blocks','counts','simulated');
end

function checkOrders(dest,src,id,face)
complete=ismember(id,[1005 1008]);
if complete, R=load(fullfile(src,'responses.mat')); end
for day=2:3
    if face
        folder=fullfile(dest,'face',sprintf('day%d',day)); file='face_noise_order.mat';
    else
        folder=fullfile(dest,sprintf('day%d',day)); file=sprintf('day%d_experiment_order_sbj_%d.mat',day,id);
    end
    D=load(fullfile(folder,file)); B=D.blocks;
    main=[B.image_global_id]; other=[B.noise_source_id];
    assert(numel(B)==20 && numel(main)==1200 && all(main~=other));
    assert(size(unique([main(:) other(:)],'rows'),1)==numel(unique(main)));
    if face
        assert(all(D.catalog.emotion(main)==D.catalog.emotion(other)));
    else
        [ok,loc]=ismember(other,main); val=[B.selected_valence_positive_neutral_negative]; ty=[B.image_type_food_object];
        assert(all(ok) && all(val==val(loc) & ty==ty(loc)) && numel(unique(main))==300);
    end
    if ~complete, continue; end
    for k=1:20
        row=(day-2)*20+k; p=B(k); n=60;
        if face, center=3-1.5*p.emotion; else, center=p.day1_rate_appealing; end
        p.is_test_subject=true; p.simulated=true; p.practice_mode=false; p.EEG=0; p.EEG_enabled=0;
        p.timing_unverified=true; p.simulation_note='SYNTHETIC ONLY';
        p.fasting_yes_no=day-1; p.fasting_duration_hr=8-7.5*(day-2);
        p.rate1=R.state(row,1:4); p.rate2=R.state(row,5:8);
        p.order_trigger=p.trigger; p.stimulus_trigger_scheme='trial_sequence_modulo';
        p.stimulus_trigger_version=2; p.stimulus_trigger_max=n; p.stimulus_trial_index=1:n;
        [p.trigger,p.stimulus_trigger_cycle]=ffs('sequence_trigger',n,n);
        p.rate_appealing=max(-4,min(4,round(center+R.delta(row,:))));
        p.rt_appealing=R.rt(row,:); p.actual_iti=R.iti(row,:); p.iti_shuf=p.actual_iti;
        p.response_timeout=false(1,n); p.time_stim_onset=cumsum(2+p.actual_iti)-2;
        p.time_stim_offset=p.time_stim_onset+2; p.time_iti_onset=p.time_stim_onset-p.actual_iti;
        p.actual_stim_duration=2*ones(1,n); p.missed_flip=zeros(1,n);
        p.completed_trial=true(1,n); p.completed_block=true; p=ffs('label_day',p,day);
        save(fullfile(folder,sprintf('day%d_session%02d_block%02d.mat',day,p.session,p.block)),'p');
    end
end
end
