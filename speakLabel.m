function speakLabel(key, P)
% SPEAKLABEL  Play the cached Kazakh audio of a recognized sign.
% sound() does not wait for the audio to finish, so the latency measurement
% stops right when playback starts.

f = fullfile(P.audioDir, key + ".wav");    % audio file of this sign
if ~isfile(f)
    warning('No audio for %s. Run makeSpeechCache(P) first.', key);
    return;
end
[y, fs] = audioread(f);                    % samples and sample rate
sound(y, fs);                              % start playback (non-blocking)
end
