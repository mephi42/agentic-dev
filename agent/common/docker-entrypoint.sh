#!/bin/sh
set -e -u -x
if ent=$(getent passwd "$HOST_UID"); then
    userdel "$(echo "$ent" | cut -d: -f1)"
fi
if ent=$(getent group "$HOST_GID"); then
    groupdel "$(echo "$ent" | cut -d: -f1)"
fi
groupadd -g "$HOST_GID" group
useradd -g "$HOST_GID" -m -s /bin/bash -u "$HOST_UID" user
for gid in ${HOST_GIDS:-}; do
    getent group "$gid" >/dev/null || groupadd -g "$gid" "group-$gid"
    usermod -a -G "$gid" user
done
# Not --global: agent-sandbox runs share ~, and each may have its own identity.
# -C /: a submodule workdir has a .git file pointing outside the container.
if [ -n "${GIT_USER_NAME:-}" ]; then
    git -C / config --system user.name "$GIT_USER_NAME"
fi
if [ -n "${GIT_USER_EMAIL:-}" ]; then
    git -C / config --system user.email "$GIT_USER_EMAIL"
fi
exec setpriv --reuid=user --regid=group --init-groups --inh-caps=-all \
         env HOME=/home/user PATH="/home/user/.local/bin:$PATH" \
         /docker-entrypoint-user.sh "$@"
