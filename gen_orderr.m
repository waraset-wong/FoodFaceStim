clear;
clc;

%% ================== PARAMETERS ==================

nPic = 256;
nCondition = 6;
nTrial = nPic * nCondition;

%% ================== CREATE CONDITIONS ==================

p.pic_order = 1:nTrial;

p.pic_name = repmat(1:nPic, 1, nCondition);

% 1 = Food
% 2 = Non-food
p.pic_type_food_object = repelem([1 1 1 2 2 2], nPic);

% 1 = Positive
% 2 = Neutral
% 3 = Negative
p.pic_valence_positive_neutral_negative = ...
    repelem([1 2 3 1 2 3], nPic);

% 1 = Right
% 2 = Left
% Balanced position within each condition
p.pic_position_right_left = ...
    repmat([ones(1,nPic/2), ones(1,nPic/2)*2], ...
    1,nCondition);

%% ================== RANDOMIZATION ==================

s.trial_order = Shuffle(1:nTrial);

s.pic_order = p.pic_order(s.trial_order);

s.pic_name = p.pic_name(s.trial_order);

s.pic_type_food_object = ...
    p.pic_type_food_object(s.trial_order);

s.pic_valence_positive_neutral_negative = ...
    p.pic_valence_positive_neutral_negative(s.trial_order);

s.pic_position_right_left = ...
    p.pic_position_right_left(s.trial_order);

%% ================== DISPLAY TABLE ==================

T = table( ...
    (1:nTrial)', ...
    s.pic_order', ...
    s.pic_name', ...
    s.pic_type_food_object', ...
    s.pic_valence_positive_neutral_negative', ...
    s.pic_position_right_left', ...
    'VariableNames', { ...
    'Trial', ...
    'PicOrder', ...
    'PicName', ...
    'FoodObject', ...
    'Valence', ...
    'Position'});

disp(T);

disp('Done');