function X = trajFeature(T, a, b, P)
% TRAJFEATURE  Step 5a: hand trajectory of a dynamic sign, normalized.
% Like Li et al. [6]: the centroid of the hand region in each frame forms the
% trajectory. We normalize it for position (subtract the mean point) and for
% scale (divide by hand size), as written in Section III-C.
% Output X is 2 x N (row 1 = x, row 2 = y), the format dtw() expects:
% rows = channels, columns = time samples.

idx = a:b;                                     % active frames only
C = T.cent(idx, :);                            % centroid of the union of both hands, N x 2

for d = 1:2                                    % frames where the glove was lost -> fill the gap
    C(:,d) = fillmissing(C(:,d), 'linear', 'EndValues', 'nearest');
end
C = movmean(C, P.smoothWin, 1);                % smooth out jitter

hs = median(T.handSize(idx), 'omitnan');       % hand size in pixels
C = (C - mean(C, 1)) / hs;                     % position-free and scale-free trajectory

X = C.';                                       % 2 x N for dtw
end
