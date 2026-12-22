<p align="center"><img width="100%" src="assets/realm.svg" alt="Minecraft × Proxmox VE — Java and Bedrock in a VM or LXC"></p>

<p align="center"><a href="README.de.md">Deutsch</a> · <a href="https://timintech.github.io/minecraft-server-Proxmox/">Project site</a> · <a href="SERVER_COMMANDS.md">Server handbook</a> · <a href="https://github.com/TimInTech/minecraft-server-Proxmox/issues">Issues</a> · <a href="LICENSE">MIT</a></p>

# Your own Minecraft server on Proxmox

Build a world for your crew. These Bash scripts prepare **one edition per fresh Linux guest** and leave the first launch to you. Choose a VM for a separate kernel or an unprivileged LXC container (CT) for a lighter guest.

| | Java Edition | Bedrock Edition |
|---|---|---|
| Server | Paper 26.x · choose your version | Official Linux dedicated server · latest release |
| Best for | Java clients and Paper plugins | Bedrock clients with custom server support |
| Default connection | TCP 25565 | UDP 19132 (IPv4) · 19133 (IPv6) |
| Save location | `/opt/minecraft` | `/opt/minecraft-bedrock` |

> [!IMPORTANT]
> This guide follows the repository checkout. Older releases, including v3.0.0, use a different flow. Keep existing servers intact. Never run a guest installer on the Proxmox host.

## Choose your adventure

Java or Bedrock? Pick a world and find the right path for your server.

<table>
<tr>
<td width="50%"><a href="#java-edition"><img src="assets/readme/java.svg" alt="Java Edition – Paper and plugins" width="100%"></a></td>
<td width="50%"><a href="#bedrock-edition"><img src="assets/readme/bedrock.svg" alt="Bedrock Edition – dedicated server" width="100%"></a></td>
</tr>
<tr>
<td width="50%"><a href="SERVER_COMMANDS.md"><img src="assets/readme/guide.svg" alt="Server handbook – console, access and backups" width="100%"></a></td>
<td width="50%"><a href="SIMULATION.md"><img src="assets/readme/paths.svg" alt="Choose your path – VM, LXC and deployment options" width="100%"></a></td>
</tr>
</table>

## Spawn point

Start with **Ubuntu 24.04 LTS x86-64**, 2 vCPUs, at least 4 GiB RAM and space for the world and backups. Use a root shell in the guest with Git, Bash, DNS and outbound access to APT and HTTPS. Keep inbound game ports private. Read the [Minecraft EULA](https://www.minecraft.net/en-us/eula) before downloading or running the software. Proceed only if you agree.

```bash
git clone https://github.com/TimInTech/minecraft-server-Proxmox.git
cd minecraft-server-Proxmox
git rev-parse --short HEAD
```

Review the checkout first. Keep the scripts together. Choose **one** path below.

<a id="java-edition"></a>

### Java · Paper

```bash
bash setup_minecraft.sh 26.3
```

26.3 is an example with a stable build at review time. Match your client. The installer requires Java 25 and tries the distribution's OpenJDK package. After accepting the EULA, create the consent file once and launch in the foreground.

```bash
runuser -u minecraft -- bash -c 'set -C; echo eula=true > /opt/minecraft/eula.txt' &&
  runuser -u minecraft -- /opt/minecraft/start.sh
```

<a id="bedrock-edition"></a>

### Bedrock · Dedicated Server

```bash
bash setup_bedrock.sh
```

Review [network and allowlist settings](docs/BEDROCK_NETWORKING.md) in `/opt/minecraft-bedrock/server.properties` before launch.

```bash
runuser -u minecraft -- /opt/minecraft-bedrock/start.sh
```

## First night

Wait for the console to finish loading. Join using the **guest IP** and your edition's port. Enter `stop` in the server console before closing it. For the next launch use just the corresponding `runuser` line ending in `start.sh`.

| Next move | Guide |
|---|---|
| Limit access, inspect logs or enable systemd | [Operations](SERVER_COMMANDS.md) |
| Back up a world, update or restore | [Offline maintenance](SERVER_COMMANDS.md#offline-maintenance) |
| Compare Docker, Vanilla and mods or create a Bedrock CT | [Deployment notes](SIMULATION.md) |

### Watch a real update

[Play the one-shot GIF](assets/paper-update.gif) · Live command output from a disposable Ubuntu 24.04 Docker container. Paper 26.2 → 26.3 preserved the old JAR and two test files. The server stayed offline. No world conversion or Proxmox test is shown.

## Troubleshooting

An existing account or directory stops setup, even after a partial run. Inspect it before deciding whether to rebuild the disposable guest. Missing stable build or checksum? Check [Paper downloads](https://docs.papermc.io/misc/downloads-service/) and the selected version. No background updater or backup schedule is installed.

[Contributing](CONTRIBUTING.md) · [Security](SECURITY.md) · [TimInTech](https://github.com/TimInTech)
