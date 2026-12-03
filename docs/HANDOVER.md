# Handover: online co-op (from the cloud session, 2026-12-03)

Branch: `ccr-ade4c06e-4sjwb6`. Read `CLAUDE.md`, then `docs/COOP_PLAN.md` (plan + status log), then the last
entries of `games/GhostRecon2/HANDOFF.md`.

## Done (all untested: the cloud session could not build or run; MinGW syntax checks only)
- F10 menu → Recomp Settings → **Network** (`runtime/app/menu.cpp`): `Join IP` text box (edits `join_ip`), and
  `Your Address` (LAN IP + bound UDP ports, from `app::NetStatus()` in `runtime/xdk/xnet.cpp`). Q/E tab switching
  is off while typing.
- `xnet.cpp`: logs once when a datagram is over 1400 bytes (fragmentation risk online).
- Review of `xnet.cpp` for internet play: Tailscale should work as is, ZeroTier on private ranges won't; NAT port
  map assumes both sides bind the same port. Details in `COOP_PLAN.md`'s log (2026-12-03).

## Next, in order
1. **Build** `games\GhostRecon2\build.bat`. Fix any compile errors in the three files above first (real compiler is
   clang-cl/MSVC, not the MinGW the checks used).
2. **Single player unchanged:** launch, open F10, check the Network section draws and reads
   "Opens with System Link"; the game plays as before.
3. **Phase 1** (`COOP_PLAN.md`): `games\GhostRecon2\run_coop_test.bat`. The user hosts System Link co-op in
   instance 1 and joins from instance 2 (menus need the user). Read `run_log_1.txt` / `run_log_2.txt`: `xnet:` lines,
   traps (a 0 address in `config/game.toml` called), `game fatal error`, `may be fragmented online`. Check that the
   `bind` port matches on both and that Your Address lists it.
4. Record results in `COOP_PLAN.md` and `HANDOFF.md`, then go on to Phase 2 (over the internet, Tailscale first).

## Open options the user hasn't chosen yet
- Make ZeroTier-style private-range VPNs work (treat a private peer reached through a non-primary adapter as
  foreign, `GetBestInterface`).
- Show the public IP in the menu (needs an outside lookup).
