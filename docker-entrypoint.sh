#!/bin/sh
#
# Docker entrypoint script for MCP SSH Server with Tailscale support
#

set -e

TAILSCALE_ENABLED="${TAILSCALE_ENABLED:-true}"
TAILSCALE_AUTH_KEY="${TAILSCALE_AUTH_KEY:-}"
TAILSCALE_HOSTNAME="${TAILSCALE_HOSTNAME:-mcp-ssh-server}"

log_info() {
  echo "[INFO] $*"
}

log_error() {
  echo "[ERROR] $*" >&2
}

# Start Tailscale daemon if enabled
if [ "$TAILSCALE_ENABLED" = "true" ]; then
  log_info "Starting Tailscale daemon..."

  tailscaled --tun=userspace-networking &
  TAILSCALED_PID=$!

  sleep 2

  if [ -n "$TAILSCALE_AUTH_KEY" ]; then
    log_info "Authenticating with Tailscale..."
    tailscale login --authkey="$TAILSCALE_AUTH_KEY" --hostname="$TAILSCALE_HOSTNAME" || {
      log_error "Failed to authenticate with Tailscale"
      kill $TAILSCALED_PID 2>/dev/null || true
      exit 1
    }
  fi

  log_info "Tailscale is ready"
fi

# Setup SSH if needed
if [ -f /etc/ssh/sshd_config ]; then
  log_info "Starting SSH server..."
  ssh-keygen -A 2>/dev/null || true
  /usr/sbin/sshd -D &
fi

log_info "Starting MCP SSH Server..."
exec "$@"
