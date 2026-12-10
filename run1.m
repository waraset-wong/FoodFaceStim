%% 

clear all;
close all;






%%path setting
%% get subject info
prompt = {'Subject','Day','Session', 'Block',  'Sex', 'Hand', 'Age', 'deadline(0.2-2; start 0.6)', 'EEG or not'};

% fill in some stock answers to the gui inputeee
% boxes 
% 1 session 8 blocks
defAns = {
    '80'              ...   # 'Subject'
    ,'1'              ...   # 'Day'
    ,'1'              ...   # 'Session'
    ,'8'              ...   # 'Block of 8'
    ,'m'              ...   # 'Sex'
    ,'r'              ...   # 'Hand'
    ,'20'             ...   # 'Age'
    ,'.6'             ...   # 'deadline(0.2-2; start 0.6)'
    ,'0'              ...   # 'EEG or not'
    }; 


mini_screen = 1;

box = inputdlg(prompt,'Enter Subject Information...', 1, defAns);
if length(box)==length(defAns) % simple check for enough input, otherw ise bail out
    p.subNum=str2double(box{1});
    p.dayNum = str2double(box{2});
    p.session_num = str2double(box{3});
    p.runNum=str2double(box{4});
    p.sex = box{5}; 
    p.hand = box{6};
    p.age = str2double(box{7});
    p.rspdeadline = str2double(box{8}); 
    p.EEG = str2double(box{9});
else % if cancel button or not enough input, then just bail
    return                                       
end

%% Serial Port connecting
if p.EEG == 1
    SerialPort = BioSemiSerialPort();
end

%%
p.s = round(sum(100*clock));
rand('state', p.s);

%%
ListenChar(2);

% build an output file name and check to make sure that it does not exist already
p.root = pwd;
if ~exist([p.root, '/data/'], 'dir')
    mkdir([p.root, '/data/']);
end

mkdir([p.root, '/data/s', num2str(p.subNum)]);

%% set up screen - load the CLUT to get the correct gamma value, open a
% screen that is filled with grey

AssertOpenGL;
% Open onscreen window:
Screen('Preference', 'SkipSyncTests', 0);
% window characteristics:

screen = max(Screen('Screens'));
% 
% [win, scr_rect] = Screen('OpenWindow', 1);
if mini_screen == 1 
    [win, scr_rect] = PsychImaging('OpenWindow', screen, 128, round([-1, -1, 1921/2, 1081/2])); % hard code debugging
else
    [win, scr_rect] = PsychImaging('OpenWindow', screen, 128, round([-1, -1, 1921, 1081])); % hard code debugging
end
% [win, scr_rect] = PsychImaging('OpenWindow', screen, 128, round([-1, -1, 1441, 901])); % nin's mac full screen
[winWidth, winHeight] = Screen('WindowSize', win);

priorityLevel = MaxPriority(win);
Priority(priorityLevel);
flipT = Screen('GetFlipInterval', win);  

black = 0;
white = 255;
red = [255 0 0];
blue = [0 0 255];
rd = 255;
bl = 255;
background = 128; % background color
p.xcenter = winWidth/2; % center is at the upper right corner
p.ycenter = winHeight/2;
% Fill screen with background color:
Screen('FillRect', win, background);
% Initial display and sync to timestamp:
[VBLTimestamp] = Screen(win, 'Flip');

Screen('BlendFunction', win, GL_SRC_ALPHA, GL_ONE_MINUS_SRC_ALPHA);



%% load sound

freq_sound = 2000;      % 2000 Hz for open
dur_ms_sound = 200;    % ms
fs_sound = 44100;      % sample rate
t_sound = 0:1/fs_sound:(dur_ms_sound/1000 - 1/fs_sound);
y_sound = 0.3*sin(2*pi*freq_sound*t_sound);   % 0.3 = volume


%% set letter details

if mini_screen == 1 
    Font = 'Arial'; Screen('TextSize', win, 30/2);
else
    Font = 'Arial'; Screen('TextSize', win, 30);
end


Screen('TextFont', win, Font);
Screen('TextColor', win, black);
HideCursor;

%% stimulus parameters
% position of target and checkerboard
p.Rec_stim = 390; % stim distance from the fixation in pixel
p.Rec_cue = 100; % cue distanceq from the fixation in pixel
p.Rfix = 5; % radius of fixation
p.Rstim = 70; % stim width of the stimulus
p.Rcue = 75;
p.Rring = 140;

% key setting
KbName('UnifyKeyNames');

% responses codes
numCode =  [KbName('w') KbName('e') KbName('r') KbName('t') ... % -4 -3 -2 -1
            KbName('space') ...                                 % 0
            KbName('u') KbName('i') KbName('o') KbName('p') ];  % 1 2 3 4 
        
numCodex = [KbName('w') KbName('e') KbName('r') KbName('t') ...
            KbName('space') ...
            KbName('u') KbName('i') KbName('o') KbName('p') ]; % responses codes

abortKey = KbName('ESCAPE');



CategorizeCode = [KbName('u'),KbName('t'),KbName('space')];

AppealCode =   [KbName('w') KbName('e') KbName('r') KbName('t') ...
                KbName('space') ...
                KbName('u') KbName('i') KbName('o') KbName('p') ];

FlushEvents;



% x-y position for search array
deg_loc = 0:2*pi/12:2*pi-pi/12;
p.LocX = p.xcenter+p.Rec_stim*(cos(deg_loc)); % stim
p.LocY = p.ycenter+p.Rec_stim*(sin(deg_loc));
p.LocXc = p.xcenter+p.Rec_cue*(cos(deg_loc)); % cue
p.LocYc = p.ycenter+p.Rec_cue*(sin(deg_loc));





%% set pic
texSize = 500;
% 
% folder_sub = sprintf('s%d', p.subNum);
file_name  = sprintf('order_food_select_image_sbj%d.mat', p.subNum);
file_path = fullfile('order_select_image', file_name);
data_load = load(file_path, 'p');
order_block = data_load.p.(sprintf('order_block_%d', p.runNum));

list_name_pic = order_block;

p.list_name_pic = list_name_pic;

tex_img = nan(1,numel(list_name_pic));
label_type_img_food_nonfood = nan(1,numel(list_name_pic));
label_type_img_appeal_positive_neutral = nan(1,numel(list_name_pic));
floder_img = 'test_6_data_base';
for i = 1:numel(list_name_pic)
    
    fname = sprintf('image_use_%03d.png', list_name_pic(i));   % image_use_001.png
    
    fpath = fullfile(floder_img, fname);
    img = imread(fpath);
    tex_img(i) = Screen('MakeTexture', win, img);
    if list_name_pic(i) <= 512
        label_type_img_food_nonfood(i) = 1;
    elseif list_name_pic(i) > 512
        label_type_img_food_nonfood(i) = 2;
    end
    
    if (list_name_pic(i) > 0 && list_name_pic(i) <= 256 )|| (list_name_pic(i) > 512 && list_name_pic(i) <= 768)
        label_type_img_appeal_positive_neutral(i) = 1;
    elseif (list_name_pic(i) > 256 && list_name_pic(i) <= 512 ) ||  (list_name_pic(i) > 768 && list_name_pic(i) <= 1024)
        label_type_img_appeal_positive_neutral(i) = 2;
    end
    
end

p.label_type_img_appeal_positive_neutral = label_type_img_appeal_positive_neutral ;
p.label_type_img_food_nonfood = label_type_img_food_nonfood ;


% create position
% position target
                    radius = 200;
                    deg = [45 135 225 315];
                    rad = deg2rad(deg-90);
                    theta = rad;

            
pic_position = [    p.xcenter + radius * cos(theta(1)),p.ycenter + radius * sin(theta(1));...
                    p.xcenter + radius * cos(theta(2)),p.ycenter + radius * sin(theta(2));...
                    p.xcenter + radius * cos(theta(3)),p.ycenter + radius * sin(theta(3));...
                    p.xcenter + radius * cos(theta(4)),p.ycenter + radius * sin(theta(4));];  
                
                    p.eccentricity_1 = radius;
                    p.degree_1 = deg;
                    p.pic_position = pic_position;
            

% location_quarter_1 = repelem(1,(numel(list_name_pic)/4));
% location_quarter_2 = repelem(2,(numel(list_name_pic)/4));
% location_quarter_3 = repelem(3,(numel(list_name_pic)/4));
% location_quarter_4 = repelem(4,(numel(list_name_pic)/4));
% 
% location_quarter_all = [location_quarter_1,location_quarter_2,location_quarter_3,location_quarter_4];
% location_quarter_shuf = Shuffle(location_quarter_all);
% p.order_location_quarter_show_pic = location_quarter_shuf ;


%% set block
time_show_pic = 300/1000;
p.time_show_pic = time_show_pic ;

set_time_delay_flip = 1;
kb_key = 0; % key protect hold key
key_was_pressed = 0;


%% set trial

categorize_rate = nan(1,numel(list_name_pic));

answer_order_name_food_correct =  nan(1,numel(list_name_pic));
answer_order_name_non_food_correct =  nan(1,numel(list_name_pic));

answer_appeal_rate_food = nan(1,numel(list_name_pic));
answer_appeal_rate_non_food = nan(1,numel(list_name_pic));


p.rate_categorize_dur_real   =  nan(1,numel(list_name_pic));
p.rate_categorize_onset      =  nan(1,numel(list_name_pic));
p.rate_categorize_RT         =  nan(1,numel(list_name_pic));
p.rate_categorize_resp       =  nan(1,numel(list_name_pic));

p.rate_appealing_dur_real   =  nan(1,numel(list_name_pic));
p.rate_appealing_onset      =  nan(1,numel(list_name_pic));
p.rate_appealing_RT         =  nan(1,numel(list_name_pic));
p.rate_appealing_resp       =  nan(1,numel(list_name_pic));

p.time_show_pic_day1_rea       l =  nan(1,numel(list_name_pic));
%% Starting
time_use = [0 0];

% guid line position


DrawFormattedText(win, 'Are you ready?', 'center', p.ycenter-400 , black);
DrawFormattedText(win,'Food select'  , 'center', p.ycenter-200, black);
Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
[VBLTimestamp] = Screen(win, 'Flip');

KbWait;
time_use(1) = GetSecs();

%% wait dot

Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
[VBLTimestamp] = Screen(win, 'Flip');
 jit = Shuffle(0:0.01:0.1);
WaitSecs(2+jit(1));

%% self rating 1 at start
%% 1st rating Hunger Stress Arousal Mood
set_time_rating = 0;
p.rate1dur = set_time_rating;
% p.rate1stimdur = 4;
p.rate1resp = nan(1, 4);
p.rate1RT= nan(1, 4);

% rating1_code{1} = [241,242,243,244] ;

kb_key = 0; % key protect hold key
 
key_was_pressed = 0;
 
for t = 1:4
    p.rate1dur_real(t) = 0;
 
    if t ==1
        DrawFormattedText(win, 'Hunger Rating', 'center', p.ycenter-200, black);
         DrawFormattedText(win, 'Neutral', 'center', p.ycenter+50, black); 
        DrawFormattedText(win,'Extremely full                                                     Extremely hungry', 'center', p.ycenter+50, black);
    elseif t ==2 
        DrawFormattedText(win, 'Stress Rating', 'center', p.ycenter-200, black);
         DrawFormattedText(win, 'Neutral', 'center', p.ycenter+50, black); 
        DrawFormattedText(win, 'Extremely relaxed                                            Extremely stressed', 'center', p.ycenter+50, black); 
    elseif t ==3
        DrawFormattedText(win, 'Arousal Rating', 'center', p.ycenter-200, black);
         DrawFormattedText(win, 'Neutral', 'center', p.ycenter+50, black); 
        DrawFormattedText(win, 'Extremely sleepy                                                Extremely alert', 'center', p.ycenter+50, black); 
    elseif t ==4 
        DrawFormattedText(win, 'Mood Rating', 'center', p.ycenter-200, black);
        DrawFormattedText(win, 'Neutral', 'center', p.ycenter+50, black); 
        DrawFormattedText(win, 'Extremely negative                                           Extremely positive', 'center', p.ycenter+50, black); 
    end
    
 
    DrawFormattedText(win, '-4      -3      -2      -1      0       1       2       3       4', 'center', p.ycenter-50, black);
    
    [VBLTimestamp] = Screen(win, 'Flip');
  
    
    if p.rate1dur_real(t) == 0 
        p.rate1onset(t) = VBLTimestamp;
    end
    
    key_loop_wait_next = 1; % key loop for wait rating
 
    while key_loop_wait_next == 1 %loop wait rating

        if key_was_pressed == 0 

            [key_was_pressed, press_time, key_list] = KbCheck; % check responses
    
            if key_was_pressed

                key_code = find(key_list);
 
                if key_code == abortKey % abort key
                    ListenChar(0);
                    ShowCursor;
                    clear screen;
                    Screen('CloseAll')
                    break; 
                    
                elseif ismember(key_code(1), numCode) %rating
                    if kb_key == 0 % for protect hold key
                        
                        kb_key = 1; %on protect hold key
                        clear respindex
                        respindex = find(numCode == key_code(1))-5;
                        p.rate1RT(t) = press_time-p.rate1onset(t);
                        p.rate1resp(t) = respindex ;
                        
                        key_loop_wait_next = 0; % exit loop to go next rating
                    end
                end
                key_was_pressed = 0; % reset for repeat when press wrong button
            
            else
                key_was_pressed = 0;
                kb_key = 0; % off protect hold when release
                
            end
        end

        
        p.rate1dur_real(t) = GetSecs() - p.rate1onset(t);
    end
    Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
    Screen(win, 'Flip');
    WaitSecs(set_time_delay_flip);
 
end

set_time_delay_flip = 1;
for t = 1: numel(list_name_pic)
    
%% show food target 

    sound(y_sound, fs_sound);
     jit = Shuffle(0:0.01:0.1);
    WaitSecs(set_time_delay_flip+jit(1));





    %x_pic = pic_position(location_quarter_shuf(t),1);
    %y_pic = pic_position(location_quarter_shuf(t),2);
    
    destRect = CenterRectOnPoint([0 0 texSize texSize], p.xcenter, p.ycenter);
    Screen('DrawTexture', win, tex_img(t), [], destRect);

    %Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
   
    [VBLTimestamp] = Screen(win, 'Flip');
    time_show_pic_start = GetSecs();
    
  
    WaitSecs(time_show_pic);


%% 1st categorize

    p.rate_categorize_dur_real(t) = 0;
%     key_was_pressed = 0;

    
    DrawFormattedText(win, 'Catagorization', 'center', p.ycenter-200, black);

            x_offset = 0;

        DrawFormattedText(win, '     \n Non-food'   , p.xcenter-400 + x_offset , p.ycenter+50, black);
        DrawFormattedText(win, '     \n Unsure' ,'center' , p.ycenter+50 , black);
        DrawFormattedText(win, '     \n Food'   , p.xcenter+300 + x_offset , p.ycenter+50, black);
    
    Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
    [VBLTimestamp] = Screen(win, 'Flip');
    time_show_pic_end = GetSecs();
    
    p.time_show_pic_day1_real(t) =  time_show_pic_end - time_show_pic_start ;
  
    
    if p.rate_categorize_dur_real(t) == 0 
        p.rate_categorize_onset(t) = VBLTimestamp;
    end
    
    key_loop_wait_next = 1; % key loop for wait rating
    
%     kb_key = 0; % key protect hold key

    while key_loop_wait_next == 1 %loop wait rating

        if key_was_pressed == 0 
            [key_was_pressed, press_time, key_list] = KbCheck; % check responses
            if key_was_pressed
                key_code = find(key_list);

                if key_code == abortKey % abort key
                    ListenChar(0);
                    ShowCursor;
                    clear screen;
                    Screen('CloseAll')
                    break; 
                    
%                 elseif key_code == Edible_Key || key_code == Inedible_Key || key_code == Unsure_Key
                elseif ismember(key_code, CategorizeCode)
               
                    if kb_key == 0 % for protect hold key
                        
                        kb_key = 1; %on protect hold key
                        clear respindex
                        respindex = find(CategorizeCode == key_code(1));
                        p.rate_categorize_RT(t) = press_time-p.rate_categorize_onset(t);
%                         p.rate_categorize_resp(t) = respindex ;
                        categorize_rate(t) = respindex;
                        
                        if respindex == 1 % response edible
                            p.rate_categorize_resp(t) = 1 ;
                            
                            if label_type_img_food_nonfood(t) == 1
                                answer_order_name_food_correct(t) = list_name_pic(t);

                            end

                        elseif respindex == 2% response inedible
                            p.rate_categorize_resp(t) = 2 ;
                            if label_type_img_food_nonfood(t) == 2
                                answer_order_name_non_food_correct(t) = list_name_pic(t);
                                
                            end

                        elseif respindex == 3
                            p.rate_categorize_resp(t) = NaN ;
                            
                        end
                        
                        key_loop_wait_next = 0; % exit loop to go next rating\
                        
                    end
                    
                else
                    
                end
                key_was_pressed = 0; % reset for repeat when press wrong button
            
            else
                key_was_pressed = 0;
                kb_key = 0; % off protect hold when release
                
            end
        end
%         disp("end 1")
        
        p.rate_categorize_dur_real(t) = GetSecs() - p.rate_categorize_onset(t);
    end
    Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
    Screen(win, 'Flip');
    WaitSecs(set_time_delay_flip);
    
    
    
%% 2nd appeal rating

answer_correct = 0;

if ~isnan(answer_order_name_food_correct(t))
    answer_correct = 1;
elseif ~isnan(answer_order_name_non_food_correct(t))
    answer_correct = 1;
end



if answer_correct == 1

    p.rate_appealing_dur_real(t) = 0;


        DrawFormattedText(win, 'Appeal rating', 'center', p.ycenter-200, black);
        x_offset = -30;

%         DrawFormattedText(win, '      -4\n Extremely\n unappealing',        p.xcenter-400 + x_offset , p.ycenter+50, black);
%         DrawFormattedText(win, '      -3\n Very\n unappealing',       p.xcenter-300 + x_offset , p.ycenter+50, black);
%         DrawFormattedText(win, '      -2\n Moderately\n unappealing', p.xcenter-200 + x_offset , p.ycenter+50 , black);
%         DrawFormattedText(win, '      -1\n Slightly\n unappealing',   p.xcenter-100 + x_offset , p.ycenter+50, black);
%      
%         DrawFormattedText(win, '       0\n Neutral',                p.xcenter + x_offset , p.ycenter+50, black);
%         
%         DrawFormattedText(win, '       1\n Slightly\n appealing',   p.xcenter+100 + x_offset , p.ycenter+50, black);
%         DrawFormattedText(win, '       2\n Moderately\n appealing', p.xcenter+200 + x_offset , p.ycenter+50 , black);
%         DrawFormattedText(win, '       3\n Very\n appealing',       p.xcenter+300 + x_offset , p.ycenter+50, black);
%         DrawFormattedText(win, '       4\n Extremely\n appealing',      p.xcenter+400 + x_offset , p.ycenter+50, black);
        

        DrawFormattedText(win, 'Neutral', 'center', p.ycenter+50, black); 
        DrawFormattedText(win, 'Extremely unappealing                                           Extremely appealing', 'center', p.ycenter+50, black); 
        DrawFormattedText(win, '-4      -3      -2      -1      0       1       2       3       4', 'center', p.ycenter-50, black);
    Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
    [VBLTimestamp] = Screen(win, 'Flip');
  
    
    if p.rate_appealing_dur_real(t) == 0 
        p.rate_appealing_onset(t) = VBLTimestamp;
    end
    
    
    key_loop_wait_next = 1; % key loop for wait rating
    
%     kb_key = 0; % key protect hold key

    while key_loop_wait_next == 1 %loop wait rating
%         disp("while loop")
        if key_was_pressed == 0 
%             disp("if 1")
            [key_was_pressed, press_time, key_list] = KbCheck; % check responses
    
            if key_was_pressed
%                 disp("if 2")
                key_code = find(key_list);

                if key_code == abortKey % abort key
                    ListenChar(0);
                    ShowCursor;
                    clear screen;
                    Screen('CloseAll')
                    break; 
                    
                elseif ismember(key_code, AppealCode)
                    
                    if kb_key == 0 % for protect hold key
                        
                        kb_key = 1; %on protect hold key
                        clear respindex
                        respindex = find(numCode == key_code(1))-5;
                        p.rate_appealing_RT(t) = press_time-p.rate_appealing_onset(t);
                        p.rate_appealing_resp(t) = respindex ;
%                         appeal_rate(t) = respindex;
                        
                        if label_type_img_food_nonfood(t) == 1
                            
                            
                            answer_appeal_rate_food(t) = respindex;
%                             appeal_rate_non_food(t) = NaN
                            
                            
                            
                        elseif label_type_img_food_nonfood(t) == 2
%                             appeal_rate_food(t) = NaN
                            answer_appeal_rate_non_food(t) = respindex;
                            
                        end
                        
                        if respindex == -4
                            
                        elseif respindex == -3
                            
                        elseif respindex == -2
                            
                        elseif respindex == -1
                            
                        elseif respindex == 0
                        
                        elseif respindex == 1
                            
                        elseif respindex == 2
                            
                        elseif respindex == 3
                            
                        elseif respindex == 4
                        
                        end

                        key_loop_wait_next = 0; % exit loop to go next rating\
                        
                    end
                   
                    
                end
                key_was_pressed = 0; % reset for repeat when press wrong button
            
            else
                key_was_pressed = 0;
                kb_key = 0; % off protect hold when release
                
            end
        end
%         disp("end 1")
        
        p.rate_appealing_dur_real(t) = GetSecs() - p.rate_appealing_onset(t);
    end
    Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
    Screen(win, 'Flip');
    WaitSecs(set_time_delay_flip);
    

% 
elseif answer_correct == 0
    p.rate_appealing_onset(t)= NaN;
    p.rate_appealing_dur_real(t) = NaN;
    p.rate_appealing_RT(t) = NaN;
    p.rate_appealing_resp(t) = NaN;
    
%     appeal_rate(t) = NaN;
%     appeal_rate_food(t) = NaN;
%     appeal_rate_non_food(t) = NaN;
    
end

end


%% self rating 2 at start
%% 2nd rating Hunger Stress Arousal Mood

p.rate2dur = set_time_rating;
% p.rate2stimdur = 4;
p.rate2resp = nan(1, 4);
p.rate2RT= nan(1, 4);

% rating2_code{1} = [246,247,248,249] ;

kb_key = 0; % key protect hold key
 
key_was_pressed = 0;
 
for t = 1:4
    p.rate2dur_real(t) = 0;
%     key_was_pressed = 0;

 
    if t ==1
        DrawFormattedText(win, 'Hunger Rating', 'center', p.ycenter-200, black);
         DrawFormattedText(win, 'Neutral', 'center', p.ycenter+50, black); 
        DrawFormattedText(win, 'Extremely full                                                     Extremely hungry', 'center', p.ycenter+50, black);
    elseif t ==2 
        DrawFormattedText(win, 'Stress Rating', 'center', p.ycenter-200, black);
         DrawFormattedText(win, 'Neutral', 'center', p.ycenter+50, black); 
        DrawFormattedText(win, 'Extremely relaxed                                            Extremely stressed', 'center', p.ycenter+50, black); 
    elseif t ==3
        DrawFormattedText(win, 'Arousal Rating', 'center', p.ycenter-200, black);
         DrawFormattedText(win, 'Neutral', 'center', p.ycenter+50, black); 
        DrawFormattedText(win, 'Extremely sleepy                                                Extremely alert', 'center', p.ycenter+50, black); 
    elseif t ==4 
        DrawFormattedText(win, 'Mood Rating', 'center', p.ycenter-200, black);
        DrawFormattedText(win, 'Neutral', 'center', p.ycenter+50, black); 
        DrawFormattedText(win, 'Extremely negative                                           Extremely positive', 'center', p.ycenter+50, black); 
    end
    
 
    DrawFormattedText(win, '-4      -3      -2      -1      0       1       2       3       4', 'center', p.ycenter-50, black);
    
    [VBLTimestamp] = Screen(win, 'Flip');
  
    
    if p.rate2dur_real(t) == 0 
 
%         if p.EEG == 1
%               SerialPort.sendTrigger(rating2_code{1}(t)); % sit
%               disp("SerialPort.sendTrigger : "+num2str(rating2_code{1}(t)));
%         else 
%             disp("SerialPort.sendTrigger : "+num2str(rating2_code{1}(t)));
%               
%         end
        p.rate2onset(t) = VBLTimestamp;
    end
    
    
    key_loop_wait_next = 1; % key loop for wait rating
    
%     kb_key = 0; % key protect hold key
 
    while key_loop_wait_next == 1 %loop wait rating

        if key_was_pressed == 0 

            [key_was_pressed, press_time, key_list] = KbCheck; % check responses
    
            if key_was_pressed

                key_code = find(key_list);
 
                if key_code == abortKey % abort key
                    ListenChar(0);
                    ShowCursor;
                    clear screen;
                    Screen('CloseAll')
                    break; 
                    
                elseif ismember(key_code(1), numCode) %rating
                    if kb_key == 0 % for protect hold key
                        
                        kb_key = 1; %on protect hold key
                        clear respindex
                        respindex = find(numCode == key_code(1))-5;
                        p.rate2RT(t) = press_time-p.rate2onset(t);
                        p.rate2resp(t) = respindex ;
                        
                        key_loop_wait_next = 0; % exit loop to go next rating
                    end
                end
                key_was_pressed = 0; % reset for repeat when press wrong button
            
            else
                key_was_pressed = 0;
                kb_key = 0; % off protect hold when release
                
            end
        end

        
        p.rate2dur_real(t) = GetSecs() - p.rate2onset(t);
    end
    Screen('FillOval', win, black, [p.xcenter-p.Rfix p.ycenter-p.Rfix p.xcenter+p.Rfix p.ycenter+p.Rfix], 15); % fixation
    Screen(win, 'Flip');
    WaitSecs(set_time_delay_flip);
 
end


%% save trial data from this block
% p.subNum
% p.subNum
% p.session_num
% p.runNum


p.answer_appeal_rate_food = answer_appeal_rate_food ;
p.answer_appeal_rate_non_food = answer_appeal_rate_non_food ;

p.answer_order_name_food_correct = answer_order_name_food_correct ;
p.answer_order_name_non_food_correct = answer_order_name_non_food_correct;

fName = [p.root, '/data/s', num2str(p.subNum), '/food_select' '_sbj',  num2str(p.subNum), '_session', num2str(p.session_num),  '_block', num2str(p.runNum) '.mat'];

save(fName, 'p');
ShowCursor;
ListenChar(0);
Screen('CloseAll');
close all;

% block_time = (GetSecs - block_start)/60;

% mean(p.hit)
% nanmean(p.RT)
% end
% end