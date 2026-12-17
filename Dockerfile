FROM alpine:3.22

# Pinned package versions, so the dump clients can never silently drift away
# from the servers we back up:
#   mariadb-client 11.4.13  -> MariaDB 11.4 LTS server
#   postgresql15-client 15.19 -> PostgreSQL 15 server
# pg_dump refuses to dump a server older than itself, so the major version must
# stay explicit here (bare "postgresql-client" resolves to PG 17 on 3.22).
# Alpine 3.23+ drops postgresql15-client entirely: do not bump the base image
# unless the database server is upgraded too.
RUN apk add --no-cache \
  mariadb-client~11.4 \
  postgresql15-client~15 \
  borgbackup \
  openssh-client \
  redis

COPY create-backup /etc/periodic/daily
RUN chmod +x /etc/periodic/daily/create-backup

RUN mkdir /root/.ssh && chmod 0700 /root/.ssh

RUN ln -sf /dev/stdout /var/log/borgbackup.log

CMD ["busybox", "crond", "-f", "-l", "0", "-L", "/var/log/crond.log"]
