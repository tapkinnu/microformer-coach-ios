#!/usr/bin/env python3
"""Generate MicroformerCoach/Resources/BuiltInPrograms.json.

The built-in programs are authored here so that unilateral blocks (first side,
then repeat) stay DRY and so segment/program UUIDs are stable across runs.
The emitted JSON decodes directly into the Swift `[Program]` Codable types.

Run:  python3 tools/generate_builtins.py
"""
import json
import os
import uuid

NS = uuid.UUID("11111111-2222-3333-4444-555555555555")
OUT = os.path.join(os.path.dirname(__file__), "..",
                   "MicroformerCoach", "Resources", "BuiltInPrograms.json")

# ---- spring helpers ---------------------------------------------------------

def spr(*pairs, note=None):
    """spr(('black',1)) -> SpringSetting dict."""
    springs = [{"color": c, "count": n} for c, n in pairs]
    out = {"springs": springs}
    if note:
        out["note"] = note
    return out

BLACK = lambda note=None: spr(("black", 1), note=note)
LIGHT = lambda note="light setting": spr(("white", 1), note=note)
WHITE_GREY = lambda: spr(("white", 1), ("grey", 1))
BLACK_WHITE = lambda: spr(("black", 1), ("white", 1))

# ---- segment helper ---------------------------------------------------------

def seg(title, dur, spring, focus="", position="", details="",
        cues=None, corrections=None, variations=None,
        transition=None, side="bilateral", mtype="generic", is_transition=False):
    s = {
        "id": "PLACEHOLDER",
        "title": title,
        "durationSeconds": dur,
        "spring": spring,
        "focusArea": focus,
        "position": position,
        "details": details,
        "cues": cues or [],
        "corrections": corrections or [],
        "variations": variations or [],
        "side": side,
        "movementType": mtype,
        "isTransition": is_transition,
    }
    if transition:
        s["transitionNote"] = transition
    return s


def transition_card(title, spring, note, dur=20):
    return seg(title, dur, spring, focus="Transition / setup",
               details=note, transition=note, mtype="generic", is_transition=True)


def assign_ids(program):
    program["id"] = str(uuid.uuid5(NS, program["name"]))
    for i, s in enumerate(program["segments"]):
        s["id"] = str(uuid.uuid5(NS, f'{program["name"]}#{i}#{s["title"]}#{s["side"]}'))
    return program


def fit_to_minutes(program, minutes):
    """Proportionally scale movement segments so the program totals exactly
    `minutes`. Transition/setup cards keep their fixed durations; any rounding
    remainder is absorbed by the final segment so the total is exact."""
    target = minutes * 60
    moves = [s for s in program["segments"] if not s["isTransition"]]
    fixed = sum(s["durationSeconds"] for s in program["segments"] if s["isTransition"])
    movable_total = sum(s["durationSeconds"] for s in moves)
    budget = target - fixed
    factor = budget / movable_total
    for s in moves:
        scaled = int(round(s["durationSeconds"] * factor / 5.0)) * 5
        s["durationSeconds"] = max(scaled, 10)
    # Absorb the remainder in the last movement segment.
    diff = target - sum(s["durationSeconds"] for s in program["segments"])
    moves[-1]["durationSeconds"] = max(moves[-1]["durationSeconds"] + diff, 10)
    return program


# ============================================================================
# Program 1: Attached 45-Min Full Body Microformer
# ============================================================================

def lunge_block(side):
    leg = "right" if side == "right" else "left"
    return [
        seg("Runner's Lunge", 60, BLACK(), focus="Legs / glutes", side=side, mtype="lunge",
            position=f"Facing back, {leg} (front) leg on carriage, back foot on front platform, feet & knees straight ahead.",
            details="Bend the front leg and push the carriage away, leaning slightly forward; back heel high; slow return.",
            cues=["Front knee tracks over the ankle", "Long spine, chest proud", "Five-count out, five-count in"],
            corrections=["Front knee does not pass the toes", "Keep the back heel lifted"],
            variations=["Back foot to the floor for stability", "Arms overhead to increase challenge"]),
        seg("Static Hold Down / Forward Lean", 30, BLACK(), focus="Legs / glutes", side=side, mtype="lunge",
            details="Hold low; upper body leans toward the front leg; spine long, core engaged.",
            cues=["Stay low and still", "Breathe into the stretch"],
            variations=["Arms optional — reach forward to deepen"]),
        seg("Lunge Full Range", 60, BLACK(), focus="Legs / glutes", side=side, mtype="lunge",
            details="Slow five-count up and down through the full lunge range.",
            cues=["Control the carriage both directions"],
            variations=["Arms by the ears or to the ceiling for extra load"]),
        seg("Moonwalker", 60, BLACK(), focus="Hamstrings / glutes", side=side, mtype="lunge",
            details="Stay low. Pull the carriage back from the back leg; at 90/90 press the back leg long again.",
            cues=["Front leg stays still — only the back leg moves", "Keep the hips low"]),
        seg("90/90 Pulses", 30, BLACK(), focus="Legs / glutes", side=side, mtype="lunge",
            details="Stay low; small, slow, controlled pulses.",
            cues=["Centimeter-by-centimeter range", "Keep tension the whole time"]),
    ]


def spider_block(side):
    knee = "left" if side == "left" else "right"
    return [
        seg("Spider Kick", 60, WHITE_GREY(), focus="Glutes / outer thigh", side=side, mtype="glute",
            position=f"Facing side, {knee} knee on carriage, hands on carriage, opposite foot against the front platform edge.",
            details="Align the working knee and the bracing foot; press the carriage out and bring it in. Working leg stops at 90°.",
            cues=["Square the hips", "Long spine", "Stop the press at 90 degrees"]),
        seg("Hold Halfway", 20, WHITE_GREY(), focus="Glutes", side=side, mtype="glute",
            details="Hold at the most challenging point; breathe and stay strong.",
            cues=["Find your sticking point and hold"]),
        seg("Spider Kick (Full Range)", 60, WHITE_GREY(), focus="Glutes / outer thigh", side=side, mtype="glute",
            details="Return to the full controlled range of the kick.",
            cues=["Slow and even on the return"]),
        seg("Spider Pulses", 30, WHITE_GREY(), focus="Glutes", side=side, mtype="glute",
            details="Move to halfway and pulse; small, slow, controlled.",
            cues=["Keep the hips square"]),
    ]


def row_lunge_block(side):
    leg = "right" if side == "right" else "left"
    return [
        seg("90/90 Squat + Low Row", 60, BLACK_WHITE(), focus="Legs + back", side=side, mtype="lunge",
            position=f"Arm cables attached, at back of machine. Facing front, {leg} (front) leg on back platform, other foot on the floor behind.",
            details="Lower to 90/90 (front & back legs at right angles); as you lower, pull the arms into a low row; rise and extend the arms.",
            cues=["Back heel high", "Front knee above the ankle", "Engage the lats on the row"],
            corrections=["Back knee stays under the hips"]),
        seg("Static 90/90 Hold + Arms Row", 30, BLACK_WHITE(), focus="Legs + back", side=side, mtype="lunge",
            details="Hold the legs at 90/90 while the arms row.",
            cues=["Hold the line of the legs perfectly still"]),
        seg("90/90 Full Range with Arms", 60, BLACK_WHITE(), focus="Legs + back", side=side, mtype="lunge",
            details="Five-count rise and lower, arms rowing with the legs.",
            cues=["Sync the arms and legs"]),
        seg("Static 90/90 Legs & Arms", 30, BLACK_WHITE(), focus="Legs + back", side=side, mtype="lunge",
            details="Hold 90/90 in the row/arms position.",
            cues=["Everything still, everything engaged"]),
        seg("90/90 Leg Pulses", 30, BLACK_WHITE(), focus="Legs", side=side, mtype="lunge",
            details="Arms static; legs pulse.",
            cues=["Tiny controlled leg pulses"]),
    ]


def obliques_block(side):
    elbow = "right" if side == "right" else "left"
    return [
        seg("Twisted Saw", 60, BLACK(), focus="Obliques / core", side=side, mtype="obliques",
            position="Knees on front platform, elbows on carriage, knee plank, hips twisted so the obliques face down.",
            details=f"Rotate the hips toward the {elbow} so more weight is on that knee. Push the carriage away with the arms, maintaining the hip twist.",
            cues=["Shoulders and hips aligned", "Maintain the twist the whole rep"],
            corrections=["Do not drop the hips"]),
        seg("Furthest Point Pulses", 30, BLACK(), focus="Obliques / core", side=side, mtype="obliques",
            details="Find the furthest point and pulse/hold centimeter by centimeter.",
            cues=["Small range, big tension"]),
        seg("Side Plank Thread the Needle", 60, BLACK(), focus="Obliques", side=side, mtype="obliques",
            position=f"Side plank, {elbow} elbow under the shoulder.",
            details="Reach the top arm under the body and twist, then open to the ceiling.",
            cues=["Lift the hips on the open"],
            variations=["Straighten the legs for more challenge"]),
    ]


attached = {
    "name": "Attached 45-Min Full Body Microformer",
    "subtitle": "Slow Lagree-tempo full-body class — core, lunges, inner thighs, spider kicks, cable rows, arms, and obliques.",
    "difficulty": "advanced",
    "focusAreas": ["Full body", "Core", "Legs", "Obliques", "Arms"],
    "isBuiltIn": True,
    "segments": (
        [
            seg("Welcome & Setup", 90, BLACK("start light"), focus="Setup", mtype="generic",
                position="Seated on the front platform, toes under the strap on the carriage.",
                details="Welcome the class, set one black spring in front, and prep the opening core block.",
                cues=["Set the tone — slow and controlled today"]),
            # --- Opening core block 1 ---
            seg("Seated Core Lean Back to Leg Extension", 60, BLACK(), focus="Core", mtype="core",
                position="Seated on front platform, toes under strap on carriage, hands behind the ears.",
                details="Lean back and extend the legs together on a five-count tempo.",
                cues=["Core active", "Slow is harder", "Chest lifted"],
                corrections=["Do not arch the lower back", "Elbows wide", "Shoulders down"],
                transition="Halfway, hold and twist"),
            seg("Seated Core Twist", 30, BLACK(), focus="Obliques", mtype="core",
                details="Hold halfway; twist right and left from the ribs.",
                cues=["Hips still", "Core tight"],
                transition="Pulse center next"),
            seg("Seated Core Pulses", 30, BLACK(), focus="Core", mtype="core",
                details="Pulse the upper body up/down in center, small controlled range."),
            # --- Core block 2 ---
            seg("Reverse Wheelbarrow", 60, BLACK(), focus="Core / shoulders", mtype="plank",
                position="Knees on front platform, straight arms on carriage (kneeling plank).",
                details="Shoulders, hips, and knees in one line; tailbone toward the belly. Move the carriage away with the arms, body still.",
                corrections=["Range can be small", "Lower back does not drop", "Shoulders down", "Use lats and triceps"]),
            seg("Reverse Wheelbarrow Hold", 10, BLACK(), focus="Core", mtype="plank",
                details="Hold the furthest controlled point."),
            seg("Reverse Wheelbarrow (Return)", 30, BLACK(), focus="Core", mtype="plank",
                details="Return to the full controlled range."),
            seg("Plank to Pike", 60, BLACK(), focus="Core", mtype="plank",
                position="Toes on the front platform where the knees were; full plank.",
                details="Lift the hips slowly to the ceiling and lower to plank. Keep the heels high and core tight.",
                corrections=["Carriage max to number 1", "Long spine", "Don't round the back", "Shoulders away from the ears"],
                transition="Set up Leg Block 1 — stay on 1 black spring"),
        ]
        + lunge_block("right")
        + [transition_card("Switch Sides", BLACK(), "Turn around and set up the lunge on the other side.")]
        + lunge_block("left")
        + [transition_card("Set Up Inner Thighs", LIGHT(), "Face the side wall, one foot on carriage, one on the front platform, weight even.")]
        + [
            seg("Gliding Open", 60, LIGHT(), focus="Inner thighs", mtype="innerThigh",
                position="Facing side wall, one foot on carriage, other on front platform, weight even.",
                details="Slowly open the legs and move the carriage away; slowly bring them together.",
                cues=["Weight equal on both feet", "Tall posture", "Soft knees"]),
            seg("Halfway Open Squat", 60, LIGHT(), focus="Inner thighs / quads", mtype="innerThigh",
                details="Hold the carriage halfway open; squat up/down with no carriage movement.",
                cues=["Move centimeter by centimeter"]),
            seg("X-Squat", 60, LIGHT(), focus="Inner thighs / quads", mtype="innerThigh",
                details="Combine the squat and the gliding open; raise the arms while gliding, return slowly.",
                corrections=["Never let the carriage hit the front", "Weight equal"],
                variations=["Smaller movement to regress"]),
            seg("Squat Pulses", 30, LIGHT(), focus="Quads / inner thighs", mtype="innerThigh",
                details="Stay low; small, slow pulses.",
                transition="Spring change to 1 white + 1 grey"),
        ]
        + [transition_card("Change Springs · 1 White + 1 Grey", WHITE_GREY(),
                           "Change to 1 white + 1 grey and set up the spider kick, kneeling on the carriage.")]
        + spider_block("right")
        + [transition_card("Switch Sides", WHITE_GREY(), "Repeat the spider kick on the other side.")]
        + spider_block("left")
        + [transition_card("Add Cables · 1 Black + 1 White", BLACK_WHITE(),
                           "Attach the arm cables, move to the back of the machine, change to 1 black + 1 white.")]
        + row_lunge_block("right")
        + [transition_card("Switch Sides", BLACK_WHITE(), "Repeat the 90/90 squat + low row on the other side.")]
        + row_lunge_block("left")
        + [transition_card("Detach Cables · 1 Black", BLACK(),
                           "Detach the cables and change to 1 black. Kneel at the back of the machine facing the carriage; grab the handles.")]
        + [
            seg("Sexy Back / Triceps Extension", 60, BLACK(), focus="Triceps / back", mtype="arms",
                position="Kneeling at back of machine facing carriage, grab the handles, hinge forward with a flat back and open chest.",
                details="Extend the forearms back and bend; elbows lifted in line with the shoulders, shoulder blades together.",
                cues=["Elbows behind the shoulders", "Squeeze the shoulder blades"],
                variations=["Palms up for harder", "Longer strap for simpler"]),
            seg("Arms Back Pulses", 30, BLACK(), focus="Triceps", mtype="arms",
                details="Extend the arms and pulse the forearms; small, slow, controlled — the carriage moves."),
            seg("Bicep Curls", 60, BLACK(), focus="Biceps", mtype="arms",
                position="Low kneeling, elbows lifted so the upper arms are parallel to the floor, palms up.",
                details="Curl the forearms but do not go over 90°, then slowly extend.",
                cues=["Keep the elbows lifted"]),
            seg("Bicep Pulses", 30, BLACK(), focus="Biceps", mtype="arms",
                details="Arms and elbows high; pulse centimeter by centimeter."),
            seg("Bicep Hold", 30, BLACK(), focus="Biceps", mtype="arms",
                details="Hold at 90°; do not drop the elbows. Last arm variation.",
                transition="Set up obliques — knees on front platform, elbows on carriage"),
        ]
        + obliques_block("right")
        + [transition_card("Switch Sides", BLACK(), "Side plank first, then the saw with the hips twisted on the other side.")]
        + obliques_block("left")
        + [
            seg("Cool Down & Breath", 210, BLACK("release tension"), focus="Recovery", mtype="generic",
                position="Seated or kneeling, carriage still.",
                details="Slow stretches and breath work. Thank the class and let the heart rate settle.",
                cues=["Long exhales", "Roll the shoulders down and back"]),
        ]
    ),
}

# ============================================================================
# Program 2: Beginner 35-Min Foundations (original)
# ============================================================================

beginner = {
    "name": "Beginner 35-Min Foundations",
    "subtitle": "An approachable on-ramp with longer setups, shorter holds, and clear cues. Original template informed by common microformer structure.",
    "difficulty": "beginner",
    "focusAreas": ["Foundations", "Core", "Legs", "Mobility"],
    "isBuiltIn": True,
    "segments": [
        seg("Welcome & Breathing", 90, LIGHT(), focus="Setup", mtype="generic",
            details="Introduce the springs and the carriage; a few breaths to center.",
            cues=["No rush — quality over speed"]),
        seg("High Plank Hold", 45, BLACK(), focus="Core / shoulders", mtype="plank",
            position="Hands on the front platform, toes on the carriage.",
            details="Hold a steady high plank, pushing back through the heels.",
            cues=["Soft bend in the elbows", "Hips in line"],
            variations=["Drop one foot to the floor to modify"]),
        seg("Plank to Pike (Slow)", 45, BLACK(), focus="Core", mtype="plank",
            details="Lift the hips toward the ceiling and lower slowly.",
            corrections=["Long spine, don't round"]),
        seg("Seated Core Lean Back", 60, BLACK(), focus="Core", mtype="core",
            position="Seated on the front platform, toes under the strap.",
            details="Lean back and extend the legs on a slow count.",
            cues=["Chest lifted", "Core active"]),
        seg("Seated Core Twist", 45, BLACK(), focus="Obliques", mtype="core",
            details="Hold halfway and rotate gently from the ribs."),
        transition_card("Set Up Lunges", BLACK(), "Face the back; front foot on carriage, back foot on the platform.", dur=30),
        seg("Runner's Lunge — Right", 60, BLACK(), focus="Legs", side="right", mtype="lunge",
            details="Bend the front leg and press the carriage away; slow return.",
            cues=["Knee over the ankle"],
            variations=["Back foot down for balance"]),
        seg("Runner's Lunge — Left", 60, BLACK(), focus="Legs", side="left", mtype="lunge",
            details="Repeat on the other side, matching the tempo."),
        transition_card("Set Up Inner Thighs", LIGHT(), "Face the side; one foot on carriage, one on platform, weight even.", dur=30),
        seg("Gliding Open", 60, LIGHT(), focus="Inner thighs", mtype="innerThigh",
            details="Open the legs slowly and bring them back together.",
            cues=["Soft knees", "Even weight"]),
        seg("Halfway Squat Hold", 45, LIGHT(), focus="Quads", mtype="innerThigh",
            details="Hold halfway open and squat with a small range."),
        transition_card("Set Up Kneeling Arms", BLACK(), "Kneel at the back, grab the handles, flat back.", dur=30),
        seg("Triceps Extension", 60, BLACK(), focus="Triceps", mtype="arms",
            details="Extend the forearms back and bend, elbows lifted.",
            cues=["Elbows stay high"]),
        seg("Bicep Curls", 60, BLACK(), focus="Biceps", mtype="arms",
            details="Curl to 90° and extend slowly."),
        transition_card("Set Up Obliques", BLACK(), "Knees on platform, elbows on carriage, hips twisted.", dur=30),
        seg("Twisted Saw — Right", 60, BLACK(), focus="Obliques", side="right", mtype="obliques",
            details="Press the carriage away while holding the hip twist.",
            corrections=["Don't drop the hips"]),
        seg("Twisted Saw — Left", 60, BLACK(), focus="Obliques", side="left", mtype="obliques",
            details="Repeat on the other side."),
        seg("Cool Down Stretch", 120, LIGHT(), focus="Recovery", mtype="generic",
            details="Gentle stretches and breathing to finish.",
            cues=["Long, slow exhales"]),
    ],
}

# ============================================================================
# Program 3: 45-Min Strength & Obliques (original)
# ============================================================================

def so_oblique(side):
    return [
        seg("Twisted Saw", 75, BLACK(), focus="Obliques", side=side, mtype="obliques",
            position="Knees on platform, elbows on carriage, hips twisted.",
            details="Press the carriage away, maintaining a strong hip twist.",
            corrections=["Keep the hips lifted"]),
        seg("Furthest-Point Pulses", 30, BLACK(), focus="Obliques", side=side, mtype="obliques",
            details="Hold the deepest point and pulse small."),
        seg("Side Plank Thread the Needle", 60, BLACK(), focus="Obliques", side=side, mtype="obliques",
            details="Thread the top arm under and open to the ceiling.",
            variations=["Straighten the legs for more"]),
    ]

strength_obliques = {
    "name": "45-Min Strength & Obliques",
    "subtitle": "Full body with extra plank, oblique, and inner-thigh emphasis. Original template; segments kept under ~2 min per side.",
    "difficulty": "intermediate",
    "focusAreas": ["Strength", "Obliques", "Core", "Inner thighs"],
    "isBuiltIn": True,
    "segments": (
        [
            seg("Welcome & Core Prep", 90, BLACK(), focus="Setup", mtype="generic",
                details="Set one black spring and warm up the core with a few slow leans.",
                cues=["Brace the core early"]),
            seg("High Plank Hold", 60, BLACK(), focus="Core / shoulders", mtype="plank",
                position="Hands on platform, toes on carriage.",
                details="Steady plank, pushing back through the heels."),
            seg("Reverse Wheelbarrow", 75, BLACK(), focus="Core", mtype="plank",
                position="Kneeling plank, straight arms on carriage.",
                details="Press the carriage away with the arms; body still.",
                corrections=["Shoulders down", "Use the lats and triceps"]),
            seg("Plank to Pike", 75, BLACK(), focus="Core", mtype="plank",
                details="Lift the hips up and lower with control.",
                corrections=["Long spine, don't round"]),
            seg("Seated Core Leg Extension", 75, BLACK(), focus="Core", mtype="core",
                position="Seated, toes under strap.",
                details="Lean back, extend the legs, slow tempo.",
                cues=["Chest lifted"]),
            seg("Seated Core Pulses", 45, BLACK(), focus="Core", mtype="core",
                details="Small controlled pulses in center."),
        ]
        + so_oblique("right")
        + [transition_card("Switch Sides", BLACK(), "Repeat the oblique series on the other side.")]
        + so_oblique("left")
        + [transition_card("Set Up Lunges", BLACK(), "Face the back for a strong lunge block.")]
        + [
            seg("Runner's Lunge — Right", 75, BLACK(), focus="Legs", side="right", mtype="lunge",
                details="Press the carriage away and return slowly.",
                cues=["Knee over ankle"]),
            seg("Moonwalker — Right", 60, BLACK(), focus="Hamstrings", side="right", mtype="lunge",
                details="Stay low; only the back leg moves."),
            seg("Runner's Lunge — Left", 75, BLACK(), focus="Legs", side="left", mtype="lunge",
                details="Repeat the lunge on the other side."),
            seg("Moonwalker — Left", 60, BLACK(), focus="Hamstrings", side="left", mtype="lunge",
                details="Repeat the moonwalker on the other side."),
        ]
        + [transition_card("Set Up Inner Thighs · Light", LIGHT(), "Face the side, weight even on both feet.")]
        + [
            seg("Gliding Open", 75, LIGHT(), focus="Inner thighs", mtype="innerThigh",
                details="Open and close the legs slowly.",
                cues=["Even weight", "Tall posture"]),
            seg("X-Squat", 75, LIGHT(), focus="Inner thighs / quads", mtype="innerThigh",
                details="Combine the squat with the glide; arms rise as you open.",
                corrections=["Never let the carriage slam the front"]),
            seg("Squat Pulses", 45, LIGHT(), focus="Quads", mtype="innerThigh",
                details="Low pulses, small and slow."),
        ]
        + [transition_card("Set Up Arms · 1 Black", BLACK(), "Kneel at the back, grab the handles.")]
        + [
            seg("Triceps Extension", 60, BLACK(), focus="Triceps", mtype="arms",
                details="Extend back and bend, elbows lifted.",
                variations=["Palms up for harder"]),
            seg("Bicep Curls", 60, BLACK(), focus="Biceps", mtype="arms",
                details="Curl to 90° and extend slowly."),
            seg("Bicep Hold", 30, BLACK(), focus="Biceps", mtype="arms",
                details="Hold at 90° to finish the arms."),
            seg("Cool Down & Breath", 120, LIGHT(), focus="Recovery", mtype="generic",
                details="Stretch and breathe to close the class.",
                cues=["Long exhales"]),
        ]
    ),
}

# ============================================================================
# Program 4: 25-Min Express Lower Body (original)
# ============================================================================

express = {
    "name": "25-Min Express Lower Body",
    "subtitle": "A quick, legs-forward session: lunges, moonwalker, spider kick, glider, and a short core finisher. Original express template.",
    "difficulty": "intermediate",
    "focusAreas": ["Lower body", "Glutes", "Inner thighs"],
    "isBuiltIn": True,
    "segments": [
        seg("Quick Setup", 60, BLACK(), focus="Setup", mtype="generic",
            details="One black spring; brief warm-up breaths and a few bodyweight squats.",
            cues=["We move fast but stay controlled"]),
        seg("Runner's Lunge — Right", 60, BLACK(), focus="Legs", side="right", mtype="lunge",
            position="Facing back, right foot on carriage, back foot on platform.",
            details="Press the carriage away and return on a slow count.",
            cues=["Knee over ankle"]),
        seg("Moonwalker — Right", 45, BLACK(), focus="Hamstrings / glutes", side="right", mtype="lunge",
            details="Stay low; pull from the back leg to 90/90 and press long."),
        seg("Runner's Lunge — Left", 60, BLACK(), focus="Legs", side="left", mtype="lunge",
            details="Repeat the lunge on the left."),
        seg("Moonwalker — Left", 45, BLACK(), focus="Hamstrings / glutes", side="left", mtype="lunge",
            details="Repeat the moonwalker on the left."),
        transition_card("Change Springs · 1 White + 1 Grey", WHITE_GREY(),
                        "Change to 1 white + 1 grey and kneel on the carriage for the spider kick."),
        seg("Spider Kick — Right", 60, WHITE_GREY(), focus="Glutes / outer thigh", side="right", mtype="glute",
            details="Press the carriage out and in; working leg stops at 90°.",
            cues=["Square hips", "Long spine"]),
        seg("Spider Pulses — Right", 30, WHITE_GREY(), focus="Glutes", side="right", mtype="glute",
            details="Halfway pulses, small and slow."),
        seg("Spider Kick — Left", 60, WHITE_GREY(), focus="Glutes / outer thigh", side="left", mtype="glute",
            details="Repeat the spider kick on the left."),
        seg("Spider Pulses — Left", 30, WHITE_GREY(), focus="Glutes", side="left", mtype="glute",
            details="Repeat the pulses on the left."),
        transition_card("Set Up Inner Thighs · Light", LIGHT(), "Face the side, weight even."),
        seg("Gliding Open", 60, LIGHT(), focus="Inner thighs", mtype="innerThigh",
            details="Open and close the legs slowly.",
            cues=["Soft knees", "Even weight"]),
        seg("Halfway Open Squat", 60, LIGHT(), focus="Quads / inner thighs", mtype="innerThigh",
            details="Hold halfway open and squat with a small range."),
        transition_card("Core Finisher · 1 Black", BLACK(), "Quick spring change to 1 black; seated core to finish."),
        seg("Seated Core Leg Extension", 60, BLACK(), focus="Core", mtype="core",
            position="Seated, toes under the strap.",
            details="Lean back and extend the legs; slow and strong.",
            cues=["Chest lifted", "Core active"]),
        seg("Seated Core Pulses", 30, BLACK(), focus="Core", mtype="core",
            details="Small controlled pulses to finish."),
        seg("Cool Down", 60, LIGHT(), focus="Recovery", mtype="generic",
            details="A short stretch and a few breaths.",
            cues=["Slow it all down"]),
    ],
}

# ---- emit -------------------------------------------------------------------

# Attached program keeps its authored per-move timings (totals 45:00 exactly).
# The three original templates are fit to the durations promised in their names.
fit_to_minutes(beginner, 35)
fit_to_minutes(strength_obliques, 45)
fit_to_minutes(express, 25)

programs = [assign_ids(p) for p in (attached, beginner, strength_obliques, express)]

os.makedirs(os.path.dirname(OUT), exist_ok=True)
with open(OUT, "w") as f:
    json.dump(programs, f, indent=2)
    f.write("\n")

for p in programs:
    total = sum(s["durationSeconds"] for s in p["segments"])
    moves = sum(1 for s in p["segments"] if not s["isTransition"])
    print(f'{p["name"]}: {total//60}:{total%60:02d} total, '
          f'{len(p["segments"])} segments, {moves} movements')
print(f"\nWrote {os.path.relpath(OUT)}")
