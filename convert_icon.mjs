import sharp from 'sharp';
import { readFileSync } from 'fs';

const svg = readFileSync('e:/my_work/roommate_finder/assets/icons/launcher_icon.svg');

await sharp(svg)
  .resize(1024, 1024)
  .png()
  .toFile('e:/my_work/roommate_finder/assets/icons/appicon.png');

console.log('✅ Done');
