# GTA VI via ReVIctory - boosted spec (v0.9.0+).
# Double-click target: powershell -ExecutionPolicy Bypass -File <this>
param(
    # Path to the title's executable (game_scarlett_master.exe).
    [string]$GameExe = 'C:\Games\Grand Theft Auto VI\game\game_scarlett_master.exe',
    # Where marked-frame captures land (VICTORY_MARK_FRAME_DIR).
    [string]$CaptureDir = "$env:USERPROFILE\Pictures\GTA6-Captures"
)
# VICTORY_TITLE_QUALITY in -More overrides PcQuality's curated spec (merged later in play.ps1).
# "Ultra-minus-convicts": title's own Ultra preset values, except:
#   dirShadow/localShadow=1  - 5/5 convicted crash trigger (larp #2695, 0x80000003)
#   globalIlluminationQuality=2 - CONVICTED artifact trigger: GI=3 allocates shader-written
#     probe atlases (4096x1024f42, 4352x1088f54/f42, 2048x808f54/f42) never copied back,
#     1.1s after apply; paint streaks/checker water follow ~1min later (larp #2031)
#   textureQuality=3, reflectionQuality=3 - CLEARED by live solo bumps (car+water clean)
#   volumetricsQuality=2, raymarch=0 - perf headroom + hang suspect
# Test benched knobs live via %LOCALAPPDATA%\revictory\quality-live.txt (delete after!).
# VICTORY_HDR10=auto: HDR10 output when the Windows display is in HDR mode (MSI QD-OLED:
# enable Windows HDR in Settings > Display), falls back to SDR otherwise.
# VICTORY_VEHICLE_HORN=ps: moves the horn (L3 click) to the pad's centre button while
#   driving (DualSense PS button; generic pads' 13th). '0' would mute it instead.
#   On foot the stick click keeps its binding. Fork-only patch; the mod menu's
#   Vehicles > Horn Button stepper overrides it live.
Set-Location "C:\Games\gta6-forks\ReVIctory"
& '.\scripts\play.ps1' -Exe $GameExe `
  -Build release -Fsr4K quality -FrameGen -Borderless -Log `
  -More @{VICTORY_PANEL='2'; VICTORY_D3D12_DRED='faults'; VICTORY_PIPELINE_BOOK='1'; VICTORY_AMBIENT_WINDOW_AIR='1'; VICTORY_PIPELINE_WORKERS='6'; VICTORY_PROMPTS='playstation'; VICTORY_DUALSENSE='1'; VICTORY_TILE_HEAP_MB='3977'; VICTORY_HIDE_CURSOR='1'; VICTORY_SMALL_CULL='1.35'; VICTORY_LOD_SCALE='0.85'; VICTORY_OUTPUT='2560x1440'; VICTORY_TEXTURE_BACK_WATCH='1'; VICTORY_SEGMENT_TIGHT='85'; VICTORY_HDR10='auto'; VICTORY_MARK_FRAME_DIR=$CaptureDir; VICTORY_VEHICLE_HORN='ps'; VICTORY_TITLE_QUALITY='ambientLightingQuality=3,directionalShadowQuality=1,globalIlluminationQuality=2,hairQuality=3,lightingQuality=3,localShadowQuality=1,mirrorQuality=3,particleQuality=3,reflectionQuality=3,taa=2,tessellation=3,textureQuality=3,volumetricsQuality=2,waterQuality=2,decalQuality=1,computeScratchQuality=1,particleLightingQuality=2,scatteringVolumeQuality=1,terrainQuality=1,terrainShadowQuality=1,treeQuality=1,imposterQuality=1,volumetricsLightingQuality=1,volumetricsRaymarchQuality=0,waterLightingQuality=3,waterReflectionQuality=2,waterRefractionQuality=2,waterSimulationQuality=3,waterTessellationQuality=2'}
