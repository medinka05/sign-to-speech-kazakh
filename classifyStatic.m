function [label, fired] = classifyStatic(F, rules, P)
% CLASSIFYSTATIC  Step 3: explicit IF-THEN rules for the 4 letters (Chen et al. [2]).
% Each rule has the form:
%   IF  finger count   == n_L            (+- fingerTol)
%   AND |solidity - s_L|  <= solidityTol
%   AND |aspect   - h_L|  <= aspectTol
%   AND |direction - d_L| <= angleTol    (only if the letter has extended fingers)
%   THEN letter = L
% The numbers n_L, s_L, h_L, d_L come from the template clip of each letter
% (buildTemplates) and can be edited by hand (see printRules).
% If no rule fires -> "unknown". If several fire -> the closest one wins.

fired = strings(0);                     % letters whose rule fired
score = [];                             % how close the hand is to each fired rule

for k = 1:numel(rules)
    R = rules(k);
    c1 = abs(F.nFingers - R.nFingers) <= P.fingerTol;     % IF finger count matches
    c2 = abs(F.solidity - R.solidity) <= P.solidityTol;   % AND compactness matches
    c3 = abs(F.aspect   - R.aspect)   <= P.aspectTol;     % AND box shape matches
    if R.nFingers > 0 && F.nFingers > 0
        c4 = abs(angDiff(F.meanAng, R.meanAng)) <= P.angleTol;  % AND fingers point the same way
    else
        c4 = true;                                         % no fingers -> no direction to check
    end
    if c1 && c2 && c3 && c4                                % THEN this letter is a candidate
        fired(end+1) = R.key; %#ok<AGROW>
        score(end+1) = abs(F.solidity - R.solidity) / P.solidityTol ...
                     + abs(F.aspect   - R.aspect)   / P.aspectTol;  %#ok<AGROW>
    end
end

if isempty(fired)
    label = "unknown";                  % no rule fired
else
    [~, j] = min(score);                % several fired -> pick the closest
    label = fired(j);
end
end

function d = angDiff(a, b)
% smallest difference between two angles in degrees, result in [-180, 180)
d = mod(a - b + 180, 360) - 180;
end
