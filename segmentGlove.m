function [mask, st] = segmentGlove(rgb, P)
% SEGMENTGLOVE  Step 1 of the pipeline: find the blue gloves in one frame.
% Same idea as HSV skin thresholding in [2],[5],[9], but we threshold the
% GLOVE colour instead of skin. HSV separates colour (H) from brightness (V) [9],
% so one hue range works for the whole glove even with small shading changes.
% Why gloves: the wall is beige (skin-like) and the face is skin, so a skin
% threshold would also pick the wall and the face. Blue appears nowhere else
% except the dark shirt, which we remove with the V threshold.
%
% Output: mask = binary image with at most 2 blobs (the hands)
%         st   = regionprops of those blobs (Area, Centroid)

hsv = rgb2hsv(rgb);                  % RGB -> HSV, all channels in [0,1]
H = hsv(:,:,1);                      % hue: which colour
S = hsv(:,:,2);                      % saturation: how strong the colour is
V = hsv(:,:,3);                      % value: how bright

mask = (H >= P.hMin) & (H <= P.hMax) ...  % blue hue
     & (S >= P.sMin) ...                   % strong colour (not grey / white / beige)
     & (V >= P.vMin);                      % bright enough (not the dark navy shirt)

mask = imopen(mask,  strel('disk', P.openR));   % opening = erode then dilate: kills small noise dots
mask = imclose(mask, strel('disk', P.closeR));  % closing = dilate then erode: closes small cracks in the glove
mask = imfill(mask, 'holes');                   % fill holes inside the hand (shadows, folds)

minA = round(P.minHandFrac * numel(mask));      % smallest area that can be a hand (in pixels)
mask = bwareaopen(mask, minA);                  % remove blobs smaller than that
mask = bwareafilt(mask, 2);                     % keep only the 2 largest blobs = up to two hands

st = regionprops(mask, 'Area', 'Centroid');     % area and centre of every remaining blob
end
