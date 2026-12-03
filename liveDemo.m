function liveDemo()
% runs the sign to speech system live from a webcam
% every camera frame goes through the same steps as the video clips
% at the start hold your hands at rest, then sign like in the videos: rest, sign, rest
% keys in the window: q to quit, r to learn the rest position again, c to calibrate the glove colour
% it needs the free webcam support package for matlab

P = config_params();                     % load settings
if ~isfield(P, 'liveScale')              % if the settings file is old
    error(['config_params has no live settings. Use the config_params.m from the same ' ...
           'commit as liveDemo.m (check: which config_params -all)']);  % show an error
end
P.scale     = P.liveScale;               % use the resize factor for the camera
P.rotateDeg = P.liveRotateDeg;           % use the rotation for the camera
P = loadCalib(P, P.liveCalibFile);       % load glove limits for the webcam if we have them

if isfile(P.tplFile)                     % if templates are already saved
    S = load(P.tplFile, 'TPL');          % load them
    TPL = S.TPL;                         % take the templates out of the loaded file
else
    TPL = buildTemplates(config_params());   % otherwise make them from the r01 clips
end
V = vocabulary();                        % list of the 20 signs

cam = webcam(P.liveCamera);              % open the camera
if ~isempty(P.liveResolution)            % if a resolution is set
    cam.Resolution = P.liveResolution;   % use it
end
cleanup = onCleanup(@() delete(cam));    % close the camera when the function ends

key = '';                                % last pressed key
stopNow = false;                         % becomes true when we want to stop
fig = figure('Name', 'Sign-to-Speech LIVE  (q = quit, r = rest, c = calibrate)', ...
             'NumberTitle', 'off', 'KeyPressFcn', @onKey, 'CloseRequestFcn', @onClose);  % open the window
[~, ~, fr] = processFrame(grabFrame(cam, P), P);  % take the first frame
hImg = imshow(fr);  hold on;             % show it in the window
hRest = rectangle('Position', [0 0 1 1], 'Curvature', [1 1], 'EdgeColor', 'y', ...
                  'LineStyle', '--', 'Visible', 'off');  % yellow circle for the rest zone
hTxt = text(10, 10, '', 'Color', 'y', 'FontSize', 13, 'FontWeight', 'bold', ...
            'VerticalAlignment', 'top', 'BackgroundColor', 'k');  % text at the top for state and fps
hLbl = text(10, size(fr,1) - 10, '', 'Color', 'g', 'FontSize', 26, 'FontWeight', 'bold', ...
            'VerticalAlignment', 'bottom', 'BackgroundColor', 'k');  % text at the bottom for the sign

rest = learnRest();                      % learn where the hands are at rest

T0 = tic;                     % start the clock
B = emptyTrack();             % empty buffer for frames
state = "REST";               % we start in the rest state
nAway = 0;                    % how many frames in a row the hand is away from rest
restSince = NaN;              % time when the hand came back to rest
segStart = 0;                 % first frame of the sign in the buffer
tPrev = 0;  fpsEst = 0;       % values to compute fps

while ~stopNow                                   % until we stop
    switch key                                   % check the pressed key
        case 'q', stopNow = true; break;         % q stops the program
        case 'r', key = ''; rest = learnRest(); B = emptyTrack(); state = "REST"; continue;  % r learns rest again
        case 'c', key = ''; calibrateLive(); continue;  % c calibrates the glove colour
    end

    [mask, f, fr] = processFrame(grabFrame(cam, P), P);   % take a frame and find the gloves
    t = toc(T0);                                 % time of this frame
    B = pushFrame(B, mask, f, t);                % add the frame to the buffer
    i = numel(B.area);                           % index of this frame in the buffer
    fpsEst = 0.9 * fpsEst + 0.1 / max(t - tPrev, 1e-3);  tPrev = t;  % smooth fps estimate

    atRest = isAtRest(f, rest, P);               % is the hand at rest now
    if atRest                                    % if yes
        nAway = 0;                               % reset the away counter
        if isnan(restSince), restSince = t; end  % remember when rest started
    else                                         % if the hand is away
        nAway = nAway + 1;                       % count the frame
        restSince = NaN;                         % forget the rest time
    end

    switch state
        case "REST"                                       % waiting for a sign
            if nAway >= P.liveStartFrames                 % if the hand is away long enough
                state = "SIGN";                           % the sign started
                segStart = i - nAway + 1;                 % first frame of the sign
            elseif atRest                                 % if still at rest
                B = keepAfter(B, t - P.livePreSec);       % keep only the last few frames
            end

        case "SIGN"                                       % the sign is going on
            signDur = t - B.t(segStart);                  % how long the sign is
            finished = atRest && (t - restSince) >= P.liveEndSec;  % back at rest long enough
            tooLong  = signDur > P.liveMaxSec;            % sign is too long
            if finished || tooLong                        % if the sign is over
                if finished, signDur = restSince - B.t(segStart); end  % length without the rest at the end
                if signDur >= P.liveMinSec                % if it is not just a small move
                    T = toTrack(B, T0);                   % make the same data as for a video clip
                    R = classifyTrack(T, TPL, P, true);   % find the sign and play the audio
                    showLabel(R);                         % show the sign on the screen
                end
                B = keepAfter(B, t - P.livePreSec);       % clear old frames
                if tooLong && ~atRest                     % if the hand is still moving
                    state = "WAIT";                       % wait until it goes back to rest
                else
                    state = "REST";                       % otherwise wait for the next sign
                end
                nAway = 0;                                % reset the away counter
            end

        case "WAIT"                                       % waiting for the hand to go back to rest
            B = keepAfter(B, t - P.livePreSec);           % clear old frames
            if atRest && (t - restSince) >= P.liveEndSec  % if the hand is at rest long enough
                state = "REST";                           % wait for the next sign
                nAway = 0;                                % reset the away counter
            end
    end

    set(hImg, 'CData', imoverlay(fr, mask, [0 1 1]));    % show the frame with the glove in cyan
    set(hTxt, 'String', sprintf('%s   %4.1f fps', state, fpsEst));  % show the state and fps
    drawnow limitrate;                                   % update the window
end

if isvalid(fig), delete(fig); end        % close the window
fprintf('Live demo stopped.\n');         % tell that the program stopped

    function onKey(~, evt)
        % runs when a key is pressed
        key = evt.Character;                     % remember the key
        if strcmp(key, 'q'), stopNow = true; end % q stops the program
    end

    function onClose(~, ~)
        % runs when the window is closed
        stopNow = true;                          % stop the main loop
    end

    function rest = learnRest()
        % hold the hands at rest, the middle position and hand size are saved
        set(hLbl, 'String', '');                 % clear the sign text
        C = zeros(0, 2);  H = [];  n = 0;        % empty lists for positions and sizes
        t1 = tic;                                % start a clock
        while toc(t1) < P.liveRestSec && ~stopNow  % for a few seconds
            [m, ff, fr1] = processFrame(grabFrame(cam, P), P);  % take a frame and find the gloves
            n = n + 1;                           % count the frame
            if ff.area > 0                       % if a hand is visible
                C(end+1, :) = ff.cent;           % save its position
                H(end+1)    = ff.handSize;       % save its size
            end
            set(hImg, 'CData', imoverlay(fr1, m, [0 1 1]));  % show the frame
            set(hTxt, 'String', sprintf('Hold hands at REST ... %.1f s', P.liveRestSec - toc(t1)));  % show the time left
            drawnow limitrate;                   % update the window
        end
        if stopNow, rest = struct('pos', [], 'hs', NaN); return; end  % stop if the window was closed
        if numel(H) > 0.5 * n                    % if the hands were visible at rest
            rest.pos = median(C, 1);             % rest position
            rest.hs  = median(H);                % hand size
            rr = P.liveRestRadius * rest.hs;     % radius of the rest zone
            set(hRest, 'Position', [rest.pos - rr, 2*rr, 2*rr], 'Visible', 'on');  % draw the rest zone
            fprintf('Rest learned at (%.0f, %.0f), hand size %.0f px\n', rest.pos, rest.hs);  % print it
        else                                     % if the hands were out of the frame
            rest.pos = [];                       % no rest position
            rest.hs  = NaN;                      % no hand size
            set(hRest, 'Visible', 'off');        % hide the rest zone
            fprintf('Rest = hands out of the frame\n');  % print it
        end
    end

    function calibrateLive()
        % takes one camera frame and lets you draw on the glove and the shirt
        [~, ~, fr1] = processFrame(grabFrame(cam, P), P);  % take one frame
        calibrateGloveHSV(fr1, [], P.liveCalibFile);        % find new glove limits
        P = loadCalib(P, P.liveCalibFile);                   % use them
        figure(fig);                                         % go back to the live window
    end

    function showLabel(R)
        % shows the found sign on the screen and prints it
        if R.label == "unknown"                  % if the sign is unknown
            s = '?';                             % show a question mark
        else
            s = sprintf('%s', V.textKK(V.key == R.label));  % otherwise show the kazakh word
        end
        set(hLbl, 'String', s);                  % put it on the screen
        fprintf('%-16s  static=%d  latency %4.0f ms\n', R.label, R.isStatic, 1000 * R.latency);  % print it
    end
end

function fr = grabFrame(cam, P)
% takes one frame from the camera
fr = snapshot(cam);                      % one picture from the camera
if P.liveMirror                          % if the camera is mirrored
    fr = flip(fr, 2);                    % flip it back
end
end

function r = isAtRest(f, rest, P)
% checks if the hand is at rest
if f.area == 0
    r = true;                            % no hand counts as rest
elseif isempty(rest.pos)
    r = false;                           % rest is out of the frame but a hand is visible
else
    r = norm(f.cent - rest.pos) < P.liveRestRadius * rest.hs;  % hand is close to the rest position
end
end

function B = emptyTrack()
% makes an empty frame buffer
B.mask = {};  B.cent = zeros(0, 2);  B.area = [];   % empty masks, centres and areas
B.nHands = [];  B.handSize = [];  B.t = [];         % empty hand counts, sizes and times
end

function B = pushFrame(B, mask, f, t)
% adds one frame to the buffer
B.mask{end+1}     = mask;                % add the mask
B.cent(end+1, :)  = f.cent;              % add the hand centre
B.area(end+1)     = f.area;              % add the area
B.nHands(end+1)   = f.nHands;            % add the number of hands
B.handSize(end+1) = f.handSize;          % add the hand size
B.t(end+1)        = t;                   % add the time
end

function B = keepAfter(B, tMin)
% removes old frames so the buffer does not grow forever
k = find(B.t >= tMin, 1);                % first frame that is new enough
if isempty(k), k = numel(B.t) + 1; end   % if none, remove all frames
B.mask = B.mask(k:end);       B.cent = B.cent(k:end, :);    % keep new masks and centres
B.area = B.area(k:end);       B.nHands = B.nHands(k:end);   % keep new areas and hand counts
B.handSize = B.handSize(k:end);  B.t = B.t(k:end);          % keep new sizes and times
end

function T = toTrack(B, T0)
% turns the buffer into the same data that we get from a video clip
T.mask = B.mask;  T.cent = B.cent;  T.area = B.area;   % copy masks, centres and areas
T.nHands = B.nHands;  T.handSize = B.handSize;         % copy hand counts and sizes
T.tStart = T0;                           % the same clock, used for latency
T.tDone  = B.t;                          % time of every frame
T.fps    = (numel(B.t) - 1) / max(B.t(end) - B.t(1), eps);   % real frame rate of the camera
T.frameSize = size(B.mask{1});           % size of the frame
end

function P = loadCalib(P, file)
% loads saved glove limits if the file exists
if isfile(file)                          % if the file exists
    C = load(file);                      % load it
    P.hMin = C.hMin;  P.hMax = C.hMax;   % use the saved hue limits
    P.sMin = C.sMin;  P.vMin = C.vMin;   % use the saved saturation and brightness limits
end
end
