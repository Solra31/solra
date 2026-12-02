#!/usr/bin/env bash
# Build docs/ (GitHub Pages) and android/assets/ from web/solra.html.
set -euo pipefail
cd "$(dirname "$0")/.."
HEAD_COMMON='<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover"><style>:root{padding:env(safe-area-inset-top,0) env(safe-area-inset-right,0) env(safe-area-inset-bottom,0) env(safe-area-inset-left,0)}body{margin:0;font:14px system-ui,sans-serif}img{max-width:100%}[hidden]{display:none!important}</style>'
# Android app
{ printf '<!doctype html><html lang="vi"><head>%s</head><body>' "$HEAD_COMMON"; cat web/solra.html; printf '</body></html>'; } > android/assets/index.html
# GitHub Pages site
mkdir -p docs
{ printf '<!doctype html><html lang="vi"><head>%s<meta name="theme-color" content="#2a1c10"><meta name="description" content="SOLRA - thư viện manga và sách cá nhân"><link rel="manifest" href="manifest.webmanifest"><link rel="icon" href="icon-192.png"><link rel="apple-touch-icon" href="icon-192.png"><script>window.SOLRA_LOCAL_XLSX=1;if("serviceWorker" in navigator)addEventListener("load",function(){navigator.serviceWorker.register("sw.js").catch(function(){})})</script></head><body>' "$HEAD_COMMON"; cat web/solra.html; printf '</body></html>'; } > docs/index.html
cp android/assets/xlsx.full.min.js docs/
cp android/res/mipmap-xxxhdpi/ic_launcher.png docs/icon-192.png
cp android/icon-512.png docs/icon-512.png
cp templates/SOLRA_mau_nhap_sach.xlsx docs/
VER=$(grep -o 'versionName="[^"]*"' android/AndroidManifest.xml | cut -d'"' -f2)
cat > docs/manifest.webmanifest <<JSON
{"name":"SOLRA","short_name":"SOLRA","description":"Thư viện manga và sách cá nhân","start_url":"./","scope":"./","display":"standalone","background_color":"#efe5cf","theme_color":"#2a1c10","lang":"vi","icons":[{"src":"icon-192.png","sizes":"192x192","type":"image/png"},{"src":"icon-512.png","sizes":"512x512","type":"image/png","purpose":"any maskable"}]}
JSON
cat > docs/sw.js <<JS
const C='solra-$VER';
const CORE=['./','index.html','xlsx.full.min.js','manifest.webmanifest','icon-192.png','icon-512.png'];
self.addEventListener('install',e=>{e.waitUntil(caches.open(C).then(c=>c.addAll(CORE)).then(()=>self.skipWaiting()))});
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(ks=>Promise.all(ks.filter(k=>k!==C).map(k=>caches.delete(k)))).then(()=>self.clients.claim()))});
self.addEventListener('fetch',e=>{const r=e.request;if(r.method!=='GET')return;const u=new URL(r.url);
  const font=/fonts\.(googleapis|gstatic)\.com$/.test(u.hostname);if(u.origin!==location.origin&&!font)return;
  e.respondWith(caches.open(C).then(async c=>{const hit=await c.match(r,{ignoreSearch:u.origin===location.origin});
    const net=fetch(r).then(res=>{if(res&&(res.ok||res.type==='opaque'))c.put(r,res.clone());return res}).catch(()=>hit);
    return hit||net}))});
JS
touch docs/.nojekyll
echo "built docs/ and android/assets/ (version $VER)"
