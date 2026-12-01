function R = recognizeClip(file, TPL, P, doSpeak)
% RECOGNIZECLIP  Full pipeline for one clip: video -> label -> speech.
% Steps (Section III-C):  1 segment gloves  ->  find start/end of the sign
%   -> 4 static or dynamic?  -> 2+3 skeleton + IF-THEN rules   (static)
%                            -> 5 trajectory + DTW             (dynamic)
%   -> play cached Piper audio (Section III-D)
% Latency = time from finishing the last frame of the sign to the start of audio.

if nargin < 4, doSpeak = false; end

T = extractTrack(file, P);                   % steps 1: masks and centroids
[a, b] = activeRange(T, P);                  % start / end of the sign

R = struct('file', file, 'label', "unknown", 'isStatic', false, 'latency', NaN, ...
           'a', a, 'b', b, 'holdIdx', NaN, 'F', [], 'X', [], 'dist', NaN, 'dAll', [], 'T', T);
if isempty(a)
    warning('No glove found in %s', file);
    return;
end

[R.isStatic, R.holdIdx, R.medSpeed, twoHands] = staticOrDynamic(T, a, b, P);  % step 4

if R.isStatic
    R.F = staticFeatures(T.mask{R.holdIdx}, P);        % step 2: skeleton + palm + fingers
    R.label = classifyStatic(R.F, TPL.rules, P);       % step 3: IF-THEN rules
else
    R.X = trajFeature(T, a, b, P);                     % step 5a: trajectory
    sI  = a + round(P.startFrac * (b - a));            % handshape at the start of the motion
    Fs  = staticFeatures(T.mask{sI}, P);
    [R.label, R.dist, R.dAll] = classifyDynamic(R.X, twoHands, Fs.nFingers, TPL, P);  % step 5b: DTW
end

if doSpeak && R.label ~= "unknown"
    speakLabel(R.label, P);                            % starts audio, returns at once
end
R.latency = toc(T.tStart) - T.tDone(b);                % seconds from end of sign to audio start
end
