FROM hasura/graphql-engine:v2.51.11.cli-migrations-v3

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y --no-install-recommends postgresql-common ca-certificates && \
    /usr/share/postgresql-common/pgdg/apt.postgresql.org.sh -y && \
    apt-get install -y postgresql-client-18 postgresql-18-postgis-3 postgresql-contrib postgresql-18-postgis-3-scripts && \
    apt-get autoremove -y && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

COPY ./migrations /hasura-migrations
COPY ./metadata /hasura-metadata
