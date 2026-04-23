#!/usr/bin/env bash
set -euo pipefail

cd /var/www/discourse

role="${DISCOURSE_ROLE:-web}"

case "$role" in
  web)
    # Migrations run on every web pod start. They're idempotent and
    # cheap when there's nothing to do; on a fresh deploy after an
    # image bump they apply any new schema.
    bundle exec rake db:migrate
    # Precompile here rather than at image build time: Discourse needs
    # Redis to resolve secret_key_base before any rake task can boot
    # the Rails environment, and the build environment has no Redis.
    # On steady-state restarts this is mostly a no-op (asset cache hits).
    bundle exec rake assets:precompile
    exec bundle exec unicorn -c config/unicorn.conf.rb
    ;;
  sidekiq)
    exec bundle exec sidekiq -q critical -q default -q low -q ultra_low
    ;;
  migrate)
    exec bundle exec rake db:migrate
    ;;
  *)
    echo "Unknown DISCOURSE_ROLE: $role" >&2
    exit 1
    ;;
esac
