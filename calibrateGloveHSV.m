function calibrateGloveHSV(file, tSec, saveFile)
% finds good hsv thresholds for the blue glove
% you draw one shape on the glove and one on the shirt, the code finds limits between them
% for a video give the file name and the second where the glove is clearly visible
% for the webcam the live demo gives it one camera image (key c)

P = config_params();                                         % load settings
if nargin < 3 || isempty(saveFile), saveFile = P.calibFile; end  % default file to save the result
if isnumeric(file)                                           % if we got an image and not a file name
    fr = file;                                               % use the image as it is
else                                                         % if we got a video file
    v = VideoReader(file);                                   % open the video
    v.CurrentTime = tSec;                                    % jump to the chosen second
    fr = imresize(readFrame(v), P.scale);                    % read one frame and make it smaller
    if P.rotateDeg ~= 0, fr = imrotate(fr, P.rotateDeg); end % rotate it if needed
end
hsv = rgb2hsv(fr);                                           % convert the frame to hsv
H = hsv(:,:,1); S = hsv(:,:,2); V = hsv(:,:,3);              % take hue, saturation and brightness

figure; imshow(fr);                                          % show the frame
title('Draw a polygon INSIDE the GLOVE, double-click to finish');  % ask to draw on the glove
g = roipoly;                                                 % pixels of the glove
title('Now draw a polygon on the dark SHIRT, double-click to finish');  % ask to draw on the shirt
s = roipoly;                                                 % pixels of the shirt

pct = @(x, p) prc(x, p);                                     % short name for the percentile helper

hMin = pct(H(g), 1)  - 0.02;                                 % lowest glove hue with a small margin
hMax = pct(H(g), 99) + 0.02;                                 % highest glove hue with a small margin

vGlove = pct(V(g), 2);   vShirt = pct(V(s), 98);             % darkest glove pixel and brightest shirt pixel
sGlove = pct(S(g), 2);   sShirt = pct(S(s), 98);             % same for saturation

if vShirt < vGlove                                           % if the glove is brighter than the shirt
    vMin = (vGlove + vShirt) / 2;                            % put the brightness limit in the middle
else                                                         % if they overlap
    vMin = vGlove - 0.02;                                    % use the glove value with a small margin
    warning('Glove and shirt overlap in brightness. Use more light or a brighter glove.');  % warn the user
end
sMin = max(0.15, min(sGlove - 0.05, (sGlove + sShirt) / 2));  % saturation limit, not lower than 0.15

save(saveFile, 'hMin', 'hMax', 'sMin', 'vMin');              % save the four limits
fprintf('Saved to %s: H %.2f-%.2f, S >= %.2f, V >= %.2f\n', saveFile, hMin, hMax, sMin, vMin);  % print them

P.hMin = hMin; P.hMax = hMax;                                % use the new hue limits
P.sMin = sMin; P.vMin = vMin;                                % use the new saturation and brightness limits
mask = segmentGlove(fr, P);                                  % find the glove with the new limits
figure; imshowpair(fr, mask, 'montage');                     % show frame and mask side by side
title('Check: only the gloves should be white');             % only the gloves should be white
end

function q = prc(x, p)
% simple percentile without any toolbox
x = sort(x(:));                                              % sort all values
q = x(max(1, min(numel(x), round(p/100 * numel(x)))));       % take the value at p percent
end
