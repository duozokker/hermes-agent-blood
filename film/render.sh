#!/usr/bin/env bash
# render.sh final     1080p60 master, refuses to start while a figure or the session is open
# render.sh preview   960x540 with sound; open figures show as TBD
# Builds the film, checks it, renders three chunks on three pinned cores at nice 10, adds the sound.
# SHUTTER=2 halves the final render time with coarser motion blur.
# FILM_DATA=<dir> reads numbers.json, session.txt and fonts/ from another folder.
set -euo pipefail
film="$(cd "$(dirname "$0")" && pwd)"
mode="${1:-}"
shot="${BLOODSHOT_DIR:-$HOME/bloodshot}"
source "${BLOODSHOT_ENV:-$HOME/bloodshot/env.sh}"
case "$mode" in
  final)   out="${2:-$film/out/new-blood.mp4}"; look=(--set final=true --shutter-samples "${SHUTTER:-4}" --crf 15) ;;
  preview) out="${2:-$film/preview/timing-preview.mp4}"; look=(--layout-size --shutter-samples 1 --crf 20) ;;
  *) sed -n 2,7p "$0"; exit 2 ;;
esac
export FILM_DIR="${FILM_DATA:-$film}" OMP_NUM_THREADS=1 LP_NUM_THREADS=1
bin="$shot/target/new_blood"
"$film/build.sh"
work="$(mktemp -d "${TMPDIR:-/tmp}/new-blood-render.XXXXXX")"
trap 'rm -rf "$work"' EXIT
gate=(--lint); [ "$mode" = final ] && gate+=(--set final=true)
cap "$bin" "${gate[@]}"
cap "$bin" --audio-out "$work/mix.wav"
began=$SECONDS
pids=()
for k in 1 2 3; do
  cap "$bin" --render "$work/$k.mp4" --chunk "$k/3" --no-audio --no-verify "${look[@]}" >"$work/$k.log" 2>&1 &
  pids+=($!)
done
for i in 0 1 2; do
  wait "${pids[$i]}" || { cat "$work/$((i + 1)).log"; exit 1; }
done
printf "file '%s'\n" "$work/1.mp4" "$work/2.mp4" "$work/3.mp4" >"$work/parts.txt"
mkdir -p "$(dirname "$out")"
cap ffmpeg -v error -y -f concat -safe 0 -i "$work/parts.txt" -i "$work/mix.wav" -map 0:v -map 1:a \
  -c:v copy -c:a aac -b:a 320k -movflags +faststart -map_metadata -1 "$out"
ffprobe -v error -count_packets -show_entries stream=codec_name,width,height,r_frame_rate,nb_read_packets,duration -of compact "$out"
echo "rendered in $((SECONDS - began)) s: $out"
# Flash safety, loudness, peak and duration, measured on the finished file.
out="$(realpath "$out")"
cd "$shot" && cap ./scripts/bloodshot qa --video "$out" --check-audio
