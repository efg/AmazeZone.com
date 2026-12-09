# AMAZEZONE.COM

This guide provides instructions to setup the Amazezone application using Docker.

## Prerequisites:
1. VSCode
2. Git
3. Docker
    - Windows users install Docker Desktop
4. Clone this repo

## Getting up and running

### Open VSCode and clone this repo

- CTRL + SHIFT + P will open the VSCode command palette
- Type Git: Clone in the palette window
- Press enter to select it and then paste the git url for the repo
- You will be asked to save the repo to a local directory
- After selecting the repository destination, you can have it open in the current window or a new window of VSCode

### Ensure that Docker is running

>NOTE:
>
>Windows users can run the `BuildTools/scripts/install_docker.ps1` script which will ensure that it's installed and is running. Full script details: [BuildTools/README.md](BuildTools/README.md)

### Configure the environment

Open this project in VSCode

Copy BuildTools/example.env to BuildTools/.env (step-by-step instructions: [BuildTools/README.md](BuildTools/README.md))

You should not need to change these settings. Note that `.env` only holds Node/coverage flags; the OS and Ruby versions are set as Docker build args in `BuildTools/ruby/dockerfile` (`RUBY_VERSION`, `RUBY_OS`), not in `.env`.

### Launch the docker compose stack

Open your terminal in VSCode,  CTRL + SHIFT + `

>NOTE: Windows powershell users can use the `BuildTools/scripts/compose_project.ps1` script (full options: [BuildTools/README.md](BuildTools/README.md))

```pwsh
docker compose -f BuildTools/docker-compose.yml up -d
```

The docker compose stack will run the rails server on port 3004.  You can access it on [http://localhost:3004](http://localhost:3004)

> NOTE:
> 
> The container entrypoint creates the database if it is missing, then runs migrations and seeds, so the SQLite file under `db/` (repo root) gets generated when the container starts up.
> 
> If a sqlite3 file already exists when doing docker compose up -d or stopping/starting the container it will not overwrite the development.sqlite3 file

#### To get a fresh sqlite3 file:

- using the command line
  ```pwsh
  docker exec -it amazezone /bin/bash -c "rm /app/db/development.sqlite3; rails db:migrate"
  ```
- using vscode/docker:
  - in vscode navigate to db (repo root)
  - delete the development.sqlite3 file
  - restart the docker container called amazezone
    - this can be done via docker desktop using the restart icon
    - via the command line
      ```pwsh
      docker compose -f BuildTools/docker-compose.yml restart ruby
      ```

In case of any issues, don't hesitate to post on Piazza for assistance, or open an issue on GitHub

> NOTE:
> 
> Alternative instructions can be found on the [Google Drive](https://docs.google.com/document/d/1hsa23-vL33alJoUZcxoniq_zXaVrPfQ_oiu-M-2Pdx8/edit?tab=t.0#heading=h.ra1gu0kdz5ut)


## Adding gems

You do NOT need Ruby or Bundler on your host machine — the container installs the gems for you. The entrypoint (`BuildTools/ruby/entrypoint.sh`) re-syncs `Gemfile.lock` and runs `bundle install` on every container start, installing into the persisted `gem_cache` volume.

1. Add the gem to the `Gemfile` (repo root).
   - Pin the version with `~>` to match the existing convention (e.g. `gem 'my_gem', '~> 2.5'`).
   - Gems used only for development/testing go under `group :development, :test` (or `group :test`), like `byebug` / `solargraph`.
   - Gems with native extensions (e.g. `sqlite3`, `nokogiri`) may need a C library installed in `BuildTools/ruby/dockerfile` (see `libsqlite3-dev` for the sqlite3 gem).

2. Apply the change. Pick one:
   - **Restart the stack** (fastest — installs the gem into the `gem_cache` volume, does not touch the built image):

     ```pwsh
     docker compose -f BuildTools/docker-compose.yml restart ruby
     ```

   - **Rebuild the image** (bakes the gem into the image; use for fresh environments or VCL):

     ```pwsh
     .\BuildTools\scripts\compose_project.ps1 -Start -Build
     ```

     This is equivalent to `docker compose -f BuildTools/docker-compose.yml up -d --build`. Note: a plain `up -d` does NOT rebuild an existing image.

3. Verify the gem was installed:

   ```pwsh
   docker compose -f BuildTools/docker-compose.yml logs ruby
   # or
   docker exec -it amazezone bundle list | Select-String my_gem
   ```

Notes:
- `Gemfile.lock` is committed to the repo and is re-synced automatically by the entrypoint on restart, so the new gem will appear in it.
- Restarting runs the full entrypoint (bundle sync → `db:migrate` → `db:seed` → server), so it is the canonical "apply my change" action.
- If you previously stopped with `-RemoveVolumes`, the gems must be reinstalled on the next start (the `gem_cache` volume is gone).