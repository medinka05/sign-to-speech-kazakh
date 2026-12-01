%% MAIN_DEMO  Run the whole system on one clip and hear the result.
% Order of first use:
%   1) put the renamed clips in the "videos" folder
%   2) calibrateGloveHSV('videos/S03_B_r01.mp4', 1.5)   -> glove thresholds
%   3) run this script (it builds templates the first time)
%   4) makeSpeechCache(config_params())                 -> audio (once, needs Piper)

clear; clc; close all;
P = config_params();                         % all settings

if isfile(P.tplFile)
    load(P.tplFile, 'TPL');                  % templates already made
else
    TPL = buildTemplates(P);                 % first run: make them from the r01 clips
end

file = findClip(P, 4, "V", 1);          % <- change sign id / key / repetition here
R = recognizeClip(file, TPL, P, true);       % true = play the audio

fprintf('\nFile: %s\nRecognized: %s   (static = %d)\nLatency: %.0f ms\n', ...
        file, R.label, R.isStatic, 1000 * R.latency);
if ~R.isStatic
    [ds, o] = sort(R.dAll);                  % show the 3 closest templates
    for k = 1:3
        fprintf('  %d. %-16s DTW = %.3f\n', k, TPL.dyn(o(k)).key, ds(k));
    end
end
showResult(R);
