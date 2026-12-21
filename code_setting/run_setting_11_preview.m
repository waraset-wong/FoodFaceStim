%% 01 | EDIT PARAMETER SUBJECT
% FoodFaceStim V11.3 | run_setting_11_preview.m
% Shared | Preview PTB screen only
if exist('pendingBlockFile','var')
    error('Unsaved block in %s. Run its section 04 before starting another script.',pendingBlockFile);
end
clear; clc; setting_path();
stepFile = 'run_setting_11_preview';
% Not applicable.

%% 02 | EDIT PARAMETER SETTING PROGRAM
assert(exist('stepFile','var') && strcmp(stepFile,'run_setting_11_preview'),'Run section 01 in this file first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
clear configuredStep;
mini_screen = 0;
skip_sync_tests = 1;
expected_refresh_hz = 60; % required selected monitor mode
refresh_tolerance_hz = .5; % accepts e.g. 59.94 Hz
screen_override = [];
confirm_before_start = true;
p.background = 128;
p.image_size_px = 600;
p.eccentricity_px = 325;
p.display = ffs('display_settings'); % edit shared display settings in ffs.m
configuredStep=stepFile;

%% 03 | CODE EXPERIMENT
assert(exist('configuredStep','var') && strcmp(configuredStep,'run_setting_11_preview'),'Run sections 01 and 02 first.');
if exist('pendingBlockFile','var'), error('Save the previous block in section 04 first'); end
stepReady=false;
try
    [display_ok,display_preflight]=ffs('display_preflight',screen_override,expected_refresh_hz,refresh_tolerance_hz,skip_sync_tests,mini_screen);
    if ~display_ok, return; end
    if ~ffs('confirm',confirm_before_start,'Display preview only: Space advances, Escape exits. No data saved.'), return; end
    try
        KbName('UnifyKeyNames'); AssertOpenGL; Screen('CloseAll');
        Screen('Preference','SkipSyncTests',skip_sync_tests);
        screen=display_preflight.screen;
        [refresh_ok,w,rect,p.refresh_check]=ffs('open_checked_display',screen,p.background,mini_screen,expected_refresh_hz,refresh_tolerance_hz,display_preflight);
        if ~refresh_ok, return; end
        if mini_screen
            p.image_size_px=round(p.image_size_px/2); p.eccentricity_px=round(p.eccentricity_px/2);
        end
        p=ffs('apply_display',w,p,mini_screen); p=ffs('check_geometry',w,p,true); [cx,cy]=RectCenter(rect);
        space=KbName('space'); esc=KbName('ESCAPE'); HideCursor;
        for k=1:9
            fprintf('Preview %d/9 | Space = next | Escape = exit\n',k);
            Screen('FillRect',w,p.background);
            switch k
                case 1
                    ffs('draw_instruction',w,p,{'Practice','Keep looking at the center fixation.', ...
                        'Object                 Unsure                 Food','Press SPACE to start.'},false);
                case 2
                    ffs('draw_fixation',w,cx,cy,p); Screen('Flip',w);
                case 3
                    ffs('draw_instruction',w,p,{'What did you see?','Object                 Unsure                 Food'},true);
                case 4
                    ffs('draw_rating',w,p,'Appeal Rating',p.display.appeal_labels,false); Screen('Flip',w);
                case {5,6,7,8}
                    state_titles={'Hunger Rating','Stress Rating','Arousal Rating','Mood Rating'};
                    ffs('draw_rating',w,p,state_titles{k-4},p.display.state_labels{k-4},false); Screen('Flip',w);
                case 9
                    ffs('draw_rating',w,p,'Appeal rating',p.display.appeal_labels,true);
                    % Geometry placeholders, NOT research stimuli.
                    for x=[cx-p.eccentricity_px cx+p.eccentricity_px]
                        r=CenterRectOnPointd([0 0 p.image_size_px p.image_size_px],x,cy);
                        Screen('FrameRect',w,0,r,2);
                    end
                    ffs('draw_fixation',w,cx,cy,p,false); Screen('Flip',w);
            end
            if ~next_screen(space,esc), break; end
        end
        Screen('CloseAll'); ShowCursor;
    catch ME
        try, Screen('CloseAll'); catch, end
        try, ShowCursor; catch, end
        rethrow(ME);
    end
    stepReady=true;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

%% 04 | SAVE
assert(exist('stepReady','var') && stepReady && strcmp(stepFile,'run_setting_11_preview'),'No successful section 03 for this file.');
try
    fprintf('Preview finished. No files saved.\n');
    stepReady=false;
catch stepError
    ffs('error_popup',stepError,stepFile);
    rethrow(stepError);
end

%% 05 | FUNCTION
function ok=next_screen(space,esc)
% Require a fresh Space press between preview screens.
ok=true;
while true
    [~,~,c]=KbCheck;
    if c(esc), ok=false; return; end
    if ~c(space), break; end
    WaitSecs(.01);
end
while true
    [~,~,c]=KbCheck;
    if c(esc), ok=false; return; end
    if c(space), return; end
    WaitSecs(.01);
end
end
