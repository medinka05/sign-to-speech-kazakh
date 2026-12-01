function calibrateGloveHSV(file, tSec, saveFile)
% CALIBRATEGLOVEHSV  Choose the HSV thresholds from your own video (do this once).
% The report says the first clips are used "to choose the first thresholds".
% You draw a polygon on the GLOVE and one on the SHIRT. The code takes the
% glove colour range and puts the V and S limits between glove and shirt.
% Example: calibrateGloveHSV('videos/S03_B_r01.mp4', 1.5)   % frame at 1.5 s
% Live:    calibrateGloveHSV(frame, [], P.liveCalibFile)    % frame = webcam image,
%          already resized like the live pipeline (liveDemo does this for you, key 'c')

P = config_params();
if nargin < 3 || isempty(saveFile), saveFile = P.calibFile; end
if isnumeric(file)                             % an image was given (webcam frame)
    fr = file;
else
    v = VideoReader(file);
    v.CurrentTime = tSec;                      % jump to a frame where the glove is clearly visible
    fr = imresize(readFrame(v), P.scale);      % same size as in the pipeline
    if P.rotateDeg ~= 0, fr = imrotate(fr, P.rotateDeg); end
end
hsv = rgb2hsv(fr);
H = hsv(:,:,1); S = hsv(:,:,2); V = hsv(:,:,3);

figure; imshow(fr);
title('Draw a polygon INSIDE the GLOVE, double-click to finish');
g = roipoly;                                   % glove pixels
title('Now draw a polygon on the dark SHIRT, double-click to finish');
s = roipoly;                                   % shirt pixels (the hard negative)

pct = @(x, p) prc(x, p);                       % percentile helper (no toolbox needed)

hMin = pct(H(g), 1)  - 0.02;                   % glove hue range with a small margin
hMax = pct(H(g), 99) + 0.02;

vGlove = pct(V(g), 2);   vShirt = pct(V(s), 98);   % darkest glove vs brightest shirt
sGlove = pct(S(g), 2);   sShirt = pct(S(s), 98);

if vShirt < vGlove
    vMin = (vGlove + vShirt) / 2;              % brightness separates them: put the limit in the middle
else
    vMin = vGlove - 0.02;
    warning('Glove and shirt overlap in brightness. Use more light or a brighter glove.');
end
sMin = max(0.15, min(sGlove - 0.05, (sGlove + sShirt) / 2));  % saturation limit, never too low

save(saveFile, 'hMin', 'hMax', 'sMin', 'vMin');
fprintf('Saved to %s: H %.2f-%.2f, S >= %.2f, V >= %.2f\n', saveFile, hMin, hMax, sMin, vMin);

P.hMin = hMin; P.hMax = hMax;                  % use the new numbers for the check
P.sMin = sMin; P.vMin = vMin;
mask = segmentGlove(fr, P);                    % test them on the same frame
figure; imshowpair(fr, mask, 'montage');
title('Check: only the gloves should be white');
end

function q = prc(x, p)
% simple percentile: sort and take the value at position p%
x = sort(x(:));
q = x(max(1, min(numel(x), round(p/100 * numel(x)))));
end
