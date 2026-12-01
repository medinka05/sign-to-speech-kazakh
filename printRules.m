function printRules(rules, P)
% PRINTRULES  Print the static rules as readable IF-THEN lines.
% Copy these into the report, or edit the numbers by hand:
%   load templates.mat; TPL.rules(2).solidity = 0.85; save templates.mat TPL

fprintf('\nStatic IF-THEN rules:\n');
for k = 1:numel(rules)
    R = rules(k);
    s = sprintf('IF fingers = %d AND solidity = %.2f+-%.2f AND aspect = %.2f+-%.2f', ...
        R.nFingers, R.solidity, P.solidityTol, R.aspect, P.aspectTol);
    if R.nFingers > 0
        s = [s sprintf(' AND direction = %.0f+-%.0f deg', R.meanAng, P.angleTol)]; %#ok<AGROW>
    end
    fprintf('  %s THEN "%s"\n', s, R.key);
end

% Warn if two letters got the same finger count and almost the same shape:
% then the rules cannot tell them apart and you must add / tighten a rule.
for i = 1:numel(rules)
    for j = i+1:numel(rules)
        if rules(i).nFingers == rules(j).nFingers && ...
           abs(rules(i).solidity - rules(j).solidity) < P.solidityTol && ...
           abs(rules(i).aspect - rules(j).aspect) < P.aspectTol
            warning('Rules for %s and %s overlap. Tighten tolerances or add a feature.', ...
                rules(i).key, rules(j).key);
        end
    end
end
end
