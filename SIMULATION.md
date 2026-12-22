# Deployment notes and migration from v3

The installer targets a fresh guest. Use a disposable VM for the first trial. No Proxmox hardware or live world is required for the repository tests.

| Route | When to choose it | Trade-off |
|---|---|---|
| Paper in an Ubuntu VM | Recommended for Java plugins and predictable service isolation | Separate kernel and guest maintenance |
| Unprivileged LXC (CT) | Lower overhead with a shared kernel | Host restrictions may affect systemd sandboxing |
| [Manual Vanilla](https://www.minecraft.net/en-us/download/server) | Official Java gameplay, matching Java runtime | Manage downloads and updates yourself |
| [Fabric](https://fabricmc.net/use/server/) | Modded Java worlds | Match loader, mods and sometimes client versions |
| [Docker image](https://docker-minecraft-server.readthedocs.io/en/latest/) in a VM | Existing Docker setup with persistent /data and pinned tags | Third-party image lifecycle, permissions and volume backups |
| [Bedrock Linux](https://www.minecraft.net/en-us/download/server/bedrock) | Bedrock clients | Separate protocol, native x86-64 binary and manual migration |

## Guest boundaries

Both scripts accept Ubuntu 24.04 or 26.04 x86-64. Mojang lists Ubuntu 22.04 or later. Paper also accepts Debian 12/13 with Java 25 selected beforehand if APT lacks the package. These are script gates, not a tested platform matrix. [Paper 26.1+](https://docs.papermc.io/paper/getting-started/) requires Java 25. This updater accepts numeric 26.x versions only. It stops on missing stable metadata, network failures or hash mismatch. The JVM starts with 1 GiB and can use 2 GiB heap. Leave headroom for native memory and the OS.

Installers use APT without a system upgrade, reserve a new directory and create a restricted account. No global screen permission changes. A failure can leave packages, a partial directory and an account. Inspect these before rebuilding the disposable guest. The LXC entry point delegates to the same Java installer. Keep the whole checkout together. Old single-file downloads and embedded v3 updaters are incompatible with this guide.

Bedrock resolves the Linux ZIP from the [Minecraft download feed](https://net-secondary.web.minecraft-services.net/api/v1.0/download/links), tests ZIP integrity and prints a local digest. The feed supplies no trusted checksum. Set REQUIRE_BEDROCK_SHA=1 and REQUIRED_BEDROCK_SHA256 to an independently trusted lowercase digest for strict verification. Archive extraction runs as minecraft.

## Optional host helper for Bedrock

Only on an administered Proxmox host, after reviewing the script and accepting the license. Check [pveam](https://pve.proxmox.com/pve-docs/pveam.1.html) and [pct](https://pve.proxmox.com/pve-docs/pct.1.html) against your installation. Reviewed against PVE 9 documentation, never exercised on a host here. Requires an unused ID (example 121), local template storage, local-lvm with 12 GiB free, vmbr0 with DHCP, DNS and internet. The root shell must be in the checkout.

```bash
CTID=121 bash scripts/proxmox_create_ct_bedrock.sh
pct enter 121
```

Enter only after successful creation and confirmation of the CT identity. STORE selects template storage and MEM sets MiB (default 4096). The helper downloads Ubuntu 24.04, creates an unprivileged CT, starts it, copies local scripts and runs setup. No password is generated. On failure check CT ownership, network readiness and package logs. Preserve any partial CT for inspection. Retire only the confirmed new guest through the Proxmox UI after checking its contents.

[Operations, backups and recovery](SERVER_COMMANDS.md)

## Verification scope

On 2026-12-22 disposable Ubuntu 24.04 Docker guests installed Paper 26.3 build 277 and Bedrock 1.26.71.1. Repeat setup refused existing data. The [update recording](assets/paper-update.gif) displays actual process output during a separate 26.2 → 26.3 update. The test compared the previous JAR and two sentinel files by digest. No EULA acceptance, game process, playable world, Proxmox provisioning or systemd runtime was tested. The older GIFs and tape text belong to v3 and must not be used as current instructions.
