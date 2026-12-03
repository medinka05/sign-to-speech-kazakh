function [label, dBest, dAll] = classifyDynamic(X, twoHands, startFingers, TPL, P)
% compares the hand path with the 16 dynamic templates using dtw
% dtw can match two paths with the same shape even if one is faster
% the closest template gives the answer

nT   = numel(TPL.dyn);                           % number of dynamic templates
dAll = inf(1, nT);                               % distance to each template
Nx   = size(X, 2);                               % length of the test path

for k = 1:nT                                     % go through all templates
    Y  = TPL.dyn(k).X;                           % path of this template
    Ny = size(Y, 2);                             % its length
    w  = max(round(P.dtwWindowFrac * max(Nx, Ny)), 1);  % size of the dtw window
    d  = dtw(X, Y, w);                           % dtw distance between the two paths
    d  = d / (Nx + Ny);                          % divide by length so long signs are not punished
    if TPL.dyn(k).twoHands ~= twoHands           % if the number of hands is different
        d = d * P.handPenalty;                   % make the distance bigger
    end
    dAll(k) = d;                                 % save the distance
end

[ds, order] = sort(dAll);                        % sort templates from closest to farthest
best = order(1);                                 % the closest one

if nT > 1 && ds(2) < P.tieRatio * ds(1)          % if the second one is almost as close
    second = order(2);                           % take the second one
    if TPL.dyn(second).startFingers == startFingers && ...
       TPL.dyn(best).startFingers   ~= startFingers  % and only its finger count matches
        best = second;                           % then choose the second one
    end
end

dBest = dAll(best);                              % distance of the chosen template
if dBest > P.rejectThr                           % if it is still too far
    label = "unknown";                           % the sign is unknown
else
    label = TPL.dyn(best).key;                   % otherwise take the name of the template
end
end
