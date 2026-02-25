<p align="center">
  <img src="icon.png" width="120" alt="BTC Tracker logo" />
</p>

<h1 align="center">BTC Tracker — Start9 Wrapper</h1>

<p align="center">
  Start9/StartOS packaging wrapper for <a href="https://github.com/wilqq-the/BTC-Tracker">BTC Tracker</a>, a self-hosted Bitcoin portfolio tracker.
</p>

---

Pulls the upstream Docker image from Docker Hub and packages it into a `.s9pk` file that can be sideloaded or submitted to the Start9 Community Registry.

## Files

| File | Purpose |
|------|---------|
| `manifest.yaml` | Package metadata, volumes, interfaces, health checks |
| `Dockerfile` | Extends upstream image with Start9-specific scripts |
| `docker_entrypoint.sh` | Start9 entrypoint — sets env vars, then starts the app |
| `check-web.sh` | Health check script injected into the running container |
| `instructions.md` | User-facing instructions shown in the Start9 UI |
| `Makefile` | Builds the `.s9pk` package |
| `prepare.sh` | Installs all build dependencies on Debian/Ubuntu |
| `LICENSE` | MIT license |

## Prerequisites

Install all build tools on Debian/Ubuntu:

```bash
./prepare.sh
```

This installs Docker, Docker Buildx, Rust/Cargo, start-sdk, and yq.

## Building

```bash
# Universal package (arm64 + amd64)
make

# arm64 only (Raspberry Pi, most Start9 devices)
make arm

# x86_64 only
make x86
```

Produces `btc-tracker.s9pk`.

## Verifying

```bash
make verify
```

## Testing on StartOS

1. In the StartOS UI go to **System → Sideload a Service**
2. Upload `btc-tracker.s9pk` and click **Install**
3. Start the service and wait for the health check to pass
4. Click **Launch UI**

Or install directly from the CLI (requires `~/.embassy/config.yaml`):

```bash
make install
```

## How It Works

The wrapper `Dockerfile` extends `thewilqq/btc-tracker:stable` from Docker Hub and adds:

- `/docker_entrypoint.sh` — generates/persists `NEXTAUTH_SECRET`, sets `DATABASE_URL` and `NEXTAUTH_URL`, then hands off to the upstream entrypoint
- `/usr/local/bin/check-web.sh` — lightweight health check that queries `/api/health`

**Secret persistence:** `NEXTAUTH_SECRET` is generated on first boot and stored in `/app/data/.nextauth_secret` so it survives restarts and upgrades.

**NEXTAUTH_URL:** Set to `http://$TOR_ADDRESS` if Start9 provides that variable, otherwise falls back to `http://localhost:3000`.

## Updating

1. Update `version` in `manifest.yaml` to match the new upstream release
2. Update the `release-notes` section
3. Run `make clean && make`

## Resources

- [Start9 Packaging Docs](https://docs.start9.com/0.3.5.x/developer-docs/packaging.html)
- [Start9 Manifest Spec](https://docs.start9.com/0.3.5.x/developer-docs/specification/manifest)
- [BTC Tracker Repository](https://github.com/wilqq-the/BTC-Tracker)
- [Docker Hub Image](https://hub.docker.com/r/thewilqq/btc-tracker)
