function T = extractTrack(file, P)
% EXTRACTTRACK  Read a clip and segment every used frame.
% Saves per frame: mask, centroid of both hands together, area, number of hands,
% hand size, and the time when the frame was finished (for latency).
% The centroid of the union of both hands is used, as in Section III-C of the report.
% The per-frame work is in processFrame.m (also used by liveDemo.m).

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

    [mask, f] = processFrame(fr, P);  % resize + rotate + glove mask + measurements
    T.mask{i}     = mask;             % keep the mask (needed later for the skeleton)
    T.cent(i,:)   = f.cent;           % NaN if no hand
    T.area(i)     = f.area;
    T.nHands(i)   = f.nHands;
    T.handSize(i) = f.handSize;
    T.tDone(i) = toc(T.tStart);       % time (s) when this frame was fully processed
end
T.frameSize = size(T.mask{1});        % [rows cols], used for plots
end
