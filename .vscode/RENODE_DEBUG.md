# Renode Debugging Setup

This project is configured for debugging Zephyr applications in Renode with VS Code.

## Prerequisites

The Docker container includes Renode. If building from scratch, the Dockerfile will install it automatically.

## Usage

### Option 1: Debug with Breakpoints (Recommended)

1. **Start Renode and attach debugger:**
   - Press `F5` or go to Run and Debug
   - Select either:
     - `Renode Debug: nrf52840dk`
     - `Renode Debug: stm32f411e_disco`
   - This will:
     1. Start Renode with the GDB server on port 3333
     2. Connect VS Code's debugger
     3. Allow you to set breakpoints, step through code, inspect variables

### Option 2: Run Renode Interactively

1. **Open the Command Palette** (`Ctrl+Shift+P` or `Cmd+Shift+P`)
2. **Run a task:**
   - `Tasks: Run Task` → `Renode: nrf52840dk (terminal)` or `Renode: stm32f411e_disco (terminal)`
3. **Use Renode CLI** to interact with the simulation

### Option 3: Manual GDB Connection

If Renode is already running:

1. Open the Run and Debug view
2. Select `Attach to GDB Server` configuration
3. Ensure GDB server is running on `localhost:3333`

## Files

- `.vscode/launch.json` - Debug configurations
- `.vscode/tasks.json` - Renode tasks
- `rescs/*.resc` - Renode script files for each board

## Troubleshooting

### Port 3333 already in use

Kill any existing process using the port:
```bash
lsof -ti:3333 | xargs kill -9  # macOS/Linux
```

### Renode not found

Ensure you're inside the devcontainer. The Dockerfile installs Renode to `/usr/local/bin/renode`.

### GDB connection fails

1. Make sure the preLaunchTask completed (check the Tasks terminal)
2. Check that Renode is running: `ps aux | grep renode`
3. Verify port 3333 is listening: `netstat -an | grep 3333`
