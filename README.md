# TTK Hermes

Static website exported from the supplied `germes.zip` archive.

Live site: https://opadiman.github.io/germes/

On Windows, run `START.bat` to serve the original export locally.

GitHub Pages is deployed automatically from `main`. The build command
`node scripts/build-pages.mjs` adapts root-relative resource URLs for `/germes/`
and writes the publication artifact to `docs/`. Internal page navigation loads
the exported HTML so it works without the original Next.js server.

The archive contains the compiled site rather than the original Next.js sources.
