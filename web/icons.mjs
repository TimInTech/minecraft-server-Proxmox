const paths = {
  globe: '<circle cx="12" cy="12" r="10"/><ellipse cx="12" cy="12" rx="4" ry="10"/><path d="M2 12h20"/>',
  terminal: '<path d="m4 6 6 6-6 6m9 0h7"/>',
  book: '<path d="M12 6Q7 3 2 5v14q5-2 10 1 5-3 10-1V5q-5-2-10 1v14"/>',
  arrow: '<path d="M5 12h14m-6-6 6 6-6 6"/>',
  link: '<path d="M5 19 19 5M6 5h13v13"/>',
  menu: '<path d="M2 6h20M2 12h20M2 18h20"/>',
  down: '<path d="M12 3v18m-7-7 7 7 7-7"/>',
  branch: '<circle cx="6" cy="5" r="3"/><circle cx="6" cy="19" r="3"/><circle cx="18" cy="5" r="3"/><path d="M6 8v8m12-8q0 5-6 5t-6 3"/>',
};

export function icon(name) {
  return `<svg aria-hidden="true" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">${paths[name]}</svg>`;
}

// Draw original block textures at build time, then project onto three faces.
export function block(kind) {
  const colors = {
    grass: ["#6eb83b","#8ad449","#9ae456","#559c34","#995e3b","#774830","#b27a4d","#684130"],
    rock: ["#9295a6","#b7bac8","#73788a","#646879","#434557","#626476","#999faf","#333648"],
    rack: ["#6f7286","#808396","#898b9d","#61647b","#272a44","#41415a","#10122a","#ff9045"],
  }[kind];
  function face(side) {
    return Array.from({length:64}, (_,i) => {
      const x = i%8, y = Math.floor(i/8);
      let c = (i*13 + Math.floor(i*i/11)) % 4;
      if (side && kind === "grass" && y >= [2,3,2,2,3,4,2,3][x]) c += 4;
      if (side && kind === "rock") c = (i*7 + Math.floor(i*i/13)) % 8;
      if (kind === "rack") c = side ? (y%3===0 ? 5 : y%3===1 ? 4 : x===1 || x===6 ? 7 : 6) : 1;
      return `<rect x="${x}" y="${y}" width="1.03" height="1.03" fill="${colors[c]}"/>`;
    }).join("");
  }
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 34 34">
    <g transform="matrix(2 1 -2 1 17 1)">${face(false)}</g>
    <g transform="matrix(2 1 0 2 1 9)">${face(true)}</g>
    <g transform="matrix(2 -1 0 2 17 17)">${face(true)}<rect width="8" height="8" opacity=".3"/></g>
  </svg>`;
}
