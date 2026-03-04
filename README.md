# Neverball Visual Fix Tools

Utilities for restoring Neverball item visuals (coins, grow, shrink) on SD-card deployments.

## Included Script

- `fix_neverball_visuals.sh`

This script:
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

## Safety

- The script creates a timestamped backup of live `data/` before replacement.
- Log file is written to `/tmp/nb_fix_visuals_YYYYMMDD_HHMMSS.log`.

## Notes

- Fully quit and relaunch Neverball after running to clear runtime caches.
