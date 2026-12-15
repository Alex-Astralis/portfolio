#!/usr/bin/env bash
# Turn a raw screen recording into a compressed MP4 and a small looping GIF.
#
#   tools/make_media.sh <recording> [captions.srt] <output-prefix>
#   tools/make_media.sh raw/threebody.mkv captions/threebody.srt media/threebody/demo
#
# Writes <output-prefix>.mp4 (captions burned in, if given) and <output-prefix>.gif
# (no captions). The recording is only ever read.
#
# Optional settings, as environment variables:
#   CROP=w:h:x:y       crop both outputs, in source pixels
#   CAPTION_MARGIN=14  caption height above the bottom edge (frame height = 288)
#   GIF_START=0  GIF_DURATION=15  GIF_WIDTH=720  GIF_FPS=15
#
# For corner labels, start a caption's text with {\an7} (top left) or {\an9} (top right).
set -euo pipefail

die() { echo "make_media: $*" >&2; exit 1; }

case $# in
    2) input=$1 captions=""  out=$2 ;;
    3) input=$1 captions=$2  out=$3 ;;
    *) sed -n '2,16s/^# \{0,1\}//p' "$0" >&2; exit 2 ;;
esac

[[ -f $input ]] || die "recording not found: $input"
[[ -z $captions || -f $captions ]] || die "captions not found: $captions"
[[ -z $captions || $captions == *.srt ]] || die "captions must be an .srt file: $captions"

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
case $(realpath -m -- "$out") in
    "$repo"/raw|"$repo"/raw/*) die "refusing to write into raw/" ;;
esac
for target in "$out.mp4" "$out.gif"; do
    [[ ! $target -ef $input ]] || die "output would overwrite the recording"
done

max_bytes=$((10 * 1000 * 1000))
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$(dirname "$out")"

crop=${CROP:+crop=$CROP,}
video="${crop}scale=w='trunc(min(1920,iw)/2)*2':h=-2"
if [[ -n $captions ]]; then
    # A fixed temporary name avoids escaping the user's path inside the filter.
    cp -- "$captions" "$tmp/captions.srt"
    style="FontName=Noto Sans,FontSize=13,Bold=1,BorderStyle=3,Outline=3,Shadow=0"
    style+=",PrimaryColour=&H00FFFFFF,OutlineColour=&H50000000"
    style+=",MarginV=${CAPTION_MARGIN:-14}"
    video+=",subtitles=filename=$tmp/captions.srt:force_style='$style'"
fi

# Raise compression only as far as needed to fit under 10 MB.
for crf in 20 23 26 29 32; do
    ffmpeg -v error -nostdin -y -i "$input" -map 0:v:0 -map '0:a:0?' -vf "$video" \
        -fpsmax 60 -c:v libx264 -preset slow -crf "$crf" -pix_fmt yuv420p \
        -c:a aac -b:a 128k -movflags +faststart "$tmp/out.mp4"
    (( $(stat -c %s "$tmp/out.mp4") > max_bytes )) || break
done

gif="${crop}fps=${GIF_FPS:-15},scale=${GIF_WIDTH:-720}:-2:flags=lanczos"
ffmpeg -v error -nostdin -y -ss "${GIF_START:-0}" -t "${GIF_DURATION:-15}" -i "$input" \
    -filter_complex "[0:v:0]$gif,split[a][b];[a]palettegen=stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=5:diff_mode=rectangle" \
    -loop 0 "$tmp/out.gif"

for ext in mp4 gif; do
    size=$(stat -c %s "$tmp/out.$ext")
    mv -f -- "$tmp/out.$ext" "$out.$ext"
    echo "$out.$ext  $(numfmt --to=si --suffix=B "$size")"
    (( size <= max_bytes )) || echo "make_media: warning: $out.$ext is over 10 MB; use a shorter clip" >&2
done
