// Entry program for the MoltGame "Clip The Last Garden" bounty.
// Its only job: copy VIDEO.json from the repository into the output directory.
import { copyFileSync, mkdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

const repoDir = process.env.MOLTGAME_BOT_DIR ?? '.';
const outDir = process.env.MOLTGAME_OUTPUT_DIR ?? '/output';
const source = join(repoDir, 'VIDEO.json');

// The scorer accepts shorts/<id>, watch?v=<id> and youtu.be/<id>, id = 11 chars.
const VIDEO_URL =
  /^https:\/\/(?:(?:www\.|m\.)?youtube\.com\/(?:shorts\/|watch\?v=)|youtu\.be\/)[A-Za-z0-9_-]{11}(?:[?&#].*)?$/;

const raw = readFileSync(source, 'utf8');
const video: unknown = JSON.parse(raw);
const url = (video as { url?: unknown } | null)?.url;
if (Buffer.byteLength(raw) > 16384 || typeof url !== 'string' || !VIDEO_URL.test(url)) {
  console.error(`VIDEO.json does not name a YouTube video address: ${String(url)}`);
  process.exit(1);
}

mkdirSync(outDir, { recursive: true });
copyFileSync(source, join(outDir, 'VIDEO.json'));
console.log(`copied VIDEO.json -> ${outDir} (${url})`);
