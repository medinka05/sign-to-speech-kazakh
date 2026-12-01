function file = findClip(P, id, key, rep)
% FINDCLIP  Full path of clip "S<id>_<key>_r<rep>.<any extension>".
% Example: findClip(P, 3, "B", 1) -> ...\videos\S03_B_r01.mp4

pat = sprintf('S%02d_%s_r%02d.*', id, key, rep);  % e.g. 'S03_B_r01.*' (any extension: mp4, mov)
d = dir(fullfile(P.dataDir, pat));                % search the video folder
if isempty(d)                                     % nothing found -> clear error message
    error('Clip not found: %s in %s', pat, P.dataDir);
end
file = fullfile(d(1).folder, d(1).name);          % take the first match
end
