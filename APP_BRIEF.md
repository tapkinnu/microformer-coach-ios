# Microformer Instructor iOS App Brief

Goal: Build a native SwiftUI iOS app for instructing microformer/Lagree-style classes in real time.

Primary use case: the instructor selects a class program, presses Start, and the phone shows the current movement, upcoming movement, spring changes, variation/cue notes, and a countdown timer. The instructor should be able to pause/resume, skip forward/back, and create/edit their own programs.

Platform constraint in this WSL environment: no Xcode or Swift compiler is available, so implement source/project files and add non-Xcode-verifiable structure. Hermes will run filesystem/static checks, but final iOS build must be run on macOS with Xcode.

## Required app features

1. Program library
   - Built-in programs selectable from a list.
   - Include at least the attached 45-minute sample program and additional researched/baseline microformer programs.
   - Show total duration, focus areas, difficulty, and springs summary.

2. Live instructor mode
   - Countdown timer for every movement/segment.
   - Current movement name, duration, spring setting, machine position/setup, description, cues, corrections, variations.
   - Upcoming movement preview.
   - Spring-change/transition cards.
   - Pause/resume, previous/next movement, restart.
   - Progress bar/time elapsed.
   - Optional animation placeholder: if no real animation exists, show a simple SwiftUI animated carriage/spring diagram keyed by movement type (core, lunge, plank, arms, obliques, generic).

3. Program editor
   - Create custom programs.
   - Add/edit/delete/reorder segments.
   - Segment fields: title, duration seconds, spring setting, focus/body area, position/setup, description, cues, corrections, variations, transition note, side (left/right/bilateral), movement type for animation.
   - Persist custom programs locally.

4. Data model
   - Use Codable model types.
   - Seed built-in programs in app source.
   - Persist user-created programs in UserDefaults or local documents JSON.

5. UX preference
   - Clean high-contrast instructor-friendly UI readable at a glance.
   - Large timer.
   - Dark mode friendly.
   - Use native SwiftUI only; avoid external dependencies.

## Attached program OCR summary

The attached PDF is an 18-page scanned/image PDF, OCR'd through vision. Treat this as seed content; clean spelling and normalize timing.

Program: `Attached 45-Min Full Body Microformer`
Style: slow Lagree tempo, instructor script/cues. Many pages focus on one side, then repeat other side. Where OCR timing is ambiguous, preserve movement order and use practical durations.

### Opening core block, 1 black spring
- Core Block 1, 2:00, start seated on front platform with toes under strap on carriage.
  1. Seated Core Lean Back to Leg Extension, 1:00. Hands behind ears. Lean back and extend legs together, five-count tempo. Cues: core active; slow is harder; chest lifted. Corrections: do not arch lower back; elbows wide; shoulders down. Transition: halfway hold and twist.
  2. Seated Core Twist, 0:30. Hold halfway, twist right/left from ribs. Hips still, core tight. Transition: pulse center.
  3. Seated Core Pulses, 0:30. Pulse upper body up/down in center, small controlled range.
- Core Block 2, about 2:40, position change: knees on front platform, straight arms on carriage.
  4. Reverse Wheelbarrow, 1:00. Kneeling plank: shoulders/hips/knees one line, tailbone toward belly. Move carriage away by arms, body still. Corrections: range can be small; lower back does not drop; shoulders down; use lats/triceps.
  5. Reverse Wheelbarrow Hold, 0:10. Hold furthest controlled point.
  6. Reverse Wheelbarrow, 0:30. Return to full range.
  7. Plank to Pike, 1:00. Toes on front platform where knees were; plank. Lift hips slowly to ceiling and lower to plank. Keep heels high/core tight. Corrections: carriage max to number 1; long spine; don't round back; shoulders away from ears. Transition: change to 1 black spring.

### Leg Block 1, lunges, 1 black spring, first side then repeated opposite side
Starting position: facing back, front leg on carriage, back leg on front platform, feet/knees straight ahead.
- Runner's Lunge, 1:00. Bend front leg and push carriage away, lean slightly forward, back heel high, front knee over ankle, slow return. Corrections: long spine, knee does not pass toes. Variation: back foot to floor for stability; arms up for challenge.
- Static Hold Down / Forward Lean, 0:30. Hold low, upper body leans toward front leg; spine long, core engaged. Arms optional.
- Lunge Full Range, 1:00. Slow five-count up and down. Extra challenge: arms by ears/to ceiling.
- Moonwalker, 1:00. Stay low. Pull carriage back from back leg; at 90/90 press back leg long again. Front leg still; only back leg moves.
- 90/90 Pulses, 0:30. Stay low, small slow controlled pulses.
Then repeat the same sequence on the other side (front leg left/back leg right per OCR).

### Leg Block 2, bilateral light inner thighs / standing outer thigh, about 3:30
Starting position: facing side wall, one foot on carriage, other on front platform, weight even. Spring not always clear in OCR; use light setting.
- Gliding Open, 1:00. Slowly open legs and move carriage away; slowly bring together. Weight equal; tall posture; soft knees.
- Halfway Open Squat, 1:00. Hold carriage halfway open, squat up/down with no carriage movement. Move centimeter by centimeter.
- X-Squat, 1:00. Combine squat and gliding open; raise arms while gliding, return slowly. Correction: never let carriage hit front; weight equal. Variation: smaller movement.
- Squat Pulses, 0:30. Stay low, small slow pulses. Transition: spring change to 1 white + 1 grey.

### Leg Block 3, Spider Kick, 1 white + 1 grey spring, about 3:00, first side then repeat
Starting position: facing side, kneeled on carriage, one leg against front platform.
- Spider Kick, 1:00. Left knee on carriage, hands on carriage, right foot against front platform edge, feet face front; align left knee and right foot; working leg stops at 90°. Press carriage out and bring it in. Square hips and long spine.
- Hold Halfway, 0:20. Hold most challenging point; encourage.
- Spider Kick, 1:00. Return full range.
- Spider Pulses, 0:30. Move halfway and pulse; small, slow, controlled.
Repeat other side.

### Leg Block 4, arm cables and 90/90 squat / super lunge, 1 black + 1 white, first side then repeat
Setup: attach arm cables, move to back of machine. Facing front, one leg on back platform, other leg on floor behind platform. Low-row arms with lunge.
- 90/90 Squat + Low Row, 1:00. Lower to 90/90 (front/back legs at right angles); as lowering, pull arms into low row; rise and extend arms. Corrections: back heel high, front knee above ankle, back knee under hips, lats engage.
- Static 90/90 Hold + Arms Row, 0:30. Hold legs at 90/90 while arms row.
- 90/90 Full Range with Arms, 1:00. Five-count rise/lower with arms.
- Static 90/90 Legs and Arms, 0:30. Hold 90/90 with row/arms position.
- 90/90 Leg Pulses, 0:30. Arms static, legs pulse. Transition: repeat other side. After block: detach cables and change to 1 black.

### Upper Body Block, about 3:00
Setup: kneeling at back of machine facing carriage, grab handles, hinge forward with flat back and open chest.
- Sexy Back / Triceps Extension, 1:00. Extend forearms back and bend; elbows lifted in line with shoulders, shoulder blades together, elbows behind shoulders. Variation: palms up for harder, long strap for simpler.
- Arms Back Pulses, 0:30. Extend arms and pulse forearms; small, slow, controlled; carriage moves.
- Bicep Curls, 1:00. Low kneeling, elbows lifted so upper arms parallel to floor, palms up. Curl forearms but do not go over 90°, then slowly extend.
- Bicep Pulses, 0:30. Arms/elbows high, pulse centimeter by centimeter.
- Bicep Hold, 0:30. Hold at 90°, do not drop elbows. Last arm variation.

### Obliques Block, 1 black spring, 5:00 total, first side then repeat
Starting position: knees on front platform, elbows on carriage, knee plank, hips twisted, obliques facing down.
- Twisted Saw, 1:00. Rotate hips to right so more weight on right knee. Push carriage away with arms, maintain hip twist. Shoulders and hips aligned. Correction: do not drop hips.
- Furthest Point Pulses / Pauses, 0:30. Find furthest point and pulse/hold centimeter by centimeter.
- Side Plank Thread the Needle, 1:00. Come to side plank, right elbow under shoulder. Reach top arm under body and twist, then open to ceiling. Variation: straighten legs for challenge.
Repeat on other side: side plank first, then saw with hips twisted.

## Research notes from public/search sources

Source snippets/searches:
- Lagree Fitness says the Micro supports 1,000+ exercises and can perform many Lagree moves.
- Lagree On Demand describes short body-part sequences and notes exercises are generally not held too long (e.g., no more than around 2 minutes per leg).
- Reform Athletica advertises 45-minute microformer classes incorporating Microformer movements plus optional free weights/kettlebells/cardio bursts/mat work.
- Public 45-minute YouTube class transcript (`research_youtube_45min_transcript.txt`) includes a sequence starting on a light/black spring with front high plank, reverse crunch/core, kneeling plank/wheelbarrow, lunges/standing work, and final handlebars/upper-body work.

Use research to create additional original, non-copied built-in programs, e.g.:
1. Beginner 35-Min Foundations: shorter holds, more setup time, lower difficulty. Blocks: high plank hold/pike, seated core, runner lunge left/right, inner thighs, kneeling arms, obliques, cool down.
2. 45-Min Strength & Obliques: full body but more plank/oblique/inner-thigh emphasis. Keep segments under ~2 min per side.
3. 25-Min Express Lower Body: lunges, moonwalker, spider kick, inner thigh/glider, short core finisher.

Do not claim these researched programs are exact copyrighted transcripts. They should be original class templates informed by common microformer/Lagree structure.

## Preferred deliverable

Create a self-contained repository under this directory with:
- README with how to open/run in Xcode.
- Xcode-compatible SwiftUI app source if practical (`MicroformerCoach.xcodeproj` or clear Xcode project instructions).
- If generating a full .xcodeproj manually is error-prone, a Swift Package/source layout plus an Xcode project generation note is acceptable, but prefer a real Xcode project skeleton.
- Native SwiftUI views and data models; no external packages.
- Use sample data in Swift source or JSON bundled resource.
- Include static verification script(s) that can run under Linux to check JSON/data model consistency and project file presence.
