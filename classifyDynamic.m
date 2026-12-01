function [label, dBest, dAll] = classifyDynamic(X, twoHands, startFingers, TPL, P)
% CLASSIFYDYNAMIC  Step 5b: compare the trajectory with the 16 templates by DTW.
% DTW (dynamic time warping) lines up two sequences that have the same shape
% but different speed, and returns the summed distance along the best alignment.
% One stored template per sign, no training (Li et al. [6]).
% The warping path is restricted to a window around the diagonal (Sakoe-Chiba
% band), which makes it faster and stops unrealistic warps [6].
% Extra rules from the report:
%  - one- vs two-handed: soft penalty if the hand count differs from the template
%  - signs with almost the same path: finger count at the start breaks the tie
%  - too far from every template -> "unknown"

nT   = numel(TPL.dyn);
dAll = inf(1, nT);                               % distance to each template
Nx   = size(X, 2);                               % length of the test trajectory

for k = 1:nT
    Y  = TPL.dyn(k).X;                           % template trajectory, 2 x M
    Ny = size(Y, 2);
    w  = max(round(P.dtwWindowFrac * max(Nx, Ny)), 1);  % window size in samples
    d  = dtw(X, Y, w);                           % Signal Processing Toolbox DTW, Euclidean distance
    d  = d / (Nx + Ny);                          % divide by length so long signs are not punished
    if TPL.dyn(k).twoHands ~= twoHands
        d = d * P.handPenalty;                   % wrong number of hands -> less likely
    end
    dAll(k) = d;
end

[ds, order] = sort(dAll);                        % best template first
best = order(1);

if nT > 1 && ds(2) < P.tieRatio * ds(1)          % two templates almost equally close?
    second = order(2);
    if TPL.dyn(second).startFingers == startFingers && ...
       TPL.dyn(best).startFingers   ~= startFingers
        best = second;                           % the handshape agrees with the 2nd -> take it
    end
end

dBest = dAll(best);
if dBest > P.rejectThr
    label = "unknown";                           % movement not like any known sign
else
    label = TPL.dyn(best).key;
end
end
