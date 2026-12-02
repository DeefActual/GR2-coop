# GR2-XBERecomp — Claude Code guide

Unofficial native PC port of Ghost Recon 2 (original Xbox), statically recompiled from `default.xbe` with the
Xbox XBE Recomp SDK. Game x86 code is translated to C++ ahead of time; the Xbox kernel and XDK libraries
(D3D8, DirectSound, XAPI, XNet) are reimplemented at the API level on Windows (D3D12 + XAudio2 + SDL3).

**Current goal: online co-op multiplayer.** See `docs/COOP_PLAN.md` for the plan and status. Keep it current.

## Layout
- `runtime/` — SDK runtime shared by all games. Networking lives in `runtime/xdk/xnet.cpp` (System Link on
  host Winsock, `--instance N` loopback testing, `join_ip` for a host past the LAN).
- `runtime/kernel/` — Xbox kernel exports (`xboxkrnl.cpp`), threads, files, memory.
- `runtime/app/` — window, settings (`settings.cpp`, `app.h` `Settings`), ImGui menu (`menu.cpp`).
- `games/GhostRecon2/` — game project: `config/game.toml` (XDK symbol addresses; 0 = not found, traps if
  called), `src/game/*.cpp` (hooks into guest code by address), `HANDOFF.md` (running record — read it first).
- `xdk/`, `tools/`, `cmake/`, `templates/` — SDK pieces. Avoid editing unless the change belongs in the SDK.

## Build & run (Windows only)
- Needs VS 2022 (Desktop C++, Clang tools, CMake tools), Windows 10 x64, D3D12 GPU.
- Game files go in `assets/` (with `default.xbe`); never commit game data.
- `games\GhostRecon2\build.bat` → exe in `out\build\release`. First build is slow (~4 min).
- `run_game.bat` (errors only), set `XBE_LOG=info` for verbose logs. Logs go to `run_log.txt`.
- Two copies on one PC for System Link tests: `GhostRecon2.exe --instance 1` and `--instance 2`
  (binds 127.0.0.N). See `games\GhostRecon2\run_coop_test.bat`.

## Conventions
- Match the existing style: terse comments explaining *why*, guest addresses in hex (`0x4AD3F8`).
- Record every finding, address and fix in `games/GhostRecon2/HANDOFF.md`; co-op specifics in
  `docs/COOP_PLAN.md`.
- Guest-code hooks go in `games/GhostRecon2/src/game/`; generic network fixes go in `runtime/xdk/xnet.cpp`.
- The game must stay identical in single player. Gate co-op-only changes behind settings or the net being active.
- Claude can't run the game from the cloud: ask the user to run builds/tests and paste `run_log.txt`.
- No game assets, ROM/ISO data or Xbox Live servers/content in the repo.
