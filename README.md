# Neverball Visual Fix Tools

> [!WARNING]
> This repository is deprecated and archived.
>
> Use the full Neverball repackage repository instead:
> - https://github.com/hyjinx187/neverball-gsg
> - Latest release: https://github.com/hyjinx187/neverball-gsg/releases/latest

Utilities for restoring Neverball item visuals (coins, grow, shrink) on SD-card deployments.

## What This Repo Contains

- `fix_neverball_visuals.sh`: unattended repair/rebuild script for selected Neverball item assets.
- No game binaries, maps, textures, music, or full data packs are included.

## What The Script Does

- Selects a valid base data snapshot.
- Restores canonical coin map bindings (`coin`, `coin5`, `coin10`).
- Restores canonical coin material files (non-emissive defaults).
- Rebuilds `.sol` assets via `mapc` in a non-interactive Debian container.
- Backs up current live `data/` before syncing fixed assets.

## Requirements

- `podman`
- `rsync`
- `mapc` binary at `/tmp/neverball-src/mapc` (or set `SRC`)
- Writable Neverball install at `/run/media/kyle/SD64/neverball` (or set `NBD`)

## Usage

Run unattended with defaults:

```bash
/var/home/kyle/neverball_tools/fix_neverball_visuals.sh
```

Optional overrides:

```bash
NBD=/path/to/neverball \
SRC=/tmp/neverball-src \
BASE=/path/to/base-data \
STAGE=/tmp/nb_item_only_stage \
/var/home/kyle/neverball_tools/fix_neverball_visuals.sh
```

## CFW Install (SD Card Workflow)

These steps match the common setup where Neverball lives on your handheld SD card at:

`/run/media/kyle/SD64/neverball`

1. Connect the SD card and confirm the Neverball folder exists:

```bash
ls -la /run/media/kyle/SD64/neverball
```

2. Copy this tool folder onto your workstation (or keep it in your home dir) and ensure the script is executable:

```bash
chmod +x /var/home/kyle/neverball_tools/fix_neverball_visuals.sh
```

3. Run the fix against the SD-card install (unattended):

```bash
NBD=/run/media/kyle/SD64/neverball \
/var/home/kyle/neverball_tools/fix_neverball_visuals.sh
```

4. Safely eject/sync the SD card:

```bash
sync
```

5. Reinsert card in the device, fully quit Neverball if running, then relaunch.

Notes:
- The script creates a timestamped backup of `data/` before changes.
- If your CFW mounts SD differently, set `NBD` to that path.
- If your `mapc` is not at `/tmp/neverball-src/mapc`, set `SRC` accordingly.

## Safety

- Creates a timestamped backup of live `data/` before replacement.
- Writes logs to `/tmp/nb_fix_visuals_YYYYMMDD_HHMMSS.log`.
- After running, fully quit and relaunch Neverball to clear runtime caches.

## Attribution

This tooling is for the **Neverball** game project.

- Neverball project: https://neverball.org/
- Upstream source: https://github.com/Neverball/neverball
- Original Neverball author: **Robert Kooima**
- Additional credits: Neverball contributors listed in `doc/authors.txt` upstream.

This repository is an independent helper toolkit and is not an official Neverball distribution.

## Licensing

This repository is licensed under **GPL-2.0-or-later** (see [LICENSE](LICENSE)).

Some map/material definitions in the script are canonical values derived from Neverball data conventions and are attributed to the Neverball project. This repo intentionally does not redistribute full Neverball game assets.

If you distribute this script together with game data or binaries, you are responsible for complying with the applicable upstream licenses.
