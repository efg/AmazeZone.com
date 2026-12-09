#!/usr/bin/env bash
set -eo pipefail

# include linux platform in Gemfile.lock to avoid "Your bundle only supports platforms" error when running on linux host
# re-syncs gemfile.lock in case of a possibly edited gemfile
bundle lock --add-platform x86_64-linux

# If the app volume's Gemfile.lock no longer matches the installed bundle
# (e.g. Gemfile/lock edited on the host), sync the installed gems to it.
# `bundle install` re-resolves when the
# lock changed and is a fast no-op otherwise.
bundle install

# Create the database if it doesn't exist, but don't fail if it does.
bundle exec rails db:create || true

# Run db migrations
rails db:migrate

# seed the db
rails db:seed

# launches container command
exec "$@"
