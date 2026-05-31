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
