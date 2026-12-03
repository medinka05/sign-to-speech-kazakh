function [a, b] = activeRange(T, P)
% finds the frame where the sign starts (a) and where it ends (b)
% every clip starts and ends with the hands at rest, so we cut those rest frames

det = find(T.area > 0);              % frames where a hand was found
if isempty(det)                      % if there is no hand in the whole clip
    a = []; b = [];                  % return empty start and end
    return;                          % and stop here
end

hs = median(T.handSize(det), 'omitnan');  % typical hand size in pixels
r  = P.restRadius * hs;                   % radius around the rest position in pixels

p0 = T.cent(det(1), :);               % rest position at the start of the clip
p1 = T.cent(det(end), :);             % rest position at the end of the clip

a = det(1);                           % start from the first frame with a hand
while a < det(end) && (T.area(a) == 0 || norm(T.cent(a,:) - p0) < r)
    a = a + 1;                        % move forward while the hand is missing or still at rest
end

b = det(end);                         % start from the last frame with a hand
while b > a && (T.area(b) == 0 || norm(T.cent(b,:) - p1) < r)
    b = b - 1;                        % move backward while the hand is missing or already at rest
end

if b - a < 3                          % if almost nothing is left
    a = det(1);                       % use the first frame with a hand
    b = det(end);                     % and the last frame with a hand
end
end
