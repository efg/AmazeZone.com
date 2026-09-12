# Docker App Setup

Docker Compose setup for the Amazezone application (a Ruby on Rails app backed by SQLite).

Starts a single service `ruby`: this builds and runs the `amazezone` container that is the Rails server with the application code.

This document focuses on Windows users, but there are helper scripts for VCL that can also be used on Linux

## Prerequisites
- Internet access for the first image pulls

Windows Users:
- Windows 10/11 with PowerShell (the helper scripts target Windows)
- Docker Desktop with the WSL2 backend (install it with the script below if needed)

Mac/Linux Users:
- Install docker desktop or the docker cli, whichever you are more comfortable with

> NOTE: VCL Users
>
> VCL is Linux and there's documentation with how to get up and running with VCL and docker in the BuildTools/scripts/vcl directory

## Quick Start

1. **Install or start Docker Desktop** (no-op if already running):

   ```powershell
   .\BuildTools\scripts\install_docker.ps1
   ```

2. **Create `BuildTools\.env` in VS Code**:
   - In the Explorer, open `BuildTools/example.env`, then select all (Ctrl+A) and copy (Ctrl+C).
   - In the `BuildTools/` folder, right-click → *New File…*, name it `.env`, and paste (Ctrl+V).
   
3. **Build and start the stack**:

   ```powershell
   .\BuildTools\scripts\compose_project.ps1 -Start
   ```

4. **Open the AmazeZone app** in your browser: `http://localhost:3004`

5. **Stop the stack** when done:

   ```powershell
   .\BuildTools\scripts\compose_project.ps1 -Stop
   ```

## Docker Installation Script

`scripts\install_docker.ps1` — installs or starts Docker Desktop on Windows (WSL2 backend).

- Docker already running → prints a message and exits.
- Docker installed but stopped → prompts to start Docker Desktop (default: yes) and waits up to 5 minutes for the daemon.
- Docker not installed → must be run from an **elevated (Administrator)** prompt; enables the WSL feature if missing (reboot + re-run in that case), downloads the Docker Desktop installer to `%USERPROFILE%\Downloads`, and launches it.

```powershell
.\BuildTools\scripts\install_docker.ps1 [-DockerPath <path>] [-Help]
```

## Project Startup Script

`scripts\compose_project.ps1` — starts or stops the Docker Compose project (manages `BuildTools\docker-compose.yml` by default).

- `-Start` → `docker compose up -d`, then prints service status. The image is built automatically if it is missing, or always when `-Build` is passed.
- `-Build` → used with `-Start`: adds `--build` to the up command, forcing the image to be rebuilt (use this after changing `Gemfile`/`Gemfile.lock` or the dockerfile if you want the gems baked into the image).
- `-Stop` → `docker compose down --remove-orphans`; unless `-RemoveVolumes` / `-RemoveImages` are passed, it prompts about cleaning up volumes and images (default: no). `-RemoveVolumes` removes the project's named `gem_cache` volume (which holds the installed gems, so the next start reinstalls them); `-RemoveImages` removes the images, forcing a full rebuild the next start.
- `-ComposeFile <path>` → manage a different compose file.
- `-Cleanup` → reserved; no-op in the current implementation (cleanup is controlled by `-RemoveVolumes` / `-RemoveImages`).
- `-Help` → usage.

```powershell
.\BuildTools\scripts\compose_project.ps1 -Start
.\BuildTools\scripts\compose_project.ps1 -Start -Build
.\BuildTools\scripts\compose_project.ps1 -Stop
.\BuildTools\scripts\compose_project.ps1 -Stop -RemoveVolumes -RemoveImages
```

### Service overview

| Service | Container | Host port | Notes |
| --- | --- | --- | --- |
| ruby | `amazezone` | 3004 | image `amazezone:local`; repo root is bind-mounted at `/app`; `CMD` is `rails server -b 0.0.0.0 --port 3004` |

### Container behavior

- Entrypoint (`ruby/entrypoint.sh`) runs `bundle lock --add-platform x86_64-linux`, `bundle install`, `rails db:create`, `rails db:migrate`, and `rails db:seed` before starting the server — so the SQLite database under `db/` (repo root) is created and migrated automatically on first start.
- Healthcheck: `docker-compose.yml` probes `http://localhost:3004/healthz` (the `rails/health#show` endpoint from `config/routes.rb`) every 90 seconds.
