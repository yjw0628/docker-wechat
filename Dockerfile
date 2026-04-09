FROM ubuntu:24.04

ARG DEBIAN_FRONTEND=noninteractive

ENV HOME=/config \
    USER=wx

RUN sed -i 's|http://archive.ubuntu.com/ubuntu/|http://mirrors.aliyun.com/ubuntu/|g; s|http://security.ubuntu.com/ubuntu/|http://mirrors.aliyun.com/ubuntu/|g' /etc/apt/sources.list.d/ubuntu.sources

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    dbus-x11 \
    desktop-file-utils \
    fonts-noto-cjk \
    gosu \
    libasound2t64 \
    libatomic1 \
    libdbus-1-3 \
    libegl1 \
    libfontconfig1 \
    libgbm1 \
    libgl1 \
    libglib2.0-0 \
    libgtk-3-0 \
    libnss3 \
    libpulse0 \
    libx11-xcb1 \
    libxcb-glx0 \
    libxcb-icccm4 \
    libxcb-image0 \
    libxcb-keysyms1 \
    libxcb-randr0 \
    libxcb-render-util0 \
    libxcb-render0 \
    libxcb-shape0 \
    libxcb-shm0 \
    libxcb-sync1 \
    libxcb-xfixes0 \
    libxcb-xkb1 \
    libxcomposite1 \
    libxdamage1 \
    libxfixes3 \
    libxkbcommon-x11-0 \
    libxkbcommon0 \
    libxrandr2 \
    libxrender1 \
    libxss1 \
    libxtst6 \
    locales \
    openbox \
    psmisc \
    python3 \
    python3-websockify \
    ssl-cert \
    wmctrl \
    x11-xserver-utils \
    xauth \
    xdg-utils \
    && locale-gen en_US.UTF-8 zh_CN.UTF-8 \
    && update-ca-certificates

ENV LANG=zh_CN.UTF-8 \
    LANGUAGE=zh_CN:zh:en_US:en \
    LC_ALL=zh_CN.UTF-8 \
    TZ=Asia/Shanghai

COPY kasmvncserver_noble_1.4.0_amd64.deb /tmp/kasmvncserver_noble_1.4.0_amd64.deb

RUN apt-get install -y --no-install-recommends /tmp/kasmvncserver_noble_1.4.0_amd64.deb \
    && rm -f /tmp/kasmvncserver_noble_1.4.0_amd64.deb

RUN rm -rf /usr/share/kasmvnc/www \
    && mkdir -p /usr/share/kasmvnc/www

COPY noVNC/dist/ /usr/share/kasmvnc/www/

COPY WeChatLinux_x86_64.deb /tmp/WeChatLinux_x86_64.deb

RUN apt-get install -y --no-install-recommends /tmp/WeChatLinux_x86_64.deb \
    && rm -f /tmp/WeChatLinux_x86_64.deb

RUN useradd -d /config -s /bin/bash wx \
    && usermod -aG audio,video,ssl-cert wx \
    && mkdir -p /config/.vnc /config/.config/openbox /config/.config/wechat-container \
    && chown -R wx:wx /config

COPY entrypoint.sh /usr/local/bin/entrypoint.sh
COPY kasmvnc.yaml /usr/local/share/wechat-container/kasmvnc.yaml
COPY openbox-autostart /usr/local/share/wechat-container/openbox-autostart
COPY openbox-menu.xml /usr/local/share/wechat-container/openbox-menu.xml
COPY weixin-logo.png /usr/local/share/wechat-container/weixin-logo.png
COPY xstartup.sh /usr/local/bin/xstartup.sh

RUN chmod 0755 /usr/local/bin/entrypoint.sh /usr/local/bin/xstartup.sh /usr/local/share/wechat-container/openbox-autostart

WORKDIR /config

EXPOSE 6901

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
