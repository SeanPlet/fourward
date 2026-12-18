# Fourward development status

_Last updated: 2026-12-18 (Phase 00-A, written by the setup session)._

## Summary

| Area | Status |
|---|---|
| Phase 00-A: autonomy supervisor and backup | Built and tested:<br>- mock suite 81/81;<br>- real F/O/S/H smoke COMPLETE;<br>- real GitHub push and restore PASS.<br>Evidence: `development/autonomy/evidence/00A-supervisor/`. **Not armed.** Waiting for the owner's preflight and approval. |
| Phases 00–10 (game) | Not started. |
| Game content in the repository | The original Godot 4.8 project only: `project.godot` (Forward+, Jolt Physics, D3D12), `icon.svg`, `new_script.gd`. No gameplay yet. |

## Verified environment (2026-12-18)

- **Engine:** Godot `4.8.stable.steam.6b1d9928d` (Steam).
  - Export templates are **not installed**.
  - Steam auto-update is **on**; the owner preflight changes this.
- **Tools:**
  - Blender 5.3
  - ffmpeg 9.0
  - Git 2.49 with LFS
  - Python 3.11 (uv)
  - Claude Code 2.1.352
- **Reference PC:** Windows 10 Home 19045, i7-8700K, RTX 3080 Ti.
- **Not available here:** lower-spec hardware, Steam multiplayer with real accounts, human playtesters. These are
  external criteria. They are reported as unverified and never claimed as done.

## Known risks

- **Subscription usage limits** set the pace of development. The mission ends at **2027-01-03 23:59 SAST**
  whether or not all phases are done.
- **Visual capture** needs an unlocked desktop session.

See `development/autonomy/DECISIONS.md` and `development/autonomy/PREFLIGHT.md`.
