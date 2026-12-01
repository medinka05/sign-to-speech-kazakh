function E = evaluate(whichSet)
% EVALUATE  Metrics of Section III-E: per-class accuracy, overall accuracy,
% 20x20 confusion matrix and latency.
%   evaluate("tune")       -> reps 02-06, use this while changing thresholds
%   evaluate("test")       -> reps 07-15, run ONLY at the end (final numbers)
%   evaluate("templates")  -> r01 only, sanity check now (should be ~100%)

if nargin < 1, whichSet = "test"; end
P = config_params();
V = vocabulary();
load(P.tplFile, 'TPL');

switch whichSet                                  % which repetitions to use
    case "tune",      reps = P.tuneReps;
    case "test",      reps = P.testReps;
    case "templates", reps = P.templateRep;
end

files = dir(fullfile(P.dataDir, 'S*_r*.*'));     % all clips
yTrue = strings(0); yPred = strings(0); lat = [];
for f = files.'
    tok = regexp(f.name, '^S(\d+)_(.+)_r(\d+)\.\w+$', 'tokens', 'once');  % {id, key, rep}
    if isempty(tok) || ~ismember(str2double(tok{3}), reps), continue; end
    R = recognizeClip(fullfile(f.folder, f.name), TPL, P, false);  % no audio during evaluation
    yTrue(end+1) = string(tok{2});  %#ok<AGROW>
    yPred(end+1) = R.label;         %#ok<AGROW>
    lat(end+1)   = R.latency;       %#ok<AGROW>
    fprintf('%-28s -> %-16s %s\n', f.name, R.label, ternary(R.label == tok{2}, 'ok', 'WRONG'));
end
if isempty(yTrue), error('No clips found for set "%s".', whichSet); end

classes = [V.key; "unknown"];                    % 20 signs + reject class
[~, ti] = ismember(yTrue, classes);              % true class index
[~, pIdx] = ismember(yPred, classes);            % predicted class index
CM = accumarray([ti(:) pIdx(:)], 1, [numel(classes) numel(classes)]);  % rows = true, cols = predicted

E.perClass = table(V.key, diag(CM(1:20, 1:20)) ./ max(sum(CM(1:20, :), 2), 1), ...
                   'VariableNames', {'sign', 'accuracy'});           % correct / total for each sign
E.overall  = mean(yTrue == yPred);
E.CM       = CM;
E.latencyMean = mean(lat);
E.latencyMax  = max(lat);

disp(E.perClass);
fprintf('Overall accuracy: %.1f %%  (target >= 85 %%)\n', 100 * E.overall);
fprintf('Latency: mean %.0f ms, max %.0f ms  (target < 1000 ms)\n', ...
        1000 * E.latencyMean, 1000 * E.latencyMax);

figure;                                          % confusion matrix picture for the report
heatmap(cellstr(classes), cellstr(classes), CM, 'XLabel', 'Predicted', 'YLabel', 'True', ...
        'Title', sprintf('Confusion matrix (%s set)', whichSet));
end

function out = ternary(c, a, b)
% small helper: a if c is true, else b
if c, out = a; else, out = b; end
end
