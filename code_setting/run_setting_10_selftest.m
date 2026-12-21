%% 01 | EDIT PARAMETER SUBJECT
% FoodFaceStim V11.4 | Read-only tests. No PTB or hardware.
subNum=1000;
%% 02 | EDIT PARAMETER SETTING PROGRAM
check_face_practice=false;
check_face_main=true; % requires face_demo from Run0.4
%% 03 | CODE EXPERIMENT
setting_path();
assert(isscalar(subNum) && ffs('is_test',subNum),'Use a test subject >=999');
root=setting_path();
assert(isequal(ffs('is_test',[998 999 1000 1001 1005 2000]),logical([0 1 1 1 1 1])));
assert(isequal(ffs('uses_demo',[998 999 1000]),logical([0 0 1])));
assert(strcmp(ffs('face_set',999),'face_use'));
for value=[0 -1 1000.5 NaN Inf]
    rejected=false;
    try, ffs('is_test',value); catch, rejected=true; end
    assert(rejected,'Invalid ID accepted');
end
[codes,cycle]=ffs('sequence_trigger',60,60);
assert(isequal(codes,1:60) && all(cycle==1));
x=reshape(uint8(1:100),10,10);
assert(isequal(ffs('tiles',x,10,100:-1:1),rot90(x,2)));
fprintf('PASS | ID boundary, invalid IDs, 60 trigger codes, tile permutation.\n');
for practiceFlag=[true false]
    if practiceFlag && ~check_face_practice, continue; end
    if ~practiceFlag && ~check_face_main, continue; end
    kind=ffs('face_set',subNum); if practiceFlag, kind='face_practice'; end
    if ~isfolder(fullfile(root,'picture',kind,'original'))
        fprintf('SKIP | %s folder missing. Run setup and prepare images.\n',kind); continue
    end
    [schedule,~]=ffs_face('orders',root,subNum,2026,practiceFlag);
    for dayIndex=1:2
        if practiceFlag
            testBlocks=schedule(dayIndex);
            assert(numel(unique(testBlocks.identity))==10 && all(testBlocks.gender==0));
            assert(all(accumarray(testBlocks.image_global_id(:),1,[30 1])==2));
        else
            testBlocks=schedule{dayIndex}; assert(numel(testBlocks)==20);
        end
        for b=1:numel(testBlocks)
            validatePairs(testBlocks(b),practiceFlag);
        end
    end
    fprintf('PASS | %s schedule for both days, generated in memory.\n',kind);
end
%% 04 | SAVE
fprintf('Self-test finished. No files saved.\n');
%% 05 | FUNCTION
function validatePairs(q,practiceFlag)
assert(q.n_trial==60 && all(accumarray(q.condition(:),1,[12 1])==5));
assert(sum(q.target_deg==180)==30 && sum(q.position_right_left==1)==30);
assert(all(q.other_deg==0) && all(endsWith(q.other_path,"_noise.png")));
assert(all(isfile(fullfile(ffs('root'),q.image_path))) && all(isfile(fullfile(ffs('root'),q.other_path))));
if practiceFlag
    for n=12:12:60
        c=q.condition(1:n);
        assert(all(accumarray(c(:),1,[12 1])==n/12));
    end
else
    assert(sum(q.gender==1)==30 && sum(q.gender==2)==30);
end
end
