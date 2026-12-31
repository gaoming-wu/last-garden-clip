#!/bin/bash
# Renders the Short "She destroyed her ex in 3 words" from the licensed footage
# of The Last Garden (footage is NOT in this repository; point FOOTAGE at it).
#
#   FOOTAGE=/path/to/footage OUT=clip.mp4 ./render/render.sh
#
# Structure (31.2 s, 1080x1920, 30 fps):
#   0.0-20.0  EP4 02.0-22.0  hook: ex insults her -> "Mr. Three Minutes." -> fireball
#                            -> vine shield -> "Kick their asses!" -> "You'll pay for this"
#   20.0-24.2 EP5 57.5-61.7  twist: two bosses in the doorway, "Fiancé number three, huh?"
#   24.2-31.2 end.jpg        Reel.AI pitch card + on-screen search line + voiceover
set -euo pipefail
cd "$(dirname "$0")"
FOOTAGE=${FOOTAGE:?set FOOTAGE to the licensed footage folder}
OUT=${OUT:-../out/last-garden-mr-three-minutes.mp4}
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

BLACK="/System/Library/Fonts/Supplemental/Arial Black.ttf"
BOLD="/System/Library/Fonts/Supplemental/Arial Bold.ttf"

# Cut points (seconds in the source episodes)
S1=2.0;  E1=22.0
S2=57.5; E2=61.7
P=7.0    # pitch card; the voice runs 6.0 s

# On-screen text, kept in files so quotes and accents need no escaping
printf 'SHE DESTROYED HER EX' > "$WORK/h1.txt"
printf 'IN 3 WORDS'           > "$WORK/h2.txt"
printf 'PLOT TWIST:'          > "$WORK/t1.txt"
printf 'SHE HAS 3 FIANCÉS'    > "$WORK/t2.txt"
printf 'Search "Reel.AI" in your app store' > "$WORK/p1.txt"

# Pitch voiceover (macOS text-to-speech). "A.I." makes it say the letters.
say -v Samantha -r 185 -o "$WORK/pitch.aiff" \
  "Want to meet fiancé number three? Watch the full series on Reel A.I. Just search Reel A.I. in your app store."

# caption FILE Y START END SIZE -> white heavy text with a black outline, centred
caption() {
  echo "drawtext=fontfile='$BLACK':textfile='$WORK/$1':fontsize=$5:fontcolor=white:borderw=7:bordercolor=black:x=(w-text_w)/2:y=$2:enable='between(t,$3,$4)'"
}

mkdir -p "$(dirname "$OUT")"
ffmpeg -v error -y \
  -ss $S1 -to $E1 -i "$FOOTAGE/EP4.mp4" \
  -ss $S2 -to $E2 -i "$FOOTAGE/EP5.mp4" \
  -loop 1 -framerate 30 -t $P -i "$FOOTAGE/end.jpg" \
  -i "$WORK/pitch.aiff" \
  -filter_complex "
  [0:v]fps=30,scale=1080:1920,setsar=1,$(caption h1.txt 190 0 3.7 70),$(caption h2.txt 285 0 3.7 70)[v0];
  [1:v]fps=30,scale=1080:1920,setsar=1,$(caption t1.txt 190 0.3 9 80),$(caption t2.txt 290 0.3 9 80)[v1];
  [2:v]scale=1080:1920,setsar=1,zoompan=z='1+0.00025*on':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':d=1:s=1080x1920:fps=30,
       drawtext=fontfile='$BOLD':textfile='$WORK/p1.txt':fontsize=58:fontcolor=0xFFE9B0:box=1:boxcolor=black@0.62:boxborderw=24:x=(w-text_w)/2:y=300:alpha='min(1,max(0,(t-0.6)/0.4))',
       fade=t=in:st=0:d=0.25[v2];
  [0:a]aresample=48000,aformat=channel_layouts=stereo,afade=t=out:st=19.8:d=0.2[a0];
  [1:a]aresample=48000,aformat=channel_layouts=stereo,afade=t=in:d=0.05,afade=t=out:st=4.0:d=0.2[a1];
  [3:a]aresample=48000,aformat=channel_layouts=stereo,adelay=300|300,volume=1.25,alimiter=limit=0.85:level=false,apad,atrim=0:$P[a2];
  [v0][a0][v1][a1][v2][a2]concat=n=3:v=1:a=1[v][a]" \
  -map "[v]" -map "[a]" -c:v libx264 -preset slow -crf 18 -pix_fmt yuv420p -profile:v high \
  -c:a aac -b:a 192k -movflags +faststart "$OUT"

ffprobe -v error -show_entries format=duration:stream=codec_name,width,height -of compact "$OUT"
