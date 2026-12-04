FROM scratch AS claude
ADD --chmod=755 \
    --checksum=sha256:e102f5752019657477a0f39f9c8eed2bab7bf99e6adbbe4be10f939a8990e282 \
    https://downloads.claude.ai/claude-code-releases/2.1.337/linux-x64/claude \
    /claude

FROM base
COPY --from=claude /claude /usr/bin/claude
ENV CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1
ARG REVIEW_PROMPTS_PROJECT=
RUN if [ -n "$REVIEW_PROMPTS_PROJECT" ]; then \
        git clone https://github.com/masoncl/review-prompts \
            /opt/review-prompts && \
        git -C /opt/review-prompts checkout --detach abdb03e8d690; \
    fi
