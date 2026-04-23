FROM discourse/base:release-stable

ARG VZEKC_VERLOSUNG_REF=main
ARG VZEKC_MAP_REF=main
ARG DOCKER_MANAGER_REF=main

ENV RAILS_ENV=production \
    DISCOURSE_SERVE_STATIC_ASSETS=true

# Discourse stable is already checked out at /var/www/discourse by the
# base image; we layer our plugins on top. Bundling extra plugins
# requires re-running bundle install + asset precompile so any plugin
# gems and JS assets land in the image.
WORKDIR /var/www/discourse

# Without this, the runtime entrypoint that re-runs `bundle install`
# (or anything else touching git) trips on git's "dubious ownership"
# check because the working tree was created by a different user.
RUN git config --global --add safe.directory /var/www/discourse

RUN git clone --branch "${DOCKER_MANAGER_REF}" --depth 1 \
        https://github.com/discourse/docker_manager.git plugins/docker_manager && \
    git clone --branch "${VZEKC_VERLOSUNG_REF}" --depth 1 \
        https://github.com/vzekc/vzekc-verlosung.git plugins/vzekc-verlosung && \
    git clone --branch "${VZEKC_MAP_REF}" --depth 1 \
        https://github.com/vzekc/vzekc-map.git plugins/vzekc-map

# Re-bundle picks up any plugin Gemfile entries.
RUN bundle install --jobs 4 --retry 3

# Precompile assets so the running pod doesn't have to. Skip if the
# plugins introduce JS/CSS that's already covered by the base image
# (no harm done — precompile is idempotent).
RUN SKIP_EMBER_CLI_COMPILE=0 bundle exec rake assets:precompile

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 3000

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
