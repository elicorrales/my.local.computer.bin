#!/bin/bash
set -e

# -----------------------------------------------------------------------------
# 1. Usage check: ensure the user passed a project directory as the first argument
# -----------------------------------------------------------------------------
if [ -z "$1" ]; then
  echo "Usage: $0 /path/to/project"
  exit 1
fi

# -----------------------------------------------------------------------------
# 2. Resolve the project directory to an absolute path and verify it exists
# -----------------------------------------------------------------------------
project_dir="$(realpath "$1")"
if [ ! -d "$project_dir" ]; then
  echo "Directory '$project_dir' does not exist"
  exit 1
fi

# -----------------------------------------------------------------------------
# 3. Show which directory we will serve from (for debugging/confirmation)
# -----------------------------------------------------------------------------
echo "Serving from directory: $project_dir"

# -----------------------------------------------------------------------------
# 4. Change into the project directory so the Python server serves its files
# -----------------------------------------------------------------------------
cd "$project_dir" || { echo "Failed to cd to '$project_dir'"; exit 1; }

# -----------------------------------------------------------------------------
# 5. Verify required commands are available
# -----------------------------------------------------------------------------
command -v python3 >/dev/null 2>&1 || { echo "python3 not found"; exit 1; }
command -v brave-browser >/dev/null 2>&1 || { echo "brave-browser not found"; exit 1; }

# -----------------------------------------------------------------------------
# 6. Port selection and “always start a new server” logic
# -----------------------------------------------------------------------------
ports=(8000 8080 9000 10000)
open_port=""
started_server=false

# Find the first free port in our list
for port in "${ports[@]}"; do
  if ! lsof -iTCP:"$port" -sTCP:LISTEN >/dev/null 2>&1; then
    open_port=$port
    break
  fi
done

# If no free port was found, exit with an error
if [ -z "$open_port" ]; then
  echo "No available ports to start server"
  exit 1
fi

# Start a Python HTTP server on the chosen port, serving from $project_dir
echo "Starting python server on port $open_port (serving from '$project_dir')"
python3 -m http.server "$open_port" &
server_pid=$!
started_server=true

# Wait up to ~2.5 seconds for the server to become responsive
for i in {1..5}; do
  if curl -s "http://localhost:$open_port" >/dev/null; then
    break
  fi
  sleep 0.5
done

# If the server never started properly, kill the process and exit
if ! curl -s "http://localhost:$open_port" >/dev/null; then
  echo "Failed to start python server on port $open_port"
  kill "$server_pid" 2>/dev/null || true
  exit 1
fi

# -----------------------------------------------------------------------------
# 7. Define cleanup function to kill the Python server if we started it
# -----------------------------------------------------------------------------
cleanup() {
  if $started_server; then
    echo "Stopping python server (pid $server_pid)"
    kill "$server_pid" 2>/dev/null || true
    wait "$server_pid" 2>/dev/null || true
  fi
  exit
}
# Trap SIGINT and SIGTERM so Ctrl+C or kill will invoke cleanup() immediately
trap cleanup SIGINT SIGTERM

# -----------------------------------------------------------------------------
# 8. Prepare Brave-profile cleanup and launch Brave with --app, then WAIT
# -----------------------------------------------------------------------------

# 8a. Remove all previous temp profiles to avoid leftover tabs/sessions
rm -rf /tmp/brave-temp-profile-*

# 8b. Create a fresh unique temp profile directory (use the script’s PID for uniqueness)
tmp_profile_dir="/tmp/brave-temp-profile-$$"
mkdir -p "$tmp_profile_dir"

# 8c. Launch Brave in APP mode (single window) so that this command blocks
#     until the browser window is closed. This way, the script does not exit
#     (and kill the server) until the user closes Brave.
brave-browser \
  --app="http://localhost:$open_port" \
  --user-data-dir="$tmp_profile_dir" \
  --window-size=412,915 \
  --user-agent="Mozilla/5.0 (Linux; Android 12; Pixel 5) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/137.0.0.0 Mobile Safari/537.36"

# -----------------------------------------------------------------------------
# 9. Once Brave (APP window) is closed, invoke cleanup() to kill the Python server
# -----------------------------------------------------------------------------
cleanup

