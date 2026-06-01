# cherokee-pacman
Currently hosted at r12ngames.com

## Intro screen bonus digit patch

The stock Pac-Man routine at CPU `0x26B2` writes the DIP-configured extra-life threshold digits (for example, "10" for 10,000 points) into video RAM `0x4136`. Cherokee intro text now includes the full value statically, so those runtime digits appeared as a stray blue "10".

Patch in `pacman/pacman.6h`:

| File offset | CPU address | Change |
|-------------|-------------|--------|
| `0x06B4-0x06B5` | `0x26B4` | `36 41` → `FE 43` (`LD IX,#4136` → `LD IX,#43FE`) |
| `0x0FFE` | `0x2FFE` | `83` → `BB` (even-pass ROM checksum) |
| `0x0FFF` | `0x2FFF` | `4C` → `4A` (odd-pass ROM checksum) |

Both checksum bytes must be updated because the patch spans an even and an odd address. Updating only `0x0FFE` to `B9` breaks boot checksum validation and the emulator will not run.

Gameplay extra-life logic and jump tables are unchanged; only the on-screen digit destination moves off-screen.

## Deploy to r12ngames.com

The live game is GitHub Pages at [r12ngames/r12ngames.github.io](https://github.com/r12ngames/r12ngames.github.io). Merge a PR here first, then update `pacman.zip` in the Pages repo:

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

Verify ROM before deploying:

```bash
xxd -s 0x6b4 -l 2 ~/Projects/cherokee-pacman/pacman/pacman.6h   # expect fe43
xxd -s 0xffe -l 2 ~/Projects/cherokee-pacman/pacman/pacman.6h   # expect bb4a
```
