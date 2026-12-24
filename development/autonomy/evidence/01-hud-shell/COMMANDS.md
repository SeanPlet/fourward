# Commands of task 01-hud-shell

Every command of the task with its real outcome, in the order run. Run from the repository root.

## Session 1 (2026-12-24)

### 1.1 Offline API reference

```
tools/dev/godot_docs
```

Exit 0. Output (abridged to its first and last lines): `Godot Engine v4.8.stable.steam.6b1d9928d`,
`Loading docs...`, one `Loading docs from: .godot/engine_docs/...` line per module, `Merging docs...`,
`Generating new docs...`, `Deleting docs cache...`. The dump in `.godot/engine_docs/doc/classes/` holds
signatures only (no descriptions). Checked there: `StyleBoxFlat.skew` (Vector2), `FontVariation.base_font`,
`variation_embolden`, `variation_transform`, `spacing_glyph`, `Node.auto_translate_mode`,
`Control.theme_type_variation`, `TranslationServer.add_translation`, `has_translation`, `translate`,
`Translation.add_message`, `locale`.

No other engine command was run in session 1: `tools/dev/import` and `tools/dev/run_tests` have NOT been
run on the new files yet.
