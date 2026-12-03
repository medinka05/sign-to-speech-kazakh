function P = config_params()
% all settings and thresholds of the project in one place
% if you want to change a number, change it here and not in other files

P.dataDir  = fullfile(pwd, 'videos');          % folder with the video clips
P.audioDir = fullfile(pwd, 'audio');           % folder with the audio files
P.tplFile  = fullfile(pwd, 'templates.mat');   % file with the saved templates
P.calibFile = fullfile(pwd, 'glove_hsv.mat');  % file with the saved glove colour limits

P.scale     = 0.4;  % make frames smaller, 1080x1920 becomes 432x768, the hand is still about 80 px
P.frameStep = 2;    % use every second frame, 60 fps becomes 30 fps
P.rotateDeg = 0;    % rotate the video if it is sideways, for example 90, -90 or 180

% blue is about 0.55 to 0.72 in hue, the navy shirt has the same hue but is darker
P.hMin = 0.55;  P.hMax = 0.72;   % hue range of the glove
P.sMin = 0.40;                   % minimum saturation, removes the grey and beige wall
P.vMin = 0.30;                   % minimum brightness, removes the dark shirt

P.openR  = 1;          % size of the opening, removes small noise dots
P.closeR = 2;          % size of the closing, small so the fingers do not stick together
P.minHandFrac = 0.002; % blobs smaller than 0.2 percent of the frame are noise

P.restRadius = 0.6;    % hand is at rest if it is closer than 0.6 hand sizes to the rest position

P.smoothWin     = 5;     % how many frames we average to remove shaking
P.stillSpeedThr = 0.4;   % slower than 0.4 hand sizes per second means the hand is still
P.minHoldSec    = 0.5;   % still for 0.5 seconds or more means a static letter
P.twoHandFrac   = 0.3;   % two blobs in more than 30 percent of frames means a two handed sign

P.minBranchFrac = 0.35;  % skeleton branches shorter than 0.35 palm radius are removed
P.tipDistFactor = 1.6;   % an end point farther than 1.6 palm radius is a finger
P.wristConeDeg  = 35;    % end points that point down within 35 degrees are the wrist

P.fingerTol   = 0;     % finger count must be exactly the same
P.solidityTol = 0.06;  % solidity can differ by 0.06
P.aspectTol   = 0.25;  % height to width ratio can differ by 0.25
P.angleTol    = 25;    % finger direction can differ by 25 degrees

P.startFrac     = 0.15;  % hand shape is checked at 15 percent of the motion
P.dtwWindowFrac = 0.2;   % dtw window is 20 percent of the longer path
P.handPenalty   = 1.5;   % distance is multiplied by 1.5 if the number of hands is different
P.tieRatio      = 1.15;  % if the second best is within 15 percent, finger count decides
P.rejectThr     = Inf;   % if the distance is bigger than this, the sign is unknown

P.templateRep = 1;       % repetition 1 is the template
P.tuneReps    = 2:6;     % repetitions 2 to 6 are for tuning
P.testReps    = 7:15;    % repetitions 7 to 15 are for the final test

P.piperExe   = fullfile(pwd, 'piper', 'piper.exe');                % path to the piper program
P.piperModel = fullfile(pwd, 'piper', 'kk_KZ-issai-high.onnx');    % kazakh voice model from issai

P.liveCamera      = 1;          % number of the webcam, see webcamlist
P.liveResolution  = '640x480';  % camera resolution, empty means default
P.liveScale       = 1.0;        % resize factor for the camera, use 0.5 for 1280x720
P.liveRotateDeg   = 0;          % rotate the camera image if needed
P.liveMirror      = false;      % true if the camera image is mirrored like a selfie
P.liveCalibFile   = fullfile(pwd, 'glove_hsv_live.mat');  % glove colour limits for the webcam
P.liveRestSec     = 2;          % how long to hold the hands at rest at the start
P.liveRestRadius  = 1.0;        % hand is at rest if it is closer than this many hand sizes
P.liveStartFrames = 3;          % hand away from rest for 3 frames means the sign started
P.liveEndSec      = 0.4;        % hand back at rest for 0.4 seconds means the sign ended
P.livePreSec      = 0.3;        % rest frames we keep before the sign
P.liveMinSec      = 0.3;        % shorter movements are ignored
P.liveMaxSec      = 5;          % longer signs are checked anyway

if isfile(P.calibFile)                 % if we saved glove limits before
    C = load(P.calibFile);             % load them
    P.hMin = C.hMin; P.hMax = C.hMax;  % use the saved hue limits
    P.sMin = C.sMin; P.vMin = C.vMin;  % use the saved saturation and brightness limits
end
end
