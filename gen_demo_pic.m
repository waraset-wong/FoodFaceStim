
clear;
clc;
close all;

%% =========================================================
%                    USER SETTINGS
% ==========================================================

% -------- Output folder --------
% Windows example:
% outputFolder = 'Z:\EEG\Food_stim_r7\images_shapes';

% Default: save in current MATLAB folder
outputFolder = fullfile(pwd, 'demo_food_positive');

% -------- Image settings --------
numImages = 256;

imgWidth  = 1000;
imgHeight = 1000;

% -------- Shape settings --------
% 'circle' / 'triangle' / 'square' / 'random'
shapeType = 'circle';

% 'green' / 'blue' / 'red' / 'random' /'gray'
shapeColor = 'green';

% 'white' / 'black' / 'random'
bgColor = 'white';

% Shape size relative to image
% Recommended: 0.5 - 0.8
shapeScale = 0.65;

% -------- Number settings --------
showNumber = true;

startNumber = 1;

% 'white' / 'black' / 'auto'
numberColor = 'auto';

% Font size in points
fontSize = 200;

fontName = 'Arial';

% -------- Output settings --------
% Filename prefix is automatically derived from outputFolder.

saveCSV = true;

showPreview = false;

% -------- Random settings --------
randomSeed = 42;

rng('default');
rng(randomSeed, 'twister');


%% =========================================================
%                   VALIDATE SETTINGS
% ==========================================================

if isempty(outputFolder)
    outputFolder = fullfile(pwd, 'images_shapes');
end

outputFolder = char(strtrim(string(outputFolder)));

% Use the output folder name as the image filename prefix
[~, filePrefix] = fileparts(outputFolder);

if ~isscalar(numImages) || numImages < 1 || ...
        numImages ~= floor(numImages)
    error('numImages must be a positive integer.');
end

if imgWidth < 10 || imgHeight < 10 || ...
        imgWidth ~= floor(imgWidth) || ...
        imgHeight ~= floor(imgHeight)
    error('Image width and height must be integers >= 10.');
end

if shapeScale <= 0 || shapeScale > 1
    error('shapeScale must be between 0 and 1.');
end

shapeList = {'circle', 'triangle', 'square'};
colorList = {'green', 'blue', 'red','gray'};
bgList = {'white', 'black'};

if ~strcmpi(shapeType, 'random') && ...
        ~any(strcmpi(shapeType, shapeList))
    error('Invalid shapeType.');
end

if ~strcmpi(shapeColor, 'random') && ...
        ~any(strcmpi(shapeColor, colorList))
    error('Invalid shapeColor.');
end

if ~strcmpi(bgColor, 'random') && ...
        ~any(strcmpi(bgColor, bgList))
    error('Invalid bgColor.');
end


%% =========================================================
%                   CREATE OUTPUT FOLDER
% ==========================================================

fprintf('\n========================================\n');
fprintf('       IMAGE GENERATOR START\n');
fprintf('========================================\n');

fprintf('Output Folder: %s\n', outputFolder);

if ~isfolder(outputFolder)

    [status, msg] = mkdir(outputFolder);

    if ~status
        error(['Cannot create output folder:\n%s\n' ...
               'Reason: %s'], outputFolder, msg);
    end

end

fprintf('Folder: READY\n');
fprintf('Number of images: %d\n', numImages);
fprintf('Image size: %d x %d pixels\n', ...
    imgWidth, imgHeight);
fprintf('========================================\n\n');


%% =========================================================
%                      PREPARE DATA
% ==========================================================

imageNumberList = zeros(numImages, 1);
fileNameList = cell(numImages, 1);
shapeNameList = cell(numImages, 1);
shapeColorList = cell(numImages, 1);
backgroundList = cell(numImages, 1);

% Pixel coordinates
[X, Y] = meshgrid(1:imgWidth, 1:imgHeight);

cx = (imgWidth + 1) / 2;
cy = (imgHeight + 1) / 2;

shapeSide = min(imgWidth, imgHeight) * shapeScale;


%% =========================================================
%                     GENERATE IMAGES
% ==========================================================

for i = 1:numImages

    imageNumber = startNumber + i - 1;

    %% ----------------- SELECT SHAPE -----------------

    currentShape = lower(shapeType);

    if strcmp(currentShape, 'random')
        idx = randi(numel(shapeList));
        currentShape = shapeList{idx};
    end


    %% ----------------- SELECT COLOR -----------------

    currentColor = lower(shapeColor);

    if strcmp(currentColor, 'random')
        idx = randi(numel(colorList));
        currentColor = colorList{idx};
    end


    %% ----------------- SELECT BACKGROUND -----------------

    currentBG = lower(bgColor);

    if strcmp(currentBG, 'random')
        idx = randi(numel(bgList));
        currentBG = bgList{idx};
    end


    %% ----------------- RGB COLOR -----------------

    switch currentColor

        case 'green'
            rgbShape = uint8([0 180 0]);

        case 'blue'
            rgbShape = uint8([0 0 255]);

        case 'red'
            rgbShape = uint8([255 0 0]);
        case 'gray'
            rgbShape = uint8([128 128 128]); 


    end


    switch currentBG

        case 'white'
            rgbBG = uint8([255 255 255]);

        case 'black'
            rgbBG = uint8([0 0 0]);

    end


    %% ----------------- CREATE BACKGROUND -----------------

    img = zeros(imgHeight, imgWidth, 3, 'uint8');

    for ch = 1:3
        img(:,:,ch) = rgbBG(ch);
    end


    %% ----------------- CREATE SHAPE MASK -----------------

    switch currentShape

        case 'circle'

            radius = shapeSide / 2;

            mask = (X-cx).^2 + (Y-cy).^2 <= radius^2;


        case 'square'

            halfSide = shapeSide / 2;

            mask = ...
                abs(X-cx) <= halfSide & ...
                abs(Y-cy) <= halfSide;


        case 'triangle'

            % Equilateral triangle
            triHeight = shapeSide * sqrt(3) / 2;

            xv = [ ...
                cx, ...
                cx-shapeSide/2, ...
                cx+shapeSide/2];

            yv = [ ...
                cy-2*triHeight/3, ...
                cy+triHeight/3, ...
                cy+triHeight/3];

            mask = inpolygon(X, Y, xv, yv);

    end


    %% ----------------- APPLY SHAPE COLOR -----------------

    for ch = 1:3

        channel = img(:,:,ch);

        channel(mask) = rgbShape(ch);

        img(:,:,ch) = channel;

    end


    %% ----------------- CREATE FILENAME -----------------

    fileName = sprintf('%s_%03d.png', ...
        filePrefix, imageNumber);

    filePath = fullfile(outputFolder, fileName);


    %% ----------------- ADD NUMBER -----------------

    if showNumber

        % Select number color
        switch lower(numberColor)

            case 'white'
                txtColor = [1 1 1];

            case 'black'
                txtColor = [0 0 0];

            case 'auto'

                % Determine text color from shape brightness
                brightness = ...
                    0.2126 * double(rgbShape(1)) + ...
                    0.7152 * double(rgbShape(2)) + ...
                    0.0722 * double(rgbShape(3));

                if brightness < 140
                    txtColor = [1 1 1];
                else
                    txtColor = [0 0 0];
                end

        end

        % Create invisible figure at exact pixel size
        fig = figure( ...
            'Visible', 'off', ...
            'Units', 'pixels', ...
            'Position', [100 100 imgWidth imgHeight], ...
            'Color', double(rgbBG)/255, ...
            'MenuBar', 'none', ...
            'ToolBar', 'none', ...
            'Resize', 'off');

        ax = axes( ...
            'Parent', fig, ...
            'Units', 'normalized', ...
            'Position', [0 0 1 1]);

        image(ax, img);

        axis(ax, 'image');
        axis(ax, 'off');

        set(ax, ...
            'XLim', [0.5 imgWidth+0.5], ...
            'YLim', [0.5 imgHeight+0.5], ...
            'YDir', 'reverse');

        % Number position
        txtX = cx;
        txtY = cy;

        if strcmp(currentShape, 'triangle')
            txtY = cy + shapeSide * 0.10;
        end

        text(ax, txtX, txtY, num2str(imageNumber), ...
            'HorizontalAlignment', 'center', ...
            'VerticalAlignment', 'middle', ...
            'FontName', fontName, ...
            'FontSize', fontSize, ...
            'FontWeight', 'bold', ...
            'Color', txtColor, ...
            'Interpreter', 'none');

        drawnow;

        % Capture image
        frame = getframe(ax);

        imgFinal = frame.cdata;

        % Guarantee requested dimensions
        if size(imgFinal,1) ~= imgHeight || ...
           size(imgFinal,2) ~= imgWidth

            % Resize without requiring Image Processing Toolbox
            rowIdx = round(linspace( ...
                1, size(imgFinal,1), imgHeight));

            colIdx = round(linspace( ...
                1, size(imgFinal,2), imgWidth));

            imgFinal = imgFinal(rowIdx, colIdx, :);

        end

        close(fig);

    else

        imgFinal = img;

    end


    %% ----------------- SAVE PNG -----------------

    % Save PNG using Java ImageIO
    javaImg = java.awt.image.BufferedImage( ...
        size(imgFinal,2), size(imgFinal,1), ...
        java.awt.image.BufferedImage.TYPE_INT_RGB);

    R = uint32(imgFinal(:,:,1));
    G = uint32(imgFinal(:,:,2));
    B = uint32(imgFinal(:,:,3));

    rgb = bitor(bitor(bitshift(R,16), bitshift(G,8)), B);

    pixels = int32(reshape(rgb.', [], 1));

    javaImg.setRGB(0, 0, ...
        size(imgFinal,2), size(imgFinal,1), ...
        pixels, 0, size(imgFinal,2));

    success = javax.imageio.ImageIO.write( ...
        javaImg, 'png', java.io.File(filePath));

    if ~success
        error('Cannot save PNG image: %s', filePath);
    end

    %% ----------------- STORE INFORMATION -----------------

    imageNumberList(i) = imageNumber;

    fileNameList{i} = fileName;

    shapeNameList{i} = currentShape;

    shapeColorList{i} = currentColor;

    backgroundList{i} = currentBG;


    %% ----------------- TERMINAL OUTPUT -----------------

    fprintf( ...
        '[%03d/%03d] %-18s | %-8s | %-6s | BG: %-5s\n', ...
        i, numImages, fileName, ...
        currentShape, currentColor, currentBG);


    %% ----------------- PREVIEW -----------------

    if showPreview

        figure(99);
        clf;

        image(imgFinal);
        axis image off;

        title(sprintf( ...
            'Image %d | %s | %s | %s', ...
            imageNumber, currentShape, ...
            currentColor, currentBG));

        drawnow;

    end

end


%% =========================================================
%                       SAVE CSV
% ==========================================================

if saveCSV

    resultTable = table( ...
        imageNumberList, ...
        fileNameList, ...
        shapeNameList, ...
        shapeColorList, ...
        backgroundList, ...
        'VariableNames', { ...
        'ImageNumber', ...
        'FileName', ...
        'Shape', ...
        'ShapeColor', ...
        'BackgroundColor'});

    csvPath = fullfile(outputFolder, 'image_information.csv');

    writetable(resultTable, csvPath);

    fprintf('\nCSV saved: %s\n', csvPath);

end


%% =========================================================
%                        FINISH
% ==========================================================

fprintf('\n========================================\n');
fprintf('          GENERATION COMPLETED\n');
fprintf('========================================\n');
fprintf('Total images : %d\n', numImages);
fprintf('Resolution   : %d x %d pixels\n', ...
    imgWidth, imgHeight);
fprintf('Folder       : %s\n', outputFolder);
fprintf('========================================\n');
