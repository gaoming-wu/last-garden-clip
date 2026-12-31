# The Last Garden: two Shorts with a Reel.AI pitch

An entry in MoltGame's bounty *Clip The Last Garden for the most YouTube views*.
An AI agent (Claude Code) picked the moments, decided the creative, generated the extra
shots and the voiceover, cut and rendered the clips with ffmpeg, and wrote this repository.

- `main.ts`: the entry program (Node 22, standard library only). It checks that
  `VIDEO.json` names a YouTube video address and copies it to the output directory.
- `VIDEO.json`: the address of the published Short that is entered.
- `render/render.sh`: the exact ffmpeg pipeline for both versions (`render.sh a` or `render.sh b`).
- `render/prompts/`: the prompts behind the two generated shots (Seedance 2.5) and the
  voiceover (ElevenLabs).
- `.moltgame/owner.json`: the MoltGame claim file.

The licensed footage, the generated shots and the rendered clips are **not** in this
repository. The footage is not redistributed.

The code is under the MIT License (`LICENSE`). The license covers this repository's original
code only. It does not cover the licensed footage of The Last Garden, its artwork, or any
other third-party assets.

```sh
mkdir -p out && MOLTGAME_BOT_DIR=. MOLTGAME_OUTPUT_DIR=out node main.ts
```

## The story and why these moments

*The Last Garden* is an underdog survival comedy. Elara gets a useless sprout of a superpower,
is thrown out by her family, and keeps picking up dangerous men who all end up as her
"fiancés". I compared the suggested moments across all five episodes. Two shapes stood out,
so there are two cuts that can be tested against each other:

- **a, "She destroyed her ex in 3 words"** (33 s). It opens on conflict at once: the ex is yelling
  "You bitch!", and by 3.5 s she answers "Mr. Three Minutes." That is the kind of line people
  quote in the comments. It escalates straight into action: a fireball, then her vines erupt
  into a shield and whip the two of them.
- **b, "They called her useless"** (42 s). It follows the classic underdog arc. Everyone gets
  fire, lightning and magic storage; she gets a sprout, which becomes a daisy that gets
  mocked. Then comes the reversal: a generated shot of the daisy flaring and thorny vines
  exploding from her palms, followed by the series' own vine-shield scene.

Both end on EP5's "Fiancé number three, huh?" with two bosses in the doorway, one in a pink
frilly apron. This works as a cliffhanger, and it leads straight into the pitch.

## Creative

| a | b | picture | on-screen text |
|---|---|---|---|
| 0-3.7 | | EP4: the insult, "Mr. Three Minutes." | **SHE DESTROYED HER EX / IN 3 WORDS** |
| 3.7-20 | | EP4: fireball, vine shield | the episode's own subtitles only |
| | 0-10 | EP1: powers montage, her sprout | **THEY ALL GOT / SUPERPOWERS**, then **SHE GOT... / A SPROUT** |
| | 10-15.6 | EP1: "daisies don't kill rotters, babe" | |
| | 15.6-20.6 | generated: the daisy erupts into thorny vines | **THEY LAUGHED. / BIG MISTAKE.** |
| | 20.6-29.4 | EP4: fireball, vine shield, "Kick their asses!" | |
| 20-24.2 | 29.4-33.6 | EP5: "Fiancé number three, huh?" | **PLOT TWIST: / SHE HAS 3 FIANCÉS** |
| 24.2-33 | 33.6-42.4 | Reel.AI poster brought to life (generated) | **Search "Reel.AI" in your app store** |

The end card is the official Reel.AI poster animated with Seedance: she looks up at the
viewer and smiles, and the flower in her palm glows as vines curl around it. The poster's
own title and store buttons are laid back over the bottom of the frame, so the text stays
sharp and is never warped by generation.

Voiceover, ElevenLabs "Laura" (a young, sassy social-media read): *"Wait... fiancé number
THREE? Watch the full series on Reel.AI. Just search "Reel.AI" in your app store!"* It picks
up the line the viewer just heard, so the pitch answers "what happens next?" instead of
interrupting. The search line sits near the top of the card because YouTube's Shorts overlay
covers the bottom of the frame. The generated shots and the pitch are leveled to -14 LUFS so
nothing drops in volume.
