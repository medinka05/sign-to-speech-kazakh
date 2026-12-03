function [mask, st] = segmentGlove(rgb, P)
% finds the blue gloves in one frame using hsv colour limits
% we use gloves because the wall is beige like skin and the face is also skin
% the navy shirt has the same colour but it is darker, so the brightness limit removes it

hsv = rgb2hsv(rgb);                  % convert the frame to hsv
H = hsv(:,:,1);                      % hue, the colour
S = hsv(:,:,2);                      % saturation, how strong the colour is
V = hsv(:,:,3);                      % value, how bright it is

mask = (H >= P.hMin) & (H <= P.hMax) ...  % blue colour
     & (S >= P.sMin) ...                   % strong colour, not grey or beige
     & (V >= P.vMin);                      % bright enough, not the dark shirt

mask = imopen(mask,  strel('disk', P.openR));   % opening removes small noise dots
mask = imclose(mask, strel('disk', P.closeR));  % closing fills small cracks in the glove
mask = imfill(mask, 'holes');                   % fill holes inside the hand

minA = round(P.minHandFrac * numel(mask));      % smallest area that can be a hand
mask = bwareaopen(mask, minA);                  % remove smaller blobs
mask = bwareafilt(mask, 2);                     % keep only the 2 biggest blobs, the two hands

st = regionprops(mask, 'Area', 'Centroid');     % area and centre of every hand
end
