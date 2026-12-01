# Sign-to-Speech (KRSL) — MATLAB code

Classical pipeline from our report: no training, no deep learning.
Blue gloves are used for segmentation (this is the one change from the interim report, see section 5).

## 1. Plan

| Step | What happens | File | Report / reference |
|---|---|---|---|
| 0 | Read video, resize ×0.4, use every 2nd frame (60 → 30 fps) | `extractTrack.m` | III-B |
| 1 | HSV threshold of the **blue glove** + opening/closing + 2 largest blobs | `segmentGlove.m` | III-C.1, [2], [5], [9] |
| – | Cut rest frames at start and end of the clip | `activeRange.m` | III-B (clips start/end at rest) |
| 4 | Static or dynamic? Median hand speed in the middle of the sign | `staticOrDynamic.m` | III-C.4 |
| 2 | Palm centre = max of distance transform; pruned 1-px skeleton | `staticFeatures.m` | [10], [11], [12] |
| 3 | IF-THEN rules on finger count, direction, solidity, aspect → А, Ә, Б, В | `classifyStatic.m` | [2], [4] |
| 5 | Centroid trajectory (union of both hands), normalized, DTW with window vs 16 templates | `trajFeature.m`, `classifyDynamic.m` | [6] |
| 6 | Play cached Piper audio | `makeSpeechCache.m`, `speakLabel.m` | III-D |
| 7 | Per-class accuracy, 20×20 confusion matrix, latency | `evaluate.m` | III-E |

Live: `liveDemo.m` (webcam loop), `processFrame.m` (one frame, shared with `extractTrack`), `classifyTrack.m` (track → label → speech, shared with `recognizeClip`).

Helpers: `config_params.m` (all thresholds), `vocabulary.m` (20 signs), `findClip.m`, `buildTemplates.m`, `printRules.m`, `calibrateGloveHSV.m`, `showResult.m`, `main_demo.m`.

## 2. File names

Pattern: `S<id>_<key>_r<rep>.<ext>` — for example `S05_rakhmet_r01.mp4`.
Your 20 current clips are all `r01` (= templates). Later repetitions: `r02` … `r15`.
Only ASCII in file names (Kazakh letters in names break on some Windows setups).

| id | file name (rep 1) | sign | meaning |
|---|---|---|---|
| 01 | `S01_A_r01.mp4` | А | letter |
| 02 | `S02_AE_r01.mp4` | Ә | letter |
| 03 | `S03_B_r01.mp4` | Б | letter |
| 04 | `S04_V_r01.mp4` | В | letter |
| 05 | `S05_rakhmet_r01.mp4` | рақмет | thank you |
| 06 | `S06_ia_r01.mp4` | иә | yes |
| 07 | `S07_zhoq_r01.mp4` | жоқ | no |
| 08 | `S08_bilu_r01.mp4` | білу | to know |
| 09 | `S09_zhas_r01.mp4` | жас | young / age |
| 10 | `S10_zhiyrma_r01.mp4` | жиырма | twenty |
| 11 | `S11_zhuz_r01.mp4` | жүз | hundred |
| 12 | `S12_qaida_r01.mp4` | қайда? | where? |
| 13 | `S13_qashan_r01.mp4` | қашан? | when? |
| 14 | `S14_salemetsiz_be_r01.mp4` | сәлеметсіз бе | hello |
| 15 | `S15_sau_bolynyz_r01.mp4` | сау болыңыз | goodbye |
| 16 | `S16_menin_atym_r01.mp4` | менің атым | my name is |
| 17 | `S17_atynyz_kim_r01.mp4` | атыңыз кім? | what is your name? |
| 18 | `S18_ne_r01.mp4` | не? | what? |
| 19 | `S19_komek_r01.mp4` | көмек | help |
| 20 | `S20_keshirim_surau_r01.mp4` | кешірім сұрау | to apologize |

`.mov` also works — the code accepts any extension.

## 3. How to run

1. Put all files in one folder, clips in `videos/`. Open that folder in MATLAB (it must be the current folder).
2. Check one frame: `v = VideoReader('videos/S03_B_r01.mp4'); imshow(readFrame(v))`. If it is sideways, set `P.rotateDeg` in `config_params.m`.
3. `calibrateGloveHSV('videos/S03_B_r01.mp4', 1.5)` — draw on the glove, then on the shirt. Only gloves should be white in the check image.
4. `TPL = buildTemplates(config_params());` — every line must say `OK`. If a line says `WRONG`, change `P.staticSpeedThr` (look at the printed `medSpeed` values: put the threshold between the static and dynamic numbers).
5. `makeSpeechCache(config_params())` — once, needs Piper + Kazakh voice.
6. `main_demo` — runs one clip, plays the audio, shows the plots.
7. Later: `evaluate("tune")` while tuning, `evaluate("test")` once at the end.

Toolboxes: Image Processing (`bwskel`, `bwdist`, `regionprops` …), Signal Processing (`dtw`). MATLAB R2020a or newer (UTF-8 `.m` files).

## 3b. Live version (webcam)

`liveDemo` runs the same pipeline on a live camera. Every frame goes through `processFrame` (resize + glove mask), and when a sign is finished the buffered frames go to `classifyTrack`. That is the same code `recognizeClip` uses, so templates, rules and DTW stay the same.

1. Install **MATLAB Support Package for USB Webcams** (Add-Ons → Get Add-Ons, free). Check it with `webcamlist`. A phone can be the camera too (Continuity Camera on Mac, or apps like DroidCam / Camo / iVCam).
2. Set the `P.live*` values in `config_params.m`: camera, resolution, `liveScale` (a hand should be about 60–100 px wide), and `liveMirror` (the templates are not mirrored, so turn off selfie mirroring).
3. Run `liveDemo`. Hold your hands at rest for 2 s (it learns the rest position), then press **c** to calibrate the glove colour under the live lighting. This is saved to `glove_hsv_live.mat`, so the video thresholds are not changed.
4. Sign like in the clips: **rest → sign → back to rest**. The sign ends after the hands have been at rest (or out of the frame) for `P.liveEndSec`. Then it is classified and the audio plays. Keys: **q** quit, **r** learn rest again, **c** calibrate.

The window shows the glove mask (cyan), the rest zone (yellow circle), the state (`REST` / `SIGN` / `WAIT`), the fps, and the last word. The latency is printed for every sign. It now includes the `liveEndSec` wait at the end of the sign, so lower `liveEndSec` for faster answers (but too low cuts signs that pause in the middle).

Tuning: if signs start by themselves, increase `liveRestRadius` or `liveStartFrames`. If a sign is cut into two, increase `liveEndSec`. If the fps is below ~15, lower the resolution or `liveScale`.

## 4. Why each choice

**Glove colour in HSV (step 1).** HSV separates colour (H) from brightness (V) [9], so one hue range covers the whole glove even with shading. Thresholding is the simplest and fastest way to separate an object [9]; [2] and [5] used HSV thresholds for skin, we use the same idea for the glove colour.
Why gloves: the wall in our clips is beige (skin-like) and the face is skin, so skin thresholding would also pick the wall and the face. Blue appears only on the gloves and on the dark navy shirt. The shirt has the same hue, so we cut it with V (brightness) and S: the glove is bright, the shirt is dark. This is why `calibrateGloveHSV` asks for both regions.

**Small morphology (step 1).** Opening radius 1 removes noise dots. Closing radius 2 only closes small cracks; a large closing would glue fingers together and kill the finger count. `imfill` fills holes from folds and shadows. `bwareafilt(mask,2)` keeps up to two hands (III-C.1).

**Resize ×0.4 and every 2nd frame.** A full-HD frame is 2 M pixels; at ×0.4 the hand is still about 80 px wide, enough for a skeleton. 30 fps is plenty for hand motion. Both make processing about 12× faster, which helps the latency target (< 1 s).

**Rest trimming.** Clips start and end at rest (III-B). The rest pose is wherever the hand is in the first/last frame with a hand, so it works if hands are visible at rest or out of the frame. Without trimming, DTW would also compare the "raise hand" and "lower hand" parts, which are the same for all signs.

**Static/dynamic (step 4).** The report rule is "displacement below a threshold → static". But a static letter still has the hand going up and down, so we look only at the middle 50% (the hold). We use the *median* speed (robust to one bad frame), in hand-sizes per second, so it does not depend on distance to camera:

$$v_t = \frac{\lVert \mathbf{c}_{t+1}-\mathbf{c}_t \rVert \cdot f_s}{s_{hand}}, \qquad \text{static} \iff \operatorname{median}(v_t) < 0.5 \ \text{and one hand}$$

Signs with two hands are always dynamic, because all 4 letters are one-handed (Table II).

**Palm centre (step 2).** Distance transform: each hand pixel gets its distance to the background; the maximum is the centre of the largest circle inside the hand = palm centre [12]. Its value $r$ is the palm radius, our size unit, so all distances are scale-free.

**Skeleton and pruning (step 2).** `bwskel` thins the mask to a 1-pixel skeleton [10]. Contour noise makes small fake branches [11], so we remove end branches shorter than $0.35\,r$ with `MinBranchLength` — the simple length-threshold version of [11] that the report promised.

**Fingers (step 2).** Endpoints of the skeleton farther than $1.6\,r$ from the palm centre are extended fingers [2]. Endpoints pointing straight down are the wrist (the glove ends there), not fingers. For the fingers we keep count, mean direction, spread and length, like the finger number/direction/position features of [4]. We also keep solidity (area / convex hull area: a fist is high, spread fingers are low, the same idea as convex hull finger counting in [8]) and box aspect ratio.

**IF-THEN rules (step 3).** Explicit rules, no classifier [2]. The numbers in each rule are measured on that letter's template clip, then `printRules` prints them as readable text for the report. You can edit them by hand. If no rule fires → `unknown`; if more than one fires → the closest wins. `printRules` warns when two letters have overlapping rules (likely for А and Ә — check it).

**Trajectory (step 5).** As in [6], the hand centroid per frame forms the trajectory. For two-handed signs it is the centroid of the union of both blobs (III-C). Missing frames are filled by interpolation, jitter is removed by a moving average, then position and scale are normalized:

$$\tilde{\mathbf{c}}_t = \frac{\mathbf{c}_t - \bar{\mathbf{c}}}{s_{hand}}$$

**DTW (step 5).** DTW aligns two sequences of the same shape but different speed, which is exactly what two repetitions of a sign are. One template per sign, no training [6]. The warping path is restricted to a band of 20% of the length (Sakoe–Chiba band, the "restricted search path" of [6]); this is faster and blocks silly alignments. The distance is divided by the total length so long signs are not punished:

$$d(X,Y) = \frac{\mathrm{DTW}(X,Y)}{N_X + N_Y}$$

Extra rules from the report: wrong number of hands → distance ×1.5 (soft, because touching hands can merge into one blob); if the best two are within 15%, the finger count at the start of the motion picks the winner (III-C); above `rejectThr` → `unknown`.

**Speech.** 20 phrases only, so Piper makes all `.wav` files once; at run time we only play a file (III-D). Text is passed through a UTF-8 file, because Kazakh letters often break on the Windows command line.

**Latency.** Time from finishing the last frame of the sign to the start of audio. It includes processing the rest frames after the sign, classification and audio start. It does not include video recording time, because the clips are offline.

## 5. What to update in the report

- Section III-C.1 and Abstract: "HSV skin thresholding" → "HSV thresholding of blue gloves", with the reason (beige background, face). Possible extra reference: R. Y. Wang and J. Popović, "Real-time hand-tracking with a color glove," *ACM Trans. Graphics*, vol. 28, no. 3, 2009 (please check it before citing).
- Section III-B: add "blue gloves".
- Static/dynamic: say it is the median speed in the middle part of the clip.
- Static rules: say the rule numbers are measured on the template clip of each letter.

## 6. Known risks

- **Shirt vs glove**: both blue. If the mask shows the shirt, use more light, a brighter glove, or calibrate again.
- **HEVC video**: iPhone records HEVC by default. Windows may not open it in `VideoReader`. Fix: install "HEVC Video Extensions", or set the iPhone to *Settings → Camera → Formats → Most Compatible*, or convert: `ffmpeg -i in.MOV -c:v libx264 -crf 18 -an out.mp4` (this also fixes rotation).
- **Fingers together** (like В) give one skeleton branch, not four. That is fine: the rules use what the template shows, not a "true" finger count.
- **А vs Ә** may look almost the same as a still image. If `printRules` warns, add one more feature to the rule (e.g. `spreadAng` or `maxDist`, already computed).
- **Position is removed** in the trajectory (as in the report). If two signs have the same path at different body places, add the mean position as a third DTW channel.
- Code was written without MATLAB available, so the first run may need small fixes.

## References (same numbers as the report)

[2] Chen et al., 2014 · [4] Li & Zhang, 2022 · [5] Khaliluzzaman et al., 2024 · [6] Li et al., 2019 · [8] Zahra et al., 2023 · [9] Al Naffakh et al., 2021 · [10] Jain & Kumar, 2017 · [11] Shen et al., 2013 · [12] Raheja et al., 2011
