%% FoodFaceStim V6 sequence | Preview fixation and text layout, no data collection
clear; clc;
%% 01 | EDIT PARAMETER SUBJECT
% Not applicable.
%% 02 | EDIT PARAMETER SETTING PROGRAM
mini_screen = 0;
skip_sync_tests = 1;
screen_override = [];
confirm_before_start = true;
p.background = 128;
p.image_size_px = 600;
p.eccentricity_px = 325;
p.display = ffs('display_settings'); % edit shared display settings in ffs.m
%% 03 | CODE EXPERIMENT
if ~ffs('confirm',confirm_before_start,'Display preview only: Space advances, Escape exits. No data saved.'), return; end
try
    KbName('UnifyKeyNames'); AssertOpenGL; Screen('CloseAll');
    Screen('Preference','SkipSyncTests',skip_sync_tests);
    screen=max(Screen('Screens')); if ~isempty(screen_override), screen=screen_override; end
    if mini_screen
        sr=Screen('Rect',screen);
        [w,rect]=Screen('OpenWindow',screen,p.background,[0 0 floor(RectWidth(sr)/2) floor(RectHeight(sr)/2)]);
        p.image_size_px=round(p.image_size_px/2); p.eccentricity_px=round(p.eccentricity_px/2);
    else
        [w,rect]=Screen('OpenWindow',screen,p.background);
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
    Screen('CloseAll'); ShowCursor; rethrow(ME);
end
%% 04 | SAVE
fprintf('Preview finished. No files saved.\n');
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
