function makeSpeechCache(P)
% MAKESPEECHCACHE  Generate one .wav per sign with Piper, ONCE (Section III-D).
% Vocabulary is only 20 items, so we make all audio in advance. At run time we
% only play a file, so speech adds almost no delay.
% Needs: piper executable + Kazakh voice (e.g. kk_KZ-issai-high.onnx and .onnx.json)
% from https://github.com/rhasspy/piper  (voices: huggingface.co/rhasspy/piper-voices)
% Text goes through a UTF-8 file, not through the command line, because Kazakh
% letters often break when passed as command-line text on Windows.

if ~isfolder(P.audioDir), mkdir(P.audioDir); end
V = vocabulary();

for k = 1:height(V)
    wav = fullfile(P.audioDir, V.key(k) + ".wav");     % e.g. audio\rakhmet.wav
    txt = [tempname '.txt'];                            % temporary text file
    fid = fopen(txt, 'w', 'n', 'UTF-8');                % open as UTF-8 so Ә, Қ, Ү ... stay correct
    fprintf(fid, '%s\n', V.textKK(k));                  % one line = one sentence for Piper
    fclose(fid);

    cmd = sprintf('"%s" --model "%s" --output_file "%s" < "%s"', ...
                  P.piperExe, P.piperModel, wav, txt);  % piper reads text from stdin
    [status, out] = system(cmd);                        % run piper
    delete(txt);                                        % clean up
    if status ~= 0
        error('Piper failed for %s:\n%s', V.key(k), out);
    end
    fprintf('%-16s -> %s\n', V.key(k), wav);
end
end
