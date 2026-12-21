function fixture_run5_face_collect(subNum,outputRoot)
% Private V3.1 simulation copy. No experiment scripts are edited.
%% 01 | EDIT PARAMETER SUBJECT
% FoodFaceStim V11.3 | run5_face_collect.m
% Face | Collect saved main results only.
if exist('pendingBlockFile','var')
    error('Unsaved block in %s. Run its section 04 before starting another script.',pendingBlockFile);
end

stepFile = 'run5_face_collect';
assert(ismember(subNum,999:1010) && ffs('is_test',subNum),'Test only');

%% 02 | EDIT PARAMETER SETTING PROGRAM
assert(exist('stepFile','var') && strcmp(stepFile,'run5_face_collect'),'Run section 01 in this file first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
clear configuredStep;
require_complete=true;
if any(ismember(subNum,101:104))
    warning('Legacy IDs 101-104 were used for demos. Check archived data before reusing.');
end
configuredStep=stepFile;

%% 03 | CODE EXPERIMENT
assert(exist('configuredStep','var') && strcmp(configuredStep,'run5_face_collect'),'Run sections 01 and 02 first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
try
    base=fullfile(outputRoot,'data',sprintf('sub%d',subNum),'face');
    rows={}; blocks={}; protocol='';
    for day=2:3
        folder=fullfile(base,sprintf('day%d',day));
        order=load(fullfile(folder,'face_noise_order.mat'),'blocks','mode');
        if isempty(protocol), protocol=order.mode; end
        assert(strcmp(protocol,order.mode),'Mixed face modes');
        for k=1:20
            s=ceil(k/10); b=mod(k-1,10)+1;
            path=fullfile(folder,sprintf('day%d_session%02d_block%02d.mat',day,s,b));
            if ~isfile(path), assert(~require_complete,'Missing %s',path); continue; end
            a=load(path,'p'); q=a.p; o=order.blocks(k);
            assert(q.completed_block && all(q.completed_trial) && ~q.practice_mode && q.n_trial==60 && isequal(q.trigger,1:60),'Invalid block %s',path);
            for field={'subNum','day','session','block','condition','identity','gender','emotion','position_right_left','mode','target_deg','other_deg','image_path','other_path'}
                f=field{1}; assert(isequal(q.(f),o.(f)),'Order mismatch %s in %s',f,path);
            end
            noiseID=nan(60,1);
            if isfield(o,'noise_source_id')
                assert(isequal(q.noise_source_id,o.noise_source_id),'Noise order mismatch');
                noiseID=q.noise_source_id(:);
            end
            blocks{end+1}=q;
            x=ones(60,1);
            rows{end+1}=table(x*subNum,x*day,x*s,x*b,q.trial(:),noiseID,q.trigger(:),q.condition(:),q.identity(:),q.gender(:),q.emotion(:),q.position_right_left(:),q.target_deg(:),q.other_deg(:),q.rate_appealing(:),q.rt_appealing(:),q.actual_stim_duration(:),q.missed_flip(:),x*q.fasting_yes_no,repmat(string(protocol),60,1),...
               'VariableNames',{'subject','day','session','block','trial','noise_source_id','trigger','condition','identity','gender','emotion','position','target_deg','other_deg','appeal','rt_s','duration_s','missed_flip','fasting','mode'});
        end
    end
    assert(~isempty(rows),'No completed blocks');
    trials=vertcat(rows{:}); complete=numel(rows)==40;
    is_test_subject=ffs('is_test',subNum);
    trials.is_test_subject=repmat(is_test_subject,height(trials),1);
    prefix=fullfile(base,sprintf('face_sub%d_%02dblocks',subNum,numel(rows)));
    assert(~isfile([prefix '.mat']) && ~isfile([prefix '.csv']),'Archive previous summary first');
    stepReady=true;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

%% 04 | SAVE
assert(exist('stepReady','var') && stepReady && strcmp(stepFile,'run5_face_collect'),'No successful section 03 for this file.');
try
    assert(~isfile([prefix '.mat']) && ~isfile([prefix '.csv']),'Summary already exists');
    save([prefix '.mat'],'trials','blocks','complete','protocol','is_test_subject','-v7.3');
    writetable(trials,[prefix '.csv']); fprintf('Collected %d trials\n',height(trials));
    stepReady=false;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

end
%% 05 | FUNCTION

% Shared functions are in ffs.m. No local functions required.
