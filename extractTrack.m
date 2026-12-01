function T = extractTrack(file, P)
% EXTRACTTRACK  Read a clip and segment every used frame.
% Saves per frame: mask, centroid of both hands together, area, number of hands,
% hand size, and the time when the frame was finished (for latency).
% The centroid of the union of both hands is used, as in Section III-C of the report.

v = VideoReader(file);                % open the video
T.fps = v.FrameRate / P.frameStep;    % effective frame rate after skipping frames
T.tStart = tic;                       % start clock (used to measure latency later)

T.mask = {};  T.cent = zeros(0,2);    % empty containers, they grow frame by frame
T.area = [];  T.nHands = [];  T.handSize = [];  T.tDone = [];

k = 0;                                % counter of ALL frames in the file
i = 0;                                % counter of USED frames
while hasFrame(v)                     % loop until the video ends
    fr = readFrame(v);                % read next frame (must read it even if we skip it)
    k = k + 1;
    if mod(k-1, P.frameStep) ~= 0     % keep frames 1, 3, 5, ... when frameStep = 2
        continue;
    end
    i = i + 1;

    fr = imresize(fr, P.scale);               % make it smaller -> faster
    if P.rotateDeg ~= 0
        fr = imrotate(fr, P.rotateDeg);       % fix sideways iPhone video
    end

    [mask, st] = segmentGlove(fr, P);         % step 1: glove mask
    T.mask{i} = mask;                         % keep the mask (needed later for the skeleton)

    if isempty(st)                            % no hand visible in this frame
        T.cent(i,:)    = [NaN NaN];           % NaN = "no measurement"
        T.area(i)      = 0;
        T.nHands(i)    = 0;
        T.handSize(i)  = NaN;
    else
        A = [st.Area];                                  % areas of the 1 or 2 blobs
        C = reshape([st.Centroid], 2, []).';            % their centroids, one row per blob [x y]
        T.cent(i,:)   = sum(C .* A.', 1) / sum(A);      % area-weighted mean = centroid of the union
        T.area(i)     = sum(A);                         % total hand area
        T.nHands(i)   = numel(A);                       % 1 or 2 blobs
        T.handSize(i) = sqrt(max(A));                   % size of the bigger hand in pixels (scale unit)
    end
    T.tDone(i) = toc(T.tStart);               % time (s) when this frame was fully processed
end
T.frameSize = size(T.mask{1});                % [rows cols], used for plots
end
