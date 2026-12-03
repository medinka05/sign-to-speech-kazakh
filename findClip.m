function file = findClip(P, id, key, rep)
% finds the full path of a clip by sign number, name and repetition
% any extension works, for example mov or mp4

pat = sprintf('S%02d_%s_r%02d.*', id, key, rep);  % file name pattern with any extension
d = dir(fullfile(P.dataDir, pat));                % look for it in the video folder
if isempty(d)                                     % if nothing is found
    error('Clip not found: %s in %s', pat, P.dataDir);  % show an error
end
file = fullfile(d(1).folder, d(1).name);          % take the first file that was found
end
