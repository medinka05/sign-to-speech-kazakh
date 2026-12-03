% runs the whole system on one video clip and plays the result
% before the first run put the clips in the videos folder and calibrate the glove colour

clear; clc; close all;                       % clean the workspace, the command window and the figures
P = config_params();                         % load settings

if isfile(P.tplFile)                         % if templates are already saved
    load(P.tplFile, 'TPL');                  % load them
else
    TPL = buildTemplates(P);                 % otherwise make them from the r01 clips
end

file = findClip(P, 4, "V", 1);               % choose the clip, change the sign number, name and repetition here
R = recognizeClip(file, TPL, P, true);       % recognize the clip and play the audio

fprintf('\nFile: %s\nRecognized: %s   (static = %d)\nLatency: %.0f ms\n', ...
        file, R.label, R.isStatic, 1000 * R.latency);  % print the result
if ~R.isStatic                               % for a dynamic sign
    [ds, o] = sort(R.dAll);                  % sort the templates by distance
    for k = 1:3                              % take the 3 closest
        fprintf('  %d. %-16s DTW = %.3f\n', k, TPL.dyn(o(k)).key, ds(k));  % and print them
    end
end
showResult(R);                               % show the pictures
