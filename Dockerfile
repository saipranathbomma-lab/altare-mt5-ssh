FROM lanzara/lxde-metatrader5:latest

USER root
RUN apt-get update \
 && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends openssh-server \
 && rm -rf /var/lib/apt/lists/* \
 && mkdir -p /run/sshd /etc/ssh/sshd_config.d \
 && mv /usr/local/bin/entrypoint.sh /usr/local/bin/mt5-entrypoint-original.sh

COPY entrypoint-ssh.sh /usr/local/bin/entrypoint.sh
COPY altare-mt5-ssh/scripts/mt5-start altare-mt5-ssh/scripts/mt5-stop altare-mt5-ssh/scripts/mt5-status altare-mt5-ssh/scripts/mt5-logs /usr/local/bin/C

RUN chmod 0755 /usr/local/bin/entrypoint.sh \
 /usr/local/bin/mt5-start /usr/local/bin/mt5-stop \
 /usr/local/bin/mt5-status /usr/local/bin/mt5-logs

EXPOSE 3389 28006

# Inherits upstream tini entrypoint and healthcheck CMD.
