%% ============================================================
%  SUPER INTELLIGENT IMAGE TOOLBOX
%  automatically detects and fixes image quality issues.
% ============================================================

clc; clear; close all;

% --- Input Image ---
filename = input('Enter image filename (e.g., photo.jpg): ', 's');
img = imread(filename);
figure; imshow(img); title('Original Image');

while true
    disp(' ');
    disp('========= 🧠 SUPER INTELLIGENT IMAGE TOOLBOX =========');
    disp(' 1.  Resize Image');
    disp(' 2.  Rotate Image');
    disp(' 3.  Contrast Enhancement');
    disp(' 4.  Denoise Image');
    disp(' 5.  Background Correction');
    disp(' 6.  Convert RGB → Grayscale');
    disp(' 7.  Convert RGB → HSI');
    disp(' 8.  Convert HSI → RGB');
    disp(' 9.  Manual Threshold');
    disp('10.  Remove Region (User Select)');
    disp('11.  ML-Based Image Classification');
    disp('12.  🤖 Auto Image Analysis & Correction');
    disp('13.  Exit');
    disp('=======================================================');

    choice = input('Select your choice: ');

    switch choice
        case 1
            resize_image(filename);
        case 2
            rotate_image(filename);
        case 3
            contrast_enhancement(filename);
        case 4
            denoising_comparison(filename);
        case 5
            background_correction(filename);
        case 6
            convert_rgb_gray(filename);
        case 7
            rgb_to_hsi(filename);
        case 8
            hsi_to_rgb(filename);
        case 9
            manual_threshold(filename);
        case 10
            remove_region(filename);
        case 11
            ml_classification(filename);
        case 12
            auto_image_fixer(filename);
        case 13
            disp('Exiting... 👋');
            break;
        otherwise
            disp('Invalid choice! Try again.');
    end
end

%% ============================================================
% Function: Resize Image
% ============================================================
function resize_image(filename)

[filename, pathname] = uigetfile({'*.jpg;*.png;*.jpeg;*.bmp', 'Image Files'}, ...
                                 'Select an Image to Resize');
if isequal(filename, 0)
    disp('❌ No image selected. Function terminated.');
    return;
end

img = imread(fullfile(pathname, filename));

disp('Original image size:');
disp(size(img));

choice = menu('Choose resize option:', ...
              'Resize by scale factor', ...
              'Resize to fixed dimensions (e.g. 256x256)');

switch choice
    case 1  % Resize by scale factor
        scale = input('Enter scale factor (e.g. 0.5 for 50%): ');
        if isempty(scale) || scale <= 0
            disp('⚠️ Invalid scale factor. Using 0.5 as default.');
            scale = 0.5;
        end
        resized_img = imresize(img, scale);
        method = ['Scaled by ', num2str(scale)];

    case 2  % Resize to fixed size
        new_h = input('Enter new height (e.g. 256): ');
        new_w = input('Enter new width (e.g. 256): ');
        if isempty(new_h) || isempty(new_w) || new_h <= 0 || new_w <= 0
            disp('⚠️ Invalid dimensions. Using [256 256] as default.');
            new_size = [256 256];
        else
            new_size = [new_h new_w];
        end
        resized_img = imresize(img, new_size);
        method = ['Fixed size: [', num2str(new_size(1)), '×', num2str(new_size(2)), ']'];

    otherwise
        disp('❌ Operation cancelled.');
        return;
end

figure;
subplot(1,2,1); imshow(img); title('Original');
subplot(1,2,2); imshow(resized_img); title(method);

imwrite(resized_img, 'resized_image.jpg');

disp('✅ Image resizing completed and saved as resized_image.jpg');
end


%% ============================================================
% Function: Rotate Image
% ============================================================
function rotate_image(filename)
img = imread(filename);
angle = input('Enter rotation angle (in degrees): ');
rotated = imrotate(img, angle, 'bilinear', 'crop');
figure;
subplot(1,2,1); imshow(img); title('Original');
subplot(1,2,2); imshow(rotated); title(['Rotated ', num2str(angle), '°']);
end

%% ============================================================
% Function: Contrast Enhancement
% ============================================================
function contrast_enhancement(filename)
img = imread(filename);
gray = rgb2gray(img);
enhanced = adapthisteq(gray);
figure;
subplot(1,2,1); imshow(gray); title('Original Gray');
subplot(1,2,2); imshow(enhanced); title('Enhanced Contrast');
end

%% ============================================================
% Function: Denoising Comparison
% ============================================================

function denoising_comparison(filename)
    img = im2double(imread(filename));

    % Add artificial Gaussian noise for testing
    noisy = imnoise(img, 'gaussian', 0, 0.01);

    % Convert to grayscale for median filter
    gray_noisy = rgb2gray(noisy);

    % Apply median filter
    f1 = medfilt2(gray_noisy, [3 3]);

    % Apply AI denoiser (DnCNN)
    net = denoisingNetwork('DnCNN');
    f2 = denoiseImage(gray_noisy, net);  % ✅ Correct function name

    % Display results
    figure;
    subplot(1,3,1); imshow(gray_noisy); title('Noisy Gray');
    subplot(1,3,2); imshow(f1); title('Median Filter');
    subplot(1,3,3); imshow(f2); title('AI Denoised (DnCNN)');
end

%% ============================================================
% Function: Background Correction
% ============================================================
function background_correction(filename)
I = im2double(rgb2gray(imread(filename)));
background = imopen(I, strel('disk', 15));
corrected = I - background;
corrected = imadjust(corrected);
figure;
subplot(1,3,1); imshow(I); title('Original');
subplot(1,3,2); imshow(background); title('Estimated Background');
subplot(1,3,3); imshow(corrected); title('Corrected Image');
end

%% ============================================================
% Function: Convert RGB → Grayscale
% ============================================================
function convert_rgb_gray(filename)
img = imread(filename);
gray = rgb2gray(img);
figure; imshow(gray); title('Grayscale Image');
end

%% ============================================================
% Function: RGB → HSI
% ============================================================
function rgb_to_hsi(filename)
RGB = im2double(imread(filename));
I = rgb2hsv(RGB); % HSI-like
figure; imshow(I); title('HSI Representation');
end

%% ============================================================
% Function: HSI → RGB
% ============================================================
function hsi_to_rgb(filename)
[filename, filepath] = uigetfile({'*.jpg;*.png;*.bmp;*.tif', 'Image Files'}, ...
    'Select an HSI Image File');
if isequal(filename, 0)
    disp('❌ No file selected.');
    return;
end

fullpath = fullfile(filepath, filename);
HSI = im2double(imread(fullpath));

HSI = max(min(HSI, 1), 0); 
RGB = hsv2rgb(HSI);
RGB = imadjust(RGB, stretchlim(RGB, [0.01, 0.99])); % enhances contrast
figure;
subplot(1, 2, 1);
imshow(HSI);
title('Input HSI Image');

subplot(1, 2, 2);
imshow(RGB);
title('Clear Converted RGB Image');

imwrite(RGB, 'Clear_Converted_RGB.jpg');
disp('✅ Clear RGB image saved as "Clear_Converted_RGB.jpg".');

end

%% ============================================================
% Function: Manual Threshold
% ============================================================
function manual_threshold(filename)
I = rgb2gray(imread(filename));
thresh = input('Enter threshold value (0–1): ');
BW = imbinarize(I, thresh);
figure; imshow(BW); title(['Manual Threshold = ', num2str(thresh)]);
end

%% ============================================================
% Function: Remove Region (User Select)
% ============================================================
function remove_region(filename)
I = imread(filename);
figure; imshow(I);
h = drawrectangle('Color', 'r');
mask = createMask(h);
I(repmat(mask, [1 1 size(I,3)])) = 0;
figure; imshow(I); title('Selected Region Removed');
end

%% ============================================================
% Function: ML Classification (Pretrained ResNet)
% ============================================================
function ml_classification(filename)
net = resnet18;
img = imread(filename);
img = imresize(img, [224 224]);
[label, score] = classify(net, img);
figure;
imshow(img);
title(['Predicted: ', char(label), ' (', num2str(max(score)*100, '%.2f'), '%)']);
disp(['✅ Predicted Label: ', char(label)]);
end

%% ============================================================
% 🤖 Function: Auto Image Analyzer & Fixer
% ============================================================
function auto_image_fixer(filename)
    % AUTO IMAGE FIXER
    % ===============================
    % Detects common image quality problems and auto-corrects them.
    % Supports: noise removal, contrast enhancement, blur correction,
    % brightness correction, and more.

    img = im2double(imread(filename));
    disp('🔍 Analyzing image quality...');

    % Convert to grayscale for analysis
    gray = rgb2gray(img);

    % Calculate basic image metrics
    contrastVal = std2(gray);
    brightnessVal = mean2(gray);
    sharpnessVal = std2(edge(gray, 'sobel'));
    noiseVal = estimate_noise(gray);

    fprintf('Contrast: %.3f | Brightness: %.3f | Sharpness: %.3f | Noise: %.3f\n', ...
             contrastVal, brightnessVal, sharpnessVal, noiseVal);

    % Detect image problem type
    if contrastVal < 0.05
        prob = 'Low Contrast';
    elseif noiseVal > 0.015
        prob = 'Noisy Image';
    elseif sharpnessVal < 0.01
        prob = 'Blurry Image';
    elseif brightnessVal < 0.25
        prob = 'Too Dark';
    elseif brightnessVal > 0.75
        prob = 'Too Bright';
    else
        prob = 'Good Quality';
    end

    fprintf('🧠 Detected Problem: %s\n', prob);

    % Apply correction based on detected problem
    switch prob
        case 'Low Contrast'
            fixed = adapthisteq(gray);

        case 'Noisy Image'
            net = denoisingNetwork('DnCNN');
            if size(img, 3) == 3
                grayImg = rgb2gray(img);
            else
                grayImg = img;
            end
            fixedGray = denoiseImage(grayImg, net);
            fixed = cat(3, fixedGray, fixedGray, fixedGray);

        case 'Blurry Image'
            fixed = imsharpen(img);

        case 'Too Dark'
            fixed = imadjust(img, [0 1], [0 1], 0.8);

        case 'Too Bright'
            fixed = imadjust(img, [0 1], [0 1], 1.2);

        otherwise
            fixed = img;
    end

    % Show results
    figure;
    subplot(1,2,1); imshow(img); title(['Original (', prob, ')']);
    subplot(1,2,2); imshow(fixed); title('Auto Corrected');
    disp('✅ Auto correction completed successfully!');
end

% -------------------------------------------------------------------------
% Helper Function: Estimate noise level in grayscale image
% -------------------------------------------------------------------------
function n = estimate_noise(I)
    % Use high-frequency component (Laplacian) to estimate noise
    h = fspecial('laplacian', 0.2);
    L = imfilter(I, h, 'replicate');
    n = std2(L) / mean2(abs(I)); % normalized noise metric
end
