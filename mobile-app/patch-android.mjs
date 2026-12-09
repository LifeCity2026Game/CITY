import fs from 'node:fs';
import path from 'node:path';
const root='android/app/src/main/java';
function walk(d){if(!fs.existsSync(d))return [];return fs.readdirSync(d,{withFileTypes:true}).flatMap(x=>x.isDirectory()?walk(path.join(d,x.name)):[path.join(d,x.name)]);}
const files=walk(root).filter(x=>x.endsWith('MainActivity.java'));
if(!files.length)throw new Error('MainActivity.java not found');
const f=files[0];let s=fs.readFileSync(f,'utf8');
if(!s.includes('lifeCityImmersiveMode')){
const add='\n @Override public void onCreate(android.os.Bundle state){super.onCreate(state);lifeCityImmersiveMode();}\n @Override public void onWindowFocusChanged(boolean focus){super.onWindowFocusChanged(focus);if(focus)lifeCityImmersiveMode();}\n private void lifeCityImmersiveMode(){getWindow().getDecorView().setSystemUiVisibility(android.view.View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY|android.view.View.SYSTEM_UI_FLAG_LAYOUT_STABLE|android.view.View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION|android.view.View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN|android.view.View.SYSTEM_UI_FLAG_HIDE_NAVIGATION|android.view.View.SYSTEM_UI_FLAG_FULLSCREEN);}\n';
s=s.replace(/}\s*$/,add+'}\n');fs.writeFileSync(f,s);
}
console.log('Immersive fullscreen enabled: '+f);
