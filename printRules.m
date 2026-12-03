function printRules(rules, P)
% prints the static rules as simple if-then lines
% you can copy them into the report

fprintf('\nStatic IF-THEN rules:\n');                 % title
for k = 1:numel(rules)                                % go through all rules
    R = rules(k);                                     % one rule
    s = sprintf('IF fingers = %d AND solidity = %.2f+-%.2f AND aspect = %.2f+-%.2f', ...
        R.nFingers, R.solidity, P.solidityTol, R.aspect, P.aspectTol);  % first part of the rule
    if R.nFingers > 0                                 % if the letter has fingers
        s = [s sprintf(' AND direction = %.0f+-%.0f deg', R.meanAng, P.angleTol)];  % add the direction
    end
    fprintf('  %s THEN "%s"\n', s, R.key);            % print the rule
end

for i = 1:numel(rules)                                % compare every pair of rules
    for j = i+1:numel(rules)
        if rules(i).nFingers == rules(j).nFingers && ...
           abs(rules(i).solidity - rules(j).solidity) < P.solidityTol && ...
           abs(rules(i).aspect - rules(j).aspect) < P.aspectTol  % if two letters look almost the same
            warning('Rules for %s and %s overlap. Tighten tolerances or add a feature.', ...
                rules(i).key, rules(j).key);          % warn the user
        end
    end
end
end
