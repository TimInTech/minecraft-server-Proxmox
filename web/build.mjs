import { cp, mkdir, writeFile } from "node:fs/promises";
import { fileURLToPath } from "node:url";

import { block, icon } from "./icons.mjs";

process.chdir(fileURLToPath(new URL(".", import.meta.url)));
const base = "https://timintech.github.io/minecraft-server-Proxmox/";
const repo = "https://github.com/TimInTech/minecraft-server-Proxmox";
const doc = repo + "/blob/main/";
await mkdir("dist/en", { recursive: true });
await cp("site", "dist", { recursive: true });
for (const kind of ["grass", "rock", "rack"]) {
  await writeFile(`dist/${kind}.svg`, block(kind));
}
await writeFile("dist/sitemap.xml", `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  <url><loc>${base}</loc></url>
  <url><loc>${base}en/</loc></url>
</urlset>
`);

for (const lang of ["de", "en"]) {
  const de = lang === "de";
  const t = (a, b) => de ? a : b;
  const path = t("", "en/");
  const root = t("./", "../");
  const readme = doc + t("README.de.md", "README.md");
  const title = t("Minecraft-Server auf Proxmox", "Minecraft server on Proxmox");
  const description = t(
    "Richte Paper oder Bedrock in einer frischen Proxmox-VM oder einem LXC-Container ein. Anleitung für Ubuntu, Spielports, Backups und Updates.",
    "Set up Paper or Bedrock in a fresh Proxmox VM or LXC container. Ubuntu setup, game ports, backups and updates."
  );
  function command(code) {
    return `<div class="shell"><code>${code}</code><button hidden type="button">${t("Kopieren","Copy")}</button></div>`;
  }
  function guide(id, name, text, file) {
    return `<a class="guide" href="${doc + file}"><small>${id}</small><div><h3>${name}</h3><p>${text}</p></div><b aria-hidden="true">${icon("link")}</b></a>`;
  }
  const links = `
    <a href="#start">${t("Installation","Setup")}</a>
    <a href="#guide">${t("Handbuch","Handbook")}</a>`;
  function shortcut(id, image, heading, detail) {
    return `<a href="#${id}"><img width="48" height="48" alt="" src="${root}${image}.svg">
      <span>${heading}<span>${detail}</span></span>${icon("arrow")}</a>`;
  }
  await writeFile("dist/" + path + "index.html", `<!doctype html>
<html lang="${lang}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${title} · Paper &amp; Bedrock | TimInTech</title>
<meta name="description" content="${description}">
<meta name="theme-color" content="#0c0c18">
<link rel="canonical" href="${base + path}">
<link rel="alternate" hreflang="de" href="${base}">
<link rel="alternate" hreflang="en" href="${base}en/">
<link rel="preload" href="${root}space.woff2" as="font" type="font/woff2" crossorigin>
<link rel="stylesheet" href="${root}style.css">
<link rel="icon" href="${root}cube.svg">
<script defer src="${root}scene.js"></script>
<script defer src="${root}copy.js"></script>
</head>
<body>
<a class="skip" href="#start">${t("Zur Anleitung","Skip to setup")}</a>
<header>
  <div class="wrap bar">
    <a class="brand" href="https://github.com/TimInTech"><img src="${root}cube.svg" width="32" height="34" alt="">TimInTech</a>
    <nav aria-label="${t("Hauptmenü","Main navigation")}">${links}</nav>
    <a class="lang" lang="${t("en","de")}" aria-label="${t("English","Deutsch")}" href="${t("./en/","../")}">${icon("globe")}${t("EN","DE")}</a>
    <a class="glass github" href="${repo}">${icon("branch")} GitHub ${icon("link")}</a>
    <details>
      <summary aria-label="${t("Menü","Menu")}">${icon("menu")}</summary>
      <nav>${links}</nav>
    </details>
  </div>
</header>
<main>
  <section class="hero">
    <picture>
      <source media="(max-width: 700px)" srcset="${root}cliff.webp">
      <img fetchpriority="high" src="${root}valley.webp" width="1774" height="887" alt="">
    </picture>
    <div class="sparks" aria-hidden="true"></div>
    <div class="wrap intro">
      <small><i></i> Open Source &nbsp; / &nbsp; Homelab</small>
      <h1>${t("Minecraft-Server","Minecraft server")}<br>${t("auf","on")} <em>Proxmox</em></h1>
      <p>${t("Hoste deine eigene Welt im Homelab. Richte Java oder Bedrock per Bash in einer Proxmox-VM oder einem LXC-Container ein.","Host your own world in your homelab. Set up Java or Bedrock with Bash in a Proxmox VM or LXC container.")}</p>
      <div class="actions">
        <a class="cta" href="#start">${icon("terminal")}${t("Zur Installation","Get started")}${icon("down")}</a>
        <a class="glass" href="${readme}">${icon("book")} README</a>
      </div>
    </div>
  </section>
  <nav class="wrap shortcuts glass" aria-label="${t("Schnelleinstieg","Quick links")}">
    ${shortcut("start","rack","Proxmox VE","VM / LXC")}
    ${shortcut("java","grass","Java Edition","Paper · TCP 25565")}
    ${shortcut("bedrock","rock","Bedrock Edition","Linux · UDP 19132 / 19133")}
  </nav>
  <section id="start" class="wrap">
    <small>01 &nbsp; / &nbsp; Installation</small>
    <h2>${t("Bereite den Gast vor.","Prepare your guest.")}</h2>
    <p>${t("Starte mit einem frischen Gast. Wir empfehlen Ubuntu 24.04 LTS (x86-64), 2 vCPUs und mindestens 4 GiB RAM. Plane Platz für Welt und Backups ein.","Start with a fresh guest. We recommend Ubuntu 24.04 LTS (x86-64), 2 vCPUs and at least 4 GiB RAM. Reserve space for your world and backups.")}</p>
    <div class="warning"><b>!</b><div>${t("Nur als root im Gast ausführen. Bestehende Installationen separat sichern. Lies die","Run as root inside the guest only. Back up existing installations separately. Read the")} <a href="https://www.minecraft.net/en-us/eula">Minecraft EULA</a> ${t("und fahre nur fort, wenn du zustimmst.","and proceed only if you agree.")}</div></div>
    <h3>${t("Projekt mit Git holen","Get the project with Git")}</h3>
    ${command("git clone " + repo + ".git\ncd minecraft-server-Proxmox\ngit rev-parse --short HEAD")}
    <p>${t("Prüfe den Quellcode. Wähle genau einen Installer pro Gast. Beide lassen den Server gestoppt.","Review the code. Choose just one installer per guest. Both leave the server stopped.")}</p>
    <h2>${t("Wähle deine Edition.","Choose your edition.")}</h2>
    <div class="editions">
      <article id="java">
        <img width="66" height="66" src="${root}grass.svg" alt="">
        <small>TCP &nbsp; 25565</small>
        <h3>Java <em>· Paper</em></h3>
        <p>${t("Für Java-Clients und Paper-Plugins. Wähle einen stabilen 26.x-Build passend zum Client. Java 25 erforderlich.","For Java clients and Paper plugins. Choose a stable 26.x release matching your client. Requires Java 25.")}</p>
        <a class="prerequisites" href="#start">${t("Zuerst Gast vorbereiten und EULA prüfen","Prepare the guest and review the EULA first")} ↑</a>
        ${command("bash setup_minecraft.sh 26.3")}
        <a href="${readme}">${t("EULA und erster Start","EULA and first launch")} ↗</a>
      </article>
      <article id="bedrock">
        <img width="66" height="66" src="${root}rock.svg" alt="">
        <small>UDP &nbsp; 19132 / 19133</small>
        <h3>Bedrock <em>· Linux</em></h3>
        <p>${t("Für Bedrock-Clients mit eigener Serveradresse. Lädt die aktuelle Linux-Version. Prüfe vor dem Start die Spielerliste.","For Bedrock clients supporting custom addresses. Downloads the current Linux release. Review the allowlist before launch.")}</p>
        <a class="prerequisites" href="#start">${t("Zuerst Gast vorbereiten und EULA prüfen","Prepare the guest and review the EULA first")} ↑</a>
        ${command("bash setup_bedrock.sh")}
        <a href="${readme}">${t("Zugriff und erster Start","Access and first launch")} ↗</a>
      </article>
    </div>
    <div class="status" role="status"></div>
  </section>
  <section id="guide" class="wrap">
    <div>
    <small>02 &nbsp; / &nbsp; ${t("Handbuch · Englisch","Handbook")}</small>
    <h2>${t("Nach dem ersten Spawn.","After the first spawn.")}</h2>
    </div>
    <div>
    ${guide("01",t("Netzwerk","Networking"),t("Gast-IP, UDP und Bedrock-Spielerliste","Guest IP, UDP and Bedrock allowlist"),"docs/BEDROCK_NETWORKING.md")}
    ${guide("02",t("Server steuern","Server controls"),t("Konsole, Logs und optionaler Autostart","Console, logs and optional autostart"),"SERVER_COMMANDS.md")}
    ${guide("03",t("Welt sichern","Save your world"),t("Offline-Backup, manuelles Update und Wiederherstellung","Offline backup, manual update and recovery"),"SERVER_COMMANDS.md#offline-maintenance")}
    ${guide("04",t("Andere Wege","Other paths"),t("CT-Helfer, Docker, Vanilla und Mods","CT helper, Docker, Vanilla and mods"),"SIMULATION.md")}
    </div>
  </section>
</main>
<footer class="wrap"><a href="${repo}">TimInTech / GitHub ↗</a><a href="${doc}LICENSE">MIT</a>
<span>${t("Unabhängiges Community-Projekt. Kein offizielles Produkt von Mojang, Microsoft oder Proxmox.","Independent community project. Unaffiliated with Mojang, Microsoft or Proxmox.")}</span></footer>
</body></html>`);
}
