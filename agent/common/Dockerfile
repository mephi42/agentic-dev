ARG BASE_IMAGE=scratch
FROM ${BASE_IMAGE}
ARG RUST_VERSION=
RUN --mount=type=bind,from=dev-install,source=rust.sh,target=/tmp/rust.sh \
    /tmp/rust.sh "$RUST_VERSION"
RUN --mount=type=bind,source=packages.txt,target=/tmp/packages.txt \
    --mount=type=bind,source=packages-localhost.txt,target=/tmp/localhost.txt \
    apt-get update && \
    cat /tmp/packages.txt /tmp/localhost.txt | xargs apt-get install -y
RUN --mount=type=bind,source=pip-packages-localhost.txt,target=/tmp/pip-packages.txt \
    --mount=type=bind,from=dev-install,source=pip.sh,target=/tmp/pip.sh \
    /tmp/pip.sh /tmp/pip-packages.txt
COPY docker-entrypoint.sh /docker-entrypoint.sh
COPY docker-entrypoint-user.sh /docker-entrypoint-user.sh
ENV LANG=C.UTF-8
ENTRYPOINT ["/docker-entrypoint.sh"]
CMD ["/bin/bash"]
