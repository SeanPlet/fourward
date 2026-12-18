# Fourward tool locations (sourced by the tools/dev wrappers). Protected: workers may not edit.
# Pinned private copy of the owner's Steam Godot 4.8 binary (D-024): Steam updates never change the mission engine.
GODOT="$(cygpath -u "${LOCALAPPDATA:-}")/FourwardAutonomy/engine/godot-4.8.stable.steam.6b1d9928d/godot.windows.opt.tools.64.exe"
BLENDER="/c/Program Files/Blender Foundation/Blender 5.3/blender.exe"
FFMPEG="$(cygpath -u "${LOCALAPPDATA:-}")/Microsoft/WinGet/Packages/Gyan.FFmpeg.Shared_Microsoft.Winget.Source_8wekyb3d8bbwe/ffmpeg-9.0-full_build-shared/bin/ffmpeg.exe"
FFPROBE="${FFMPEG%ffmpeg.exe}ffprobe.exe"
# Wrappers always run from the repository root so res:// and relative paths are stable.
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$REPO_ROOT" || exit 90
