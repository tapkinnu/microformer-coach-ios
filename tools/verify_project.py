#!/usr/bin/env python3
import json
import re
from pathlib import Path
from uuid import UUID

ROOT = Path(__file__).resolve().parents[1]
APP = ROOT / "MicroformerCoach"
PROJECT = ROOT / "MicroformerCoach.xcodeproj" / "project.pbxproj"
PROGRAMS = APP / "Resources" / "BuiltInPrograms.json"

REQUIRED_FILES = [
    ROOT / "README.md",
    PROJECT,
    APP / "MicroformerCoachApp.swift",
    APP / "Models" / "Models.swift",
    APP / "Data" / "ProgramStore.swift",
    APP / "Data" / "SessionEngine.swift",
    APP / "Views" / "ProgramLibraryView.swift",
    APP / "Views" / "ProgramDetailView.swift",
    APP / "Views" / "LiveSessionView.swift",
    APP / "Views" / "ProgramEditorView.swift",
    APP / "Views" / "SegmentEditorView.swift",
    APP / "Views" / "MovementAnimationView.swift",
    APP / "Views" / "SharedComponents.swift",
    PROGRAMS,
]

DIFFICULTIES = {"beginner", "intermediate", "advanced"}
SIDES = {"left", "right", "bilateral"}
MOVEMENT_TYPES = {"core", "lunge", "plank", "arms", "obliques", "innerThigh", "glute", "generic"}
SPRINGS = {"black", "white", "grey", "red", "yellow"}

def fail(msg):
    raise SystemExit(f"FAIL: {msg}")

def check_required_files():
    missing = [str(p.relative_to(ROOT)) for p in REQUIRED_FILES if not p.exists()]
    if missing:
        fail("missing files: " + ", ".join(missing))

def valid_uuid(value, label):
    try:
        UUID(str(value))
    except Exception:
        fail(f"invalid UUID for {label}: {value!r}")

def check_programs():
    data = json.loads(PROGRAMS.read_text())
    if len(data) < 4:
        fail(f"expected at least 4 built-in programs, found {len(data)}")
    names = set()
    ids = set()
    for p in data:
        for key in ["id", "name", "difficulty", "focusAreas", "isBuiltIn", "segments"]:
            if key not in p:
                fail(f"program missing {key}: {p.get('name')}")
        if p["name"] in names:
            fail(f"duplicate program name: {p['name']}")
        names.add(p["name"])
        valid_uuid(p["id"], p["name"])
        if p["id"] in ids:
            fail(f"duplicate program id: {p['id']}")
        ids.add(p["id"])
        if p["difficulty"] not in DIFFICULTIES:
            fail(f"bad difficulty in {p['name']}: {p['difficulty']}")
        if not p["isBuiltIn"]:
            fail(f"built-in program not marked built-in: {p['name']}")
        if not p["segments"]:
            fail(f"program has no segments: {p['name']}")
        total = 0
        seg_ids = set()
        for i, s in enumerate(p["segments"], 1):
            for key in ["id", "title", "durationSeconds", "spring", "focusArea", "position", "details", "cues", "corrections", "variations", "side", "movementType", "isTransition"]:
                if key not in s:
                    fail(f"segment {i} in {p['name']} missing {key}")
            valid_uuid(s["id"], f"{p['name']} segment {i}")
            if s["id"] in seg_ids:
                fail(f"duplicate segment id in {p['name']}: {s['id']}")
            seg_ids.add(s["id"])
            if not s["title"].strip():
                fail(f"blank segment title in {p['name']} at {i}")
            if not isinstance(s["durationSeconds"], int) or s["durationSeconds"] <= 0:
                fail(f"bad duration in {p['name']} / {s['title']}")
            total += s["durationSeconds"]
            if s["side"] not in SIDES:
                fail(f"bad side in {p['name']} / {s['title']}: {s['side']}")
            if s["movementType"] not in MOVEMENT_TYPES:
                fail(f"bad movement type in {p['name']} / {s['title']}: {s['movementType']}")
            spring = s["spring"]
            if "springs" not in spring:
                fail(f"spring missing springs in {p['name']} / {s['title']}")
            for item in spring["springs"]:
                if item.get("color") not in SPRINGS:
                    fail(f"bad spring color in {p['name']} / {s['title']}: {item}")
                if not isinstance(item.get("count"), int) or item["count"] <= 0:
                    fail(f"bad spring count in {p['name']} / {s['title']}: {item}")
        if total < 20 * 60:
            fail(f"program too short ({total}s): {p['name']}")
    if "Attached 45-Min Full Body Microformer" not in names:
        fail("attached 45-minute program missing")
    print(f"Built-in programs: {len(data)}")
    for p in data:
        total = sum(s["durationSeconds"] for s in p["segments"])
        print(f"- {p['name']}: {len(p['segments'])} segments, {total//60}:{total%60:02d}")

def check_xcode_project_references():
    pbx = PROJECT.read_text()
    for p in REQUIRED_FILES:
        if p.suffix in {".swift", ".json"} and p.name not in pbx:
            fail(f"Xcode project does not reference {p.name}")
    if "com.apple.product-type.application" not in pbx:
        fail("Xcode project missing application target")
    if "IPHONEOS_DEPLOYMENT_TARGET = 17.0" not in pbx:
        fail("Xcode project missing iOS 17 deployment target")


def check_swift_smoke():
    # Lightweight static checks only; real syntax checking requires xcodebuild/swiftc on macOS.
    for path in APP.rglob("*.swift"):
        text = path.read_text()
        if text.count("{") != text.count("}"):
            fail(f"brace count mismatch in {path.relative_to(ROOT)}")
        if re.search(r"TODO|fatalError\(", text):
            fail(f"unfinished marker in {path.relative_to(ROOT)}")


def main():
    check_required_files()
    check_programs()
    check_xcode_project_references()
    check_swift_smoke()
    print("OK: static project verification passed")

if __name__ == "__main__":
    main()
