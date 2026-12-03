# Sign to Speech for Kazakh Sign Language

This is our ROBT310 project. The program looks at a video of a person signing in Kazakh Sign Language, finds which sign it is, and says the word out loud in Kazakh. It can work with recorded videos and live from a webcam.

We do not use deep learning or any training. We use simple image processing in MATLAB. The signer wears blue gloves, so the hands are easy to find by colour.

The program knows 20 signs: 4 static letters (А, Ә, Б, В) and 16 dynamic words and phrases (for example рақмет, иә, жоқ, сәлеметсіз бе).

## How it works

1. Every frame is made smaller and the blue gloves are found by their colour in HSV.
2. The rest frames at the start and end of the sign are cut.
3. If the hand stays still for some time, the sign is static (a letter). Otherwise it is dynamic.
4. For a static letter we make a skeleton of the hand, find the palm centre and count the fingers. Then simple if-then rules give the letter.
5. For a dynamic sign we follow the centre of the hands over time and compare this path with saved examples using DTW.
6. The answer is played as a Kazakh audio file made with Piper and the ISSAI Kazakh voice.

## What you need

- MATLAB R2020a or newer
- Image Processing Toolbox
- Signal Processing Toolbox
- MATLAB Support Package for USB Webcams (only for the live version)
- Piper with the voice `kk_KZ-issai-high` in a folder called `piper` (only to make the audio files)

## Files

- `main_demo.m` runs one video clip
- `liveDemo.m` runs live from the webcam
- `evaluate.m` measures accuracy, confusion matrix and latency
- `config_params.m` has all settings and thresholds
- `vocabulary.m` has the list of 20 signs
- `calibrateGloveHSV.m` finds the colour limits of the glove
- `buildTemplates.m` makes the saved examples from the first repetition of each sign
- `makeSpeechCache.m` makes the audio files with Piper
- the other files are the steps of the program, each file does one step

## Video file names

Videos go in the `videos` folder and are named like `S05_rakhmet_r01.MOV`, where `S05` is the sign number, `rakhmet` is the sign name and `r01` is the repetition. Repetition 1 is the example, repetitions 2 to 6 are for tuning and 7 to 15 are for testing. MOV and MP4 both work.

## How to run on a video

1. Open the project folder in MATLAB.
2. Calibrate the glove colour once: `calibrateGloveHSV('videos/S03_B_r01.MOV', 1.5)`. Draw on the glove, then on the shirt.
3. Make the examples: `buildTemplates(config_params());`
4. Make the audio files once: `makeSpeechCache(config_params())`
5. Run `main_demo`. To try another clip, change the line with `findClip` in `main_demo.m`.
6. To get the results, run `evaluate("test")`.

## How to run live

1. Open the project folder in MATLAB and run `liveDemo`.
2. Hold your hands at rest for 2 seconds.
3. The first time, show a gloved hand and press `c` to calibrate the colour, then press `r` and hold rest again.
4. Sign like in the videos: rest, sign, back to rest. The word appears on the screen and is spoken.
5. Press `q` or close the window to stop.

If nothing is found, press `c` again. If signs start by themselves, make `liveRestRadius` bigger in `config_params.m`. If one sign is cut in two, make `liveEndSec` bigger.

## Note

iPhone videos can be in HEVC format, which MATLAB on Windows sometimes cannot open. Installing "HEVC Video Extensions" or converting the video to H.264 fixes it.
