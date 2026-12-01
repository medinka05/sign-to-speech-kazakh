function liveDemo()
% LIVEDEMO  Real-time sign-to-speech from a webcam.
% It uses the same pipeline as the video clips: every camera frame goes
% through processFrame (resize + glove mask), and when one sign is finished
% the buffered frames go to classifyTrack (static rules / DTW + speech).
%
% How it decides where one sign starts and ends (the live version of activeRange):
%   1) at start you hold your hands at REST for P.liveRestSec -> rest position is learned
%      (if the hands are out of the frame at rest, "no hand" counts as rest)
%   2) hand leaves rest for P.liveStartFrames frames         -> SIGN started
%   3) hand back at rest / gone for P.liveEndSec             -> SIGN finished -> classify + speak
% So sign like in the recorded clips: rest -> sign -> rest.
%
% Keys in the figure window:  q = quit   r = learn rest again   c = calibrate glove colour
% Needs: "MATLAB Support Package for USB Webcams" (Add-On Explorer, free).

P = config_params();
if ~isfield(P, 'liveScale')
    error(['config_params has no live settings. Use the config_params.m from the same ' ...
           'commit as liveDemo.m (check: which config_params -all)']);
end
P.scale     = P.liveScale;               % live camera has its own size / rotation
P.rotateDeg = P.liveRotateDeg;
P = loadCalib(P, P.liveCalibFile);       % live glove thresholds, if calibrated

if isfile(P.tplFile)
    S = load(P.tplFile, 'TPL');          % templates made from the r01 clips
    TPL = S.TPL;                         % (plain load() is not allowed with nested functions)
else
    TPL = buildTemplates(config_params());   % offline settings for the video clips
end
V = vocabulary();

cam = webcam(P.liveCamera);              % open the camera
if ~isempty(P.liveResolution)
    cam.Resolution = P.liveResolution;
end
cleanup = onCleanup(@() delete(cam));    % release the camera even after an error / Ctrl+C

%% ---------- window ----------
key = '';                                % last pressed key (set by onKey below)
stopNow = false;                         % set by q or by closing the window
fig = figure('Name', 'Sign-to-Speech LIVE  (q = quit, r = rest, c = calibrate)', ...
             'NumberTitle', 'off', 'KeyPressFcn', @onKey, 'CloseRequestFcn', @onClose);
% Closing the window only sets stopNow; the window is deleted after the loop,
% so we never draw into a deleted window in the middle of a frame.
[~, ~, fr] = processFrame(grabFrame(cam, P), P);
hImg = imshow(fr);  hold on;
hRest = rectangle('Position', [0 0 1 1], 'Curvature', [1 1], 'EdgeColor', 'y', ...
                  'LineStyle', '--', 'Visible', 'off');          % rest zone
hTxt = text(10, 10, '', 'Color', 'y', 'FontSize', 13, 'FontWeight', 'bold', ...
            'VerticalAlignment', 'top', 'BackgroundColor', 'k');
hLbl = text(10, size(fr,1) - 10, '', 'Color', 'g', 'FontSize', 26, 'FontWeight', 'bold', ...
            'VerticalAlignment', 'bottom', 'BackgroundColor', 'k');

rest = learnRest();

%% ---------- main loop ----------
T0 = tic;                     % clock for frame times and latency
B = emptyTrack();             % frame buffer: a few rest frames + the current sign
state = "REST";               % REST -> SIGN -> (classify) -> REST   or  WAIT after a too long sign
nAway = 0;                    % frames in a row away from rest
restSince = NaN;              % time when the current run of rest frames began
segStart = 0;                 % buffer index of the first frame of the sign
tPrev = 0;  fpsEst = 0;

while ~stopNow
    switch key                                   % keyboard commands
        case 'q', stopNow = true; break;
        case 'r', key = ''; rest = learnRest(); B = emptyTrack(); state = "REST"; continue;
        case 'c', key = ''; calibrateLive(); continue;
    end

    [mask, f, fr] = processFrame(grabFrame(cam, P), P);   % step 1, same as offline
    t = toc(T0);
    B = pushFrame(B, mask, f, t);
    i = numel(B.area);
    fpsEst = 0.9 * fpsEst + 0.1 / max(t - tPrev, 1e-3);  tPrev = t;

    atRest = isAtRest(f, rest, P);
    if atRest
        nAway = 0;
        if isnan(restSince), restSince = t; end
    else
        nAway = nAway + 1;
        restSince = NaN;
    end

    switch state
        case "REST"                                       % waiting for a sign to start
            if nAway >= P.liveStartFrames
                state = "SIGN";
                segStart = i - nAway + 1;
            elseif atRest
                B = keepAfter(B, t - P.livePreSec);       % keep only a short rest pre-roll
            end

        case "SIGN"                                       % sign in progress
            signDur = t - B.t(segStart);
            finished = atRest && (t - restSince) >= P.liveEndSec;
            tooLong  = signDur > P.liveMaxSec;
            if finished || tooLong
                if finished, signDur = restSince - B.t(segStart); end
                if signDur >= P.liveMinSec
                    T = toTrack(B, T0);
                    R = classifyTrack(T, TPL, P, true);   % steps 2-6, same as offline
                    showLabel(R);
                end
                B = keepAfter(B, t - P.livePreSec);
                if tooLong && ~atRest
                    state = "WAIT";                       % do not start a new sign mid-movement
                else
                    state = "REST";
                end
                nAway = 0;
            end

        case "WAIT"                                       % after a too long sign: wait for rest
            B = keepAfter(B, t - P.livePreSec);
            if atRest && (t - restSince) >= P.liveEndSec
                state = "REST";
                nAway = 0;
            end
    end

    set(hImg, 'CData', imoverlay(fr, mask, [0 1 1]));    % glove mask in cyan
    set(hTxt, 'String', sprintf('%s   %4.1f fps', state, fpsEst));
    drawnow limitrate;
end

if isvalid(fig), delete(fig); end        % now it is safe to close the window
fprintf('Live demo stopped.\n');

%% ================= nested helpers (they share the variables above) =================

    function onKey(~, evt)
        key = evt.Character;
        if strcmp(key, 'q'), stopNow = true; end
    end

    function onClose(~, ~)
        stopNow = true;                  % main loop stops and deletes the window
    end

    function rest = learnRest()
        % Hold the hands at rest -> median position and hand size = rest pose.
        set(hLbl, 'String', '');
        C = zeros(0, 2);  H = [];  n = 0;
        t1 = tic;
        while toc(t1) < P.liveRestSec && ~stopNow
            [m, ff, fr1] = processFrame(grabFrame(cam, P), P);
            n = n + 1;
            if ff.area > 0
                C(end+1, :) = ff.cent; %#ok<AGROW>
                H(end+1)    = ff.handSize; %#ok<AGROW>
            end
            set(hImg, 'CData', imoverlay(fr1, m, [0 1 1]));
            set(hTxt, 'String', sprintf('Hold hands at REST ... %.1f s', P.liveRestSec - toc(t1)));
            drawnow limitrate;
        end
        if stopNow, rest = struct('pos', [], 'hs', NaN); return; end
        if numel(H) > 0.5 * n                   % hands visible at rest
            rest.pos = median(C, 1);
            rest.hs  = median(H);
            rr = P.liveRestRadius * rest.hs;
            set(hRest, 'Position', [rest.pos - rr, 2*rr, 2*rr], 'Visible', 'on');
            fprintf('Rest learned at (%.0f, %.0f), hand size %.0f px\n', rest.pos, rest.hs);
        else                                     % hands out of the frame at rest
            rest.pos = [];
            rest.hs  = NaN;
            set(hRest, 'Visible', 'off');
            fprintf('Rest = hands out of the frame\n');
        end
    end

    function calibrateLive()
        % Take one camera frame and draw on glove + shirt (same as calibrateGloveHSV).
        [~, ~, fr1] = processFrame(grabFrame(cam, P), P);
        calibrateGloveHSV(fr1, [], P.liveCalibFile);
        P = loadCalib(P, P.liveCalibFile);
        figure(fig);
    end

    function showLabel(R)
        if R.label == "unknown"
            s = '?';
        else
            s = sprintf('%s', V.textKK(V.key == R.label));
        end
        set(hLbl, 'String', s);
        fprintf('%-16s  static=%d  latency %4.0f ms\n', R.label, R.isStatic, 1000 * R.latency);
    end
end

%% ================= local helpers =================

function fr = grabFrame(cam, P)
fr = snapshot(cam);                      % one RGB frame from the camera
if P.liveMirror
    fr = flip(fr, 2);                    % undo selfie mirroring
end
end

function r = isAtRest(f, rest, P)
if f.area == 0
    r = true;                            % no hand = rest (hands down / out of frame)
elseif isempty(rest.pos)
    r = false;                           % rest is "out of frame", but a hand is visible
else
    r = norm(f.cent - rest.pos) < P.liveRestRadius * rest.hs;
end
end

function B = emptyTrack()
B.mask = {};  B.cent = zeros(0, 2);  B.area = [];
B.nHands = [];  B.handSize = [];  B.t = [];
end

function B = pushFrame(B, mask, f, t)
B.mask{end+1}     = mask;
B.cent(end+1, :)  = f.cent;
B.area(end+1)     = f.area;
B.nHands(end+1)   = f.nHands;
B.handSize(end+1) = f.handSize;
B.t(end+1)        = t;
end

function B = keepAfter(B, tMin)
% drop old frames so the buffer does not grow forever
k = find(B.t >= tMin, 1);
if isempty(k), k = numel(B.t) + 1; end
B.mask = B.mask(k:end);       B.cent = B.cent(k:end, :);
B.area = B.area(k:end);       B.nHands = B.nHands(k:end);
B.handSize = B.handSize(k:end);  B.t = B.t(k:end);
end

function T = toTrack(B, T0)
% buffer -> the same struct that extractTrack makes, so classifyTrack works unchanged
T.mask = B.mask;  T.cent = B.cent;  T.area = B.area;
T.nHands = B.nHands;  T.handSize = B.handSize;
T.tStart = T0;                           % same clock -> latency = now - end of sign
T.tDone  = B.t;
T.fps    = (numel(B.t) - 1) / max(B.t(end) - B.t(1), eps);   % real camera frame rate
T.frameSize = size(B.mask{1});
end

function P = loadCalib(P, file)
if isfile(file)
    C = load(file);
    P.hMin = C.hMin;  P.hMax = C.hMax;
    P.sMin = C.sMin;  P.vMin = C.vMin;
end
end
