<!-- markdownlint-disable-next-line -->
![marketing_assets_banner](https://github.com/user-attachments/assets/b8b4ae5c-06bb-46a7-8d94-903a04595036)
[![GitHub License](https://img.shields.io/github/license/indifferentbroccoli/rimworld-together-server-docker?style=for-the-badge&color=6aa84f)](https://https://github.com/indifferentbroccoli/rimworld-together-server-docker/blob/main/LICENSE)
[![GitHub Release](https://img.shields.io/github/v/release/indifferentbroccoli/rimworld-together-server-docker?style=for-the-badge&color=6aa84f)](https://https://github.com/indifferentbroccoli/rimworld-together-server-docker/releases)
[![GitHub Repo stars](https://img.shields.io/github/stars/indifferentbroccoli/rimworld-together-server-docker?style=for-the-badge&color=6aa84f)](https://https://github.com/indifferentbroccoli/rimworld-together-server-docker)
[![Discord](https://img.shields.io/discord/798321161082896395?style=for-the-badge&label=Discord&labelColor=5865F2&color=6aa84f)](https://discord.gg/indifferentbroccoli)
[![Docker Pulls](https://img.shields.io/docker/pulls/indifferentbroccoli/rimworld-together-server-docker?style=for-the-badge&color=6aa84f)](https://hub.docker.com/r/indifferentbroccoli/rimworld-together-server-docker)

Game server hosting

Fast RAM, high-speed internet

Eat lag for breakfast

[Try our Rimworld Together Server hosting free for 2 days!](https://indifferentbroccoli.com/rimworld-together-server-hosting)

# Rimworld Together Server Docker

> [!IMPORTANT]
> Using Docker Desktop with WSL2 on Windows will result in a very slow download!

## Server Requirements

| Resource | Minimum | Recommended                             |
|----------|---------|-----------------------------------------|
| CPU      | 2 cores | 4+ cores                                |
| RAM      | 2GB     | Recommend over 8GB for stable operation with many mods |
| Storage  | 5GB     | 5GB                                    |

## How to use

Copy the .env.example file to a new file called .env file. Then use either `docker compose` or `docker run`

### Docker compose

Starting the server with Docker Compose:

```yaml
services:
  rimworld-together:
    image: indifferentbroccoli/rimworld-together-server-docker
    stdin_open: true
    tty: true
    stop_grace_period: 45s
    restart: unless-stopped
    container_name: rimworld-together
    ports:
      - 25555:25555
    env_file:
      - .env.example
    volumes:
      - ./server-data:/rimworld

```

Then run:

```bash
docker-compose up -d
```

### Docker Run

```bash
docker run -dit \
    --restart unless-stopped \
    --name rimworld-together \
    --stop-timeout 45 \
    -p 25555:25555 \
    --env-file .env.example \
    -v ./server-data:/rimworld \
    indifferentbroccoli/rimworld-together-server-docker
```

## Environment Variables

The following environment variables control server behavior:

| Variable                                          | Default                                                                                       | Info                                                                                                                                                |
|---------------------------------------------------|-----------------------------------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------|
| SERVER_NAME                                         | Indifferent Broccoli Rimworld-Together Server                                                                                      | Server name in the server browser when public.                                                                                                                      |
| SERVER_PASSWORD                                                    | CHANGEME                                                                                                                          | Optional: Adds a password to the server.                                                                                                                                                                     |
| MAX_PLAYERS                                       | 2                                                                                             | Number of players that can join the server.                                                                         | 
| ENABLE_SERVER_BROWSER                                      | false                                                                                             | Number of backups that will be kept on the system.                                                                                                  | 
| RT_VERSION                                                           | latest                                                                                                  | Optional: Allows you to specify the github release like `26.11.21.1`                                                                                                                                                       |
| UPDATE_ON_START                                                                     | false                                                                                                        | Optional: Will automatically install the latest version on startup if set true.                                                                                                                                                                                                                            |

## Configuration Files

Server configurations are typically done within the game by an admin user, but can be edited directly in the configuration files while the server is off. 

These files are stored in your `server-data` volume (`./server-data` on the host), under `Configs/`. They persist across container restarts and can be edited directly while the server is stopped.

> [!IMPORTANT]
> Configurations are overwritten on server shutdown. 

## Developer information

### Building the image

You can build the image from the Dockerfile using the following command:

```bash
docker build -t indifferentbroccoli/rimworld-together-server-docker .
```

## Support

For issues and questions:
* GitHub Issues: [Report an issue](https://github.com/indifferentbroccoli/rimworld-together-server-docker/issues)
* Game Server Hosting: [indifferentbroccoli.com](https://indifferentbroccoli.com)
-->
