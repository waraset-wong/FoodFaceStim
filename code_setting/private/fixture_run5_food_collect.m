function fixture_run5_food_collect(subNum,outputRoot)
% Private V3.1 simulation copy. No experiment scripts are edited.
%% 01 | EDIT PARAMETER SUBJECT
% FoodFaceStim V11.3 | run5_food_collect.m
% Food | Aggregate participant results
if exist('pendingBlockFile','var')
    error('Unsaved block in %s. Run its section 04 before starting another script.',pendingBlockFile);
end

stepFile = 'run5_food_collect';
assert(ismember(subNum,999:1010) && ffs('is_test',subNum),'Test only');

%% 02 | EDIT PARAMETER SETTING PROGRAM
assert(exist('stepFile','var') && strcmp(stepFile,'run5_food_collect'),'Run section 01 in this file first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
clear configuredStep;
% All main and synthetic data are under data/subN. Practice files are excluded.
require_complete=1; % 1 = require all 56 blocks; 0 = allow clearly marked partial data
confirm_before_start=false; % Popup Start / Cancel
if any(ismember(subNum,101:104))
    warning('Legacy IDs 101-104 were used for demos. Check archived data before reusing.');
end
configuredStep=stepFile;

%% 03 | CODE EXPERIMENT
assert(exist('configuredStep','var') && strcmp(configuredStep,'run5_food_collect'),'Run sections 01 and 02 first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
try
    if ~ffs('confirm',confirm_before_start,sprintf('Run 5 | subject=%d | require complete=%d',subNum,require_complete)), return; end
    root=ffs('root');
    assert(isscalar(subNum) && subNum>0 && subNum==fix(subNum),'Invalid subject');
    assert(ismember(require_complete,[0 1]),'Invalid flag');
    base=fullfile(outputRoot,'data',sprintf('sub%d',subNum));
    out=base;
    fprintf('Loading Day 1 from %s\n',base);
    fprintf('Loading Day 2/3 from %s\n',out);
    source=ffs('load_day1',fullfile(base,'day1'),subNum);
    p=struct('subNum',subNum,'schema_version',1,'test_mode',0,'simulated',ffs('is_test',subNum));
    for name={'sex','hand','age','tall','weight','bmi','fasting_yes_no','fasting_duration_hr'}
        f=name{1}; p.(['day1_' f])=source.(f);
    end
    p.is_test_subject=ffs('is_test',subNum);
    p.day1_blocks=source.blocks;
    S=load(fullfile(base,'day1','day1_selected_images.mat'));
    assert(S.p.subNum==subNum,'Selection subject mismatch');
    p.day1_selection=ffs('attach_day1',S.p,source);
    assert(isequaln(double(S.p.rate_appealing),p.day1_selection.day1_rate_appealing),'Selection ratings do not match Day 1');
    assert(all(p.day1_selection.day1_response_correct_incorrect_unsure==1),'Selected image was not correctly categorized');
    p.day1_selection_record=S;
    p.day1_order=load(fullfile(base,'day1',sprintf('day0_rating_order_sbj_%d.mat',subNum)));
    for b=1:16
        assert(strcmp(ffs('picture_set',p.day1_order.blocks(b)),source.picture_set),'Day 1 order picture set mismatch');
        assert(isequal(double(p.day1_order.blocks(b).image_global_id),double(source.blocks{b}.image_global_id)),'Day 1 order mismatch');
    end
    % Reference shared image database, with mapping if available. Images remain external.
    p.picture_set=ffs('picture_set',S.p);
    p.image_database_file=fullfile('picture',['food_' p.picture_set],'image_database_noise.mat');
    if any(contains(strrep(string(source.blocks{1}.image_scramble_path),char(92),'/'),'/noise_spiral/')), p.image_database_file=fullfile('picture',['food_' p.picture_set],'image_database_spiral.mat'); end
    if ~isfield(source.blocks{1},'noise_source_id'), p.image_database_file=fullfile('picture',['food_' p.picture_set],'image_database.mat'); end
    if strcmp(p.picture_set,'legacy'), p.image_database_file='image_database.mat'; end
    if isfile(fullfile(root,p.image_database_file)), p.image_database=load(fullfile(root,p.image_database_file)); end
    selectedIDs = double(S.p.image_global_id(:)');
    assert(numel(unique(selectedIDs))==600,'Expected 600 selected images');
    % Tables are numeric/cell-string trial columns, raw blocks retain every field.
    common={'noise_source_id','image_global_id','image_local_id','image_type_food_object','image_valence_positive_neutral_negative','position_right_left','condition','trial','rate_appealing','rt_appealing','actual_stim_duration','missed_flip','completed_trial','stim_duration_error_ms','timing_outlier'};
    d1extra={'response_food_object_unsure','response_correct_incorrect_unsure','rt_categorization','time_stim_onset','time_stim_offset','actual_pre_fixation'};
    mainextra={'selected_valence_positive_neutral_negative','day1_rate_appealing','day1_rt_appealing','day1_block','day1_trial','day1_response_food_object_unsure','day1_response_correct_incorrect_unsure','day1_rt_categorization','day1_position_right_left','day1_condition','trigger','order_trigger','stimulus_trial_index','stimulus_trigger_cycle','response_trigger','time_trigger','time_trigger_return','time_response_trigger','time_response_trigger_return','response_trigger_delay_ms','response_trigger_after_offset','time_stim_onset','time_stim_offset','time_iti_onset','actual_iti','iti_shuf','response_timeout','iti_duration_error_ms','iti_timing_outlier'};
    p.day1_trials=makeTable(source.blocks,[common d1extra],1);
    [found,ix]=ismember(p.day1_trials.image_global_id,selectedIDs);
    p.day1_trials.is_selected=found;
    p.day1_trials.selected_valence_positive_neutral_negative=nan(height(p.day1_trials),1);
    p.day1_trials.selected_valence_positive_neutral_negative(found)=double(S.p.selected_valence_positive_neutral_negative(ix(found)));
    p.day1_rate1=source.rate1; p.day1_rate2=source.rate2;
    p.day1_rate_label={'Hunger','Stress','Arousal','Mood'};
    p.day1_completed_blocks=16; p.day1_expected_blocks=16;
    for d=2:3
        pref=sprintf('day%d_',d); df=fullfile(base,sprintf('day%d',d));
        order=load(fullfile(df,sprintf('day%d_experiment_order_sbj_%d.mat',d,subNum)));
        assert(order.design.subNum==subNum && order.design.day==d,'Invalid order');
        assert(order.design.n_session==2 && order.design.n_block_per_session==10 && order.design.n_trial==60,'Expected 2 x 10 x 60 design');
        p.([pref 'order'])=order;
        n = numel(order.blocks);
        assert(n==20,'Expected 20 order blocks per day');
        raw = cell(1,n);
        missing = true(n,1);
        pre = nan(n,4);
        post = pre;
        yy=NaN; hh=NaN; ee=NaN;
        for k=1:n
            o=order.blocks(k); f=fullfile(out,sprintf('day%d',d),sprintf('day%d_session%02d_block%02d.mat',d,o.session,o.block));
            if ~isfile(f)
                fprintf(2,'Missing file: %s\n',f);
                continue;
            end
            fprintf('Loading Day %d | Session %d | Block %02d\n',d,o.session,o.block);
            A=load(f,'p'); q=A.p;
            assert(q.subNum==subNum && q.day==d && q.session==o.session && q.block==o.block && q.completed_block && all(q.completed_trial),'Invalid block: %s',f);
            assert(~isfield(q,'practice_mode') || ~q.practice_mode,'Practice data not allowed');
            assert(strcmp(ffs('picture_set',q),p.picture_set) && strcmp(ffs('picture_set',o),p.picture_set),'Picture set mismatch');
            assert(~isfield(q,'pilot_mode') || ~q.pilot_mode || (p.simulated && strcmp(p.picture_set,'legacy')),'Legacy pilot data not allowed for real subjects');
            assert(logical(q.simulated)==p.simulated,'Simulation flag mismatch');
            for name={'image_global_id','condition','position_right_left','selected_valence_positive_neutral_negative'}
                z=name{1}; assert(isequal(double(q.(z)),double(o.(z))),'Order mismatch: %s (%s)',z,f);
            end
            [version,max_code,cycle]=ffs('validate_stimulus_trigger',q,o);
            q.stimulus_trigger_version=version; q.stimulus_trigger_max=max_code;
            q.order_trigger=double(o.trigger); q.stimulus_trial_index=1:q.n_trial; q.stimulus_trigger_cycle=cycle;
            assert(ismember(q.fasting_yes_no,[1 2]) && isfinite(q.fasting_duration_hr) && q.fasting_duration_hr>=0,'Invalid fasting metadata');
            assert(isnan(yy) || (yy==q.fasting_yes_no && hh==q.fasting_duration_hr),'Fasting metadata mismatch');
            assert(isnan(ee) || ee==q.EEG,'Mixed EEG settings within day');
            yy=q.fasting_yes_no; hh=q.fasting_duration_hr; ee=q.EEG;
            q=ffs('attach_day1',q,source); raw{k}=q; missing(k)=false; pre(k,:)=q.rate1; post(k,:)=q.rate2;
        end
        p.([pref 'blocks'])=raw; p.([pref 'missing_blocks'])=find(missing)';
        p.([pref 'completed_blocks'])=sum(~missing); p.([pref 'expected_blocks'])=n;
        p.([pref 'fasting_yes_no'])=yy; p.([pref 'fasting_duration_hr'])=hh; p.([pref 'EEG'])=ee;
        p.([pref 'rate1'])=pre; p.([pref 'rate2'])=post; p.([pref 'rate_label'])=p.day1_rate_label;
        p.([pref 'trials'])=makeTable(raw(~missing),[common mainextra],d);
        versions=unique(p.([pref 'trials']).stimulus_trigger_version);
        if numel(versions)>1, warning('Day %d has mixed legacy/sequential stimulus triggers. Raw codes retained; decode by block and trial, not code alone.',d); end
        fprintf('Day %d complete: %d/%d blocks | %d trial rows\n',d,sum(~missing),n,height(p.([pref 'trials'])));
    end
    allVersions=unique([p.day2_trials.stimulus_trigger_version; p.day3_trials.stimulus_trigger_version]);
    allMax=unique([p.day2_trials.stimulus_trigger_max; p.day3_trials.stimulus_trigger_max]);
    allMax=allMax(isfinite(allMax));
    if numel(allVersions)>1 || numel(allMax)>1, warning('Different stimulus marker protocols across saved blocks. Use block and trial index when decoding; do not pool raw marker numbers.'); end
    assert(isempty(intersect(p.day2_order.design.daily_ids,p.day3_order.design.daily_ids)),'Day 2/3 image overlap');
    assert(isequal(sort(double([p.day2_order.design.daily_ids(:); p.day3_order.design.daily_ids(:)])'),sort(selectedIDs)),'Daily image sets do not cover selection');
    assert(isnan(p.day2_fasting_yes_no) || isnan(p.day3_fasting_yes_no) || p.day2_fasting_yes_no~=p.day3_fasting_yes_no,'Expected opposite fasting conditions');
    p.complete=p.day2_completed_blocks==20 && p.day3_completed_blocks==20;
    fprintf('Day 1: %d/16 | Day 2: %d/20 | Day 3: %d/20 | Complete: %d\n',p.day1_completed_blocks,p.day2_completed_blocks,p.day3_completed_blocks,p.complete);
    if require_complete && ~p.complete
        fprintf(2,'Expected Day 2/3 blocks under: %s\n',out);
        error('Incomplete subject; see missing file paths above. No summary saved.');
    end
    % Convenience aliases: p.day2_rate_appealing etc. are entire day vectors.
    for d=1:3
        pref=sprintf('day%d_',d); T=p.([pref 'trials']);
        for k=1:width(T)
            f=T.Properties.VariableNames{k}; key=[pref f];
            if ~isfield(p,key), p.(key)=T.(f); end
        end
    end
    stepReady=true;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

%% 04 | SAVE
assert(exist('stepReady','var') && stepReady && strcmp(stepFile,'run5_food_collect'),'No successful section 03 for this file.');
try
    % Store a derived file only; raw files and selection are never modified.
    if ~isfolder(out), mkdir(out); end
    file=fullfile(out,sprintf('subject_%d_all_data.mat',subNum));
    tmp=[tempname(out) '.mat']; save(tmp,'p','-v7.3');
    [ok,msg]=movefile(tmp,file,'f'); assert(ok,'%s',msg);
    fprintf('Day 1: %d/16 | Day 2: %d/20 | Day 3: %d/20 | Complete: %d\nSaved %s\n',p.day1_completed_blocks,p.day2_completed_blocks,p.day3_completed_blocks,p.complete,file);
    stepReady=false;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

end
%% 05 | FUNCTION
function T=makeTable(blocks,fields,day)
% Explicit columns prevent accidental concatenation of block-level metadata.
fields=unique(fields,'stable'); T=table();
for name={'day','session','block','block_global','fasting_yes_no','fasting_duration_hr','EEG','timing_unverified','stimulus_trigger_version','stimulus_trigger_max'}, T.(name{1})=zeros(0,1); end
for k=1:numel(fields), T.(fields{k})=zeros(0,1); end
for name={'image_name','image_path','image_scramble_name','image_scramble_path'}, T.(name{1})=strings(0,1); end
for b=1:numel(blocks)
    q=blocks{b}; n=q.n_trial; R=table();
    for name={'day','session','block','block_global','fasting_yes_no','fasting_duration_hr','EEG','timing_unverified','stimulus_trigger_version','stimulus_trigger_max'}
        f=name{1}; x=NaN; if isfield(q,f), x=double(q.(f)); elseif strcmp(f,'block_global'), x=q.block; elseif strcmp(f,'timing_unverified') && isfield(q,'skip_sync_tests'), x=double(q.skip_sync_tests~=0); end
        R.(f)=repmat(x,n,1);
    end
    for k=1:numel(fields)
        f=fields{k}; x=nan(n,1);
        if isfield(q,f), assert(numel(q.(f))==n,'Invalid trial field %s',f); y=q.(f); x=double(y(:)); end
        R.(f)=x;
    end
    for name={'image_name','image_path','image_scramble_name','image_scramble_path'}
        f=name{1}; R.(f)=reshape(string(q.(f)),[],1);
    end
    T=[T;R];
end
assert(all(T.day==day),'Day mismatch');
end
