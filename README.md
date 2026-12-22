<div align="center">

# YOUR WORLD. YOUR RULES.

### Minecraft Server × Proxmox

A world for your friends, running in your own homelab.<br>
Pick your edition, set up a fresh guest and let the adventure begin.

[Explore the website](https://timintech.github.io/minecraft-server-Proxmox/) &nbsp; · &nbsp; [Deutsch](README.de.md) &nbsp; · &nbsp; [Server handbook](SERVER_COMMANDS.md)

<img src="assets/readme/world-cover.png" width="100%" alt="A floating block-built world at night, with a welcoming base, forest and waterfalls">

**BUILD YOUR WORLD** &nbsp; / &nbsp; **INVITE YOUR FRIENDS** &nbsp; / &nbsp; **KEEP IT YOURS**

</div>

---

## Choose your world

<table><tr>
<td width="100%"><a href="#java--paper"><img src="assets/readme/java.svg" alt="Java Edition – Paper and plugins" width="100%"></a></td>
</tr><tr>
<td width="100%"><a href="#bedrock--dedicated-server"><img src="assets/readme/bedrock.svg" alt="Bedrock Edition – dedicated server" width="100%"></a></td>
</tr><tr>
<td width="100%"><a href="SERVER_COMMANDS.md"><img src="assets/readme/guide.svg" alt="Server handbook – commands and backups" width="100%"></a></td>
</tr><tr>
<td width="100%"><a href="SIMULATION.md"><img src="assets/readme/paths.svg" alt="Deployment paths – VM and LXC" width="100%"></a></td>
</tr></table>

Choose a **VM** for its own kernel or an **unprivileged LXC container** for a lighter guest. This project prepares one edition per fresh Linux guest; it does not combine Java and Bedrock players on one server.

> [!IMPORTANT]
> Use a fresh guest. Never run these guest installers on the Proxmox host or over an existing server. Older releases, including v3.0.0, use a different installation flow.

<img src="assets/readme/start-strip.svg" width="100%" alt="Level 01: From spawn to server">

## From spawn to server

**Your starting gear:** Ubuntu 24.04 LTS x86-64, 2 vCPUs, at least 4 GiB RAM, storage for the world and backups, and a root shell in the guest with Git, Bash, DNS and outbound APT/HTTPS access. Keep game ports private at first. Read the [Minecraft EULA](https://www.minecraft.net/en-us/eula) before downloading or running the software; proceed only if you agree.

Clone and review the complete project inside the guest:

```bash
git clone https://github.com/TimInTech/minecraft-server-Proxmox.git
cd minecraft-server-Proxmox
git rev-parse --short HEAD
```

Keep the scripts together and choose **one** installer per guest. Both leave the server stopped.

### Java · Paper

```bash
bash setup_minecraft.sh 26.3
```

Version 26.3 is an example with a stable build at review time; select one compatible with your clients. The installer requires Java 25 and tries the distribution's OpenJDK package. After accepting the EULA, create the consent file once and start in the foreground:

```bash
runuser -u minecraft -- bash -c 'set -C; echo eula=true > /opt/minecraft/eula.txt' &&
  runuser -u minecraft -- /opt/minecraft/start.sh
```

### Bedrock · Dedicated Server

```bash
bash setup_bedrock.sh
```

Review [network and allowlist settings](docs/BEDROCK_NETWORKING.md) in `/opt/minecraft-bedrock/server.properties`, then start in the foreground:

```bash
runuser -u minecraft -- /opt/minecraft-bedrock/start.sh
```

<img src="assets/readme/night-strip.svg" width="100%" alt="Level 02: Your first night">

## Your first night

Wait for the console to finish loading, then join using your **guest IP** and the port for your edition. Enter `stop` in the server console before closing it. For subsequent launches, use the matching `runuser` command ending in `start.sh`.

| Your next move | Where to go |
|---|---|
| Control the server, limit access or enable systemd | [Server handbook](SERVER_COMMANDS.md) |
| Back up your world, update or restore | [Offline maintenance](SERVER_COMMANDS.md#offline-maintenance) |
| Explore Docker, Vanilla, mods or the Bedrock CT helper | [Deployment options](SIMULATION.md) |
| Watch a real offline Paper update in a disposable container | [Play the update GIF](assets/paper-update.gif) |

The recording shows Paper 26.2 → 26.3, preserving the previous JAR and two test files. It does not show world conversion or a Proxmox test. Updates and backups are not scheduled automatically.

<details>
<summary><strong>Something not working?</strong></summary>

Setup refuses an existing target directory or `minecraft` account, even after a partial run. Inspect existing data before rebuilding a disposable guest. If a stable build or checksum is missing, check the selected version and [Paper downloads](https://docs.papermc.io/misc/downloads-service/).

</details>

---

<div align="center">

**Built for the world you want to make.**

[Website](https://timintech.github.io/minecraft-server-Proxmox/) · [Contributing](CONTRIBUTING.md) · [Security](SECURITY.md) · [MIT license](LICENSE) · [TimInTech](https://github.com/TimInTech)

An independent community project, not affiliated with Mojang, Microsoft or Proxmox.

</div>
