function X = trajFeature(T, a, b, P)
% makes the hand path of a dynamic sign
% the path is moved to the centre and divided by hand size, so place and distance do not matter

idx = a:b;                                     % frames of the sign
C = T.cent(idx, :);                            % hand centres in these frames

for d = 1:2                                    % for x and y
    C(:,d) = fillmissing(C(:,d), 'linear', 'EndValues', 'nearest');  % fill frames where the glove was lost
end
C = movmean(C, P.smoothWin, 1);                % smooth the path

hs = median(T.handSize(idx), 'omitnan');       % hand size in pixels
C = (C - mean(C, 1)) / hs;                     % move to the centre and divide by hand size

X = C.';                                       % turn it so rows are x and y, as dtw needs
end
