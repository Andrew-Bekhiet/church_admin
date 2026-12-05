# postgis/postgis publishes amd64 only; the official image is multi-arch and ships the PGDG apt repo.
# 18-trixie floats minor releases but holds Debian 13, whose glibc the collation versions are stored against.
FROM postgres:18-trixie

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        postgresql-18-postgis-3 \
        postgresql-18-postgis-3-scripts \
        postgresql-18-cron && \
    rm -rf /var/lib/apt/lists/*

ENV POSTGRES_DB="church_admin"
# Same C.UTF-8 ordering as the timescale-ha image, from the builtin provider so it carries no glibc collation version.
ENV POSTGRES_INITDB_ARGS="--locale-provider=builtin --locale=C.UTF-8"

COPY ./initdb.d/ /docker-entrypoint-initdb.d/
COPY ./scripts/ /opt/church-admin-db/
COPY --chown=postgres:postgres ./postgresql.conf /etc/postgresql/postgresql.conf

CMD [ "-c", "config_file=/etc/postgresql/postgresql.conf" ]
