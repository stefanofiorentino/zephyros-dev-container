# Zephyros Dev Container

A pre-built Docker environment for Zephyr development that starts instantly.

## How It Works

The entire Zephyr environment is baked into a single Docker image (`zephyros-dev:latest`):

- Zephyr v4.0.0 source code
- All west modules (initialized and updated)
- Python virtual environment with all requirements
- Auto-activated venv on shell startup

## Quick Start

### First Time Setup

Build the image (takes ~10 minutes, one-time):

```bash
docker build -f Dockerfile-dev -t zephyros-dev:latest .
```

Then open this folder in VS Code - it will connect instantly since no build is required.

## Rebuilding

When you need to update the Zephyr version or change dependencies:

```bash
# Force rebuild the image
docker build --no-cache -f Dockerfile-dev -t zephyros-dev:latest .

# Or update the ZEPHYR_VERSION in Dockerfile-dev and rebuild
docker build -f Dockerfile-dev -t zephyros-dev:latest .
```

## File Structure

```
.devcontainer/
├── Dockerfile-dev       # Complete Dockerfile (builds zephyros-dev:latest)
├── devcontainer.json    # VS Code config (uses pre-built image)
└── README.md            # This file
```

## Benefits

| Metric | Traditional | This Setup |
|--------|-------------|------------|
| First open | 10 minutes | 10 min (build once) |
| Subsequent opens | 10 minutes | **Instant** |
| postCreateCommand | Runs every time | Not needed |
