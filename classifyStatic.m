function [label, fired] = classifyStatic(F, rules, P)
% checks the if-then rules of the 4 letters
% a rule fires if finger count, solidity, aspect and direction are close to the template
% no rule fires gives unknown, many rules fire gives the closest one

fired = strings(0);                     % letters whose rule fired
score = [];                             % how close the hand is to each fired rule

for k = 1:numel(rules)                  % go through all rules
    R = rules(k);                       % one rule
    c1 = abs(F.nFingers - R.nFingers) <= P.fingerTol;     % finger count is the same
    c2 = abs(F.solidity - R.solidity) <= P.solidityTol;   % solidity is close
    c3 = abs(F.aspect   - R.aspect)   <= P.aspectTol;     % height to width ratio is close
    if R.nFingers > 0 && F.nFingers > 0                    % if there are fingers
        c4 = abs(angDiff(F.meanAng, R.meanAng)) <= P.angleTol;  % fingers point the same way
    else
        c4 = true;                                         % no fingers so no direction to check
    end
    if c1 && c2 && c3 && c4                                % if all conditions are true
        fired(end+1) = R.key;                              % remember this letter
        score(end+1) = abs(F.solidity - R.solidity) / P.solidityTol ...
                     + abs(F.aspect   - R.aspect)   / P.aspectTol;  % and how close it is
    end
end

if isempty(fired)                       % if no rule fired
    label = "unknown";                  % the letter is unknown
else
    [~, j] = min(score);                % find the closest fired rule
    label = fired(j);                   % and take its letter
end
end

function d = angDiff(a, b)
% difference between two angles in degrees, from -180 to 180
d = mod(a - b + 180, 360) - 180;        % wrap the difference around the circle
end
