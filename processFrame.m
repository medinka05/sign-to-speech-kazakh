function [mask, f, fr] = processFrame(fr, P)
% PROCESSFRAME  Step 0+1 for ONE frame: resize, rotate, segment the gloves.
% Shared by extractTrack (video files) and liveDemo (webcam), so both paths
% use exactly the same preprocessing.
% Output: mask = glove mask, f = per-frame measurements, fr = the resized frame.

fr = imresize(fr, P.scale);                   % make it smaller -> faster
if P.rotateDeg ~= 0
    fr = imrotate(fr, P.rotateDeg);           % fix sideways video
end

[mask, st] = segmentGlove(fr, P);             % step 1: glove mask

if isempty(st)                                % no hand visible in this frame
    f = struct('cent', [NaN NaN], 'area', 0, 'nHands', 0, 'handSize', NaN);
else
    A = [st.Area];                            % areas of the 1 or 2 blobs
    C = reshape([st.Centroid], 2, []).';      % their centroids, one row per blob [x y]
    f.cent     = sum(C .* A.', 1) / sum(A);   % area-weighted mean = centroid of the union
    f.area     = sum(A);                      % total hand area
    f.nHands   = numel(A);                    % 1 or 2 blobs
    f.handSize = sqrt(max(A));                % size of the bigger hand in pixels (scale unit)
end
end
