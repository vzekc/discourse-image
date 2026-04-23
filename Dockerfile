FROM discourse/base:release

ARG DISCOURSE_REF=stable
ARG VZEKC_VERLOSUNG_REF=main
ARG VZEKC_MAP_REF=main
ARG DOCKER_MANAGER_REF=main

ENV RAILS_ENV=production \
    DISCOURSE_SERVE_STATIC_ASSETS=true

WORKDIR /var/www/discourse

RUN git clone --branch "${DISCOURSE_REF}" --depth 1 \
        https://github.com/discourse/discourse.git . && \
    git clone --branch "${DOCKER_MANAGER_REF}" --depth 1 \
        https://github.com/discourse/docker_manager.git plugins/docker_manager && \
    git clone --branch "${VZEKC_VERLOSUNG_REF}" --depth 1 \
        https://github.com/vzekc/vzekc-verlosung.git plugins/vzekc-verlosung && \
    git clone --branch "${VZEKC_MAP_REF}" --depth 1 \
        https://github.com/vzekc/vzekc-map.git plugins/vzekc-map

RUN bundle config set --local deployment true && \
    bundle config set --local without 'development test' && \
    bundle install --jobs 4 --retry 3

RUN yarn install --production --frozen-lockfile

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

EXPOSE 3000

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
