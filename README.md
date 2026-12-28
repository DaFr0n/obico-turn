# TURN relay for self-hosted Obico

<p align="center">
  <img src="assets/obico-turn-icon.png" alt="Coturn project icon" width="160">
</p>

[Coturn](https://github.com/coturn/coturn) as a container image for
[Obico](https://github.com/TheSpaghettiDetective/obico-server) on Unraid. It lets you
watch your printer's webcam from outside your home network.

**Image:** `ghcr.io/dafr0n/obico-turn:latest`

The image is **unmodified Coturn**. This repository adds the configuration that works with
Obico, an Unraid template, and tests that each Coturn update must pass before it is
published. It is an unofficial project, not affiliated with Coturn or Obico.

## Setup on Unraid

1. Create a secret with `sh generate-turn-secret.sh`.
2. Copy [`turnserver.conf.example`](turnserver.conf.example) to
   `/mnt/cache/appdata/obico-turn/turnserver.conf`. Fill in the secret, your public IP
   address and Unraid's IP address.
3. Install the [Unraid template](Obico-TURN.xml). It uses host networking.
4. In the Obico container, set `RELAY_HOST` to Unraid's IP address, `RELAY_PORT` to
   `3478` and `RELAY_SECRETS` to the same secret. This needs the
   [obico-ad5x](https://github.com/DaFr0n/obico-ad5x-unraid) image, because the standard
   Obico server only supports ports 80 and 443.
5. Forward these ports on your router to Unraid:

   ```text
   UDP and TCP 3478
   UDP 49160-49200
   ```

## Good to know

- If your public IP address changes, update `external-ip` and restart the container.
- Leave `verbose` off. It can write very large log files inside the container.
- Change the file in appdata, not the copy inside the container.

## Tags

- `latest`: built from `main`. Every Monday it is rebuilt if there is a new upstream
  image, which [`upstream.txt`](upstream.txt) records
- Dated versions, such as `4.19.2-20261228`: to stay on, or return to, a known version
- Branch names: test builds

Every image must pass [`test.sh`](test.sh) before it is published.

## Security

Never publish `turnserver.conf`: anyone with the secret can use your relay.

## Upstream projects, source and attribution

| Project | Used for | Licence |
|---|---|---|
| [Coturn](https://github.com/coturn/coturn) by the Coturn project | The TURN server and [base image](https://hub.docker.com/r/coturn/coturn), unmodified | BSD 3-Clause |
| [Obico Server](https://github.com/TheSpaghettiDetective/obico-server) by TheSpaghettiDetective | The server this relay is configured for. Not included | AGPL-3.0 |

Coturn is copyright (C) 2011, 2012, 2013 Citrix Systems and its
[contributors](https://github.com/coturn/coturn/blob/master/AUTHORS.md). Its licence is in
[LICENSE-COTURN](LICENSE-COTURN), and in the image at `/usr/share/licenses/coturn/`. The
image's labels record the exact upstream image it was built from.

**Icon:** the Coturn project's GitHub avatar. It is used here only to show what
this image is for, and does not mean that the project is official or endorsed.
