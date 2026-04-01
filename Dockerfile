FROM debian:bullseye

ARG MPLC_VERSION=latest

ARG MPL_BUILD_SYSTEM_COMMIT=develop
ARG MPL_FILESYSTEM_COMMIT=develop
ARG MPL_SL_COMMIT=master
ARG MPL_UTILS_COMMIT=develop

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        ca-certificates \
        clang \
        coreutils \
        dos2unix \
        git \
        openssh-client \
        jq \
        curl \
        wget && \
    rm -rf /var/lib/apt/lists/*

ENV MPL_LIBS_PATH=/opt/mpl-libs
ENV MPL_DIR=/opt/.mpl_cache
ENV MPL_BIN_PATH=/usr/local/bin

RUN mkdir -p ${MPL_LIBS_PATH}
RUN mkdir -p ${MPL_DIR}

RUN --mount=type=secret,id=gitea_token \
    GITEA_TOKEN=$(cat /run/secrets/gitea_token) && \
    echo "https://git:${GITEA_TOKEN}@gitea.gravilink.org" > ~/.git-credentials && \
    git config --global credential.helper store

WORKDIR /usr/local/bin
RUN MPLC_URL=$(if [ "$MPLC_VERSION" = "latest" ]; then echo "https://github.com/Matway/mpl-c/releases/latest/download/mplc"; else echo "https://github.com/Matway/mpl-c/releases/download/${MPLC_VERSION}/mplc"; fi) && \
    wget -q "$MPLC_URL" -O mplc && \
    chmod +x ./mplc

WORKDIR ${MPL_LIBS_PATH}
RUN git clone "https://github.com/Matway/mpl-sl.git" \
    --depth 1 \
    --branch ${MPL_SL_COMMIT}
RUN git clone "https://gitea.gravilink.org/Common/mpl-utils.git" \
    --depth 1 \
    --branch ${MPL_UTILS_COMMIT}
RUN git clone "https://gitea.gravilink.org/Common/mpl-filesystem.git" \
    --depth 1 \
    --branch ${MPL_FILESYSTEM_COMMIT}
RUN git clone "https://gitea.gravilink.org/Tools/tiny.git" \
    --depth 1 \
    --branch ${MPL_BUILD_SYSTEM_COMMIT}
RUN git clone "https://gitea.gravilink.org/Tools/llcache.git" \
    --depth 1
RUN git clone "https://gitea.gravilink.org/Tools/mpl-project-template.git" \
    --depth 1

RUN --mount=type=secret,id=gitea_token \
    GITEA_TOKEN=$(cat /run/secrets/gitea_token) && \
    ARCH=$(uname -m) && \
    TAG=$(curl -s -H "Authorization: token ${GITEA_TOKEN}" "https://gitea.gravilink.org/api/v1/repos/Tools/tiny/releases/latest" | \
          grep -o '"tag_name":"[^"]*"' | \
          cut -d'"' -f4) && \
    ASSET_URL="https://gitea.gravilink.org/Tools/tiny/releases/download/${TAG}/tiny-linux-${ARCH}" && \
    curl -sL "${ASSET_URL}" -H "Authorization: token ${GITEA_TOKEN}" -o ${MPL_BIN_PATH}/tiny && \
    chmod +x ${MPL_BIN_PATH}/tiny

RUN cd ${MPL_LIBS_PATH}/llcache tiny build && \
    ln -s ${MPL_LIBS_PATH}/llcache/output/llcache ${MPL_BIN_PATH}/llcache

WORKDIR ${MPL_LIBS_PATH}/mpl-project-template
