# cherokee-pacman
Currently hosted at r12ngames.com

## Intro screen bonus digit patch

The stock Pac-Man routine at CPU `0x26B2` writes the DIP-configured extra-life threshold digits (for example, "10" for 10,000 points) into video RAM `0x4136`. Cherokee intro text now includes the full value statically, so those runtime digits appeared as a stray blue "10".

Patch in `pacman/pacman.6h`:

| File offset | CPU address | Change |
|-------------|-------------|--------|
| `0x06B4-0x06B5` | `0x26B4` | `36 41` → `FE 43` (`LD IX,#4136` → `LD IX,#43FE`) |
| `0x0FFE` | `0x2FFE` | `83` → `B9` (ROM bank checksum) |

Gameplay extra-life logic and jump tables are unchanged; only the on-screen digit destination moves off-screen.

## Deploy to r12ngames.com

The live game is **GitHub Pages** at [r12ngames/r12ngames.github.io](https://github.com/r12ngames/r12ngames.github.io). It loads `pacman.zip` in the browser via Emularity. Merging a PR here updates the ROM source only; you still need to update `pacman.zip` in the Pages repo.

From your machine (with both repos cloned under `~/Projects`):

```bash
cd ~/Projects/cherokee-pacman
git pull origin master

./scripts/update-site-pacman-zip.sh ~/Projects/r12ngames.github.io

cd ~/Projects/r12ngames.github.io
git checkout -b hide-bonus-10-fix
git add pacman.zip
git commit -m "Update pacman.zip with intro bonus digit fix"
git push -u origin hide-bonus-10-fix
```

Merge that branch on GitHub, then hard-refresh https://r12ngames.com.
