# Copilot Instructions (AI Coding Agents)

## Simulation-Only (nicht ausführen)
- **Keine Side-Effects** in dieser Workspace-Umgebung: kein `apt`, `systemctl`, `curl/wget` (wenn es Dinge installiert/ändert), keine `./setup_*.sh`.
- Bei „run/build“ nur **Beispiel-Kommandos für externe Hosts** zeigen und kurz erklären. Siehe [SIMULATION.md](SIMULATION.md).
- Für Copilot-CLI-/Diff-Workflow: [COPILOT_RUN_INSTRUCTIONS.md](COPILOT_RUN_INSTRUCTIONS.md).

## Entry Points
- Java VM Installer: `setup_minecraft.sh`
- Java LXC Installer: `setup_minecraft_lxc.sh`
- Bedrock Installer: `setup_bedrock.sh`
- Java Updater: `update.sh`
- systemd Units: `minecraft.service`, `minecraft-bedrock.service`
- Doku: `README.md`, `SIMULATION.md`, `docs/BEDROCK_NETWORKING.md`

Use README.md for guest prerequisites and SERVER_COMMANDS.md for foreground launch and optional service operation. Preserve existing worlds, configs and backups.
