<div align="center">

# DEINE WELT. DEINE REGELN.

### Minecraft Server × Proxmox

Eine Welt für dich und deine Freunde, direkt in deinem Homelab.<br>
Wähle deine Edition, bereite einen frischen Gast vor und starte ins Abenteuer.

[Website entdecken](https://timintech.github.io/minecraft-server-Proxmox/) &nbsp; · &nbsp; [English](README.md) &nbsp; · &nbsp; [Serverhandbuch](SERVER_COMMANDS.md)

<img src="assets/readme/world-cover.png" width="100%" alt="Eine schwebende Blockwelt bei Nacht mit gemütlicher Basis, Wald und Wasserfällen">

**BAUE DEINE WELT** &nbsp; / &nbsp; **LADE FREUNDE EIN** &nbsp; / &nbsp; **BEHALTE DIE KONTROLLE**

</div>

---

## Wähle deine Welt

<table><tr>
<td width="100%"><a href="#java--paper"><img src="assets/readme/java.svg" alt="Java Edition – Paper und Plugins" width="100%"></a></td>
</tr><tr>
<td width="100%"><a href="#bedrock--dedicated-server"><img src="assets/readme/bedrock.svg" alt="Bedrock Edition – eigener Server" width="100%"></a></td>
</tr><tr>
<td width="100%"><a href="SERVER_COMMANDS.md"><img src="assets/readme/guide.svg" alt="Serverhandbuch – Befehle und Backups" width="100%"></a></td>
</tr><tr>
<td width="100%"><a href="SIMULATION.md"><img src="assets/readme/paths.svg" alt="Installationswege – VM und LXC" width="100%"></a></td>
</tr></table>

Wähle eine **VM** mit eigenem Kernel oder einen **unprivilegierten LXC-Container** als schlankeren Gast. Das Projekt richtet eine Edition pro frischem Linux-Gast ein; Java und Bedrock spielen damit nicht automatisch auf demselben Server zusammen.

> [!IMPORTANT]
> Verwende einen frischen Gast. Starte die Gast-Installer niemals auf dem Proxmox-Host oder über einem bestehenden Server. Ältere Releases einschließlich v3.0.0 nutzen einen anderen Installationsablauf.

<img src="assets/readme/start-strip.svg" width="100%" alt="Level 01: Vom Spawnpunkt zum Server">

## Vom Spawnpunkt zum Server

**Deine Startausrüstung:** Ubuntu 24.04 LTS x86-64, 2 vCPUs, mindestens 4 GiB RAM, Platz für Welt und Backups sowie eine Root-Shell im Gast mit Git, Bash, DNS und ausgehendem APT-/HTTPS-Zugriff. Halte die Spielports zunächst privat. Lies vor Download und Nutzung die [Minecraft-EULA](https://www.minecraft.net/en-us/eula) und fahre nur fort, wenn du zustimmst.

Klon das vollständige Projekt im Gast und sieh dir die Dateien an:

```bash
git clone https://github.com/TimInTech/minecraft-server-Proxmox.git
cd minecraft-server-Proxmox
git rev-parse --short HEAD
```

Lass die Skripte zusammen im Projektordner und wähle **einen** Installer pro Gast. Beide lassen den Server gestoppt.

### Java · Paper

```bash
bash setup_minecraft.sh 26.3
```

Version 26.3 ist ein Beispiel, für das bei der Prüfung ein stabiler Build verfügbar war. Wähle passend zu deinen Clients. Der Installer benötigt Java 25 und versucht bei Bedarf das OpenJDK-Paket der Distribution zu installieren. Nach Zustimmung zur EULA legst du einmalig die Zustimmungsdatei an und startest im Vordergrund:

```bash
runuser -u minecraft -- bash -c 'set -C; echo eula=true > /opt/minecraft/eula.txt' &&
  runuser -u minecraft -- /opt/minecraft/start.sh
```

### Bedrock · Dedicated Server

```bash
bash setup_bedrock.sh
```

Prüfe [Netzwerk und Spielerliste](docs/BEDROCK_NETWORKING.md) in `/opt/minecraft-bedrock/server.properties` und starte dann im Vordergrund:

```bash
runuser -u minecraft -- /opt/minecraft-bedrock/start.sh
```

<img src="assets/readme/night-strip.svg" width="100%" alt="Level 02: Deine erste Nacht">

## Deine erste Nacht

Warte, bis die Konsole den Start bestätigt. Verbinde dich über die **IP des Gasts** und den Port deiner Edition. Gib vor dem Schließen `stop` in der Serverkonsole ein. Für weitere Starts genügt der jeweilige `runuser`-Befehl mit `start.sh`.

| Dein nächster Schritt | Hier geht's weiter |
|---|---|
| Server steuern, Zugriff begrenzen oder systemd aktivieren | [Serverhandbuch](SERVER_COMMANDS.md) |
| Welt sichern, aktualisieren oder wiederherstellen | [Offline-Wartung](SERVER_COMMANDS.md#offline-maintenance) |
| Docker, Vanilla, Mods oder den Bedrock-CT-Helfer entdecken | [Installationswege](SIMULATION.md) |
| Ein echtes Offline-Update im Testcontainer ansehen | [Update-GIF abspielen](assets/paper-update.gif) |

Die Aufnahme zeigt Paper 26.2 → 26.3; die vorherige JAR und zwei Testdateien blieben erhalten. Weltkonvertierung und Proxmox-Betrieb sind damit nicht getestet. Updates und Backups werden nicht automatisch geplant.

<details>
<summary><strong>Etwas funktioniert nicht?</strong></summary>

Das Setup stoppt bei einem vorhandenen Zielordner oder `minecraft`-Konto, auch nach einem Teilfehler. Prüfe vorhandene Daten, bevor du einen Testgast neu aufsetzt. Fehlt ein stabiler Build oder eine Prüfsumme, prüfe die gewählte Version und [Paper-Downloads](https://docs.papermc.io/misc/downloads-service/).

</details>

---

<div align="center">

**Für die Welt, die du erschaffen willst.**

[Website](https://timintech.github.io/minecraft-server-Proxmox/) · [Mitmachen](CONTRIBUTING.md) · [Sicherheit](SECURITY.md) · [MIT-Lizenz](LICENSE) · [TimInTech](https://github.com/TimInTech)

Ein unabhängiges Community-Projekt ohne Verbindung zu Mojang, Microsoft oder Proxmox.

</div>
