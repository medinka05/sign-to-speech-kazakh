function speakLabel(key, P)
% plays the saved kazakh audio of the sign
% it does not wait for the audio to finish

f = fullfile(P.audioDir, key + ".wav");    % audio file of this sign
if ~isfile(f)                              % if the file does not exist
    warning('No audio for %s. Run makeSpeechCache(P) first.', key);  % warn the user
    return;                                % and stop here
end
[y, fs] = audioread(f);                    % read the audio
sound(y, fs);                              % start playing it
end
