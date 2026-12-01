function TPL = buildTemplates(P)
% BUILDTEMPLATES  Make the "memory" of the system from the r01 clips.
%  - 4 static letters  -> one IF-THEN rule each (numbers measured on the template)
%  - 16 dynamic signs  -> one DTW trajectory each + hand count + start finger count
% No training: one clean example per sign is stored (report, Section III-B).
% It also prints the automatic static/dynamic decision, so you can see if
% P.staticSpeedThr is set right (every line should say OK).

V = vocabulary();
TPL.rules = struct('key', {}, 'nFingers', {}, 'solidity', {}, 'aspect', {}, 'meanAng', {});
TPL.dyn   = struct('key', {}, 'X', {}, 'twoHands', {}, 'startFingers', {});

fprintf('\n%-16s %-8s %-8s %10s  %s\n', 'sign', 'true', 'auto', 'medSpeed', 'check');
for k = 1:height(V)
    file = findClip(P, V.id(k), V.key(k), P.templateRep);  % e.g. S05_rakhmet_r01.mp4
    T = extractTrack(file, P);                              % masks + centroids of all frames
    [a, b] = activeRange(T, P);                             % cut the rest at start and end
    if isempty(a)
        warning('No glove found in %s. Check HSV thresholds.', file);
        continue;
    end
    [isStat, holdIdx, medSpeed] = staticOrDynamic(T, a, b, P);

    autoType = "dynamic"; if isStat, autoType = "static"; end
    okStr = "OK"; if autoType ~= V.type(k), okStr = "<-- WRONG, tune staticSpeedThr"; end
    fprintf('%-16s %-8s %-8s %10.2f  %s\n', V.key(k), V.type(k), autoType, medSpeed, okStr);

    if V.type(k) == "static"                               % use the TRUE type to build templates
        F = staticFeatures(T.mask{holdIdx}, P);            % features of the held pose
        TPL.rules(end+1) = struct('key', V.key(k), 'nFingers', F.nFingers, ...
            'solidity', F.solidity, 'aspect', F.aspect, 'meanAng', F.meanAng);
    else
        X  = trajFeature(T, a, b, P);                       % normalized trajectory
        sI = a + round(P.startFrac * (b - a));              % frame near the start of the motion
        Fs = staticFeatures(T.mask{sI}, P);                 % handshape at the start
        TPL.dyn(end+1) = struct('key', V.key(k), 'X', X, ...
            'twoHands', V.hands(k) == 2, 'startFingers', Fs.nFingers);
    end
end

save(P.tplFile, 'TPL');                                    % keep for later runs
fprintf('\nTemplates saved to %s\n', P.tplFile);
printRules(TPL.rules, P);                                  % show the static rules as text
end
