"""Generator of the TEMPORARY placeholder racer of Phase 01 (task 01-placeholder-racer-rig, TD-019).

Run it from the repository root:

  tools/dev/blender --python-exit-code 1 --python asset_sources/characters/placeholder_racer/generate_placeholder_racer.py

It builds a figure of boxes and capsules with large boots, an armature of 15 bones, rigid skin
weights and nine keyed clips, and exports ONE self-contained file:

  assets/characters/placeholder_racer.glb

and writes the measured counts into placeholder_racer_report.json beside this script. No .blend file
is saved. Nothing depends on a clock or on a random number: two runs are meant to give the same bytes.

Optional, after `--`:
  --out=<path below the repository root>   write the .glb there instead and leave the asset and the
                                           report alone (for a byte comparison of two runs)

This is a temporary asset (08 section 7, MASTER 1A). It is not the art of Phase 07.

Conventions:
- Blender axes: the figure looks along +Y, +Z is up, its right hand is at +X. The exporter turns this
  into the glTF and Godot convention: front at -Z, up at +Y, right at +X.
- A pose is a dict of channels in degrees, "<bone>.rx|ry|rz", plus "hips.x|y|z" in metres. The
  rotation of a bone is D = Rz @ Rx @ Ry about the armature axes, in the frame of its parent; for the
  bones of WORLD_BONES it is the orientation in the armature frame itself (a flat foot is 0).
  Signs: a hanging limb swings forward with rx > 0 and toward -X with ry > 0; an upright bone leans
  back with rx > 0; a knee bends with rx < 0, an elbow with rx > 0; toes go up with rx > 0.
- Every clip stays in place: the root bone never moves, the game moves the node.
"""

import hashlib
import json
import math
import os
import struct
import sys

import bpy
from mathutils import Matrix, Vector

FPS = 30
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
REPO_ROOT = os.path.normpath(os.path.join(SCRIPT_DIR, "..", "..", ".."))
GENERATOR_PATH = "asset_sources/characters/placeholder_racer/generate_placeholder_racer.py"
DEFAULT_OUTPUT = "assets/characters/placeholder_racer.glb"
REPORT_PATH = "asset_sources/characters/placeholder_racer/placeholder_racer_report.json"

# The racer volume of the movement tunables that the figure is built for (metres).
STANDING_HEIGHT_M = 1.80
SLIDING_HEIGHT_M = 0.70
BODY_WIDTH_M = 0.60

# Material slots, in this order. Colours are sRGB hex; the file stores them linear.
ACCENT, DARK, SKIN, BOOT = 0, 1, 2, 3
MATERIALS = (
    ("accent", "#EF4444"),
    ("dark", "#1F2430"),
    ("skin", "#C8A88A"),
    ("boot", "#F2F2EE"),
)

# name, parent, head, tail (metres, rest pose: standing, arms hanging).
BONES = (
    ("root", None, (0.0, 0.0, 0.0), (0.0, 0.0, 0.20)),
    ("hips", "root", (0.0, 0.0, 0.94), (0.0, 0.0, 1.06)),
    ("spine", "hips", (0.0, 0.0, 1.06), (0.0, 0.0, 1.24)),
    ("chest", "spine", (0.0, 0.0, 1.24), (0.0, 0.0, 1.50)),
    ("head", "chest", (0.0, 0.0, 1.50), (0.0, 0.0, 1.80)),
    ("upper_arm_l", "chest", (-0.245, 0.0, 1.44), (-0.245, 0.0, 1.16)),
    ("lower_arm_l", "upper_arm_l", (-0.245, 0.0, 1.16), (-0.245, 0.0, 0.88)),
    ("upper_arm_r", "chest", (0.245, 0.0, 1.44), (0.245, 0.0, 1.16)),
    ("lower_arm_r", "upper_arm_r", (0.245, 0.0, 1.16), (0.245, 0.0, 0.88)),
    ("upper_leg_l", "hips", (-0.10, 0.0, 0.92), (-0.10, 0.0, 0.50)),
    ("lower_leg_l", "upper_leg_l", (-0.10, 0.0, 0.50), (-0.10, 0.0, 0.10)),
    ("foot_l", "lower_leg_l", (-0.10, 0.0, 0.10), (-0.10, 0.0, 0.0)),
    ("upper_leg_r", "hips", (0.10, 0.0, 0.92), (0.10, 0.0, 0.50)),
    ("lower_leg_r", "upper_leg_r", (0.10, 0.0, 0.50), (0.10, 0.0, 0.10)),
    ("foot_r", "lower_leg_r", (0.10, 0.0, 0.10), (0.10, 0.0, 0.0)),
)
BONE_NAMES = tuple(bone[0] for bone in BONES)
KEYED_BONES = BONE_NAMES[1:]
WORLD_BONES = frozenset(("head", "upper_leg_l", "upper_leg_r", "foot_l", "foot_r"))

CAPSULE_SEGMENTS = 8
BOX_FACES = ((0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (2, 3, 7, 6), (1, 2, 6, 5), (3, 0, 4, 7))


# --------------------------------------------------------------------------------------------------
# Geometry
# --------------------------------------------------------------------------------------------------

class MeshBuilder:
    """Collects the parts of the figure. Every vertex belongs to exactly one bone."""

    def __init__(self):
        self.vertices = []
        self.faces = []
        self.face_material = []
        self.face_smooth = []
        self.vertex_bone = []
        self.part_count = 0

    def _add(self, points, faces, bone, material, smooth):
        base = len(self.vertices)
        self.vertices.extend(points)
        self.vertex_bone.extend([bone] * len(points))
        for face in faces:
            self.faces.append(tuple(base + index for index in face))
            self.face_material.append(material)
            self.face_smooth.append(smooth)
        self.part_count += 1

    def frustum(self, bone, material, bottom, z_bottom, top, z_top):
        """A flat-shaded box whose bottom and top rectangles (x0, x1, y0, y1) may differ."""
        bx0, bx1, by0, by1 = bottom
        tx0, tx1, ty0, ty1 = top
        points = [
            (bx0, by0, z_bottom), (bx1, by0, z_bottom), (bx1, by1, z_bottom), (bx0, by1, z_bottom),
            (tx0, ty0, z_top), (tx1, ty0, z_top), (tx1, ty1, z_top), (tx0, ty1, z_top),
        ]
        self._add(points, BOX_FACES, bone, material, False)

    def box(self, bone, material, x_range, y_range, z_range):
        rectangle = (x_range[0], x_range[1], y_range[0], y_range[1])
        self.frustum(bone, material, rectangle, z_range[0], rectangle, z_range[1])

    def capsule(self, bone, material, x, y, z_upper, z_lower, radius):
        """A smooth-shaded vertical capsule whose two sphere centres sit on the joints."""
        cap = math.radians(45.0)
        rings = (
            (z_upper + radius * math.cos(cap), radius * math.sin(cap)),
            (z_upper, radius),
            (z_lower, radius),
            (z_lower - radius * math.cos(cap), radius * math.sin(cap)),
        )
        points = [(x, y, z_upper + radius)]
        for z, ring_radius in rings:
            for step in range(CAPSULE_SEGMENTS):
                angle = 2.0 * math.pi * step / CAPSULE_SEGMENTS
                points.append((x + ring_radius * math.cos(angle), y + ring_radius * math.sin(angle), z))
        points.append((x, y, z_lower - radius))
        bottom_pole = len(points) - 1
        last_ring = 1 + 3 * CAPSULE_SEGMENTS
        faces = []
        for step in range(CAPSULE_SEGMENTS):
            following = (step + 1) % CAPSULE_SEGMENTS
            faces.append((0, 1 + step, 1 + following))
            for ring in range(3):
                upper = 1 + ring * CAPSULE_SEGMENTS
                lower = upper + CAPSULE_SEGMENTS
                faces.append((upper + step, lower + step, lower + following, upper + following))
            faces.append((last_ring + step, bottom_pole, last_ring + following))
        self._add(points, faces, bone, material, True)


def build_parts():
    builder = MeshBuilder()
    # Trunk: dark trousers, the jacket in the accent colour (the colour of the variant).
    builder.box("hips", DARK, (-0.145, 0.145), (-0.095, 0.095), (0.86, 1.06))
    builder.frustum("spine", ACCENT, (-0.140, 0.140, -0.090, 0.090), 1.04,
                    (-0.155, 0.155, -0.095, 0.095), 1.25)
    builder.frustum("chest", ACCENT, (-0.155, 0.155, -0.095, 0.095), 1.24,
                    (-0.190, 0.190, -0.105, 0.105), 1.50)
    # Head: neck, face, a cap in the accent colour, and a dark brim and visor that mark the front.
    builder.box("head", SKIN, (-0.045, 0.045), (-0.045, 0.045), (1.48, 1.58))
    builder.box("head", SKIN, (-0.100, 0.100), (-0.110, 0.110), (1.56, 1.72))
    builder.box("head", ACCENT, (-0.105, 0.105), (-0.115, 0.115), (1.72, 1.80))
    builder.box("head", DARK, (-0.090, 0.090), (0.115, 0.190), (1.72, 1.74))
    builder.box("head", DARK, (-0.090, 0.090), (0.110, 0.120), (1.62, 1.68))
    for side, sign in (("l", -1.0), ("r", 1.0)):
        arm_x = 0.245 * sign
        builder.capsule("upper_arm_" + side, ACCENT, arm_x, 0.0, 1.44, 1.16, 0.050)
        builder.capsule("lower_arm_" + side, SKIN, arm_x, 0.0, 1.16, 0.93, 0.042)
        builder.box("lower_arm_" + side, DARK, (arm_x - 0.040, arm_x + 0.040), (-0.050, 0.050),
                    (0.80, 0.92))
        leg_x = 0.10 * sign
        builder.capsule("upper_leg_" + side, DARK, leg_x, 0.0, 0.92, 0.50, 0.075)
        builder.capsule("lower_leg_" + side, DARK, leg_x, 0.0, 0.50, 0.20, 0.058)
        # Boots: a light shaft on the shin, a light wedge on the foot, a sole in the accent colour.
        builder.box("lower_leg_" + side, BOOT, (leg_x - 0.070, leg_x + 0.070), (-0.085, 0.075),
                    (0.10, 0.30))
        builder.frustum("foot_" + side, BOOT, (leg_x - 0.070, leg_x + 0.070, -0.100, 0.190), 0.03,
                        (leg_x - 0.065, leg_x + 0.065, -0.095, 0.100), 0.15)
        builder.box("foot_" + side, ACCENT, (leg_x - 0.075, leg_x + 0.075), (-0.105, 0.200),
                    (0.0, 0.03))
    return builder


# --------------------------------------------------------------------------------------------------
# Poses
# --------------------------------------------------------------------------------------------------

def euler(rx, ry, rz):
    return (Matrix.Rotation(math.radians(rz), 3, "Z") @ Matrix.Rotation(math.radians(rx), 3, "X")
            @ Matrix.Rotation(math.radians(ry), 3, "Y"))


def spline(keys, phase, loop):
    """Catmull-Rom through (phase, value) keys: periodic over one phase unit, or held at the ends."""
    if len(keys) == 1:
        return keys[0][1]
    if loop:
        phase = phase % 1.0
        points = ([(p - 1.0, v) for p, v in keys] + list(keys) + [(p + 1.0, v) for p, v in keys])
    else:
        phase = min(max(phase, keys[0][0]), keys[-1][0])
        points = list(keys)
    index = 0
    for candidate in range(len(points) - 1):
        if points[candidate][0] <= phase:
            index = candidate
    index = min(index, len(points) - 2)

    def tangent(at):
        if at <= 0 or at >= len(points) - 1:
            return 0.0
        return (points[at + 1][1] - points[at - 1][1]) / (points[at + 1][0] - points[at - 1][0])

    t0, v0 = points[index]
    t1, v1 = points[index + 1]
    span = t1 - t0
    u = (phase - t0) / span
    return ((2.0 * u ** 3 - 3.0 * u ** 2 + 1.0) * v0 + (u ** 3 - 2.0 * u ** 2 + u) * span * tangent(index)
            + (-2.0 * u ** 3 + 3.0 * u ** 2) * v1 + (u ** 3 - u ** 2) * span * tangent(index + 1))


def keyed(keys, phase, loop):
    """Interpolates whole poses: keys is a tuple of (phase, pose); a missing channel is 0."""
    channels = sorted(set().union(*(pose.keys() for _phase, pose in keys)))
    return {channel: spline([(key_phase, pose.get(channel, 0.0)) for key_phase, pose in keys], phase, loop)
            for channel in channels}


def mix(base, changes):
    pose = dict(base)
    pose.update(changes)
    return pose


# One leg of the sprint, phase 0 at its foot strike: thigh against the vertical, knee flexion, pitch
# of the foot. Strike 0.00, mid-stance 0.15, toe-off 0.35, heel up 0.52, knee drive 0.70, reach 0.85.
RUN_THIGH = ((0.00, 28.0), (0.15, 12.0), (0.35, -22.0), (0.52, -5.0), (0.70, 50.0), (0.85, 68.0))
RUN_KNEE = ((0.00, 18.0), (0.15, 28.0), (0.35, 12.0), (0.52, 95.0), (0.70, 115.0), (0.85, 75.0))
RUN_FOOT = ((0.00, 5.0), (0.15, 0.0), (0.35, -55.0), (0.52, -110.0), (0.70, -70.0), (0.85, -5.0))


def run_pose(phase):
    pose = {"hips.rx": -10.0, "spine.rx": -3.0, "chest.rx": -3.0, "head.rx": -4.0}
    for side, shift, outward in (("l", 0.0, 6.0), ("r", 0.5, -6.0)):
        leg = phase + shift
        pose["upper_leg_%s.rx" % side] = spline(RUN_THIGH, leg, True)
        pose["lower_leg_%s.rx" % side] = -spline(RUN_KNEE, leg, True)
        pose["foot_%s.rx" % side] = spline(RUN_FOOT, leg, True)
        # An arm swings with the leg of the other side.
        swing = math.cos(2.0 * math.pi * (leg + 0.5 - 0.85))
        pose["upper_arm_%s.rx" % side] = -5.0 + 45.0 * swing
        pose["upper_arm_%s.ry" % side] = outward
        pose["lower_arm_%s.rx" % side] = 85.0 + 10.0 * swing
    turn = math.cos(2.0 * math.pi * (phase - 0.85))
    pose["hips.rz"] = -7.0 * turn
    pose["spine.rz"] = 7.0 * turn
    pose["chest.rz"] = 9.0 * turn
    pose["hips.z"] = 0.025 * math.cos(4.0 * math.pi * (phase - 0.42))
    return pose


RUN_READY = mix(run_pose(0.0), {"hips.z": 0.0})

IDLE_A = {
    "hips.rx": -2.0, "spine.rx": -1.0, "chest.rx": -1.0, "head.rx": 0.0,
    "upper_leg_l.rx": 9.0, "upper_leg_l.ry": 5.0, "lower_leg_l.rx": -16.0,
    "upper_leg_r.rx": 5.0, "upper_leg_r.ry": -5.0, "lower_leg_r.rx": -10.0,
    "upper_arm_l.rx": -4.0, "upper_arm_l.ry": 8.0, "lower_arm_l.rx": 18.0,
    "upper_arm_r.rx": -4.0, "upper_arm_r.ry": -8.0, "lower_arm_r.rx": 18.0,
}
IDLE_B = mix(IDLE_A, {
    "spine.rx": -2.0, "chest.rx": -3.0, "head.rx": -2.0,
    "upper_leg_l.rx": 11.0, "lower_leg_l.rx": -20.0,
    "upper_leg_r.rx": 7.0, "lower_leg_r.rx": -14.0,
    "upper_arm_l.ry": 10.0, "lower_arm_l.rx": 22.0,
    "upper_arm_r.ry": -10.0, "lower_arm_r.rx": 22.0,
})

JUMP_A = {  # take-off: the left leg pushes, the right knee drives up
    "hips.rx": -12.0, "spine.rx": -4.0, "chest.rx": -4.0, "head.rx": -5.0,
    "upper_leg_l.rx": -18.0, "lower_leg_l.rx": -8.0, "foot_l.rx": -45.0,
    "upper_leg_r.rx": 55.0, "lower_leg_r.rx": -85.0, "foot_r.rx": -30.0,
    "upper_arm_l.rx": 45.0, "upper_arm_l.ry": 6.0, "lower_arm_l.rx": 95.0,
    "upper_arm_r.rx": -45.0, "upper_arm_r.ry": -6.0, "lower_arm_r.rx": 75.0,
}
JUMP_B = {  # over the obstacle: lead leg up, trail leg tucked
    "hips.rx": -18.0, "spine.rx": -6.0, "chest.rx": -6.0, "head.rx": -2.0,
    "upper_leg_l.rx": 25.0, "lower_leg_l.rx": -115.0, "foot_l.rx": -80.0,
    "upper_leg_r.rx": 82.0, "lower_leg_r.rx": -72.0, "foot_r.rx": 5.0,
    "upper_arm_l.rx": 95.0, "upper_arm_l.ry": 14.0, "lower_arm_l.rx": 55.0,
    "upper_arm_r.rx": -25.0, "upper_arm_r.ry": -22.0, "lower_arm_r.rx": 70.0,
}

FALL_A = {  # coming down: legs reach for the ground, arms out
    "hips.rx": -5.0, "spine.rx": -2.0, "chest.rx": -2.0, "head.rx": -8.0,
    "upper_leg_l.rx": 12.0, "lower_leg_l.rx": -25.0, "foot_l.rx": -20.0,
    "upper_leg_r.rx": 30.0, "lower_leg_r.rx": -42.0, "foot_r.rx": -15.0,
    "upper_arm_l.rx": 10.0, "upper_arm_l.ry": 55.0, "lower_arm_l.rx": 30.0,
    "upper_arm_r.rx": 10.0, "upper_arm_r.ry": -55.0, "lower_arm_r.rx": 30.0,
}
FALL_B = mix(FALL_A, {
    "chest.rx": -4.0,
    "upper_leg_l.rx": 17.0, "lower_leg_l.rx": -32.0,
    "upper_leg_r.rx": 25.0, "lower_leg_r.rx": -35.0,
    "upper_arm_l.ry": 66.0, "lower_arm_l.rx": 22.0,
    "upper_arm_r.ry": -66.0, "lower_arm_r.rx": 22.0,
})

LAND_A = {  # touch-down
    "hips.rx": -8.0, "spine.rx": -3.0, "chest.rx": -3.0, "head.rx": -6.0,
    "upper_leg_l.rx": 18.0, "lower_leg_l.rx": -30.0, "foot_l.rx": 0.0,
    "upper_leg_r.rx": 32.0, "lower_leg_r.rx": -46.0, "foot_r.rx": 0.0,
    "upper_arm_l.rx": 5.0, "upper_arm_l.ry": 45.0, "lower_arm_l.rx": 30.0,
    "upper_arm_r.rx": 5.0, "upper_arm_r.ry": -45.0, "lower_arm_r.rx": 30.0,
}
LAND_B = {  # the knees take the landing
    "hips.rx": -30.0, "spine.rx": -6.0, "chest.rx": -6.0, "head.rx": -4.0,
    "upper_leg_l.rx": 48.0, "lower_leg_l.rx": -88.0, "foot_l.rx": 0.0,
    "upper_leg_r.rx": 60.0, "lower_leg_r.rx": -100.0, "foot_r.rx": 0.0,
    "upper_arm_l.rx": -35.0, "upper_arm_l.ry": 16.0, "lower_arm_l.rx": 40.0,
    "upper_arm_r.rx": -35.0, "upper_arm_r.ry": -16.0, "lower_arm_r.rx": 40.0,
}

SLIDE_A = {  # on the seat, leaning back, right leg stretched, left knee up, arms out
    "hips.rx": 80.0, "spine.rx": -2.0, "chest.rx": -8.0, "head.rx": 34.0,
    "upper_leg_r.rx": 96.0, "lower_leg_r.rx": -4.0, "foot_r.rx": 85.0,
    "upper_leg_l.rx": 122.0, "lower_leg_l.rx": -78.0, "foot_l.rx": 40.0,
    "upper_arm_l.rx": 8.0, "upper_arm_l.ry": 34.0, "lower_arm_l.rx": 40.0,
    "upper_arm_r.rx": 8.0, "upper_arm_r.ry": -34.0, "lower_arm_r.rx": 40.0,
}
SLIDE_B = mix(SLIDE_A, {
    "hips.rx": 81.5, "chest.rz": 3.0,
    "upper_leg_r.rx": 99.0, "upper_leg_l.rx": 119.0,
    "upper_arm_l.ry": 39.0, "upper_arm_r.ry": -29.0,
})

STUMBLE_A = mix(RUN_READY, {"hips.rx": -4.0, "head.rx": 4.0})  # the hit jolts the trunk upright
STUMBLE_B = {  # pitched forward, arms thrown out, the left leg catches the step
    "hips.rx": -40.0, "spine.rx": -8.0, "chest.rx": -8.0, "head.rx": -18.0,
    "upper_leg_l.rx": 38.0, "lower_leg_l.rx": -58.0, "foot_l.rx": 0.0,
    "upper_leg_r.rx": -38.0, "lower_leg_r.rx": -72.0, "foot_r.rx": -75.0,
    "upper_arm_l.rx": 75.0, "upper_arm_l.ry": 28.0, "lower_arm_l.rx": 28.0,
    "upper_arm_r.rx": 62.0, "upper_arm_r.ry": -32.0, "lower_arm_r.rx": 24.0,
}
STUMBLE_C = {  # coming back up
    "hips.rx": -24.0, "spine.rx": -5.0, "chest.rx": -5.0, "head.rx": -8.0,
    "upper_leg_l.rx": 8.0, "lower_leg_l.rx": -30.0, "foot_l.rx": -5.0,
    "upper_leg_r.rx": 42.0, "lower_leg_r.rx": -90.0, "foot_r.rx": -35.0,
    "upper_arm_l.rx": 30.0, "upper_arm_l.ry": 18.0, "lower_arm_l.rx": 60.0,
    "upper_arm_r.rx": 15.0, "upper_arm_r.ry": -20.0, "lower_arm_r.rx": 65.0,
}

CRASH_A = {  # the impact: arms up in front
    "hips.rx": 4.0, "spine.rx": 3.0, "chest.rx": 5.0, "head.rx": 10.0,
    "upper_leg_l.rx": 22.0, "lower_leg_l.rx": -28.0, "foot_l.rx": 0.0,
    "upper_leg_r.rx": -8.0, "lower_leg_r.rx": -30.0, "foot_r.rx": -20.0,
    "upper_arm_l.rx": 62.0, "upper_arm_l.ry": 10.0, "lower_arm_l.rx": 100.0,
    "upper_arm_r.rx": 62.0, "upper_arm_r.ry": -10.0, "lower_arm_r.rx": 100.0,
}
CRASH_B = {  # thrown back
    "hips.rx": 24.0, "spine.rx": 8.0, "chest.rx": 8.0, "head.rx": 28.0,
    "upper_leg_l.rx": 40.0, "lower_leg_l.rx": -55.0, "foot_l.rx": 5.0,
    "upper_leg_r.rx": 22.0, "lower_leg_r.rx": -45.0, "foot_r.rx": 0.0,
    "upper_arm_l.rx": 30.0, "upper_arm_l.ry": 62.0, "lower_arm_l.rx": 30.0,
    "upper_arm_r.rx": 30.0, "upper_arm_r.ry": -62.0, "lower_arm_r.rx": 30.0,
    "hips.y": -0.10,
}
CRASH_C = {  # going down on the seat
    "hips.rx": 50.0, "spine.rx": 4.0, "chest.rx": -2.0, "head.rx": 30.0,
    "upper_leg_l.rx": 100.0, "lower_leg_l.rx": -62.0, "foot_l.rx": 30.0,
    "upper_leg_r.rx": 112.0, "lower_leg_r.rx": -84.0, "foot_r.rx": 22.0,
    "upper_arm_l.rx": -45.0, "upper_arm_l.ry": 30.0, "lower_arm_l.rx": 25.0,
    "upper_arm_r.rx": -45.0, "upper_arm_r.ry": -30.0, "lower_arm_r.rx": 25.0,
    "hips.y": -0.26,
}
CRASH_D = {  # down, propped on the elbows
    "hips.rx": 68.0, "spine.rx": 0.0, "chest.rx": -8.0, "head.rx": 32.0,
    "upper_leg_l.rx": 106.0, "lower_leg_l.rx": -42.0, "foot_l.rx": 58.0,
    "upper_leg_r.rx": 126.0, "lower_leg_r.rx": -92.0, "foot_r.rx": 30.0,
    "upper_arm_l.rx": -70.0, "upper_arm_l.ry": 12.0, "lower_arm_l.rx": 100.0,
    "upper_arm_r.rx": -70.0, "upper_arm_r.ry": -12.0, "lower_arm_r.rx": 100.0,
    "hips.y": -0.36,
}

RECOVER_B = {  # sitting up
    "hips.rx": 22.0, "spine.rx": -10.0, "chest.rx": -14.0, "head.rx": 0.0,
    "upper_leg_l.rx": 122.0, "lower_leg_l.rx": -118.0, "foot_l.rx": 8.0,
    "upper_leg_r.rx": 128.0, "lower_leg_r.rx": -124.0, "foot_r.rx": 8.0,
    "upper_arm_l.rx": 25.0, "upper_arm_l.ry": 14.0, "lower_arm_l.rx": 45.0,
    "upper_arm_r.rx": 25.0, "upper_arm_r.ry": -14.0, "lower_arm_r.rx": 45.0,
    "hips.y": -0.26,
}
RECOVER_C = {  # a squat with the weight over the feet
    "hips.rx": -32.0, "spine.rx": -8.0, "chest.rx": -8.0, "head.rx": -6.0,
    "upper_leg_l.rx": 78.0, "lower_leg_l.rx": -128.0, "foot_l.rx": 0.0,
    "upper_leg_r.rx": 88.0, "lower_leg_r.rx": -138.0, "foot_r.rx": 0.0,
    "upper_arm_l.rx": 42.0, "upper_arm_l.ry": 10.0, "lower_arm_l.rx": 50.0,
    "upper_arm_r.rx": 42.0, "upper_arm_r.ry": -10.0, "lower_arm_r.rx": 50.0,
    "hips.y": -0.10,
}

IDLE_KEYS = ((0.0, IDLE_A), (0.5, IDLE_B))
JUMP_KEYS = ((0.0, JUMP_A), (1.0, JUMP_B))
FALL_KEYS = ((0.0, FALL_A), (0.5, FALL_B))
LAND_KEYS = ((0.0, LAND_A), (0.4, LAND_B), (1.0, RUN_READY))
SLIDE_KEYS = ((0.0, SLIDE_A), (0.5, SLIDE_B))
STUMBLE_KEYS = ((0.0, STUMBLE_A), (0.35, STUMBLE_B), (0.7, STUMBLE_C), (1.0, RUN_READY))
CRASH_KEYS = ((0.0, CRASH_A), (0.3, CRASH_B), (0.65, CRASH_C), (1.0, CRASH_D))
RECOVER_KEYS = ((0.0, CRASH_D), (0.35, RECOVER_B), (0.65, RECOVER_C), (1.0, RUN_READY))

# name, frames, loop, grounding, pose function of the phase 0..1.
# Grounding "frame": the lowest vertex is on the ground in every frame. "cycle": one lift for the whole
# clip, so that the lowest vertex of the clip is on the ground (a run and a jump leave the ground).
CLIPS = (
    ("idle", 60, True, "frame", lambda phase: keyed(IDLE_KEYS, phase, True)),
    ("run", 12, True, "cycle", run_pose),
    ("jump", 9, False, "cycle", lambda phase: keyed(JUMP_KEYS, phase, False)),
    ("fall", 12, True, "cycle", lambda phase: keyed(FALL_KEYS, phase, True)),
    ("land", 6, False, "frame", lambda phase: keyed(LAND_KEYS, phase, False)),
    ("slide", 15, True, "frame", lambda phase: keyed(SLIDE_KEYS, phase, True)),
    ("stumble", 10, False, "frame", lambda phase: keyed(STUMBLE_KEYS, phase, False)),
    ("crash", 18, False, "frame", lambda phase: keyed(CRASH_KEYS, phase, False)),
    ("recover", 15, False, "frame", lambda phase: keyed(RECOVER_KEYS, phase, False)),
)
CLIP_NAMES = tuple(clip[0] for clip in CLIPS)


def solve(pose, lift):
    """Forward kinematics of a pose. Per bone: (rotation in the parent, offset, world rotation,
    world translation); a rest vertex v of the bone is drawn at world_rotation @ v + world_translation."""
    solved = {}
    for name, parent, head, _tail in BONES:
        if parent is None:
            parent_rotation = Matrix.Identity(3)
            parent_translation = Vector((0.0, 0.0, 0.0))
        else:
            parent_rotation = solved[parent][2]
            parent_translation = solved[parent][3]
        wanted = euler(pose.get(name + ".rx", 0.0), pose.get(name + ".ry", 0.0), pose.get(name + ".rz", 0.0))
        relative = parent_rotation.inverted() @ wanted if name in WORLD_BONES else wanted
        offset = Vector((0.0, 0.0, 0.0))
        if name == "hips":
            offset = Vector((pose.get("hips.x", 0.0), pose.get("hips.y", 0.0), pose.get("hips.z", 0.0) + lift))
        joint = Vector(head)
        solved[name] = (
            relative,
            offset,
            parent_rotation @ relative,
            parent_rotation @ (offset + joint - relative @ joint) + parent_translation,
        )
    return solved


def posed_vertices(builder, solved):
    rest = builder.vertices
    bones = builder.vertex_bone
    return [solved[bones[index]][2] @ Vector(rest[index]) + solved[bones[index]][3] for index in range(len(rest))]


def bake_clips(builder):
    """Evaluates every frame of every clip and grounds it. Returns per clip the list of solved frames
    and the bounds of the figure over the clip."""
    baked = []
    for name, frame_count, loop, grounding, pose_function in CLIPS:
        poses = []
        for frame in range(frame_count + 1):
            phase = (frame % frame_count) / frame_count if loop else frame / frame_count
            poses.append(pose_function(phase))
        lows = [min(point.z for point in posed_vertices(builder, solve(pose, 0.0))) for pose in poses]
        if grounding == "cycle":
            lifts = [-min(lows)] * len(poses)
        else:
            lifts = [-low for low in lows]
        frames = [solve(pose, lift) for pose, lift in zip(poses, lifts)]
        low = [math.inf] * 3
        high = [-math.inf] * 3
        for solved in frames:
            for point in posed_vertices(builder, solved):
                for axis in range(3):
                    low[axis] = min(low[axis], point[axis])
                    high[axis] = max(high[axis], point[axis])
        baked.append({"name": name, "frame_count": frame_count, "loop": loop, "grounding": grounding,
                      "frames": frames, "low": low, "high": high})
    return baked


# --------------------------------------------------------------------------------------------------
# Blender scene
# --------------------------------------------------------------------------------------------------

def srgb_to_linear(value):
    return value / 12.92 if value <= 0.04045 else ((value + 0.055) / 1.055) ** 2.4


def hex_to_linear(text):
    return tuple(srgb_to_linear(int(text[index:index + 2], 16) / 255.0) for index in (1, 3, 5)) + (1.0,)


def clear_scene():
    for collection in (bpy.data.objects, bpy.data.meshes, bpy.data.materials, bpy.data.cameras,
                       bpy.data.lights, bpy.data.armatures, bpy.data.actions):
        for block in list(collection):
            collection.remove(block)


def make_materials():
    materials = []
    for name, colour in MATERIALS:
        material = bpy.data.materials.new(name)
        if material.node_tree is None:
            raise RuntimeError("a new material has no node tree in this Blender")
        shader = None
        for node in material.node_tree.nodes:
            if node.bl_idname == "ShaderNodeBsdfPrincipled":
                shader = node
        if shader is None:
            raise RuntimeError("a new material has no Principled BSDF in this Blender")
        shader.inputs["Base Color"].default_value = hex_to_linear(colour)
        shader.inputs["Metallic"].default_value = 0.0
        shader.inputs["Roughness"].default_value = 0.85
        materials.append(material)
    return materials


def make_rig(scene):
    armature = bpy.data.armatures.new("RigData")
    rig = bpy.data.objects.new("Rig", armature)
    scene.collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    bpy.ops.object.mode_set(mode="EDIT")
    for name, parent, head, tail in BONES:
        bone = armature.edit_bones.new(name)
        bone.head = head
        bone.tail = tail
        bone.roll = 0.0
        bone.use_connect = False
        if parent is not None:
            bone.parent = armature.edit_bones[parent]
    bpy.ops.object.mode_set(mode="OBJECT")
    for pose_bone in rig.pose.bones:
        pose_bone.rotation_mode = "QUATERNION"
    return rig


def make_body(scene, builder, materials, rig):
    mesh = bpy.data.meshes.new("BodyMesh")
    mesh.from_pydata(builder.vertices, [], builder.faces)
    for material in materials:
        mesh.materials.append(material)
    mesh.polygons.foreach_set("material_index", builder.face_material)
    mesh.polygons.foreach_set("use_smooth", builder.face_smooth)
    mesh.update()
    if mesh.validate():
        raise RuntimeError("the generated mesh was not valid")
    body = bpy.data.objects.new("Body", mesh)
    scene.collection.objects.link(body)
    for name in BONE_NAMES:
        indices = [index for index, bone in enumerate(builder.vertex_bone) if bone == name]
        if indices:
            body.vertex_groups.new(name=name).add(indices, 1.0, "REPLACE")
    body.parent = rig
    modifier = body.modifiers.new("Armature", "ARMATURE")
    modifier.object = rig
    return body


def channel_values(rig, baked):
    """Turns the solved frames into what Blender keys: per frame and bone the quaternion in the rest
    frame of the bone, and the location of the hips. Keeps the sign of a quaternion continuous."""
    rest = {bone.name: bone.matrix_local.to_3x3() for bone in rig.data.bones}
    for clip in baked:
        previous = {}
        values = []
        for solved in clip["frames"]:
            frame_values = {}
            for name in KEYED_BONES:
                relative, offset, _rotation, _translation = solved[name]
                quaternion = (rest[name].inverted() @ relative @ rest[name]).to_quaternion()
                quaternion.normalize()
                if name in previous:
                    if previous[name].dot(quaternion) < 0.0:
                        quaternion.negate()
                elif quaternion.w < 0.0:
                    quaternion.negate()
                previous[name] = quaternion
                frame_values[name] = (quaternion, rest[name].inverted() @ offset)
            values.append(frame_values)
        clip["values"] = values


def apply_frame(rig, frame_values):
    for name in KEYED_BONES:
        quaternion, location = frame_values[name]
        pose_bone = rig.pose.bones[name]
        pose_bone.rotation_quaternion = quaternion
        if name == "hips":
            pose_bone.location = location


def reset_pose(rig):
    for pose_bone in rig.pose.bones:
        pose_bone.rotation_quaternion = (1.0, 0.0, 0.0, 0.0)
        pose_bone.location = (0.0, 0.0, 0.0)
        pose_bone.scale = (1.0, 1.0, 1.0)


def check_against_blender(rig, body, builder, baked):
    """Sets every baked frame on the rig, lets Blender deform the mesh and compares it with the
    kinematics of this script. Returns the largest distance in metres per clip."""
    errors = {}
    count = len(builder.vertices)
    for clip in baked:
        worst = 0.0
        for solved, frame_values in zip(clip["frames"], clip["values"]):
            apply_frame(rig, frame_values)
            bpy.context.view_layer.update()
            depsgraph = bpy.context.evaluated_depsgraph_get()
            evaluated = body.evaluated_get(depsgraph)
            mesh = evaluated.to_mesh()
            if len(mesh.vertices) != count:
                raise RuntimeError("the deformed mesh has another vertex count")
            coordinates = [0.0] * (3 * count)
            mesh.vertices.foreach_get("co", coordinates)
            evaluated.to_mesh_clear()
            expected = posed_vertices(builder, solved)
            for index in range(count):
                point = Vector(coordinates[3 * index:3 * index + 3])
                worst = max(worst, (point - expected[index]).length)
        errors[clip["name"]] = worst
    reset_pose(rig)
    bpy.context.view_layer.update()
    return errors


def key_clips(rig, baked):
    rig.animation_data_create()
    for clip in baked:
        action = bpy.data.actions.new(clip["name"])
        rig.animation_data.action = action
        for frame, frame_values in enumerate(clip["values"]):
            apply_frame(rig, frame_values)
            for name in KEYED_BONES:
                pose_bone = rig.pose.bones[name]
                pose_bone.keyframe_insert("rotation_quaternion", frame=frame)
                if name == "hips":
                    pose_bone.keyframe_insert("location", frame=frame)
        # The action is kept on an NLA track of its own name; the exporter writes one glTF animation
        # per track.
        track = rig.animation_data.nla_tracks.new()
        track.name = clip["name"]
        track.strips.new(clip["name"], 0, action)
        rig.animation_data.action = None
    reset_pose(rig)


# --------------------------------------------------------------------------------------------------
# Export and read-back
# --------------------------------------------------------------------------------------------------

def export_glb(path):
    bpy.ops.export_scene.gltf(
        filepath=path,
        export_format="GLB",
        use_selection=False,
        export_yup=True,
        export_apply=False,
        export_texcoords=False,
        export_normals=True,
        export_tangents=False,
        export_materials="EXPORT",
        export_vertex_color="NONE",
        export_cameras=False,
        export_lights=False,
        export_extras=False,
        export_skins=True,
        export_morph=False,
        export_animations=True,
        export_animation_mode="ACTIONS",
        export_nla_strips=True,
        export_force_sampling=True,
        export_anim_slide_to_zero=True,
    )


def read_glb(path):
    with open(path, "rb") as handle:
        data = handle.read()
    magic, version, length = struct.unpack_from("<4sII", data, 0)
    if magic != b"glTF" or version != 2 or length != len(data):
        raise RuntimeError("the written file is not a glTF 2 binary")
    chunk_length, chunk_type = struct.unpack_from("<I4s", data, 12)
    if chunk_type != b"JSON":
        raise RuntimeError("the first chunk of the written file is not JSON")
    return data, json.loads(data[20:20 + chunk_length].decode("utf-8"))


def summarize(document):
    accessors = document.get("accessors", [])
    nodes = document.get("nodes", [])
    triangles = 0
    vertices = 0
    surfaces = 0
    for mesh in document.get("meshes", []):
        for primitive in mesh["primitives"]:
            surfaces += 1
            triangles += accessors[primitive["indices"]]["count"] // 3
            vertices += accessors[primitive["attributes"]["POSITION"]]["count"]
    skins = document.get("skins", [])
    bones = [nodes[joint].get("name", "") for joint in skins[0]["joints"]] if skins else []
    clips = []
    for animation in document.get("animations", []):
        end = 0.0
        paths = {}
        for sampler in animation["samplers"]:
            end = max(end, accessors[sampler["input"]]["max"][0])
        for channel in animation["channels"]:
            path = channel["target"]["path"]
            paths[path] = paths.get(path, 0) + 1
        clips.append({"name": animation.get("name", ""), "seconds": round(end, 6),
                      "channels": len(animation["channels"]),
                      "rotation_channels": paths.get("rotation", 0),
                      "translation_channels": paths.get("translation", 0),
                      "scale_channels": paths.get("scale", 0)})
    return {
        "generator_string": document.get("asset", {}).get("generator", ""),
        "meshes": len(document.get("meshes", [])),
        "surfaces": surfaces,
        "triangles": triangles,
        "vertices": vertices,
        "materials": [material.get("name", "") for material in document.get("materials", [])],
        "skins": len(skins),
        "bones": bones,
        "nodes": [node.get("name", "") for node in nodes],
        "textures": len(document.get("textures", [])),
        "images": len(document.get("images", [])),
        "buffers": len(document.get("buffers", [])),
        "external_uris": sum(1 for buffer in document.get("buffers", []) if "uri" in buffer)
                         + sum(1 for image in document.get("images", []) if "uri" in image),
        "clips": clips,
    }


def main():
    out_relative = DEFAULT_OUTPUT
    comparison = False
    arguments = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    for argument in arguments:
        if argument.startswith("--out="):
            out_relative = argument[len("--out="):].replace("\\", "/")
            comparison = True
        else:
            print("RACER_GEN_ERROR unknown argument %s" % argument)
            return 2
    if os.path.isabs(out_relative) or ".." in out_relative.split("/") or not out_relative.endswith(".glb"):
        print("RACER_GEN_ERROR --out must be a .glb path below the repository root")
        return 2

    print("RACER_GEN blender=%s fps=%d" % (bpy.app.version_string, FPS))
    failures = []
    scene = bpy.context.scene
    clear_scene()
    scene.render.fps = FPS
    scene.render.fps_base = 1.0
    scene.frame_start = 0
    scene.frame_end = max(clip[1] for clip in CLIPS)
    scene.frame_set(0)

    builder = build_parts()
    low = [min(vertex[axis] for vertex in builder.vertices) for axis in range(3)]
    high = [max(vertex[axis] for vertex in builder.vertices) for axis in range(3)]
    print("RACER_GEN rest parts=%d vertices=%d faces=%d x=[%.3f,%.3f] y=[%.3f,%.3f] z=[%.3f,%.3f]" % (
        builder.part_count, len(builder.vertices), len(builder.faces),
        low[0], high[0], low[1], high[1], low[2], high[2]))
    if abs(low[2]) > 1e-9 or abs(high[2] - STANDING_HEIGHT_M) > 1e-9:
        failures.append("the rest figure is not %.2f m high on the ground" % STANDING_HEIGHT_M)
    if high[0] - low[0] > BODY_WIDTH_M + 1e-9:
        failures.append("the rest figure is wider than %.2f m" % BODY_WIDTH_M)

    materials = make_materials()
    rig = make_rig(scene)
    body = make_body(scene, builder, materials, rig)
    baked = bake_clips(builder)
    channel_values(rig, baked)
    errors = check_against_blender(rig, body, builder, baked)
    for clip in baked:
        print("RACER_GEN clip name=%s frames=%d seconds=%.4f loop=%d ground=%s x=[%.3f,%.3f] "
              "y=[%.3f,%.3f] z=[%.3f,%.3f] blender_difference_m=%.2e" % (
                  clip["name"], clip["frame_count"], clip["frame_count"] / FPS, 1 if clip["loop"] else 0,
                  clip["grounding"], clip["low"][0], clip["high"][0], clip["low"][1], clip["high"][1],
                  clip["low"][2], clip["high"][2], errors[clip["name"]]))
        if errors[clip["name"]] > 1e-4:
            failures.append("clip %s: Blender deforms the mesh differently from this script" % clip["name"])
        if clip["low"][2] < -1e-6:
            failures.append("clip %s goes below the ground" % clip["name"])
        if clip["name"] == "slide" and clip["high"][2] > SLIDING_HEIGHT_M:
            failures.append("clip slide is higher than the sliding volume of %.2f m" % SLIDING_HEIGHT_M)
    key_clips(rig, baked)

    out_path = os.path.join(REPO_ROOT, *out_relative.split("/"))
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    scene.frame_set(0)
    export_glb(out_path)
    data, document = read_glb(out_path)
    summary = summarize(document)
    digest = hashlib.sha256(data).hexdigest()
    print("RACER_GEN file=%s bytes=%d sha256=%s" % (out_relative, len(data), digest))
    print("RACER_GEN counts meshes=%d surfaces=%d triangles=%d vertices=%d materials=%d skins=%d bones=%d "
          "clips=%d nodes=%d textures=%d images=%d external_uris=%d" % (
              summary["meshes"], summary["surfaces"], summary["triangles"], summary["vertices"],
              len(summary["materials"]), summary["skins"], len(summary["bones"]), len(summary["clips"]),
              len(summary["nodes"]), summary["textures"], summary["images"], summary["external_uris"]))
    print("RACER_GEN materials=%s" % ",".join(summary["materials"]))
    print("RACER_GEN bones=%s" % ",".join(summary["bones"]))
    print("RACER_GEN nodes=%s" % ",".join(summary["nodes"]))
    print("RACER_GEN generator_string=%s" % summary["generator_string"])
    for clip in summary["clips"]:
        print("RACER_GEN glb_clip name=%s seconds=%.6f channels=%d rotation=%d translation=%d scale=%d" % (
            clip["name"], clip["seconds"], clip["channels"], clip["rotation_channels"],
            clip["translation_channels"], clip["scale_channels"]))

    if sorted(summary["bones"]) != sorted(BONE_NAMES):
        failures.append("the written file does not hold exactly the %d bones" % len(BONE_NAMES))
    written = {clip["name"]: clip["seconds"] for clip in summary["clips"]}
    if sorted(written) != sorted(CLIP_NAMES):
        failures.append("the written file does not hold exactly the %d clips" % len(CLIP_NAMES))
    for name, frame_count, _loop, _grounding, _pose in CLIPS:
        if name in written and abs(written[name] - frame_count / FPS) > 1e-4:
            failures.append("clip %s is %.4f s long in the file, not %.4f s" % (
                name, written[name], frame_count / FPS))
    if summary["external_uris"] != 0:
        failures.append("the written file is not self-contained")

    if not comparison:
        report = {
            "asset": DEFAULT_OUTPUT,
            "generator": GENERATOR_PATH,
            "blender": bpy.app.version_string,
            "temporary": True,
            "bytes": len(data),
            "sha256": digest,
            "frames_per_second": FPS,
            "summary": summary,
            "clips": [{"name": clip["name"], "frames": clip["frame_count"], "loop": clip["loop"],
                       "grounding": clip["grounding"],
                       "low_m": [round(value, 4) for value in clip["low"]],
                       "high_m": [round(value, 4) for value in clip["high"]]} for clip in baked],
        }
        with open(os.path.join(REPO_ROOT, *REPORT_PATH.split("/")), "w", encoding="utf-8", newline="\n") as handle:
            json.dump(report, handle, indent=2, sort_keys=True)
            handle.write("\n")
        print("RACER_GEN report=%s" % REPORT_PATH)

    for failure in failures:
        print("RACER_GEN_ERROR %s" % failure)
    if failures:
        return 1
    print("RACER_GEN_OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
