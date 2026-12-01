function [a, b] = activeRange(T, P)
% ACTIVERANGE  Find where the sign starts (a) and ends (b).
% Each clip starts and ends with the hands at rest (Section III-B).
% Rest position = where the hands are in the first / last frame with a hand.
% We cut frames at the start while the hand is still near that start position,
% and frames at the end once the hand is back near the end position.
% Works also if the hands are out of the frame at rest (those frames have no hand).

det = find(T.area > 0);              % frames where a hand was found
if isempty(det)                      % no hand in the whole clip
    a = []; b = [];
    return;
end

hs = median(T.handSize(det), 'omitnan');  % typical hand size in pixels
r  = P.restRadius * hs;                   % "near rest" radius in pixels

p0 = T.cent(det(1), :);               % rest position at the start
p1 = T.cent(det(end), :);             % rest position at the end

a = det(1);                           % move start forward ...
while a < det(end) && (T.area(a) == 0 || norm(T.cent(a,:) - p0) < r)
    a = a + 1;                        % ... while there is no hand or it is still at rest
end

b = det(end);                         % move end backward ...
while b > a && (T.area(b) == 0 || norm(T.cent(b,:) - p1) < r)
    b = b - 1;                        % ... while there is no hand or it is already at rest
end

if b - a < 3                          % almost nothing left (sign done very close to rest)
    a = det(1);                       % then just use all frames with a hand
    b = det(end);
end
end
