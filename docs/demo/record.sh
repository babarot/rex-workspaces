#!/bin/sh
# Records scene.html as docs/demo-dark.gif and docs/demo-light.gif, which the
# README shows by the reader's color scheme: each picture is drawn by headless
# Chrome at its moment (scene.html?t=...&look=...), and ffmpeg makes the GIFs.
# Pictures are drawn at twice the size of the stage, as on a Retina screen, and
# scaled down to WIDTH, so the text stays sharp when GitHub shows the GIF at
# half its width.
#
# It needs Chrome, and ffmpeg on PATH or Nix to borrow it from.
# Usage: record.sh [DIR], the directory for the two GIFs (default docs). FPS
# (default 12), JOBS (default 8), WIDTH (default 1600) and LOOKS (default
# "dark light") can be set.
set -eu
here=$(cd "$(dirname "$0")" && pwd)

if ! command -v ffmpeg >/dev/null; then
  [ -z "${RECORD_SH_IN_NIX:-}" ] || { echo "record.sh: no ffmpeg" >&2; exit 1; }
  RECORD_SH_IN_NIX=1 exec nix shell nixpkgs#ffmpeg -c "$0" "$@"
fi

out=$(cd "${1:-$here/..}" && pwd)
fps=${FPS:-12}
jobs=${JOBS:-8}
width=${WIDTH:-1600}
looks=${LOOKS:-dark light}
chrome=${CHROME:-"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# The frames, from the scene's own timeline: number, time, and the first frame
# that shows the same
"$chrome" --headless=new --disable-gpu --allow-file-access-from-files --user-data-dir="$tmp/profile" \
  --virtual-time-budget=2000 --dump-dom "file://$here/scene.html?frames=$fps" 2>/dev/null |
  sed -n 's/^frame //p' >"$tmp/frames"
[ -s "$tmp/frames" ] || { echo "record.sh: scene.html lists no frames" >&2; exit 1; }

# shellcheck disable=SC2016
for look in $looks; do
  mkdir "$tmp/$look"
  awk -v look="$look" '$1 == $3 { print look, $1, $2 }' "$tmp/frames"
done | xargs -P "$jobs" -L 1 sh -c '
  # $1 and $2 are the directories, $3 the look, $4 the frame and $5 its time.
  # Chrome now and then exits without a screenshot, or hangs, when many run
  # at once, so a frame is given 30 seconds and tried up to three times.
  for try in 1 2 3; do
    perl -e "alarm 30; exec @ARGV" "$0" --headless=new --disable-gpu --hide-scrollbars --allow-file-access-from-files \
      --user-data-dir="$1/profile-$3-$4" --window-size=1280,832 --force-device-scale-factor=2 --virtual-time-budget=2000 \
      --screenshot="$1/$3/$4.png" "file://$2/scene.html?t=$5&look=$3" 2>/dev/null
    rm -rf "$1/profile-$3-$4"
    [ -s "$1/$3/$4.png" ] && break
  done
' "$chrome" "$tmp" "$here"

for look in $looks; do
  while read -r frame _ first; do
    [ -s "$tmp/$look/$first.png" ] || { echo "record.sh: frame $first ($look) was not drawn" >&2; exit 1; }
    [ "$frame" = "$first" ] || ln "$tmp/$look/$first.png" "$tmp/$look/$frame.png"
  done <"$tmp/frames"
  ffmpeg -v error -y -framerate "$fps" -i "$tmp/$look/%05d.png" \
    -vf "scale=$width:-1:flags=lanczos,split[a][b];[a]palettegen=stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=4:diff_mode=rectangle" \
    "$out/demo-$look.gif"
  echo "$out/demo-$look.gif"
done
