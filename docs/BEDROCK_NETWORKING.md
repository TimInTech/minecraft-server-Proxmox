# Bedrock networking

Start with a private network. Give the guest a stable DHCP lease and use the guest address. Standard ports are UDP 19132 for IPv4 and UDP 19133 for IPv6. Check actual bindings with `ss -lun` inside the guest. Restrict both the guest and Proxmox firewalls to trusted player networks. No router changes are needed for local play.

Edit `/opt/minecraft-bedrock/server.properties` while stopped. Keep `online-mode=true`, set `allow-list=true` and use the [console](../SERVER_COMMANDS.md) to add players. Set `enable-lan-visibility=false` for direct connections only. LAN discovery can bind the default ports even when custom ports are configured. Check IPv6 reachability separately. Avoid public port forwarding.

[Microsoft server properties](https://learn.microsoft.com/en-us/minecraft/creator/documents/bedrockserver/server-properties?view=minecraft-bedrock-stable)
