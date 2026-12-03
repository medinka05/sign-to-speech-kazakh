function TPL = buildTemplates(P)
% makes the templates from the r01 clips
% static letters get one rule each, dynamic signs get one trajectory each
% it also prints if the static or dynamic decision is right for every sign

V = vocabulary();                                          % list of the 20 signs
TPL.rules = struct('key', {}, 'nFingers', {}, 'solidity', {}, 'aspect', {}, 'meanAng', {});  % empty list of static rules
TPL.dyn   = struct('key', {}, 'X', {}, 'twoHands', {}, 'startFingers', {});                  % empty list of dynamic templates

fprintf('\n%-16s %-8s %-8s %10s  %s\n', 'sign', 'true', 'auto', 'medSpeed', 'check');  % header of the printed table
for k = 1:height(V)                                        % go through all 20 signs
    file = findClip(P, V.id(k), V.key(k), P.templateRep);  % path of the r01 clip of this sign
    T = extractTrack(file, P);                              % masks and hand positions of all frames
    [a, b] = activeRange(T, P);                             % cut the rest frames at start and end
    if isempty(a)                                           % if no glove was found
        warning('No glove found in %s. Check HSV thresholds.', file);  % tell the user
        continue;                                           % and skip this sign
    end
    [isStat, holdIdx, medSpeed] = staticOrDynamic(T, a, b, P);  % decide static or dynamic

    autoType = "dynamic"; if isStat, autoType = "static"; end   % type that the code found
    okStr = "OK"; if autoType ~= V.type(k), okStr = "<-- WRONG, tune staticSpeedThr"; end  % compare with the true type
    fprintf('%-16s %-8s %-8s %10.2f  %s\n', V.key(k), V.type(k), autoType, medSpeed, okStr);  % print one line

    if V.type(k) == "static"                               % for static letters
        F = staticFeatures(T.mask{holdIdx}, P);            % features of the held hand
        TPL.rules(end+1) = struct('key', V.key(k), 'nFingers', F.nFingers, ...
            'solidity', F.solidity, 'aspect', F.aspect, 'meanAng', F.meanAng);  % save them as a rule
    else                                                   % for dynamic signs
        X  = trajFeature(T, a, b, P);                       % normalized hand path
        sI = a + round(P.startFrac * (b - a));              % frame near the start of the motion
        Fs = staticFeatures(T.mask{sI}, P);                 % hand shape at that frame
        TPL.dyn(end+1) = struct('key', V.key(k), 'X', X, ...
            'twoHands', V.hands(k) == 2, 'startFingers', Fs.nFingers);  % save the path as a template
    end
end

save(P.tplFile, 'TPL');                                    % save templates to a file
fprintf('\nTemplates saved to %s\n', P.tplFile);           % tell where they are saved
printRules(TPL.rules, P);                                  % print the static rules as text
end
