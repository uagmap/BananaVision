clear; clc; close all;

%define image folders
banana_folder = 'bananas/';

%define averaging filter
averaging_filter = fspecial('average');

num_samples = 5;
num_training = 3; %number of training images in each group
num_testing = 5; %number of total testing images

mean_green = zeros(1, 2); %[hue, saturation]
mean_yellow = zeros(1, 2);
mean_test = zeros(1, 2);

%process green bananas
for i = 1:num_training
    %read and process images one at a time
    img = imread(sprintf(banana_folder + "green%d.JPEG", i));
    imgAvg = imfilter(img, averaging_filter, 'replicate');
    
    %remove background and convert to HSV
    [BW, maskedRGBImage] = remove_background(imgAvg);
    hsvImage = rgb2hsv(maskedRGBImage);
    %get H and S channels
    H = hsvImage(:, :, 1);
    S = hsvImage(:, :, 2);

    %Uncomment this to see the image output
    figure;
    subplot(1, 2, 1);
    imshow(img);
    title('Original Image');

    subplot(1, 2, 2);
    imshow(imgAvg);
    title('Averaged Image');

    figure;
    subplot(2, 2, 1);
    imshow(imgAvg);
    title('Averaged Image');

    subplot(2, 2, 2);
    imshow(BW);
    title('Binarized image');

    subplot(2, 2, 3);
    imshow(maskedRGBImage);
    title('Removed Background image');

    subplot(2, 2, 4);
    imshow(hsvImage);
    title('Converted to HSV image');

    %store channel means for every image
    mean_green(1) = mean_green(1) + calculate_mean(H(BW));
    mean_green(2) = mean_green(2) + calculate_mean(S(BW));
end

%calculate means for the green (bad) set
mean_green = mean_green / num_training;
%disp(green_mean_s);

%similarly, process yellow bananas as the good set
for i = 1:num_training
    %read and process images one at a time
    img = imread(sprintf(banana_folder + "yellow%d.JPEG", i));
    imgAvg = imfilter(img, averaging_filter, 'replicate');
    
    %remove background and convert to HSV
    [BW, maskedRGBImage] = remove_background(imgAvg);
    hsvImage = rgb2hsv(maskedRGBImage);
    %get H and S channels
    H = hsvImage(:, :, 1);
    S = hsvImage(:, :, 2);

    % figure;
    subplot(1, 2, 1);
    imshow(img);
    title('Original Image');

    subplot(1, 2, 2);
    imshow(imgAvg);
    title('Averaged Image');

    figure;
    subplot(2, 2, 1);
    imshow(imgAvg);
    title('Averaged Image');

    subplot(2, 2, 2);
    imshow(BW);
    title('Binarized image');

    subplot(2, 2, 3);
    imshow(maskedRGBImage);
    title('Removed Background image');

    subplot(2, 2, 4);
    imshow(hsvImage);
    title('Converted to HSV image');

    %store channel means for every image
    mean_yellow(1) = mean_yellow(1) + calculate_mean(H(BW));
    mean_yellow(2) = mean_yellow(2) + calculate_mean(S(BW));
end

%calculate means for the yellow (good) set
mean_yellow = mean_yellow / num_training;
%disp(yellow_mean_s);


%now need to process the test images
for i = 1:num_testing
    %reset mean values before every iteration
    mean_test = zeros(1, 2);

     %read and process images one at a time
    img = imread(sprintf(banana_folder + "unknown%d.JPEG", i));
    imgAvg = imfilter(img, averaging_filter, 'replicate');

    %remove background
    [BW, maskedRGBImage] = remove_background(imgAvg);

    %convert to hsv
    hsvImage = rgb2hsv(maskedRGBImage);
    %get H and S channels
    H = hsvImage(:, :, 1);
    S = hsvImage(:, :, 2);
    
    %store channel means for every image
    mean_test(1) = mean_test(1) + calculate_mean(H(BW));
    mean_test(2) = mean_test(2) + calculate_mean(S(BW));

    %now need to calculate euclidean distance and make the decision
    dist_green = sqrt((mean_test(1) - mean_green(1))^2 + (mean_test(2) - mean_green(2))^2);
    dist_yellow = sqrt((mean_test(1) - mean_yellow(1))^2 + (mean_test(2) - mean_yellow(2))^2);

    %classify based on euclidean distance
    if dist_green < dist_yellow
        fprintf('Test image unknown%d classified as: Green (Bad)\n', i);
    else
        fprintf('Test image unknown%d classified as: Yellow (Good Ripe)\n', i);
    end


    %debugging code
    % disp(['Mean H for test image unknown' num2str(i) ': ' num2str(mean_test(1))]);
    % disp(['Mean S for test image unknown' num2str(i) ': ' num2str(mean_test(2))]);
    % disp(['Mean H for green: ' num2str(mean_green(1))]);
    % disp(['Mean S for green: ' num2str(mean_green(2))]);
    % disp(['Mean H for yellow: ' num2str(mean_yellow(1))]);
    % disp(['Mean S for yellow: ' num2str(mean_yellow(2))]);
    disp(['Dist to green: ' num2str(dist_green)]);
    disp(['Dist to yellow: ' num2str(dist_yellow)]);

end



















function mean_value = calculate_mean(data)
    %this function calculates the mean of the input data
    
    %initialize sum and count
    total_sum = 0;
    count = 0;
    
    %loop through the data and accumulate
    for i = 1:length(data)
        total_sum = total_sum + data(i);
        count = count + 1;                
    end
    %calculate mean
    mean_value = total_sum / count;   
end