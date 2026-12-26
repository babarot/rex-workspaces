// What the demo's tabs show, traced from shots of the Rex app, for scene.html
// and scripts/ogimage/og.html; panes.css has the colors, dark and light.
//
//   panesOf(name, assets)  the panes of the tab name, as HTML to put in the
//                          window (1200 x 740 points); assets is the path of
//                          assets/ from the page
//
// "api" and "storefront" are a shell in a repository's main checkout. Any
// other name is a new worktree of acme/storefront.
//
// The plugin opens a worktree's tab with the layout its setup gives
// (workspaces.setup{ layout = ... }), or with Claude Code beside a shell. A
// tab laid out as someone really works shows better what the plugin is for,
// so the demo copies one: babarot/dotfiles (home/.config/rex), Claude Code
// and rexiew side by side over a shell. It is one person's taste, not the
// plugin's.
"use strict";

const panesOf = (() => {
  const html = (s) => String(s).replace(/[&<>]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;" }[c]));
  // Text in one of the colors of panes.css
  const ink = (color, s) => `<span style="color:var(--${color})">${html(s)}</span>`;
  const bold = (color, s) => `<b style="color:var(--${color})">${html(s)}</b>`;
  const line = (row, s) => `<div class="line" style="top:${38 + row * 16.5}px">${s}</div>`;
  const rule = (row, color) => `<div class="rule" style="top:${46 + row * 16.5}px;background:var(--${color})"></div>`;

  // p: x, y, w, h, icon, title, path, idle, buttons ("", "alone" or null for none)
  function pane(p, body, assets) {
    const mask = (name) => `-webkit-mask-image:url(${assets}/${name}.png);mask-image:url(${assets}/${name}.png)`;
    return `<div class="pane ${p.idle ? "idle" : ""}" style="left:${p.x}px;top:${p.y}px;width:${p.w}px;height:${p.h}px">` +
      `<div class="head"><span class="icon" style="${mask(p.icon)}"></span>${html(p.title)}` +
      `${p.path ? `<span class="path">${html(p.path)}</span>` : ""}</div>` +
      `${p.buttons === null ? "" : `<div class="buttons ${p.buttons}" style="${mask("pane-actions")}"></div>`}${body}</div>`;
  }

  const shell = (login, branch, dir, cursor) =>
    line(0, `Last login: ${login}`) +
    line(2, ` ${bold("t-shell", "/bin/zsh")} ${bold("t-version", "5.9")}`) +
    line(4, `$ ${cursor ? `<span class="cursor hollow"></span>` : ""}<span class="end">${ink("t-gray", `(${branch})`)} ${html(dir)}</span>`);

  // Claude Code's mascot, on a grid of half cells
  const mascot = `<svg style="left:14px;top:71.5px" width="72.25" height="41.5" viewBox="0 0 17 10" preserveAspectRatio="none" shape-rendering="crispEdges">` +
    `<path fill="#d77757" d="M2 0h13v4h2v2h-2v2H2V6H0V4h2zM2 8h1v2H2zM4 8h1v2H4zM12 8h1v2h-1zM14 8h1v2h-1z"/>` +
    `<path d="M4 2h1v2H4zM12 2h1v2h-1z"/></svg>`;

  const claude = (name) => mascot +
    line(1, `           ${bold("term", "Claude Code")} ${ink("t-dim", "v2.1.358")}`) +
    line(2, `           ${ink("t-dim", "Opus 5.6 with medium effort")}`) +
    line(3, `           ${ink("t-dim", "Claude Ultra")}`) +
    line(4, `           ${ink("t-dim", `~/…/acme/storefront/${name}`)}`) +
    rule(21, "t-rule") +
    line(22, `❯ <span class="cursor">T</span>${ink("t-hint", `ry "fix lint errors"`)}`) +
    rule(23, "t-rule") +
    line(24, `  ${ink("t-repo", "storefront")} ${ink("t-on", "on")} ${ink("t-branch", name)} ${ink("t-on", "·")} ${ink("t-model", "Opus 5.6")}`) +
    line(25, `  ${ink("t-mode", "⏵⏵ auto mode on")} ${ink("t-dim", "(shift+tab to cycle) · ← for …")}`);

  const key = (k, what) => `${bold("rx-text", k)} ${ink("rx-dim", what)}`;
  const rexiew =
    line(0, ` ${ink("rx-dim", "uncommitted")}       <b style="color:var(--rx-text);background:var(--rx-tab)">1 Changes</b>${ink("rx-dim", " ›                1/3")}`) +
    line(1, ` ${bold("rx-files", "files")} ${ink("rx-dim", "(0)")}`) +
    line(10, `             ${bold("rx-text", "No uncommitted changes")}`) +
    line(12, `      ${ink("rx-dim", "The files are as in the last commit:")}`) +
    line(13, `          ${ink("rx-dim", "8a6dcbc Add the checkout page")}`) +
    rule(24, "rx-rule") +
    line(25, ` ${[key("2", "all files"), key(",", "settings"), key("?", "keys"), key("q", "quit")].join(ink("rx-dim", " · "))}`);

  return (name, assets) => {
    if (name === "api" || name === "storefront") {
      return pane({ x: 294, y: 8, w: 898, h: 724, icon: "pane-term", title: "zsh", path: `~/src/github.com/acme/${name}`, buttons: "alone" },
        shell(name === "api" ? "Sun Dec 13 20:28:54 on ttys127" : "Sun Dec 13 20:29:34 on ttys118", "main =", `acme/${name}`), assets);
    }
    const path = `~/.rex/worktrees/acme/storefront/${name}`;
    return pane({ x: 294, y: 8, w: 445, h: 479, icon: "pane-claude", title: "Claude Code", buttons: "" }, claude(name), assets) +
      pane({ x: 747, y: 8, w: 445, h: 479, icon: "pane-term", title: "rexiew", path, idle: true, buttons: null }, rexiew, assets) +
      pane({ x: 294, y: 496, w: 898, h: 236, icon: "pane-term", title: "zsh", path, idle: true, buttons: "" },
        shell("Sun Dec 13 20:29:39 on ttys118", name, `storefront/${name}`, true), assets);
  };
})();
