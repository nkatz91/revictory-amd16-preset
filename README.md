# ReVIctory AMD-16GB preset ("ultra-minus-convicts")

A tuned launch spec for running GTA VI (Xbox Series build, `1.0.2.1`) through
[ReVIctory](https://github.com/ReTerryDavis/ReVIctory) on a high-VRAM Radeon
card + modern CPU. This is the spec a 9800X3D + RX 9070 XT box has logged
multi-hour sessions on at ~120 fps, 1440p, FSR quality + frame generation.

The philosophy: the title's own **Ultra** values everywhere *except* the handful
of knobs convicted (or cleared) by upstream issue work — maximum picture,
minimum explosions. Every non-default choice carries its evidence.

## Requirements

- GTA VI Xbox Series build `1.0.2.1` (`game_scarlett_master.exe`). **Not
  included and not linked** — you need your own copy.
- A [ReVIctory](https://github.com/ReTerryDavis/ReVIctory) source build
  (`cargo build --release`). Upstream `main` works for everything except the
  two fork-only knobs noted below; the full feature set builds from
  [nkatz91/ReVIctory](https://github.com/nkatz91/ReVIctory) `main`.
- Windows 10/11, AMD RDNA card with 16 GB VRAM (9070 XT proven; 7900 XTX class
  should behave the same; 12 GB cards should drop `textureQuality` first).
- DualSense pad optional but assumed (prompts + horn patch target it).

## Setup

1. Clone and build ReVIctory release (`cargo build --release`).
2. Drop `play-gta6.ps1` into the repo root (next to `scripts/play.ps1`).
3. Edit the two parameters at the top of the script — `$GameExe` (path to your
   `game_scarlett_master.exe`) and `$CaptureDir` (where marked-frame captures
   land) — or pass them: `.\play-gta6.ps1 -GameExe D:\...\game_scarlett_master.exe`.
4. Run it. First boot re-translates shaders and is slower once.

## The spec

### Launch flags

`-Fsr4K quality -FrameGen -Borderless -Log` — FSR renders at 1440p-quality,
frame generation on, borderless window, play.log captured.

### Engine env knobs

| Knob | Value | Why |
|---|---|---|
| `VICTORY_OUTPUT` | `2560x1440` | Native output res |
| `VICTORY_HDR10` | `auto` | HDR10 when the display is in HDR, SDR otherwise |
| `VICTORY_LOD_SCALE` | `0.85` | LOD aggressiveness tuned for 16 GB |
| `VICTORY_SMALL_CULL` | `1.35` | Small-object cull factor |
| `VICTORY_SEGMENT_TIGHT` | `85` | Segment budget tightening |
| `VICTORY_TILE_HEAP_MB` | `3977` | Tile heap sized for the card |
| `VICTORY_PIPELINE_BOOK` | `1` | Pipeline bookkeeping on |
| `VICTORY_PIPELINE_WORKERS` | `6` | 6 pipeline build workers |
| `VICTORY_AMBIENT_WINDOW_AIR` | `1` | Ambient window/air effect |
| `VICTORY_D3D12_DRED` | `faults` | DRED breadcrumbs on device-removed (free forensics) |
| `VICTORY_PANEL` | `2` | Overlay panel mode |
| `VICTORY_PROMPTS` | `playstation` | PS button glyphs (DualSense) |
| `VICTORY_DUALSENSE` | `1` | DualSense HID path (enables PS/center button) |
| `VICTORY_HIDE_CURSOR` | `1` | Hide OS cursor in-game |
| `VICTORY_MARK_FRAME_DIR` | param | Where `VICTORY_MARK_FRAME` captures land |

### Fork-only knobs (no-op on stock upstream)

| Knob | Value | What it does |
|---|---|---|
| `VICTORY_VEHICLE_HORN` | `ps` | Moves the horn off L3 while driving → pad centre button (`0` mutes instead). F1 mod menu → Vehicles → "Horn Button" steps it live. |
| `VICTORY_TEXTURE_BACK_WATCH` | `1` | Diagnostic: names shader-written texture kinds never copied back |

### Quality spec (`VICTORY_TITLE_QUALITY`)

Ultra everywhere except:

| Knob | Set | Verdict | Evidence |
|---|---|---|---|
| `directionalShadowQuality` | **1** | **CONVICTED** | Crash trigger — `0x80000003`, larp #2695 |
| `localShadowQuality` | **1** | **CONVICTED** | Same family as above |
| `globalIlluminationQuality` | **2** | **CONVICTED** | GI=3 allocates shader-written probe atlases never copied back → paint streaks / checkerboard water ~1 min later, larp #2031 |
| `volumetricsQuality` | **2** | Cautious | Perf headroom + wedge-suspect |
| `volumetricsRaymarchQuality` | **0** | Cautious | Same |
| `textureQuality` | **3** | Cleared | Live solo bumps: car + water clean |
| `reflectionQuality` | **3** | Cleared | Same |
| `waterQuality` | **2** | Neutral | |
| `waterReflectionQuality` | **2** | Neutral | |
| `waterRefractionQuality` | **2** | Neutral | |
| `waterTessellationQuality` | **2** | Neutral | |
| `waterLightingQuality` / `waterSimulationQuality` | **3** | | |
| `particleQuality` | **3** | | |
| `particleLightingQuality` | **2** | | |
| everything else | title Ultra | | |

## Diagnostics & live tuning

- **`%LOCALAPPDATA%\revictory\quality-live.txt`** — write
  `name=value,name=value` lines while the game runs; the spec is applied live
  through the title's settings path (~1 s poll). Delete the file when done.
  *(Fork only.)*
- **F1 mod menu → Vehicles → Horn Button** — cycle
  Stick Click / Muted / Centre Button mid-drive. *(Fork only.)*
- **F10 / overlay** — quality rows show live values; pending changes are marked.

## Troubleshooting

- **Page file**: if you have 16 GB RAM or a heavily-committed card, use a
  system-managed page file on an SSD with free space (or ≥16 GB fixed). Small
  fixed page files + full VRAM is the classic commit-limit crash; larp's docs
  say the same (`docs/troubleshooting-and-crashes.md` §2F).
- **Crash forensics**: `VICTORY_D3D12_DRED=faults` means a `0x887A0005` death
  leaves a DRED record in `play.log` — compare the offset against the crash
  table in larp's docs before assuming it's new.
- **Stutter after long sessions**: watch system commit; a fully-used 16 GB card
  counts ~16 GB against the commit limit on top of RAM.
- **Something looks off after a bisect**: check for a leftover
  `quality-live.txt` still forcing values.

## Known upstream issues we're tracking

- `no-frame-begun` wedge on RDNA3/RDNA4 after multi-hour sessions
  (larp #4105 — our dump is the signaled-but-unwoken `WaitOnAddress` case)
- Device-removed `0x887A0005` family (larp #3009)
- GI≥3 never-copied-back artifacts (larp #2031)
- Hot-tub/small-pool foam stepping (#2040, closed pending larp-release repro —
  see #3622 for the adjacent interior-lights flicker)

## Disclaimer

Community tuning data, not affiliated with Rockstar, Take-Two, ReVIctory, or
larpcity. Ships zero game files; bring your own copy of the title build.
GPL-3.0 (matching the parent codebase).
