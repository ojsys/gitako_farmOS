# Gitako — Marketing website

A fast, dependency‑free landing page for the Gitako Farm OS. Pure HTML/CSS/JS — **no build step**, so it hosts anywhere (cPanel, Netlify, GitHub Pages, S3, Nginx…).

```
website/
  index.html            # the page
  styles.css            # styling (brand tokens at the top)
  script.js             # nav, scroll‑reveal, footer year
  .htaccess             # Apache/cPanel: APK mime, gzip, caching
  assets/
    gitako-logo.png      # brand wordmark
    screens/*.png        # curated app screenshots
  downloads/
    gitako.apk           # the Android build users download (replace on each release)
```

## Preview locally
```bash
cd website
python3 -m http.server 8080      # then open http://localhost:8080
```

## Deploy to cPanel (static)
1. In cPanel → **File Manager**, go to `public_html/` (or a subdomain’s docroot, e.g. `public_html/www`).
2. Upload the **contents** of this `website/` folder (not the folder itself) — `index.html`, `styles.css`, `script.js`, `.htaccess`, `assets/`, `downloads/`.
3. Visit your domain. The “Download the APK” button serves `downloads/gitako.apk`.

To deploy on a **subdomain** (recommended so the app/api can live elsewhere):
- cPanel → **Domains → Create a subdomain** e.g. `www` or `get.yourdomain.com`, then upload there.

## Updating the APK
Replace `downloads/gitako.apk` with each new release build:
```bash
flutter build apk --release
cp mobile/build/app/outputs/flutter-apk/gitako.apk website/downloads/gitako.apk
```

## Editing copy / colours
- All brand colours are CSS variables at the top of `styles.css` (`--brand`, `--brand-deep`, `--bg`, …).
- Replace `assets/screens/*.png` to refresh the showcased screens (keep them portrait phone shots; the dashboard one is a wide screenshot shown in a browser frame).
- Update the contact email (`hello@gitako.app`) and any links in `index.html`.
