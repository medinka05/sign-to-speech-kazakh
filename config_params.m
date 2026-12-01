function P = config_params()
% CONFIG_PARAMS  All settings and thresholds of the pipeline in one place.
% Every number here is a "knob". Change them here, never inside other files.
% Values marked (TUNE) must be checked on the tuning clips (reps 02-06).

%% ---------- Folders ----------
P.dataDir  = fullfile(pwd, 'videos');   % where the renamed clips are (S01_A_r01.mp4 ...)
P.audioDir = fullfile(pwd, 'audio');    % where the cached Piper .wav files go
P.tplFile  = fullfile(pwd, 'templates.mat');  % saved templates (rules + DTW trajectories)
P.calibFile = fullfile(pwd, 'glove_hsv.mat'); % saved glove colour thresholds

%% ---------- Video reading ----------
P.scale     = 0.4;  % resize factor: 1080x1920 -> 432x768. Faster, hand is still ~80 px wide
P.frameStep = 2;    % use every 2nd frame: 60 fps -> 30 fps. Enough for hand motion, 2x faster
P.rotateDeg = 0;    % iPhone portrait clips may come out sideways in MATLAB. Set 90, -90 or 180 if so

%% ---------- Glove segmentation in HSV (TUNE with calibrateGloveHSV) ----------
% rgb2hsv gives H, S, V in [0,1]. Blue hue is about 200-260 deg -> 0.55-0.72.
% The shirt is dark navy (same hue!), so we separate glove and shirt by
% brightness V and saturation S: the glove is bright and strong, the shirt is dark.
P.hMin = 0.55;  P.hMax = 0.72;   % hue range of the glove
P.sMin = 0.40;                   % minimum saturation (removes grey / white / beige wall)
P.vMin = 0.30;                   % minimum brightness (removes the dark navy shirt)

%% ---------- Morphology ----------
P.openR  = 1;        % opening disk radius: removes single noisy pixels
P.closeR = 2;        % closing disk radius: small on purpose, a big one would glue fingers together
P.minHandFrac = 0.002; % blobs smaller than 0.2% of the frame are noise, not a hand

%% ---------- Start / end of the sign (rest trimming) ----------
P.restRadius = 0.6;  % hand is "still at rest" while it is closer than 0.6 hand-sizes to the rest position

%% ---------- Static / dynamic decision (TUNE) ----------
P.smoothWin     = 5;     % moving-average window (frames)
P.stillSpeedThr = 0.4;   % below 0.5 hand-sizes/s = "still"
P.minHoldSec    = 0.5;   % still for >= 0.8 s -> static letter
P.twoHandFrac   = 0.3;   % >30% of frames with 2 blobs -> two hands
% if >30% of active frames have 2 blobs -> two-handed sign

%% ---------- Skeleton and fingers (TUNE) ----------
P.minBranchFrac = 0.35;  % skeleton branches shorter than 0.35*palm radius are pruned (noise)
P.tipDistFactor = 1.6;   % an endpoint farther than 1.6*palm radius from palm centre = extended finger
P.wristConeDeg  = 35;    % endpoints pointing straight down (+-35 deg) are the wrist, not a finger

%% ---------- Static IF-THEN rule tolerances (TUNE) ----------
P.fingerTol   = 0;     % finger count must match exactly
P.solidityTol = 0.06;  % solidity may differ by at most 0.06
P.aspectTol   = 0.25;  % height/width ratio may differ by at most 0.25
P.angleTol    = 25;    % mean finger direction may differ by at most 25 deg

%% ---------- Dynamic signs: DTW (TUNE) ----------
P.startFrac     = 0.15;  % handshape is measured 15% into the motion (for signs with same path)
P.dtwWindowFrac = 0.2;   % warping window = 20% of the longer sequence (restricted path, like [6])
P.handPenalty   = 1.5;   % DTW distance x1.5 if template has a different number of hands
P.tieRatio      = 1.15;  % 2nd best within 15% of best -> use finger count to break the tie
P.rejectThr     = Inf;   % above this DTW distance -> "unknown". Set it after tuning (e.g. 0.8)

%% ---------- Data split (Section III-B of the report) ----------
P.templateRep = 1;       % r01 = template
P.tuneReps    = 2:6;     % r02-r06 = tuning thresholds
P.testReps    = 7:15;    % r07-r15 = test only

%% ---------- Text-to-speech (Piper) ----------
P.piperExe   = fullfile(pwd, 'piper', 'piper.exe');
P.piperModel = fullfile(pwd, 'piper', 'kk_KZ-issai-high.onnx');    % Kazakh voice model (+ its .onnx.json next to it)

%% ---------- Live webcam mode (liveDemo.m) ----------
P.liveCamera      = 1;          % webcam index or name, see webcamlist (a phone can be a webcam too)
P.liveResolution  = '640x480';  % '' = camera default. Bigger = slower
P.liveScale       = 1.0;        % 640x480 is already small. Use ~0.5 for 1280x720
P.liveRotateDeg   = 0;          % rotate the camera image if needed
P.liveMirror      = false;      % true if the camera gives a mirrored (selfie) image;
                                %   templates were recorded NOT mirrored, left/right matters for DTW
P.liveCalibFile   = fullfile(pwd, 'glove_hsv_live.mat');  % live lighting differs -> own thresholds
P.liveRestSec     = 2;          % at start: hold hands at rest this long -> learn rest position
P.liveRestRadius  = 1.0;        % hand closer than this many hand-sizes to rest = "at rest" (TUNE)
P.liveStartFrames = 3;          % away from rest for this many frames in a row -> sign started
P.liveEndSec      = 0.4;        % back at rest (or hands gone) this long -> sign finished
P.livePreSec      = 0.3;        % rest frames kept before the start (activeRange expects some rest)
P.liveMinSec      = 0.3;        % shorter movements are ignored (twitches)
P.liveMaxSec      = 5;          % longer than this -> classify anyway, then wait for rest

%% ---------- Load calibrated glove thresholds if they exist ----------
if isfile(P.calibFile)                 % calibrateGloveHSV saved better numbers?
    C = load(P.calibFile);             % load them
    P.hMin = C.hMin; P.hMax = C.hMax;  % and overwrite the defaults above
    P.sMin = C.sMin; P.vMin = C.vMin;
end
end
