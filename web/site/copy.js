if (navigator.clipboard?.writeText) {
  const de = document.documentElement.lang === "de";
  const status = document.querySelector(".status");
  for (const button of document.querySelectorAll(".shell button")) {
    button.hidden = false;
    const label = button.textContent;
    const code = button.previousElementSibling.textContent;
    button.setAttribute("aria-label", label + " · " + code.split("\n")[0]);
    button.onclick = async () => {
      try {
        await navigator.clipboard.writeText(code);
        button.textContent = status.textContent = de ? "Kopiert" : "Copied";
      } catch {
        button.textContent = status.textContent = de ? "Manuell kopieren" : "Copy manually";
      }
      setTimeout(() => { button.textContent = label; }, 2500);
    };
  }
}
