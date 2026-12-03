function R = recognizeClip(file, TPL, P, doSpeak)
% recognizes one video clip and can play the audio

if nargin < 4, doSpeak = false; end          % by default do not play audio

T = extractTrack(file, P);                   % find the gloves in all frames
R = classifyTrack(T, TPL, P, doSpeak, file); % find the sign and play the audio
end
