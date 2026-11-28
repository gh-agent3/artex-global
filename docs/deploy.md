# Deploy to the droplet

One page, copy-paste. The droplet is a shared host (hermes services, ~33
containers) — never restart dockerd, only the artex container.

## Before you start

Check nobody else's cycle is running:

```sh
ssh vladb@188.166.81.194 "sudo -n docker ps --format '{{.Names}}\t{{.Image}}\t{{.Status}}' | grep artex-iso-artex"
```

If the image tag is newer than your HEAD, stop — someone deployed after you.
Coordinate before overwriting.

## Build

```sh
cd /home/user8/workfu/artex/fork
./build-image.sh /home/user8/workfu/artex/fork
TAG=$(docker images --format '{{.Tag}}' | grep -E "^$(git rev-parse --short HEAD)-" | head -1)
echo "tag: $TAG"
```

## Ship and switch

```sh
docker save "artex-local:$TAG" | gzip -1 | ssh vladb@188.166.81.194 "gunzip | sudo -n docker load"
ssh vladb@188.166.81.194 "sed -i 's|image: artex-local:.*|image: artex-local:'$TAG'|' /home/vladb/artex-stack/compose.yml && cd /home/vladb/artex-stack && sudo -n docker compose up -d artex"
```

## Verify

```sh
sleep 30
ssh vladb@188.166.81.194 "curl -s http://127.0.0.1:8787/api/health --max-time 30 | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d[\"version\"], d[\"commit_sha\"][:8])'"
```

The version string must match your commit. If it shows an older SHA, the
container did not restart — check `docker compose ps` and the compose file.

## Rollback

```sh
ssh vladb@188.166.81.194 "sed -i 's|image: artex-local:.*|image: artex-local:<previous-tag>|' /home/vladb/artex-stack/compose.yml && cd /home/vladb/artex-stack && sudo -n docker compose up -d artex"
```

Previous tags are listed by `docker images | grep artex-local` on the droplet.

## Cleanup

After a successful deploy, remove the old image on the droplet:

```sh
ssh vladb@188.166.81.194 "sudo -n docker rmi artex-local:<old-tag>"
```
