# Microformer Coach

Native SwiftUI iOS prototype for guiding a microformer/Lagree instructor through timed class programs.

## What is included

- Built-in program library:
  - `Attached 45-Min Full Body Microformer` transcribed from the scanned PDF supplied in Telegram.
  - `Beginner 35-Min Foundations`
  - `45-Min Strength & Obliques`
  - `25-Min Express Lower Body`
- Live instructor mode:
  - Large countdown timer for the current movement.
  - Current movement setup, description, springs, cues, corrections, variations, and transition notes.
  - Upcoming movement preview and spring-change warning card.
  - Pause/resume, previous, next, and restart controls.
  - Animated SwiftUI carriage/spring placeholder keyed by movement type and side.
- Program editor:
  - Create, edit, delete, duplicate, and reorder custom programs.
  - Add/edit/reorder/delete segments.
  - Segment fields for title, duration, spring setting, body area, setup, description, cues, corrections, variations, transition note, side, and animation type.
  - Persists custom programs with `UserDefaults` JSON.

## Open in Xcode

1. Copy/open this folder on macOS.
2. Open `MicroformerCoach.xcodeproj` in Xcode 15 or newer.
3. Select the `MicroformerCoach` target.
4. Set your Apple Team in **Signing & Capabilities** if running on a physical device.
5. Build/run on an iPhone simulator or device.

The project targets iOS 17.0+ and uses only SwiftUI/Foundation/Combine; no external packages.

## Repository layout

```text
MicroformerCoach.xcodeproj/        Xcode project skeleton
MicroformerCoach/
  MicroformerCoachApp.swift        App entry point
  Models/Models.swift              Codable program/segment/spring models
  Data/ProgramStore.swift          Built-in loading + custom persistence
  Data/SessionEngine.swift         Countdown/session player
  Views/                           Library, detail, live mode, editor, animation
  Resources/BuiltInPrograms.json   Seed program data
APP_BRIEF.md                       Input brief and OCR notes
research_youtube_45min_transcript.txt  Public transcript used only as research context
tools/verify_project.py            Linux/macOS static verifier
```

## Verification

From this directory:

```bash
python3 tools/verify_project.py
```

This validates project/source/resource presence, JSON structure, built-in program count, durations, IDs, enums, and Xcode project references. In this WSL environment there is no `xcodebuild` or Swift compiler, so a real iOS compile must be done in Xcode on macOS.

## Notes

- The included additional programs are original templates informed by common microformer/Lagree class structure; they are not copied class transcripts.
- The attached PDF was an image/scanned PDF. OCR was manually normalized into structured segments, so your wife should review movement names/timings before using it live.
- Real exercise demonstration animations/videos are not bundled. The app uses a procedural SwiftUI carriage/spring animation placeholder so the UI still communicates movement category, side, and tempo.
