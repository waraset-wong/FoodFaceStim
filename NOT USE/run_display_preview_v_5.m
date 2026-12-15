%% FoodFaceStim V8 | Preview fixation and text layout, no data collection
clear; clc;
try % Catch runtime errors from settings, preparation, execution and saving.
%% 01 | EDIT PARAMETER SUBJECT
% Not applicable.
%% 02 | EDIT PARAMETER SETTING PROGRAM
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
%% 03 | CODE EXPERIMENT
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
%% 04 | SAVE
fprintf('Preview finished. No files saved.\n');
catch ME_outer
    ffs_error_popup(ME_outer,'Display preview');
    rethrow(ME_outer);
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
