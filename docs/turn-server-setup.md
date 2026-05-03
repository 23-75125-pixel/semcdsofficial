# TURN Server Setup

This project already supports TURN credentials through:

- `WEBRTC_STUN_URLS`
- `WEBRTC_TURN_URLS`
- `WEBRTC_TURN_USERNAME`
- `WEBRTC_TURN_CREDENTIAL`
- `WEBRTC_FORCE_RELAY`

## Important

- If your Flask app runs on Render, do not try to host public TURN on the same web service.
- Run coturn on a separate public VM or use a managed TURN provider.
- The simplest reliable path is a small Ubuntu VM with a public IPv4 address and a DNS name such as `turn.example.com`.

## Ports To Open

Open these ports on the TURN host firewall and cloud security group:

- `3478/tcp`
- `3478/udp`
- `49160-49200/udp`

Optional only if you also configure TLS certificates in coturn:

- `5349/tcp`
- `5349/udp`

## Option A: Docker On A Small VM

1. Copy `deploy/coturn/turnserver.conf.example` to `deploy/coturn/turnserver.conf`.
2. Edit these values in `turnserver.conf`:
   - `realm=turn.example.com`
   - `server-name=turn.example.com`
   - `user=semcds:replace_with_a_strong_password`
3. On the VM, copy the whole `deploy/coturn/` folder there.
4. Start coturn:

```bash
cd deploy/coturn
docker compose up -d
```

5. Point your app to that TURN host:

```env
WEBRTC_STUN_URLS=stun:turn.example.com:3478
WEBRTC_TURN_URLS=turn:turn.example.com:3478?transport=udp,turn:turn.example.com:3478?transport=tcp
WEBRTC_TURN_USERNAME=semcds
WEBRTC_TURN_CREDENTIAL=replace_with_a_strong_password
WEBRTC_FORCE_RELAY=1
```

6. Restart or redeploy the Flask app after saving those values.

## Option B: Package Install On Ubuntu

1. SSH into the VM.
2. Install coturn:

```bash
sudo apt update
sudo apt install -y coturn
```

3. Copy `deploy/coturn/turnserver.conf.example` to `/etc/turnserver.conf`.
4. Edit the same `realm`, `server-name`, and `user` values.
5. Enable and restart the service:

```bash
sudo systemctl enable coturn
sudo systemctl restart coturn
sudo systemctl status coturn
```

6. Use the same app environment variables shown above.

## Optional: Add TLS Later

If you want `turns:` on port `5349`, you also need certificate files in coturn.

Example additions to the coturn config:

```ini
tls-listening-port=5349
cert=/etc/letsencrypt/live/turn.example.com/fullchain.pem
pkey=/etc/letsencrypt/live/turn.example.com/privkey.pem
```

Then your app can include:

```env
WEBRTC_TURN_URLS=turn:turn.example.com:3478?transport=udp,turn:turn.example.com:3478?transport=tcp,turns:turn.example.com:5349?transport=tcp
```

## Notes

- `WEBRTC_FORCE_RELAY=1` is useful when students and instructors are often on different networks.
- The example config keeps one static TURN username/password because that matches the current app setup.
- If you later want stronger security, the next upgrade would be time-limited TURN credentials.
