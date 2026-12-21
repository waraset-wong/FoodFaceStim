function fixture_run3_face_blocks(subNum,outputRoot)
% Private V3.1 simulation copy. No experiment scripts are edited.
%% 01 | EDIT PARAMETER SUBJECT
% FoodFaceStim V11.3 | run3_face_blocks.m
% Face | Build main orders only. No Food ratings required.
if exist('pendingBlockFile','var')
    error('Unsaved block in %s. Run its section 04 before starting another script.',pendingBlockFile);
end

stepFile = 'run3_face_blocks';
assert(ismember(subNum,999:1010) && ffs('is_test',subNum),'Test only');

%% 02 | EDIT PARAMETER SETTING PROGRAM
assert(exist('stepFile','var') && strcmp(stepFile,'run3_face_blocks'),'Run section 01 in this file first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
clear configuredStep;
cfg=load(fullfile(fileparts(mfilename('fullpath')),'fixtures',sprintf('sub%d',subNum),'face_seed.mat')); seed=cfg.seed;
confirm_before_start=false;
if any(ismember(subNum,101:104))
    warning('Legacy IDs 101-104 were used for demos. Check archived data before reusing.');
end
configuredStep=stepFile;

%% 03 | CODE EXPERIMENT
assert(exist('configuredStep','var') && strcmp(configuredStep,'run3_face_blocks'),'Run sections 01 and 02 first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
try
    root=ffs('root');
    validateattributes(subNum,{'numeric'},{'scalar','integer','positive'});
    if ~ffs('confirm',confirm_before_start,sprintf('Face main | sub%d | 2 days | 2 sessions x 10 blocks x 60 trials',subNum)), return; end
    mode='control'; C=12;
    folders=cell(1,2);
    for day=2:3
        folders{day-1}=fullfile(outputRoot,'data',sprintf('sub%d',subNum),'face',sprintf('day%d',day));
        checkDestination(folders{day-1});
    end
    [orders,catalog]=ffs_face('orders',root,subNum,seed,false);
    for i=1:2
        assert(numel(orders{i})==20);
        fprintf('Day %d | %d trials\n',i+1,sum([orders{i}.n_trial]));
    end
    stepReady=true;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

%% 04 | SAVE
assert(exist('stepReady','var') && stepReady && strcmp(stepFile,'run3_face_blocks'),'No successful section 03 for this file.');
try
    for i=1:2
        folder=folders{i}; checkDestination(folder);
        if ~isfolder(folder), mkdir(folder); end
        blocks=orders{i};
        file=fullfile(folder,'face_noise_order.mat');
        save(file,'blocks','catalog','seed','mode','C');
        fprintf('Saved %s\n',file);
    end
    stepReady=false;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

end
%% 05 | FUNCTION
function checkDestination(d)
assert(~isfile(fullfile(d,'face_noise_order.mat')) && isempty(dir(fullfile(d,'*block*.mat'))),'Existing order or data: %s',d);
end
