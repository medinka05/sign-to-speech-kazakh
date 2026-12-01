function R = recognizeClip(file, TPL, P, doSpeak)
% RECOGNIZECLIP  Full pipeline for one clip: video -> label -> speech.
% Step 1 (segment gloves) is in extractTrack, everything after it is in
% classifyTrack, which the live webcam version (liveDemo) uses too.

if nargin < 4, doSpeak = false; end

T = extractTrack(file, P);                   % step 1: masks and centroids
R = classifyTrack(T, TPL, P, doSpeak, file); % steps 2-6
end
