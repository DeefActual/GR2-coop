# Online co-op plan

## Approach
Don't write new netcode. Ghost Recon 2 already has **System Link** (LAN) multiplayer and co-op. The SDK
already maps the game's XNet/Winsock calls to real Windows sockets (`runtime/xdk/xnet.cpp`), including a
`join_ip` setting that sends the System Link search to a host across the internet and handles NAT port
rewrites for one peer. So "online co-op" = make System Link work reliably across the internet, then make it
easy to use.

## What's already there (v0.9, 2026-12-01)
- Mapped in `config/game.toml`: `socket bind connect closesocket ioctlsocket setsockopt select sendto recvfrom
  WSARecv WSASend WSASendTo WSAGetOverlappedResult WSACancelOverlappedIO`, plus the XNet calls
  (`XNetStartup`, `XNetGetTitleXnAddr`, `XNetXnAddrToInAddr`, keys, DNS).
- Not found (0, traps if called): `accept listen recv send getsockname getsockopt WSARecvFrom`. Probably not
  linked (System Link is UDP), but **any trap in the log during a session names one to find in Ghidra**.
- `join_ip` is only in `settings.toml`, no menu UI. Never tested in GR2 (HANDOFF.md has no System Link entries).

## Phase 1 — Does System Link work at all? (local)
1. Build, run `games\GhostRecon2\run_coop_test.bat` (two instances, verbose logs).
2. Instance 1: Multiplayer → System Link → host a co-op game. Instance 2: join it.
3. Check `run_log_1.txt` / `run_log_2.txt` for `xnet:` lines, traps, `game fatal error`.
4. Play a mission: check sync of AI, doors, objectives, deaths, mission end, return to lobby.
- Fix: any missing socket/XNet function, any XOnline call the System Link path hits.

## Phase 2 — Over the internet (direct IP)
1. Host forwards the game's UDP ports (log them from `bind` in `xnet.cpp`; Xbox System Link usually uses 3074).
2. Client sets `join_ip = "<host public IP>"` in `settings.toml`.
3. Test with real latency (also try clumsy/netem to add 100–200 ms and 1–2% loss).
- Watch for: timeouts tuned for LAN, frame-rate dependence (uncapped FPS vs the game's 30 FPS net tick),
  mismatched settings between peers (graphics options must not change sim state).

## Phase 3 — Easy to use
- Menu UI: "Host" / "Join IP" field / show my IP & port, in the ImGui overlay (`runtime/app/menu.cpp`).
- Version/handshake check so mismatched builds refuse to join instead of desyncing.
- No port forwarding: UDP hole punching via a tiny rendezvous server, or a relay fallback. Simplest
  zero-code option meanwhile: both players on Tailscale/ZeroTier, join by the virtual LAN IP.
- Optional: more than 2 players (the NAT mapping in `xnet.cpp` assumes one peer).

## Status / log
- 2026-12-02: plan written. Nothing tested yet.
