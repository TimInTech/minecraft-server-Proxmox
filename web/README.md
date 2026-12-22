# Static project guide

From web/ run `node build.mjs` with Node 22 or newer. Serve the result locally using `python3 -m http.server 4173 --bind 127.0.0.1 --directory dist`. No package install or browser framework is required. Edit build.mjs for the two translations, site/ for CSS and progressive enhancements and ../assets/island.svg for the original pixel illustration.

Pages uploads dist/ on main. Keep the canonical base in build.mjs aligned with the project URL. The English guide lives at en/. A project subdirectory cannot set the host's robots.txt. Historical v3 demos and design notes are excluded from the build.
