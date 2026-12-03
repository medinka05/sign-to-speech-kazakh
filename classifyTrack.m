function R = classifyTrack(T, TPL, P, doSpeak, file)
% everything after finding the gloves: finds the sign and says it
% it is used for video clips and for the webcam

if nargin < 4, doSpeak = false; end          % by default do not play audio
if nargin < 5, file = ""; end                % by default there is no file name

[a, b] = activeRange(T, P);                  % start and end frame of the sign

R = struct('file', file, 'label', "unknown", 'isStatic', false, 'latency', NaN, ...
           'a', a, 'b', b, 'holdIdx', NaN, 'medSpeed', NaN, 'F', [], 'X', [], ...
           'dist', NaN, 'dAll', [], 'T', T);  % result with default values
if isempty(a)                                % if no glove was found
    warning('No glove found in %s', file);   % tell the user
    return;                                  % and stop here
end

[R.isStatic, R.holdIdx, R.medSpeed, twoHands] = staticOrDynamic(T, a, b, P);  % static or dynamic sign

if R.isStatic                                          % for a static letter
    R.F = staticFeatures(T.mask{R.holdIdx}, P);        % skeleton, palm and fingers
    R.label = classifyStatic(R.F, TPL.rules, P);       % check the if-then rules
else                                                   % for a dynamic sign
    R.X = trajFeature(T, a, b, P);                     % normalized hand path
    sI  = a + round(P.startFrac * (b - a));            % frame near the start of the motion
    Fs  = staticFeatures(T.mask{sI}, P);               % hand shape at that frame
    [R.label, R.dist, R.dAll] = classifyDynamic(R.X, twoHands, Fs.nFingers, TPL, P);  % compare paths with dtw
end

if doSpeak && R.label ~= "unknown"                     % if we know the sign and audio is on
    speakLabel(R.label, P);                            % play the kazakh audio
end
R.latency = toc(T.tStart) - T.tDone(b);                % time from the end of the sign to the audio
end
