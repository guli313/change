const fs = require('fs');
const path = require('path');

// Read SVG
const svgPath = path.join(__dirname, 'assets', 'icons', 'launcher_icon.svg');
const outPath = path.join(__dirname, 'assets', 'icons', 'appicon.png');

try {
  const sharp = require('sharp');
  sharp(svgPath)
    .resize(1024, 1024)
    .png()
    .toFile(outPath, (err, info) => {
      if (err) { console.error('sharp error:', err); process.exit(1); }
      console.log('✅ Saved:', outPath, info);
    });
} catch(e) {
  console.error('sharp not available:', e.message);
  process.exit(1);
}
