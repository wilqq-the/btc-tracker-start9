# BTC Tracker — Start9 Wrapper

This repository contains the Start9/StartOS packaging wrapper for [BTC Tracker](https://github.com/wilqq-the/BTC-Tracker), a self-hosted Bitcoin portfolio tracker.

The wrapper pulls the upstream Docker image from Docker Hub and packages it into a `.s9pk` file that can be sideloaded or submitted to the Start9 Community Registry.

## Files

| File | Purpose |
|------|---------|
| `manifest.yaml` | Package metadata, volumes, interfaces, health checks |
| `Dockerfile` | Extends upstream image with Start9-specific scripts |
| `docker_entrypoint.sh` | Start9 entrypoint — sets env vars, then starts the app |
| `check-web.sh` | Health check script injected into the running container |
| `instructions.md` | User-facing instructions shown in the Start9 UI |
| `LICENSE` | MIT license |
| `icon.png` | **Required — not included, see below** |
| `Makefile` | Builds the `.s9pk` package |
| `prepare.sh` | Installs all build dependencies on Debian/Ubuntu |

## Prerequisites

### icon.png

You must supply a **512×512 PNG** icon before building:

```bash
# Option A: convert the upstream SVG with ImageMagick
convert -background none -resize 512x512 \
    ../WebApp/public/favicon.svg icon.png

# Option B: provide your own 512×512 PNG named icon.png
```

### Build tools

```bash
./prepare.sh
```

This installs Docker, Docker Buildx, Rust/Cargo, start-sdk, and yq on Debian/Ubuntu.

## Building

```bash
# Universal package (arm64 + amd64)
make

# arm64 only (Raspberry Pi, most Start9 devices)
make arm

# x86_64 only
make x86
```

This produces `btc-tracker.s9pk`.

## Verifying

```bash
make verify
```

## Testing on StartOS

1. Copy `btc-tracker.s9pk` to your StartOS device (or use `make install`)
2. In the StartOS UI go to **System → Sideload a Service**
3. Upload `btc-tracker.s9pk` and click **Install**
4. Start the service and wait for the health check to pass
5. Click **Launch UI**

## How It Works

The wrapper `Dockerfile` extends `thewilqq/btc-tracker:stable` from Docker Hub and adds:

- `/docker_entrypoint.sh` — sets `DATABASE_URL`, `NEXTAUTH_SECRET`, and `NEXTAUTH_URL` before handing off to the upstream entrypoint
- `/usr/local/bin/check-web.sh` — lightweight health check that queries `/api/health`

**Secret persistence:** `NEXTAUTH_SECRET` is generated on first boot and written to `/app/data/.nextauth_secret` inside the persistent volume so it survives restarts and upgrades.

**NEXTAUTH_URL:** If Start9 provides a `TOR_ADDRESS` environment variable the URL is set to `http://$TOR_ADDRESS`. Otherwise it defaults to `http://localhost:3000`.

## Updating

1. Update `version` in `manifest.yaml` to match the new upstream release
2. Update the `release-notes` section
3. Run `make clean && make`

## Resources

- [Start9 Packaging Docs](https://docs.start9.com/0.3.5.x/developer-docs/packaging.html)
- [Start9 Manifest Spec](https://docs.start9.com/0.3.5.x/developer-docs/specification/manifest)
- [BTC Tracker Repository](https://github.com/wilqq-the/BTC-Tracker)
- [Docker Hub Image](https://hub.docker.com/r/thewilqq/btc-tracker)
