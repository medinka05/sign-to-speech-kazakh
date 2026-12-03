function [mask, f, fr] = processFrame(fr, P)
% prepares one frame and finds the gloves in it
% it is used for video clips and for the webcam, so both work the same way

fr = imresize(fr, P.scale);                   % make the frame smaller
if P.rotateDeg ~= 0                           % if rotation is needed
    fr = imrotate(fr, P.rotateDeg);           % rotate the frame
end

[mask, st] = segmentGlove(fr, P);             % find the gloves

if isempty(st)                                % if no hand is visible
    f = struct('cent', [NaN NaN], 'area', 0, 'nHands', 0, 'handSize', NaN);  % empty values
else
    A = [st.Area];                            % areas of the hands
    C = reshape([st.Centroid], 2, []).';      % centres of the hands, one row per hand
    f.cent     = sum(C .* A.', 1) / sum(A);   % common centre of both hands
    f.area     = sum(A);                      % total hand area
    f.nHands   = numel(A);                    % number of hands
    f.handSize = sqrt(max(A));                % size of the bigger hand in pixels
end
end
