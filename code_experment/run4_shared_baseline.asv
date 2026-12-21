
%% 01 | EDIT PARAMETER SUBJECT
% FoodFaceStim V11.7 | Baseline once before and once after each day.
if exist('pendingBlockFile','var'), error('Finish section 04 of the previous script first.'); end
clear; clc;
subNum=999;
day=2;              % 2 or 3
block=1;            % 1 BEFORE all main sessions, 2 AFTER all main sessions

%% 02 | EDIT PARAMETER SETTING PROGRAM
EEG=0;              % 1 = BioSemi hardware
quick_test=false;   % true = 5+5 s, test IDs only, no result files
screen_override=[];
use_audio=true;     % false = operator gives verbal cues from console
tone_level=0.08;
codes=[177 201 202]; % closed onset, open onset, end (proposed codes)
stepFile='run4_shared_baseline';
readyToSave=false;

%% 03 | CODE EXPERIMENT
assert(exist('stepFile','var') && strcmp(stepFile,'run4_shared_baseline'),'Run 01 and 02 first.');
assert(~exist('pendingBlockFile','var'),'Run 04 first.');
readyToSave=false;
validateattributes(subNum,{'numeric'},{'scalar','integer','positive','finite'});
assert(isscalar(day) && ismember(day,[2 3]) && isscalar(block) && ismember(block,[1 2]));
for flag={quick_test,EEG,use_audio}
    assert(isscalar(flag{1}) && ismember(flag{1},[0 1]));
end
validateattributes(tone_level,{'numeric'},{'scalar','positive','finite','<=',1});
validateattributes(codes,{'numeric'},{'row','numel',3,'integer','>=',1,'<=',255});
assert(numel(unique(codes))==3);
testID=ffs('is_test',subNum);
assert(~quick_test || testID,'Short demo requires a test ID.');
labels={'before','after'};
folder=fullfile(ffs('root'),'data',sprintf('sub%d',subNum),'baseline',sprintf('day%d',day));
file=fullfile(folder,sprintf('day%d_baseline_block%02d.mat',day,block));
durationSec=150;
if quick_test
    durationSec=5;
else
    assert(~isfile(file),'Already saved: %s',file);
    if ~isfolder(folder), mkdir(folder); end
end
p=struct('subNum',subNum,'day',day,'block',block,'period',labels{block},...
    'is_test_subject',testID,'EEG',logical(EEG),'quick_test',logical(quick_test),...
    'use_audio',logical(use_audio),'tone_level',tone_level,'target_s',[durationSec durationSec],...
    'trigger',codes,'completed_block',false,'protocol','baseline_v11.7');
msg=sprintf('BASELINE | ID %d | Day %d | Block %d (%s)\nClosed + open: %d + %d s | EEG=%d | Audio=%d | Quick/no save=%d',subNum,day,block,p.period,durationSec,durationSec,EEG,use_audio,quick_test);
if ~ffs('confirm',true,msg), return; end
p=baselineSession(p,screen_override);
pendingBlockFile=stepFile;
readyToSave=true;

%% 04 | SAVE
assert(exist('readyToSave','var') && readyToSave && exist('pendingBlockFile','var') && ...
    strcmp(pendingBlockFile,'run4_shared_baseline') && p.completed_block,'Complete section 03 first.');
if p.quick_test
    fprintf('Quick test finished. No file saved.\n');
else
    assert(~isfile(file),'Existing baseline protected: %s',file);
    save(file,'p');
    fprintf('Saved: %s\n',file);
end
clear pendingBlockFile
readyToSave=false;
fprintf('Actual closed %.4f s | open %.4f s\n',p.actual_s);

%% 05 | FUNCTION
function p=baselineSession(p,screenOverride)
AssertOpenGL; KbName('UnifyKeyNames');
old=Screen('Preference','SkipSyncTests',0);
restore=onCleanup(@()Screen('Preference','SkipSyncTests',old));
[ok,mode]=ffs('display_preflight',screenOverride,60,.5,0,0);
assert(ok,'Display check cancelled.');
port=[]; audio=[];
if p.EEG, port=BioSemiSerialPort(); end
if p.use_audio
    InitializePsychSound(0);
    fs=48000;
    audio=PsychPortAudio('Open',[],1,0,fs,2);
    soundCleanup=onCleanup(@()PsychPortAudio('Close',audio));
    t=(0:round(.25*fs)-1)/fs;
    tone=p.tone_level*sin(2*pi*800*t).*sin(pi*t/.25).^2;
    PsychPortAudio('FillBuffer',audio,[tone;tone]);
    PsychPortAudio('Start',audio,1,0,1);
    PsychPortAudio('Stop',audio,1);
    if ~strcmp(questdlg('Did you hear the test tone?','Baseline audio','Yes','Cancel','Cancel'),'Yes')
        error('Audio check cancelled. No data saved.');
    end
else
    assert(strcmp(questdlg('Operator must cue OPEN at screen change and END at finish. Continue?',...
        'Manual cue','Yes','Cancel','Cancel'),'Yes'),'Manual cue cancelled.');
end
p.background=128; p.display=ffs('display_settings');
cleanup=onCleanup(@closeDisplay);
[ok,w,rect,p.refresh_check]=ffs('open_checked_display',mode.screen,p.background,0,60,.5,mode);
assert(ok,'Display check failed.');
inputGuard=ffs_input_guard(true); %#ok<NASGU>
 p=ffs('apply_display',w,p,0);
[cx,cy]=RectCenter(rect); ifi=p.refresh_check.ifi;
esc=KbName('ESCAPE'); space=KbName('space');
cue='Open your eyes at the first tone.';
if ~p.use_audio, cue='Open your eyes when instructed.'; end
ffs('draw_instruction',w,p,{'Close your eyes now.',cue,'Then look at the center.','Operator: press SPACE when eyes are closed.'},false);
held=true;
while true
    [~,~,k]=KbCheck; abortCheck(k,esc);
    if ~held && k(space), break; end
    held=k(space); WaitSecs('YieldSecs',.005);
end
p.time_trigger=nan(1,3); p.time_flip=nan(1,3); p.missed_flip=nan(1,3);
p.events={'eyes_closed','eyes_open','end'};
io=ffs('run4_helpers');
Screen('FillRect',w,p.background);
origin=Screen('Flip',w); p.time_flip(1)=0;
for j=1:3
    if j>1
        if j==2
            ffs('draw_fixation',w,cx,cy,p);
        else
            Screen('FillRect',w,p.background);
        end
        deadline=ffs('flip_deadline',on,p.target_s(j-1),ifi);
        while GetSecs < deadline-2*ifi
            [~,~,k]=KbCheck; abortCheck(k,esc);
            WaitSecs('YieldSecs',.004);
        end
        [on,~,~,p.missed_flip(j)]=Screen('Flip',w,deadline);
        p.time_flip(j)=on-origin;
    else
        on=origin;
    end
    if p.EEG
        p.time_trigger(j)=GetSecs-origin;
        io.send(port,true,p.trigger(j));
    end
    if j>1 && p.use_audio
        p.tone_start_s(j-1)=PsychPortAudio('Start',audio,1,0,1)-origin;
    end
    fprintf('[BASELINE] %s | %.4f s | code=%d | EEG=%d\n',p.events{j},p.time_flip(j),p.trigger(j),p.EEG);
    drawnow;
end
if p.use_audio, PsychPortAudio('Stop',audio,1); end
p.actual_s=diff(p.time_flip); p.completed_block=true;
end
function abortCheck(k,esc)
if k(esc), error('Baseline:Abort','Stopped with ESC. No completed block saved.'); end
end
function closeDisplay()
Screen('CloseAll');
end
