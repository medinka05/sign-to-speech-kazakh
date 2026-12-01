function [isStatic, holdIdx, holdSec, twoHands] = staticOrDynamic(T, a, b, P)
% STATICORDYNAMIC  Static if the hand stays still long enough (the hold).
% We find the longest run of consecutive "still" frames. Rising and lowering
% are fast, so they are never still and do not affect the result.

idx = a:b;                                            % active frames
twoHands = mean(T.nHands(idx) == 2) > P.twoHandFrac;  % two-handed sign?

C  = movmean(T.cent(idx,:), P.smoothWin, 1, 'omitnan');   % smoothed centre (skip missing frames)
hs = median(T.handSize(idx), 'omitnan');                  % hand size in pixels
speed = [sqrt(sum(diff(C).^2, 2)); NaN] * T.fps / hs;     % speed of each frame, hand-sizes/s

still = speed < P.stillSpeedThr;                      % true = hand almost not moving (NaN -> false)

d = diff([0; still; 0]);                              % +1 where a still run starts, -1 after it ends
s = find(d == 1);                                     % start of each still run
e = find(d == -1) - 1;                                % end of each still run
if isempty(s)                                         % never still -> dynamic
    isStatic = false;  holdIdx = idx(round(end/2));  holdSec = 0;
    return;
end
[len, j] = max(e - s + 1);                            % longest still run (in frames)
holdSec  = len / T.fps;                               % ... in seconds

isStatic = (holdSec >= P.minHoldSec) && ~twoHands;    % long hold + one hand -> static letter
holdIdx  = idx(round((s(j) + e(j)) / 2));             % middle frame of the hold -> for the skeleton
end