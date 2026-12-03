function F = staticFeatures(mask, P)
% finds the skeleton, palm centre and fingers of one hand
% palm centre is the point farthest from the edge of the hand
% skeleton end points far from the palm are the fingers

F = struct('nFingers', -1, 'meanAng', NaN, 'spreadAng', 0, 'maxDist', 0, ...
           'solidity', NaN, 'aspect', NaN, 'palm', [NaN NaN], 'r', NaN, ...
           'tips', zeros(0,2), 'skel', false(size(mask)), 'mask', mask);  % default values for an empty hand

mask = bwareafilt(mask, 1);              % keep only the biggest hand
if ~any(mask(:))                         % if there is no hand
    return;                              % return the default values
end
mask = imfill(mask, 'holes');            % fill holes in the hand
F.mask = mask;                           % save the mask

D = bwdist(~mask);                       % distance of every hand pixel to the edge
[r, iMax] = max(D(:));                   % biggest distance, this is the palm radius
[py, px]  = ind2sub(size(D), iMax);      % position of that point, the palm centre
F.palm = [px py];                        % save the palm centre
F.r    = r;                              % save the palm radius

minBranch = max(3, round(P.minBranchFrac * r));       % shortest branch we keep, at least 3 pixels
sk = bwskel(mask, 'MinBranchLength', minBranch);      % thin the hand to a 1 pixel skeleton and remove short branches
F.skel = sk;                                          % save the skeleton

[ey, ex] = find(bwmorph(sk, 'endpoints'));  % end points of the skeleton
dx = ex - px;                               % horizontal distance from the palm
dy = py - ey;                               % vertical distance from the palm, up is positive
dist = hypot(dx, dy) / r;                   % distance in palm radii
ang  = atan2d(dy, dx);                      % direction in degrees, 90 is up and -90 is down

isWrist = abs(ang + 90) < P.wristConeDeg;   % end points pointing down are the wrist
tip = (dist > P.tipDistFactor) & ~isWrist;  % far from the palm and not the wrist means a finger

F.nFingers = nnz(tip);                       % number of fingers
F.tips     = [ex(tip) ey(tip)];              % fingertip positions
if F.nFingers > 0                            % if there are fingers
    a = ang(tip);                            % their directions
    F.meanAng   = atan2d(mean(sind(a)), mean(cosd(a)));  % average direction
    F.spreadAng = max(a) - min(a);                       % how wide the fingers are spread
    F.maxDist   = max(dist(tip));                        % length of the longest finger
end

st = regionprops(mask, 'Solidity', 'BoundingBox');  % shape values of the hand
F.solidity = st(1).Solidity;                        % area divided by convex hull area, a fist is high
F.aspect   = st(1).BoundingBox(4) / st(1).BoundingBox(3);  % height divided by width
end
