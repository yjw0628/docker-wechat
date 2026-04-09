# WeChat WebVNC Container

一个微信容器
docker hub上其他容器都有点问题, 所以自己编译了一个
linuxserver/weixin 的中文输入法有问题
其他要么启动不了,要么没更新
所以自己编译了一个

基于以下组件构建的单应用容器：

- Ubuntu 24.04
- KasmVNC
- Openbox
- WeChat Linux

容器内默认用户为 `wx`，主目录为 `/config`，整体设计接近 `linuxserver` 风格。

## 文件说明

当前目录下关键文件：

- `[Dockerfile](/vol1/1000/docker-compose/wechat/Dockerfile)`：镜像构建文件
- `[docker-compose.yml](/vol1/1000/docker-compose/wechat/docker-compose.yml)`：Compose 启动配置
- `[entrypoint.sh](/vol1/1000/docker-compose/wechat/entrypoint.sh)`：容器启动初始化逻辑
- `[kasmvnc.yaml](/vol1/1000/docker-compose/wechat/kasmvnc.yaml)`：固定 KasmVNC 配置
- `[xstartup.sh](/vol1/1000/docker-compose/wechat/xstartup.sh)`：KasmVNC/Openbox 会话启动脚本
- `[openbox-autostart](/vol1/1000/docker-compose/wechat/openbox-autostart)`：Openbox 自启动项
- `[openbox-menu.xml](/vol1/1000/docker-compose/wechat/openbox-menu.xml)`：右键菜单配置
- `noVNC/dist/`：自定义 WebUI 构建产物，会在构建镜像时覆盖 `/usr/share/kasmvnc/www`
- `WeChatLinux_x86_64.deb`：微信安装包
- `kasmvncserver_noble_1.4.0_amd64.deb`：KasmVNC 安装包

## 快速启动

使用 Compose：

```bash
docker compose up -d --build
```

停止：

```bash
docker compose down
```

启动后通过浏览器访问：

```text
http://<宿主机IP>:57601
```

默认 WebVNC 密码：

```text
passwd
```

## 手动构建和运行

构建镜像：

```bash
docker build -t wechat-webvnc:test .
```

运行容器：

```bash
docker run -d \
  --name wechat \
  -p 6901:6901 \
  -e PUID=1000 \
  -e PGID=1000 \
  -e VNC_PW=passwd \
  -v "$(pwd)/config:/config" \
  yjw0628/wechat:lasest
```

## 参数说明

支持的环境变量：

| 变量名 | 默认值 | 说明 |
| --- | --- | --- |
| `PUID` | `1000` | 容器内 `wx` 用户 UID |
| `PGID` | `1000` | 容器内 `wx` 用户 GID |
| `VNC_PW` | `passwd` | WebVNC 登录密码 |
| `VNC_USER` | `user` | WebVNC 登录用户名 |

## 数据目录

推荐挂载：

```text
./config:/config
```

`/config` 中会保存：

- WeChat 用户数据
- KasmVNC 配置
- Openbox 用户配置
- `.Xauthority`

## 当前行为

- 容器启动后自动启动 Openbox 会话
- Openbox 自动拉起 WeChat
- 右键菜单只保留 `WeChat`
- Openbox 工作区数量固定为 `1`，滚轮不会切换工作区
- KasmVNC 当前按 HTTP 方式提供访问，不强制 HTTPS
- 镜像构建时会使用本地 `noVNC/dist` 覆盖 KasmVNC 自带 WebUI

## 常用命令

查看日志：

```bash
docker logs wechat-webvnc
```

进入容器：

```bash
docker exec -it wechat-webvnc bash
```

查看 Compose 最终配置：

```bash
docker compose config
```

## 注意事项

- 修改 `Dockerfile`、脚本或静态配置文件后，需要重新构建镜像：

```bash
docker compose up -d --build
```

- 这个项目依赖当前目录下已有的两个本地安装包：
  - `WeChatLinux_x86_64.deb`
  - `kasmvncserver_noble_1.4.0_amd64.deb`

- 如果你已有旧数据目录从 `/home/app` 方案迁移过来，需要手动把旧数据移动到 `./config`。
