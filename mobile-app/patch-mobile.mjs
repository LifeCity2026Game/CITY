import fs from 'node:fs';
import path from 'node:path';

const root = new URL('./www/', import.meta.url);
const indexPath = new URL('index.html', root);
let html = fs.readFileSync(indexPath, 'utf8');
html = html.replace('<title>City Tour</title>', '<title>LIFE CITY</title>');
html = html.replace('<html lang="en">', '<html lang="fa" dir="rtl">');
html = html.replace('>New City</button>', '>ساخت شهر</button>');
html = html.replace('>About</button>', '>درباره</button>');
html = html.replace('>Terrain</h3>', '>زمین</h3>');
html = html.replace('>Has a River</label>', '>دارای رودخانه</label>');
html = html.replace('>Buildings</h3>', '>ساختمان‌ها</h3>');
html = html.replace('>City Size</label>', '>اندازه شهر</label>');
html = html.replace('>Max Stories</label>', '>حداکثر طبقات</label>');
html = html.replace('>Create New City</button>', '>ساخت شهر جدید</button>');
html = html.replace('>Rotation</label>', '>چرخش</label>');
html = html.replace('>Tilt</label>', '>زاویه دید</label>');
html = html.replace('>Zoom Out</button>', '>کوچک‌نمایی</button>');
html = html.replace('>Zoom In</button>', '>بزرگ‌نمایی</button>');
html = html.replace('>Take a Tour</button>', '>گشت خودکار</button>');
html = html.replace('Building new city...', 'در حال ساخت شهر سه‌بعدی...');
html = html.replace('</head>', '<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1, viewport-fit=cover"><meta name="theme-color" content="#101923"><meta name="mobile-web-app-capable" content="yes"><meta name="apple-mobile-web-app-capable" content="yes"><style>html,body,#container{width:100%;height:100%;margin:0;overflow:hidden;touch-action:none}button,input{font-size:14px}#menus-container{z-index:5}#navigation-controls-container{z-index:5;max-width:100%;border-radius:12px 0 0 0}#loading-message{z-index:10;font-size:1.5rem;padding:16px;box-sizing:border-box}</style></head>');
html = html.replace('</body>', '<script src="life-city-systems.js"></script></body>');
fs.writeFileSync(indexPath, html);
fs.copyFileSync(new URL('./life-city-systems.js', import.meta.url), new URL('life-city-systems.js', root));
fs.copyFileSync(new URL('./life-city-mobile.css', import.meta.url), new URL('life-city-mobile.css', root));
html = fs.readFileSync(indexPath, 'utf8').replace('</head>', '<link rel="stylesheet" href="life-city-mobile.css"></head>');
fs.writeFileSync(indexPath, html);
const licenseCandidates = ['THIRD_PARTY_LICENSES.txt'];
for (const candidate of licenseCandidates) {
  const source = path.resolve(new URL('.', import.meta.url).pathname, candidate);
  if (fs.existsSync(source)) fs.copyFileSync(source, new URL('THIRD_PARTY_LICENSES.txt', root));
}
console.log('Prepared LIFE CITY branded offline web assets.');
