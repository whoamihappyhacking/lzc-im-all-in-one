# The 0.0.16 release image includes the Lazycat keyboard, clipboard and desktop integration.
FROM registry.lazycat.cloud/lzc-im-all-in-one:0.3.27

USER root

RUN set -eux; \
    temp_dir="$(mktemp -d)"; \
    chmod 755 "$temp_dir"; \
    if ! curl --fail --silent --show-error --location --connect-timeout 15 --max-time 180 \
        --output "$temp_dir/wechat.deb" \
        https://dldir1v6.qq.com/weixin/Universal/Linux/WeChatLinux_x86_64.deb \
        || ! echo "d5b21c6e21186a58b2c2fd41712a4ef90f9452735931a6b8500e85c5b0913b0b  $temp_dir/wechat.deb" | sha256sum --check; then \
        curl --fail --silent --show-error --location --connect-timeout 15 --max-time 180 \
            --output "$temp_dir/wechat.deb" \
            https://github.com/Sky-Children/wechat-linux-versions/releases/download/v4.1.13.29-x86_64/WeChatLinux_x86_64.deb; \
    fi; \
    if ! curl --fail --silent --show-error --location --connect-timeout 15 --max-time 180 \
        --output "$temp_dir/qq.deb" \
        https://qqdl.gtimg.cn/qqfile/QQNTV2/9.9.38/release/94678ac2/QQ_3.2.36_261202_amd64_01.deb; then \
        curl --fail --silent --show-error --location --connect-timeout 15 --max-time 180 \
            --output "$temp_dir/qq.deb" \
            https://github.com/a1515333102/QQ-Releases/releases/download/9.9.38%2B3.2.36/QQ_3.2.36_261202_amd64_01.deb; \
    fi; \
    echo "d5b21c6e21186a58b2c2fd41712a4ef90f9452735931a6b8500e85c5b0913b0b  $temp_dir/wechat.deb" | sha256sum --check; \
    echo "a294bfa86aa1c660734a061301ee3fe39b3349d707cd27f7bbaf0cb3d6621ec9  $temp_dir/qq.deb" | sha256sum --check; \
    printf '%s\n' 'deb https://security.debian.org/debian-security bookworm-security main' > "$temp_dir/security.list"; \
    set -- -o "Dir::Etc::sourcelist=$temp_dir/security.list" -o Dir::Etc::sourceparts=-; \
    apt-get "$@" update; \
    DEBIAN_FRONTEND=noninteractive apt-get "$@" install --yes --no-install-recommends \
        "$temp_dir/wechat.deb" "$temp_dir/qq.deb" firefox-esr firefox-esr-l10n-zh-cn; \
    apt-get clean; \
    rm -rf "$temp_dir" /var/lib/apt/lists/*

USER lazycat
