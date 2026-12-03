function E = evaluate(whichSet)
% measures accuracy for every sign, overall accuracy, confusion matrix and latency
% use "tune" while changing thresholds, "test" only once at the end, "templates" to check r01

if nargin < 1, whichSet = "test"; end            % default set is the test set
P = config_params();                             % load settings
V = vocabulary();                                % list of the 20 signs
load(P.tplFile, 'TPL');                          % load the templates

switch whichSet                                  % choose which repetitions to use
    case "tune",      reps = P.tuneReps;         % tuning clips
    case "test",      reps = P.testReps;         % test clips
    case "templates", reps = P.templateRep;      % template clips
end

files = dir(fullfile(P.dataDir, 'S*_r*.*'));     % all clips in the folder
yTrue = strings(0); yPred = strings(0); lat = [];  % true labels, predicted labels and latencies
for f = files.'                                  % go through all clips
    tok = regexp(f.name, '^S(\d+)_(.+)_r(\d+)\.\w+$', 'tokens', 'once');  % get id, name and repetition from the file name
    if isempty(tok) || ~ismember(str2double(tok{3}), reps), continue; end  % skip clips from other sets
    R = recognizeClip(fullfile(f.folder, f.name), TPL, P, false);  % recognize the clip without audio
    yTrue(end+1) = string(tok{2});               % save the true sign
    yPred(end+1) = R.label;                      % save the predicted sign
    lat(end+1)   = R.latency;                    % save the latency
    fprintf('%-28s -> %-16s %s\n', f.name, R.label, ternary(R.label == tok{2}, 'ok', 'WRONG'));  % print the result
end
if isempty(yTrue), error('No clips found for set "%s".', whichSet); end  % stop if no clips were found

classes = [V.key; "unknown"];                    % 20 signs plus unknown
[~, ti] = ismember(yTrue, classes);              % number of the true class
[~, pIdx] = ismember(yPred, classes);            % number of the predicted class
CM = accumarray([ti(:) pIdx(:)], 1, [numel(classes) numel(classes)]);  % confusion matrix, rows are true, columns are predicted

E.perClass = table(V.key, diag(CM(1:20, 1:20)) ./ max(sum(CM(1:20, :), 2), 1), ...
                   'VariableNames', {'sign', 'accuracy'});  % accuracy for every sign
E.overall  = mean(yTrue == yPred);               % overall accuracy
E.CM       = CM;                                 % save the confusion matrix
E.latencyMean = mean(lat);                       % mean latency
E.latencyMax  = max(lat);                        % maximum latency

disp(E.perClass);                                % print accuracy for every sign
fprintf('Overall accuracy: %.1f %%  (target >= 85 %%)\n', 100 * E.overall);  % print overall accuracy
fprintf('Latency: mean %.0f ms, max %.0f ms  (target < 1000 ms)\n', ...
        1000 * E.latencyMean, 1000 * E.latencyMax);  % print latency in milliseconds

figure;                                          % new window
heatmap(cellstr(classes), cellstr(classes), CM, 'XLabel', 'Predicted', 'YLabel', 'True', ...
        'Title', sprintf('Confusion matrix (%s set)', whichSet));  % draw the confusion matrix
end

function out = ternary(c, a, b)
% gives a if c is true, otherwise b
if c, out = a; else, out = b; end               % choose a or b
end
