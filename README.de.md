<p align="center"><img width="100%" src="assets/realm.svg" alt="Minecraft × Proxmox VE — Java und Bedrock in VM oder LXC"></p>

<p align="center"><a href="README.md">English</a> · <a href="https://timintech.github.io/minecraft-server-Proxmox/">Projektseite</a> · <a href="SERVER_COMMANDS.md">Serverhandbuch</a> · <a href="https://github.com/TimInTech/minecraft-server-Proxmox/issues">Issues</a> · <a href="LICENSE">MIT</a></p>

# Dein Minecraft-Server auf Proxmox

Baut gemeinsam eine Welt, die bei dir zu Hause läuft. Die Bash-Skripte bereiten **eine Edition pro frischem Linux-Gast** vor. Den ersten Start steuerst du selbst. Eine VM bringt ihren eigenen Kernel mit. Ein unprivilegierter LXC-Container (CT) teilt den Kernel des Hosts.

| | Java Edition | Bedrock Edition |
|---|---|---|
| Server | Paper 26.x · Version selbst wählen | Offizieller Linux-Server · aktueller Release |
| Für wen? | Java-Spieler und Paper-Plugins | Bedrock-Spieler mit Unterstützung für eigene Server |
| Standardport | TCP 25565 | UDP 19132 (IPv4) · 19133 (IPv6) |
| Speicherort | `/opt/minecraft` | `/opt/minecraft-bedrock` |

> [!IMPORTANT]
> Diese Anleitung gehört zum aktuellen Quellcode. Ältere Releases einschließlich v3.0.0 funktionieren anders. Bestehende Server unangetastet lassen. Gast-Installer niemals auf dem Proxmox-Host starten.

## Wähle dein Abenteuer

Java oder Bedrock? Entdecke die Spielwelten und finde den passenden Weg für deinen Server.

<table>
<tr>
<td width="50%"><a href="#java-edition"><img src="assets/readme/java.svg" alt="Java Edition – Paper und Plugins" width="100%"></a></td>
<td width="50%"><a href="#bedrock-edition"><img src="assets/readme/bedrock.svg" alt="Bedrock Edition – eigener Server" width="100%"></a></td>
</tr>
<tr>
<td width="50%"><a href="SERVER_COMMANDS.md"><img src="assets/readme/guide.svg" alt="Serverhandbuch – Konsole, Zugriff und Backups" width="100%"></a></td>
<td width="50%"><a href="SIMULATION.md"><img src="assets/readme/paths.svg" alt="Wähle deinen Weg – VM, LXC und Installationsmöglichkeiten" width="100%"></a></td>
</tr>
</table>

## Spawnpunkt

Empfohlen sind **Ubuntu 24.04 LTS x86-64**, 2 vCPUs, mindestens 4 GiB RAM und Platz für Welt und Backups. Du brauchst im Gast eine Root-Shell, Git, Bash, DNS und ausgehenden Zugriff auf APT und HTTPS. Halte die Spielports zunächst privat. Lies vor Download und Nutzung die [Minecraft-EULA](https://www.minecraft.net/en-us/eula). Fahre nur fort, wenn du zustimmst.

```bash
git clone https://github.com/TimInTech/minecraft-server-Proxmox.git
cd minecraft-server-Proxmox
git rev-parse --short HEAD
```

Prüfe die Dateien und lass sie zusammen im Projektordner. Wähle **einen** der beiden Wege.

<a id="java-edition"></a>

### Java · Paper

```bash
bash setup_minecraft.sh 26.3
```

Für 26.3 war bei der Prüfung ein stabiler Build verfügbar. Wähle passend zu deinem Client. Der Installer benötigt Java 25 und versucht bei Bedarf das OpenJDK-Paket der Distribution zu installieren. Nach Zustimmung zur EULA legst du einmalig die Zustimmungsdatei an und startest im Vordergrund.

```bash
runuser -u minecraft -- bash -c 'set -C; echo eula=true > /opt/minecraft/eula.txt' &&
  runuser -u minecraft -- /opt/minecraft/start.sh
```

<a id="bedrock-edition"></a>

### Bedrock · Dedicated Server

```bash
bash setup_bedrock.sh
```

Prüfe vor dem Start [Netzwerk und Spielerliste](docs/BEDROCK_NETWORKING.md) in `/opt/minecraft-bedrock/server.properties`.

```bash
runuser -u minecraft -- /opt/minecraft-bedrock/start.sh
```

## Die erste Nacht

Warte, bis die Konsole den Start bestätigt. Verbinde dich über die **IP des Gasts** und den Port deiner Edition. Beende den Server vor dem Schließen über `stop` in der Serverkonsole. Beim nächsten Start reicht die jeweilige `runuser`-Zeile mit `start.sh`.

| Nächstes Ziel | Anleitung auf Englisch |
|---|---|
| Zugriff begrenzen, Logs prüfen oder systemd aktivieren | [Betrieb](SERVER_COMMANDS.md) |
| Welt sichern, aktualisieren oder wiederherstellen | [Offline-Wartung](SERVER_COMMANDS.md#offline-maintenance) |
| Docker, Vanilla und Mods vergleichen oder Bedrock-CT erstellen | [Installation](SIMULATION.md) |

### Ein echtes Update ansehen

[GIF einmal abspielen](assets/paper-update.gif) · Live-Ausgabe aus einem temporären Docker-Container mit Ubuntu 24.04. Beim Wechsel von Paper 26.2 auf 26.3 blieben die alte JAR und zwei Testdateien erhalten. Der Server blieb gestoppt. Weltkonvertierung und Proxmox-Betrieb sind damit ungeprüft.

## Fehlersuche

Vorhandene Konten oder Zielordner stoppen das Setup auch nach einem Teilfehler. Prüfe ihren Inhalt, bevor du den Testgast neu aufsetzt. Fehlt ein stabiler Build oder eine Prüfsumme, prüfe [Paper-Downloads](https://docs.papermc.io/misc/downloads-service/) und Versionswahl. Updates und Backups planst du selbst.

[Mitmachen](CONTRIBUTING.md) · [Sicherheit](SECURITY.md) · [TimInTech](https://github.com/TimInTech)
