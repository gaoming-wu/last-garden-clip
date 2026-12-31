#!/bin/bash
# Renders the Last Garden Shorts from the licensed footage (NOT in this repo) plus two
# AI-generated shots (prompts in render/prompts/, made with Seedance from footage frames).
#
#   FOOTAGE=/path/to/footage GEN=/path/to/generated ./render/render.sh a|b [OUT.mp4]
#
# Version a, "Mr. Three Minutes" (~33 s):
#   EP4 02.0-22.0  ex insults her -> "Mr. Three Minutes." -> fireball -> vine shield
#   EP5 57.5-61.7  two bosses in the doorway: "Fiancé number three, huh?"
#   endcard        animated Reel.AI poster + search line + voiceover
# Version b, "They called her useless" (~42 s):
#   EP1 03.9-13.9  everyone gets fire / lightning / magic space; she gets gardening
#   EP1 17.0-22.6  her daisy: "This could be useful?" / "daisies don't kill rotters, babe"
#   daisy_burst    generated: the daisy flares and thorny vines explode from her palms
#   EP4 10.8-19.6  fireball -> vine shield -> "Kick their asses!"
#   EP5 57.5-61.7  "Fiancé number three, huh?"
#   endcard        as in a
set -euo pipefail
VERSION=${1:?usage: render.sh a|b [OUT.mp4]}
HERE=$(cd "$(dirname "$0")" && pwd)
FOOTAGE=${FOOTAGE:?set FOOTAGE to the licensed footage folder}
GEN=${GEN:?set GEN to the folder with endcard_a.mp4, daisy_burst.mp4 and laura.mp3}
OUT=${2:-$HERE/../out/last-garden-$VERSION.mp4}
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

BLACK="/System/Library/Fonts/Supplemental/Arial Black.ttf"
BOLD="/System/Library/Fonts/Supplemental/Arial Bold.ttf"
ENDLEN=8.8   # voice (laura.mp3, 8.1 s) + 0.3 s lead-in + a short hold

# ---- segment list: one line per segment: SOURCE START END CAPTIONS
# CAPTIONS is a ';'-separated list of "line1|line2@start-end" (times within the segment).
case $VERSION in
  a) SEGMENTS=(
       "EP4.mp4 2.0 22.0 SHE DESTROYED HER EX|IN 3 WORDS@0-3.7"
       "EP5.mp4 57.5 61.7 PLOT TWIST:|SHE HAS 3 FIANCÉS@0.3-9" ) ;;
  b) SEGMENTS=(
       "EP1.mp4 3.9 13.9 THEY ALL GOT|SUPERPOWERS@0-5.2;SHE GOT...|A SPROUT@5.4-10"
       "EP1.mp4 17.0 22.6 "
       "GEN:daisy_burst.mp4 0 5.0 THEY LAUGHED.|BIG MISTAKE.@1.2-5"
       "EP4.mp4 10.8 19.6 "
       "EP5.mp4 57.5 61.7 PLOT TWIST:|SHE HAS 3 FIANCÉS@0.3-9" ) ;;
  *) echo "unknown version $VERSION" >&2; exit 2 ;;
esac

# caption FILE Y START END SIZE -> white heavy text, black outline, centred
caption() {
  echo "drawtext=fontfile='$BLACK':textfile='$1':fontsize=$5:fontcolor=white:borderw=7:bordercolor=black:x=(w-text_w)/2:y=$2:enable='between(t,$3,$4)'"
}

INPUTS=(); FILTER=""; CONCAT=""; n=0
for seg in "${SEGMENTS[@]}"; do
  read -r src start end caps <<<"$seg"
  if [[ $src == GEN:* ]]; then file="$GEN/${src#GEN:}"; else file="$FOOTAGE/$src"; fi
  INPUTS+=(-ss "$start" -to "$end" -i "$file")
  dur=$(echo "$end - $start" | bc)
  vf="fps=30,scale=1080:1920,setsar=1"
  if [[ -n ${caps:-} ]]; then
    IFS=';' read -ra items <<<"$caps"; k=0
    for item in "${items[@]}"; do
      text=${item%@*}; span=${item##*@}; t0=${span%-*}; t1=${span#*-}
      printf '%s' "${text%%|*}" > "$WORK/c${n}_${k}a.txt"
      printf '%s' "${text#*|}"  > "$WORK/c${n}_${k}b.txt"
      # size to the longer line so it fits the 1080 px width (Arial Black caps ~0.72 em)
      a=${text%%|*}; b=${text#*|}; len=$(( ${#a} > ${#b} ? ${#a} : ${#b} ))
      size=$(( 1390 / len )); (( size > 76 )) && size=76
      vf+=",$(caption "$WORK/c${n}_${k}a.txt" 190 "$t0" "$t1" $size),$(caption "$WORK/c${n}_${k}b.txt" $((190 + size * 13 / 10)) "$t0" "$t1" $size)"
      k=$((k+1))
    done
  fi
  fade_at=$(echo "$dur - 0.12" | bc)
  # generated shots come in far quieter than the episodes (~-28 vs -13 LUFS): level them
  level=""; [[ $src == GEN:* ]] && level="loudnorm=I=-14:TP=-1.5:LRA=11,"
  FILTER+="[$n:v]$vf[v$n];[$n:a]${level}aresample=48000,aformat=channel_layouts=stereo,afade=t=in:d=0.04,afade=t=out:st=$fade_at:d=0.12[a$n];"
  CONCAT+="[v$n][a$n]"; n=$((n+1))
done

# ---- end card: generated animation, original poster's text panel laid back on top (sharp,
# unwarped), the search line, the generated ambience under the voiceover.
printf 'Search "Reel.AI" in your app store' > "$WORK/search.txt"
INPUTS+=(-t $ENDLEN -i "$GEN/endcard_a.mp4" -i "$FOOTAGE/end.jpg" -i "$GEN/laura.mp3")
e=$n; p=$((n+1)); vo=$((n+2))
FILTER+="[$e:v]fps=30,scale=1080:1920,setsar=1,tpad=stop_mode=clone:stop_duration=1,trim=0:$ENDLEN[ecv];
[$p:v]scale=1080:1920,crop=1080:820:0:1100,format=rgba,geq=r='r(X,Y)':g='g(X,Y)':b='b(X,Y)':a='if(lt(Y,90),255*Y/90,255)'[panel];
[ecv][panel]overlay=0:1100,drawtext=fontfile='$BOLD':textfile='$WORK/search.txt':fontsize=58:fontcolor=0xFFE9B0:box=1:boxcolor=black@0.62:boxborderw=24:x=(w-text_w)/2:y=235:alpha='min(1,max(0,(t-0.6)/0.4))',fade=t=in:st=0:d=0.2,format=yuv420p[v$e];
[$e:a]aresample=48000,aformat=channel_layouts=stereo,volume=0.35,apad,atrim=0:$ENDLEN[amb];
[$vo:a]aresample=48000,aformat=channel_layouts=stereo,adelay=300|300,volume=1.15,alimiter=limit=0.85:level=false,apad,atrim=0:$ENDLEN[voice];
[amb][voice]amix=inputs=2:normalize=0,loudnorm=I=-14:TP=-1.5:LRA=11,aresample=48000,afade=t=out:st=$(echo "$ENDLEN - 0.3" | bc):d=0.3[a$e];"
CONCAT+="[v$e][a$e]"; n=$((n+1))

FILTER+="${CONCAT}concat=n=$n:v=1:a=1[v][a]"

mkdir -p "$(dirname "$OUT")"
ffmpeg -v error -y "${INPUTS[@]}" -filter_complex "$FILTER" \
  -map "[v]" -map "[a]" -c:v libx264 -preset slow -crf 18 -pix_fmt yuv420p -profile:v high \
  -c:a aac -b:a 192k -movflags +faststart "$OUT"
ffprobe -v error -show_entries format=duration:stream=codec_name,width,height -of compact "$OUT"
