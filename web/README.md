# Static project guide

From web/ run `node build.mjs` with Node 22 or newer. Serve the result locally using `python3 -m http.server 4173 --bind 127.0.0.1 --directory dist`. No package install or browser framework is required. Edit build.mjs for the two translations, site/ for CSS and progressive enhancements and icons.mjs for the original voxel icons. The AI-generated valley illustration is served as local WebP files with a separate mobile crop. Space Grotesk (Fontsource variable 5.3.1, Latin) is self-hosted under the SIL OFL in site/OFL.txt.

Pages uploads dist/ on main. Keep the canonical base in build.mjs aligned with the project URL. The English guide lives at en/. A project subdirectory cannot set the host's robots.txt. Historical v3 demos and design notes are excluded from the build.
