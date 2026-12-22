# Server handbook

Run shell examples as root **inside the guest** from the reviewed checkout. Use the README foreground launch for the first session. Keep the terminal open. Enter game commands in that console without a slash.

| Task | Paper | Bedrock |
|---|---|---|
| See available commands | `help` | `help` |
| List connected players | `list` | `list` |
| Limit access | `whitelist on`, then `whitelist add PLATZHALTER` | Set `allow-list=true` before launch, then `allowlist add "PLATZHALTER"` |
| Save and shut down | `stop` | `stop` |

Replace PLATZHALTER with the exact player name or gamertag. Keep authentication enabled. Check the running build's help before granting any privileges. Plugins and versions can change commands. See [Paper commands](https://docs.papermc.io/paper/reference/commands/) and [Microsoft's Bedrock guide](https://learn.microsoft.com/en-us/minecraft/creator/documents/bedrockserver/getting-started?view=minecraft-bedrock-stable). Console commands were not exercised in a live world.

## Optional systemd service

Stop the foreground session first. Check for an existing unit or override with `systemctl cat minecraft.service` (or `minecraft-bedrock.service`). If found, review it separately. For a fresh guest choose the matching file. Run this block once, changing the first line to `unit=minecraft-bedrock.service` for Bedrock.

```bash
unit=minecraft.service
( set -C; cat "$unit" > "/etc/systemd/system/$unit" ) &&
  systemctl daemon-reload &&
  systemctl enable --now "$unit"
systemctl status "$unit" --no-pager
journalctl -u "$unit" -n 50 --no-pager
```

Use `systemctl stop "$unit"` before maintenance and `systemctl start "$unit"` afterwards in the same shell. Check for a clean save and shutdown. `systemctl disable --now "$unit"` undoes autostart. Leave the unit file for review. In restrictive CTs systemd namespace isolation may fail. Check the journal and use a VM if necessary.

Paper logs to the journal and `/opt/minecraft/logs/latest.log`. Its unit has no interactive console. For console administration stop the unit and use the foreground launcher. The Bedrock unit uses a private GNU Screen socket. Attach with `runuser -u minecraft -- env SCREENDIR=/run/mc-bedrock screen -r bedrock`, detach with Ctrl+A then D. Its unit sends `stop` and waits up to 120 seconds. Check shutdown on a disposable world before relying on it.

## Offline maintenance

1. Stop the server, verify it exited and keep it stopped. Record the guest configuration, unit overrides, version and plugin list. Check free space. Include external mounts or linked worlds separately.
2. Archive the **whole directory**. Use `name=minecraft-bedrock` for Bedrock. Copy the completed archive outside the guest and test restoration before upgrading.

```bash
name=minecraft
(
  set -eu
  umask 077
  mkdir -p /var/backups
  archive=$(mktemp "/var/backups/$name.XXXXXXXX.tar.gz")
  tar -C /opt -czf "$archive" "$name"
  tar -tzf "$archive" >/dev/null
  echo "$archive"
)
```

3. **Paper** on a new installation, with Java 25 selected, request a compatible release explicitly. Use the same version for a build-only refresh. Check plugin compatibility and [Paper's update guidance](https://docs.papermc.io/paper/updating/) first.

```bash
runuser -u minecraft -- /opt/minecraft/update.sh 26.3
```

The updater locks the directory against the new launcher, requires a stable Fill build and verifies SHA-256 before replacing the JAR. A changed JAR gets a unique `previous.*/server.jar` copy. Keep backups off-host too. Legacy launchers bypass the lock. Never schedule an unattended version jump.

4. **Bedrock** updates are manual. Install into a separate fresh guest. Copy stopped worlds, packs and player lists into the staging installation, merge properties against new defaults and check ownership. Keep the old guest offline. Test the copy privately before redirecting players.
5. **Rollback** after any world conversion means restoring the entire pre-update state. Extract the trusted archive into an empty recovery directory on a separate guest, verify its contents and use the matching old runtime and service configuration. Reconcile ownership with the destination minecraft account. Test joining and saving before switching back. Never open upgraded worlds in an older server.

To retire a guest, disable autostart, remove its firewall and forwarding rules and keep a verified independent recovery copy before decommissioning. No installer deletes backups.
