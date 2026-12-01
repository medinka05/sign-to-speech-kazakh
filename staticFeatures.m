function F = staticFeatures(mask, P)
% STATICFEATURES  Step 2: skeleton, palm centre and finger features of ONE hand.
%  - palm centre = maximum of the distance transform (Raheja et al. [12])
%  - 1-pixel skeleton by thinning (Jain & Kumar [10]); short end branches are
%    pruned with a length threshold (simplified version of Shen et al. [11])
%  - skeleton endpoints far from the palm = extended fingers (Chen et al. [2])
%  - finger number / direction / distance as in Li & Zhang [4]

F = struct('nFingers', -1, 'meanAng', NaN, 'spreadAng', 0, 'maxDist', 0, ...
           'solidity', NaN, 'aspect', NaN, 'palm', [NaN NaN], 'r', NaN, ...
           'tips', zeros(0,2), 'skel', false(size(mask)), 'mask', mask);  % defaults (empty hand)

mask = bwareafilt(mask, 1);              % static letters are one-handed: keep the biggest blob
if ~any(mask(:))                         % no hand -> return defaults (nFingers = -1)
    return;
end
mask = imfill(mask, 'holes');            % solid hand shape
F.mask = mask;

D = bwdist(~mask);                       % distance of every hand pixel to the nearest background pixel
[r, iMax] = max(D(:));                   % largest distance = radius of the biggest circle inside the hand
[py, px]  = ind2sub(size(D), iMax);      % its position = palm centre [12]
F.palm = [px py];
F.r    = r;                              % palm radius, used as the size unit for the hand

minBranch = max(3, round(P.minBranchFrac * r));       % prune length in pixels (at least 3)
sk = bwskel(mask, 'MinBranchLength', minBranch);      % thin to 1 pixel + remove short spurs [10],[11]
F.skel = sk;

[ey, ex] = find(bwmorph(sk, 'endpoints'));  % skeleton endpoints (row = y, col = x)
dx = ex - px;                               % vector palm centre -> endpoint
dy = py - ey;                               % minus because image y goes DOWN, we want y UP
dist = hypot(dx, dy) / r;                   % distance in palm radii (size independent)
ang  = atan2d(dy, dx);                      % direction in degrees: 0 = right, 90 = up, -90 = down

isWrist = abs(ang + 90) < P.wristConeDeg;   % pointing straight down = the wrist / glove cuff
tip = (dist > P.tipDistFactor) & ~isWrist;  % far from the palm and not the wrist = extended finger

F.nFingers = nnz(tip);                       % number of extended fingers (branches)
F.tips     = [ex(tip) ey(tip)];              % fingertip positions (for plotting)
if F.nFingers > 0
    a = ang(tip);
    F.meanAng   = atan2d(mean(sind(a)), mean(cosd(a)));  % circular mean (so 170 and -170 average to 180)
    F.spreadAng = max(a) - min(a);                       % how wide the fingers are spread
    F.maxDist   = max(dist(tip));                        % longest finger in palm radii
end

st = regionprops(mask, 'Solidity', 'BoundingBox');  % shape descriptors of the whole hand
F.solidity = st(1).Solidity;                        % area / convex hull area: fist ~ high, spread fingers ~ low
F.aspect   = st(1).BoundingBox(4) / st(1).BoundingBox(3);  % height / width of the hand box
end
