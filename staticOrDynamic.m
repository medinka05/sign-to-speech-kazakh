function [isStatic, holdIdx, holdSec, twoHands] = staticOrDynamic(T, a, b, P)
% decides if the sign is static or dynamic
% a static letter has a hold, the hand stays still for some time
% we find the longest still part, raising and lowering the hand are fast so they do not count

idx = a:b;                                            % frames of the sign
twoHands = mean(T.nHands(idx) == 2) > P.twoHandFrac;  % check if it is a two handed sign

C  = movmean(T.cent(idx,:), P.smoothWin, 1, 'omitnan');   % smooth hand positions
hs = median(T.handSize(idx), 'omitnan');                  % hand size in pixels
speed = [sqrt(sum(diff(C).^2, 2)); NaN] * T.fps / hs;     % hand speed in hand sizes per second

still = speed < P.stillSpeedThr;                      % frames where the hand is almost not moving

d = diff([0; still; 0]);                              % shows where still parts start and end
s = find(d == 1);                                     % start of each still part
e = find(d == -1) - 1;                                % end of each still part
if isempty(s)                                         % if the hand is never still
    isStatic = false;  holdIdx = idx(round(end/2));  holdSec = 0;  % it is dynamic
    return;                                           % stop here
end
[len, j] = max(e - s + 1);                            % longest still part in frames
holdSec  = len / T.fps;                               % same in seconds

isStatic = (holdSec >= P.minHoldSec) && ~twoHands;    % long hold and one hand means static
holdIdx  = idx(round((s(j) + e(j)) / 2));             % middle frame of the hold
end
