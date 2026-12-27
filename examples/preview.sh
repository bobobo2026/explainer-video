#!/usr/bin/env bash
# A silent storyboard from six bundled frames, followed by the real review-sheet tool.
set -euo pipefail
cd "$(dirname "$0")/.."
command -v ffmpeg >/dev/null || { echo 'Install FFmpeg with libx264 first.' >&2; exit 1; }
mkdir -p out
out=$(mktemp -d out/preview-XXXXXX)
for frame in 02 03 07 13 16 18; do
  files=(styles/handdrawn/assets/reference/"$frame"_*.jpg)
  if [[ ${#files[@]} -ne 1 || ! -s "${files[0]}" ]]; then
    echo "Expected one JPEG for frame $frame" >&2
    exit 1
  fi
  cat "${files[0]}"
done | ffmpeg -hide_banner -loglevel error -f image2pipe -framerate 1 -vcodec mjpeg -i - \
  -an -vf 'fps=24,format=yuv420p' -c:v libx264 -crf 17 -movflags +faststart "$out/preview.mp4"
bash core/scripts/contact_sheet.sh "$out/preview.mp4" "$out/sheet.png" 1 1
printf 'Video: %s/preview.mp4\n' "$out"
