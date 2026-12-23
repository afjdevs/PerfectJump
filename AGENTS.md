# Permanent project instructions

- Read docs/CODEX_EXECUTION.md and the approved executive PDF in full, including visual pages. Analyze the supplied MP4 via playback or sequential frames. Never claim to have inspected a missing file.
- The owner's latest instructions override the PDF; the PDF overrides the video. Video is inspiration, not permission to copy third-party assets.
- Develop on work, preserve main, no automatic merges, force pushes, destructive operations or Google Play publication.
- Commit coherent changes; record SHA used for APK compilation. Preserve existing unrelated files.
- Deliver complete local gameplay, not a prototype. Do not change approved mechanics or reduce scope. Delegate implementation details, calibration, 100 object designs, logo and icon to the developer within approved constraints.
- Use only free tooling/services. No ads, IAP, billing, paid APIs, credentials in Git, or unauthorized third-party assets.
- Google Play Games, cloud save, Firebase and Ranking remain disabled for first APK; prepare documented adapters, contracts and feature flags. No real network calls or fake success/ranking data.
- Tests must exercise production code. Clearly distinguish simulated, desktop, emulator and physical Android testing. Document blockers rather than fabricate success.
- Keep gameplay deterministic, offline-first, modular and configurable. Fixed camera angle/zoom; preserve actual landing position.
- Never publish the third-party reference video in this public repository. Keep private credentials and signing keys outside Git.
