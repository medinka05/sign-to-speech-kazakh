function T = extractTrack(file, P)
% reads a video and finds the gloves in every used frame
% for every frame it saves the mask, hand centre, area, number of hands, hand size and time

v = VideoReader(file);                % open the video
T.fps = v.FrameRate / P.frameStep;    % frame rate after skipping frames
T.tStart = tic;                       % start the clock for latency

T.mask = {};  T.cent = zeros(0,2);    % empty lists for masks and centres
T.area = [];  T.nHands = [];  T.handSize = [];  T.tDone = [];  % empty lists for the other values

k = 0;                                % counter of all frames
i = 0;                                % counter of used frames
while hasFrame(v)                     % until the video ends
    fr = readFrame(v);                % read the next frame
    k = k + 1;                        % count it
    if mod(k-1, P.frameStep) ~= 0     % if this frame should be skipped
        continue;                     % go to the next frame
    end
    i = i + 1;                        % count the used frame

    [mask, f] = processFrame(fr, P);  % resize the frame and find the gloves
    T.mask{i}     = mask;             % save the mask
    T.cent(i,:)   = f.cent;           % save the hand centre
    T.area(i)     = f.area;           % save the hand area
    T.nHands(i)   = f.nHands;         % save the number of hands
    T.handSize(i) = f.handSize;       % save the hand size
    T.tDone(i) = toc(T.tStart);       % save the time when this frame was done
end
T.frameSize = size(T.mask{1});        % size of the frame, used for plots
end
