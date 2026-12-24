# Website

Static landing page (plain HTML + CSS, no build step). Deployed to GitHub Pages by `.github/workflows/pages.yml` on every push to `main` that touches `website/`.

Live: https://gimli-labs.github.io/Gimli/

Preview locally:

```bash
python3 -m http.server 4173 --directory website
```

- `index.html`: page content. The wordmark is a hand-drawn SVG; the dots of both i's are double-bit axe heads.
- `styles.css`: palette (mountain mist + forge ember), light and dark modes.
- `favicon.svg`: axe mark.
