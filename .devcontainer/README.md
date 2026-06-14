# Zephyros Dev Container

This repository contains a split Docker configuration for Zephyr development with fast rebuild times.

## Architecture

The setup uses a **base image + dev overlay** pattern:

- **`Dockerfile-base`**: Heavy base image with all dependencies (built once)
- **`Dockerfile-dev`**: Lightweight overlay with project-specific configs (builds in seconds)
- **`devcontainer.json`**: VS Code configuration pointing to `Dockerfile-dev`

## Quick Start

### First Time Setup

Build the base image (takes 10-20 minutes, one-time):

```bash
cd .devcontainer
./build-base.sh
```

This creates the `zephyros-base:latest` image with:
- Ubuntu 24.04 base
- All build tools (cmake, ninja, gcc, etc.)
- Zephyr SDK
- clangd
- Renode
- west

### Daily Development

Just open the folder in VS Code and click "Reopen in Container". The dev container builds in **seconds** because it only adds a few lines on top of the cached base image.

## Scripts

| Script | Purpose |
|--------|---------|
| `build-base.sh` | Build the base image |
| `save-base.sh` | Export base image to `.tar.gz` |
| `load-base.sh` | Import base image from `.tar.gz` |

### Save/Load for Offline Use

To share the base image or use it offline:

```bash
# Save (on machine with internet)
./save-base.sh  # Creates zephyros-base.tar.gz (~2GB)

# Transfer the tarball to another machine

# Load (on offline machine)
./load-base.sh  # Reads zephyros-base.tar.gz
```

## Building Without Cache

Even with `--no-cache` in VS Code, the dev container rebuilds instantly because:

1. **Base image layers are cached locally** - Docker recognizes `FROM zephyros-base:latest` and uses it as-is
2. **Only the final layer rebuilds** - The 2-3 lines in `Dockerfile-dev` rebuild in seconds

If you want to force rebuild the base image:

```bash
docker rmi zephyros-base:latest  # Remove base image
./build-base.sh                   # Rebuild from scratch
```

## File Structure

```
.devcontainer/
├── Dockerfile-base      # Heavy base image (built once)
├── Dockerfile-dev       # Lightweight overlay (builds in seconds)
├── devcontainer.json    # VS Code config (uses Dockerfile-dev)
├── build-base.sh        # Build script for base image
├── save-base.sh         # Export base image
├── load-base.sh         # Import base image
└── README.md            # This file
```

## Troubleshooting

### "Image not found" error

```bash
./build-base.sh  # Build the base image first
```

### VS Code still builds slowly

Check that `devcontainer.json` points to `Dockerfile-dev`:

```json
"build": {
    "dockerfile": "Dockerfile-dev"
}
```

### Update base image dependencies

Edit `Dockerfile-base` and rebuild:

```bash
docker rmi zephyros-base:latest
./build-base.sh
```

## Benefits

| Metric | Before | After |
|--------|--------|-------|
| Initial build | ~6-7 minutes | ~15 min (base) + 5 sec (dev) |
| Rebuild with `--no-cache` | ~6-7 minutes | ~5 seconds |
| Image sharing | N/A | 2GB tarball |
| CI/CD speed | Slow | Fast (cache base image) |
