function makeSpeechCache(P)
% makes one audio file for every sign with piper, only once
% there are only 20 signs, so later we just play the ready file
% the kazakh text goes through a utf-8 file because kazakh letters break in the windows command line

if ~isfolder(P.audioDir), mkdir(P.audioDir); end   % make the audio folder if it does not exist
V = vocabulary();                                   % list of the 20 signs

for k = 1:height(V)                                 % go through all signs
    wav = fullfile(P.audioDir, V.key(k) + ".wav");  % name of the audio file
    txt = [tempname '.txt'];                        % name of a temporary text file
    fid = fopen(txt, 'w', 'n', 'UTF-8');            % open it as utf-8
    fprintf(fid, '%s\n', V.textKK(k));              % write the kazakh text
    fclose(fid);                                    % close it

    cmd = sprintf('"%s" --model "%s" --output_file "%s" < "%s"', ...
                  P.piperExe, P.piperModel, wav, txt);  % command that runs piper
    [status, out] = system(cmd);                    % run piper
    delete(txt);                                    % delete the temporary text file
    if status ~= 0                                  % if piper failed
        error('Piper failed for %s:\n%s', V.key(k), out);  % show an error
    end
    fprintf('%-16s -> %s\n', V.key(k), wav);        % print which file was made
end
end
