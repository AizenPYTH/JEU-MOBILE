"use strict";
{
const H = HISTOIRE, scene = document.getElementById("scene"), avis = document.getElementById("avis");
// Sur un site de jeux (itch.io…), la page est dans un cadre : liens dans un nouvel onglet, pas de lien à prénoms.
const PORTAIL = window.PORTAIL, ONGLET = PORTAIL ? ' target="_blank" rel="noopener"' : "";
const STORE = "https://apps.apple.com/app/id6815301974";

/* ---------- Les prénoms : ceux de l'histoire, ou ceux du lien ---------- */
const propre = s => String(s || "").normalize("NFC").replace(/[^\p{L}\p{M}' -]/gu, "").replace(/\s+/g, " ").trim().slice(0, 14);
// Le lien est brouillé pour qu'on ne lise pas la réponse dedans. Les prénoms restent dans le lien : rien n'est envoyé à un serveur.
function versLien(p) {
  const o = new TextEncoder().encode([p.moi, p.a, p.b, p.c].join("|")).map((x, i) => x ^ (43 + i * 7 % 61));
  return btoa(String.fromCharCode(...o)).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}
function depuisLien(s) {
  try {
    const o = Uint8Array.from(atob(s.replace(/-/g, "+").replace(/_/g, "/")), c => c.charCodeAt(0)).map((x, i) => x ^ (43 + i * 7 % 61));
    const [moi, a, b, c] = new TextDecoder("utf-8", { fatal: true }).decode(o).split("|").map(propre);
    return moi && a && b && c && new Set([moi, a, b, c].map(x => x.toLowerCase())).size === 4 ? { moi, a, b, c } : null;
  } catch { return null; }
}
const recu = depuisLien((location.hash.match(/^#d=([\w-]+)$/) || [])[1] || "");
const P = recu || H.prenoms;
// Avec des prénoms choisis, l'ordre alphabétique : la place à l'écran ne dit rien.
const ORDRE = recu ? ["a", "b", "c"].sort((x, y) => P[x].localeCompare(P[y], "fr")) : H.ordre;

/* ---------- Petits outils ---------- */
const esc = s => String(s).replace(/[&<>"']/g, c => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]);
const nom = k => P[k] || k;
const de = n => (/^[aeiouyàâäéèêëîïôöùûüœæ]/i.test(n) ? "d'" : "de ") + n;
const brut = s => s.replace(/\{d:(\w+)\}/g, (_, k) => de(nom(k))).replace(/\{(\w+)\}/g, (_, k) => nom(k))
  .replace(/ ([?!:;»€])/g, "\u00a0$1").replace(/« /g, "«\u00a0").replace(/(\d) (h|€|min|s)\b/g, "$1\u00a0$2").replace(/ h (\d)/g, "\u00a0h\u00a0$1").replace(/\u00a0h (\d)/g, "\u00a0h\u00a0$1");
const tx = s => esc(brut(s));
const el = q => scene.querySelector(q);
const mmss = s => `${Math.floor(s / 60)}:${String(Math.floor(s % 60)).padStart(2, "0")}`;
const calme = matchMedia("(prefers-reduced-motion: reduce)").matches;
let avisT;
function dire(t) { avis.textContent = brut(t); avis.classList.add("on"); clearTimeout(avisT); avisT = setTimeout(() => avis.classList.remove("on"), 1900); }
const bruits = {};
function bruit(n, v = .5) { try { const a = bruits[n] ||= new Audio(`son/${n}.mp3`); a.currentTime = 0; a.volume = v; a.play().catch(() => {}); } catch {} }

const TEINTES = { a: "#7a4b86", b: "#2f7a5d", c: "#3a6ea5", moi: "#6b5a45", maman: "#a5503f", gite: "#7a7440", groupe: "#4d5a63" };
const avatar = (k, n, mini) => `<span class="av${mini ? " mini" : ""}" aria-hidden="true" style="background:${TEINTES[k] || "#666"}">${k === "groupe" ? ico.groupe : esc([...n][0].toUpperCase())}</span>`;
const S = d => `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">${d}</svg>`;
const ico = {
  messages: S('<path fill="currentColor" stroke="none" d="M12 3.5c-5 0-9 3.3-9 7.500 0 2.400 1.300 4.500 3.300 5.900-.1 1-.6 2.200-1.500 3.200 1.700-.1 3.300-.8 4.500-1.800.9.2 1.800.3 2.700.3 5 0 9-3.400 9-7.600S17 3.500 12 3.500z"/>'),
  tel: S('<path fill="currentColor" stroke="none" d="M6.600 2.900 9.200 2.500c.6-.1 1.100.2 1.300.8l1.100 3.100c.2.5 0 1.100-.4 1.400L9.600 9.100c.9 2.100 2.900 4.200 5.200 5.300l1.400-1.600c.4-.4 1-.6 1.500-.4l3 1.200c.6.2.9.8.8 1.400l-.5 2.700c-.2 1.500-1.500 2.500-3 2.400C10.500 19.600 4.100 12.900 3.800 6c-.1-1.500 1-2.900 2.800-3.100z"/>'),
  photos: S('<rect x="6.500" y="3.500" width="14.500" height="12" rx="2"/><path d="M3 8v9.500a2 2 0 0 0 2 2h12.500M7 13l3.800-3.800 3.200 3 2.500-2.200 4 3.800"/><circle cx="16.500" cy="7.300" r=".8" fill="currentColor"/>'),
  maison: S('<path d="M3.500 11 12 4l8.500 7M5.800 9.500V20h12.400V9.500"/><path d="M10 20v-5.500h4V20"/>'),
  agenda: S('<rect x="3.500" y="5" width="17" height="15.500" rx="2.500"/><path d="M3.500 10h17M8 2.800v4M16 2.800v4"/><path stroke-width="2.600" d="M8 14.300h.1M12 14.300h.1M16 14.300h.1M8 17.300h.1M12 17.300h.1"/>'),
  notes: S('<rect x="4" y="4" width="16" height="16.500" rx="2.500"/><path d="M4 9h16M7.500 13h9M7.500 16.500h6"/>'),
  groupe: S('<circle cx="9" cy="9" r="3"/><path d="M3.500 18.500c.5-3 2.700-4.500 5.500-4.500s5 1.500 5.500 4.500M15.500 6.500a2.800 2.800 0 0 1 0 5.300M17.500 14.300c1.800.6 2.800 2 3 4.200"/>'),
  play: '<svg viewBox="0 0 20 20" aria-hidden="true"><path fill="currentColor" d="M5 2.500v15l12.500-7.500z"/></svg>',
  pause: '<svg viewBox="0 0 20 20" aria-hidden="true"><path fill="currentColor" d="M4 3h4v14H4zM12 3h4v14h-4z"/></svg>',
  oui: S('<path stroke-width="2.600" d="m4.500 12.500 5 5 10-11"/>'), non: S('<circle cx="12" cy="12" r="8"/>'),
  signal: '<svg viewBox="0 0 62 14" fill="currentColor" aria-hidden="true"><rect x="0" y="9" width="3" height="5" rx="1"/><rect x="5" y="6" width="3" height="8" rx="1"/><rect x="10" y="3" width="3" height="11" rx="1"/><rect x="15" y="0" width="3" height="14" rx="1"/><rect x="31" y="1" width="26" height="12" rx="3.500" fill="none" stroke="currentColor"/><rect x="33" y="3" width="13" height="8" rx="1.500"/><rect x="58.500" y="5" width="2" height="4" rx="1"/></svg>',
};
const APPS = [["messages", "Messages", "#2563d9"], ["tel", "Téléphone", "#1f8a4c"], ["photos", "Photos", "#bf5a00"], ["maison", "Maison", "#0f7a86"], ["agenda", "Calendrier", "#cf3232"], ["notes", "Notes", "#8a6700"]];
const icone = (k) => `<span class="ico" style="background:${APPS.find(a => a[0] === k)[2]}">${ico[k]}</span>`;

/* ---------- L'état de la partie ---------- */
let G;
const neuf = () => ({ route: [["accueil"]], versees: new Map(), vus: new Set(), lus: new Set(), arrives: new Set(), reste: H.duree, passe: 0, marche: false, essais: 0, defil: {}, seg: "vocaux", textes: new Set(), choix: null });
const ici = () => G.route[G.route.length - 1];
const nonLus = () => H.conversations.reduce((n, c) => n + (G.lus.has(c.id) ? 0 : c.nonLus) , 0) + (G.arrives.has("partage") && !G.lus.has("partage") ? 1 : 0);
const vocauxNeufs = () => H.vocaux.filter(v => (!v.tard || G.arrives.has(v.id)) && !G.lus.has("v_" + v.id)).length;

let horloge = null, dernier = 0;
function tic() {
  const t = performance.now(), dt = Math.min(1, (t - dernier) / 1000); dernier = t;
  if (!G.marche || document.hidden) return;
  G.reste = Math.max(0, G.reste - dt); G.passe += dt;
  const c = el(".chrono"); if (c) { c.textContent = mmss(Math.ceil(G.reste)); c.classList.toggle("vite", G.reste <= 30); }
  const h = el(".etat span"); if (h) h.textContent = heure();
  if (G.passe > 30) arrive("josette");
  if (G.passe > 91) arrive("partage");
  if (G.reste <= 0) { G.marche = false; accuser(true); }
}
const heure = () => { const m = H.heure[0] * 60 + H.heure[1] + Math.floor((G.passe + 30) / 60); return `${Math.floor(m / 60)}:${String(m % 60).padStart(2, "0")}`; };
function lancer() { dernier = performance.now(); clearInterval(horloge); horloge = setInterval(tic, 250); G.marche = true; }

function arrive(id) {
  if (G.arrives.has(id)) return;
  G.arrives.add(id);
  const [r] = ici(), vocal = id === "josette", ouverte = !vocal && r === "conv" && ici()[1] === "a";
  if (ouverte) G.lus.add("partage");
  bruit("notification", .45);
  if (["accueil", "messages", "tel"].includes(r) || ouverte) vue();
  if (ouverte) return;
  const n = document.createElement("button");
  n.className = "notif";
  n.innerHTML = `${icone(vocal ? "tel" : "messages")}<strong>${vocal ? "Nouveau message vocal" : esc(P.a)}</strong><span>${vocal ? esc(H.vocaux[0].nom) : tx(H.directs.partage.x)}</span>`;
  n.onclick = () => { n.remove(); fermerTiroir(); G.seg = "vocaux"; G.route = vocal ? [["accueil"], ["tel"]] : [["accueil"], ["messages"], ["conv", "a"]]; vue(); };
  el(".tel")?.append(n); setTimeout(() => n.remove(), 6000);
}

/* ---------- Le début ---------- */
const tete = () => `<div class="tete">${PORTAIL ? "<span>" : '<a href="../index.html">'}<img src="../logo.jpg" alt="" width="30" height="30">CONCLUDE</${PORTAIL ? "span" : "a"}><span>Mini-enquête · 4 min</span></div>`;
function intro() {
  scene.innerHTML = `<div class="page intro">${tete()}
  <section class="feuille">
    <h1>L'un d'eux a menti.</h1>
    <figure class="photo tirage"><img src="img/vide.jpg" alt="Une boîte bleue en métal, ouverte et vide, sur une étagère"><figcaption>${tx("dimanche, 9 h 13")}</figcaption></figure>
    <p>${tx(`{moi} te confie son téléphone. Hier soir, il y avait 320 € dans cette boîte. Ce matin, plus rien. ${ORDRE.map(k => `{${k}}`).join(", ").replace(/, ([^,]*)$/, " et $1")} dormaient dans la maison. Enfin, c'est ce qu'ils disent.`)}</p>
    <button class="btn" id="go">Fouiller le téléphone</button>
  </section>
  <p class="petit">Ça se joue ici, sans rien installer. Mets le son si tu peux. Histoire inventée.</p></div>`;
  el("#go").onclick = ouverture;
  for (const p of H.photos) new Image().src = `img/${p.id}_p.jpg`;
}
function ouverture() {
  G = neuf(); scrollTo(0, 0);
  scene.innerHTML = `<div class="noir"><p>${tx("Le téléphone {d:moi}")}</p></div>`;
  setTimeout(() => {
    bruit("notification");
    const n = document.createElement("button"); n.className = "notif";
    n.innerHTML = `${icone("messages")}<strong>Week-end au vert</strong><span>${tx("{moi} : Qui a touché à la cagnotte ? Je rigole pas.")}</span>`;
    n.onclick = () => entrer([["accueil"], ["messages"], ["conv", "groupe"]]);
    el(".noir")?.append(n); n.focus({ preventScroll: true });
    el(".noir").firstElementChild.textContent = "Touche la notification";
  }, calme ? 100 : 900);
}
function entrer(route) {
  scene.innerHTML = `<div class="jeu"><div class="tel"><div class="ecran"></div>
    <div class="enquete"><button class="q" id="fin">Qui a menti ?</button><span class="chrono" role="timer" aria-label="Temps restant">${mmss(Math.ceil(G.reste))}</span><button class="c" id="carnet"></button></div></div></div>`;
  el("#fin").onclick = () => accuser(false); el("#carnet").onclick = carnet;
  if (route) G.route = route;
  try { if (!history.state?.jeu) history.pushState({ jeu: 1 }, ""); } catch {}
  vue(); lancer();
  if (!G.dit) { G.dit = 1; setTimeout(() => dire("Touche un message ou une photo pour le verser au carnet."), 1400); }
}
// Le bouton « retour » du navigateur recule dans le téléphone, il ne quitte pas la partie.
addEventListener("popstate", () => {
  if (!el(".tel")) return;
  try { history.pushState({ jeu: 1 }, ""); } catch {}
  if (el(".voile")) { if (G.reste > 0) fermerTiroir(); } else if (G.route.length > 1) reculer();
});

/* ---------- Le téléphone ---------- */
function aller(...r) { garder(); G.route.push(r); vue(); }
function reculer() { taire(); G.route.pop(); vue(); }
const cle = () => ici().join("/");
function garder() { const v = el(".vue"); if (v) G.defil[cle()] = v.scrollTop; }
function verser(id, ou, texte) {
  if (G.versees.has(id)) { G.versees.delete(id); dire("Retiré du carnet"); }
  else { G.versees.set(id, { ou, texte }); dire("Versé au carnet"); bruit("paper_slide", .35); }
  compter(); return G.versees.has(id);
}
function compter() { const b = el("#carnet"); if (b) b.innerHTML = `Carnet${G.versees.size ? ` <b>${G.versees.size}</b>` : ""}`; }
const marque = id => G.versees.has(id) ? " verse" : "";
const barre = (titre, sous, extra = "") => `<div class="barre"><button class="retour">${G.route.length > 2 ? "Retour" : "Accueil"}</button><h2>${tx(titre)}</h2>${sous ? `<p>${tx(sous)}</p>` : ""}${extra}</div>`;
const nomConv = c => c.qui ? P[c.qui] : c.nom;
const msgsDe = c => c.msgs.flatMap((m, i) => m.direct ? (G.arrives.has(m.direct) ? [{ d: m.d2, i }, { ...H.directs[m.direct], i: i + .5 }] : []) : [{ ...m, i }]);

let guetteur;
function vue() {
  const e = el(".ecran"); if (!e) return;
  const [r, x] = ici();
  e.className = "ecran" + (r === "accueil" ? " accueil" : r === "photo" ? " grande" : "");
  e.innerHTML = `<div><div class="etat"><span>${heure()}</span>${ico.signal}</div>${r === "accueil" ? "" : tetes[r](x)}</div><div class="vue" tabindex="-1">${corps[r](x)}</div>`;
  e.querySelector(".retour")?.addEventListener("click", reculer);
  const v = e.querySelector(".vue");
  if (r === "conv" && !(cle() in G.defil)) { v.scrollTop = v.scrollHeight; v.querySelectorAll("img").forEach(i => i.complete || i.addEventListener("load", () => { v.scrollTop = v.scrollHeight; }, { once: true })); }
  else v.scrollTop = G.defil[cle()] || 0;
  // Un indice est « vu » quand il est vraiment passé à l'écran.
  guetteur?.disconnect();
  guetteur = new IntersectionObserver(L => L.forEach(l => { if (l.isIntersecting) G.vus.add(l.target.dataset.k); }), { root: v, threshold: .6 });
  e.querySelectorAll("[data-k]").forEach(n => guetteur.observe(n));
  brancher[r]?.(e, x); compter();
}
const tetes = {
  messages: () => barre("Messages", `${H.conversations.length} conversations`),
  conv: id => { const c = H.conversations.find(c => c.id === id); return barre(nomConv(c), c.groupe ? `${nom("moi")}, ${ORDRE.map(nom).join(", ")}` : ""); },
  tel: () => barre("Téléphone", "", `<div class="segs"><button data-s="vocaux" aria-pressed="${G.seg === "vocaux"}">Répondeur${vocauxNeufs() ? ` (${vocauxNeufs()})` : ""}</button><button data-s="appels" aria-pressed="${G.seg === "appels"}">Appels</button></div>`),
  photos: () => barre("Photos", `${H.photos.length} photos`),
  photo: () => barre("Photo", ""),
  maison: () => barre("Maison", "Gîte des Tilleuls"),
  agenda: () => barre("Calendrier", "Ce week-end"),
  notes: () => barre("Notes", `${H.notes.length} notes`),
  note: i => barre(H.notes[i].titre, H.notes[i].quand),
};
const corps = {
  accueil: () => `<p class="proprio">${tx("Téléphone {d:moi}")}</p><div class="heure" aria-hidden="true">${heure()}</div><p class="jour">Dimanche</p>
    <div class="apps">${APPS.map(([k, n, c]) => { const b = k === "messages" ? nonLus() : k === "tel" ? vocauxNeufs() : 0; return `<button data-app="${k}"><span class="ico" style="background:${c}">${ico[k]}${b ? `<b>${b}</b>` : ""}</span>${n}</button>`; }).join("")}</div>`,
  messages: () => [...H.conversations].map(c => { const M = msgsDe(c).filter(m => m.f), m = M[M.length - 1], n = c.id === "a" ? G.arrives.has("partage") && !G.lus.has("partage") : c.nonLus && !G.lus.has(c.id);
    const jours = c.msgs.filter(m => m.d), jour = c.id === "a" && G.arrives.has("partage") ? "Aujourd'hui" : jours[jours.length - 1].d;
    return { c, m, n, o: jour === "Aujourd'hui" ? m.t : "", h: `<button class="ligne${n ? " neuf" : ""}" data-c="${c.id}">${avatar(c.qui || c.id, nomConv(c))}<strong>${esc(nomConv(c))}</strong><time>${jour === "Aujourd'hui" ? m.t : jour}</time><span class="ap">${m.f === "moi" ? "Vous : " : c.groupe ? esc(nom(m.f)) + " : " : ""}${m.x ? tx(m.x) : "Photo"}</span></button>` }; })
    .sort((x, y) => y.o.localeCompare(x.o)).map(x => x.h).join(""),
  conv: id => { const c = H.conversations.find(c => c.id === id); let avant = "";
    return `<div class="fil">${msgsDe(c).map(m => { if (m.d) { avant = ""; return `<div class="sep">${m.d}</div>`; }
      const suite = avant === m.f; avant = m.f; return bulle(m, `${id}:${m.i}`, c.groupe && !suite && m.f !== "moi", c.groupe); }).join("")}</div>`; },
  tel: () => G.seg === "vocaux" ? H.vocaux.filter(v => !v.tard || G.arrives.has(v.id)).map(v => `<div class="vocal${marque("v:" + v.id)}" data-v="${v.id}"><div class="haut2"><strong>${v.nom}</strong><time>${v.quand}</time></div>
      ${lecteur(v.s, `Écouter le message de ${v.nom}`)}${G.textes.has(v.id) ? `<p>${tx(v.x)}</p>` : ""}<div class="liens"><button data-t>${G.textes.has(v.id) ? "Masquer le texte" : "Lire le texte"}</button><button data-p>${G.versees.has("v:" + v.id) ? "Retirer du carnet" : "Verser au carnet"}</button></div></div>`).join("")
    : H.appels.filter(a => !a.tard || G.arrives.has("josette")).map(a => `<div class="ligne${a.rate ? " rate" : ""}">${avatar(a.nom === "Maman" ? "maman" : a.nom === "{c}" ? "c" : a.nom[0] === "G" ? "gite" : "x", a.nom[0] === "0" ? "?" : brut(a.nom))}<strong>${tx(a.nom)}</strong><time>${a.quand}</time><span class="ap">${tx(a.sens)}</span></div>`).join(""),
  photos: () => `<div class="grille">${H.photos.map(p => `<button data-ph="${p.id}" class="${marque("p:" + p.id)}"><img src="img/${p.id}_p.jpg" alt="${tx(p.x)}"></button>`).join("")}</div>`,
  photo: id => { const p = H.photos.find(p => p.id === id); return `<img src="img/${id}.jpg" alt="${tx(p.x)}"><div class="info"${p.k ? ` data-k="${p.k}"` : ""}><b>${p.quand}</b><span>${tx(p.de)}</span><p>${tx(p.x)}</p><button class="pin" aria-pressed="${G.versees.has("p:" + id)}">${G.versees.has("p:" + id) ? "Versée au carnet" : "Verser au carnet"}</button></div>`; },
  maison: () => `<div class="cartes"><div class="carte"><b>19,5°</b>Chauffage</div><div class="carte"><b>Fermée</b>Porte d'entrée</div></div><div class="journal">${jour(H.maison, "h", "Maison")}</div>`,
  agenda: () => `<div class="journal">${jour(H.agenda, "g", "Calendrier")}</div>`,
  notes: () => H.notes.map((n, i) => `<button class="ligne" data-n="${i}" style="grid-template-columns:minmax(0,1fr) auto"><strong>${tx(n.titre)}</strong><time>${n.quand}</time><span class="ap" style="grid-column:1/3">${tx(n.x.split("\n")[0])}</span></button>`).join(""),
  note: i => `<button class="note${marque("n:" + i)}" data-note="${i}">${tx(H.notes[i].x)}</button>`,
};
const jour = (L, c) => L.map((e, i) => e.d ? `<h3>${e.d}</h3>` : `<button class="ev${e.goutte ? " goutte" : ""}${marque(`${c}:${i}`)}" data-e="${c}:${i}"${e.k ? ` data-k="${e.k}"` : ""}><time>${e.t}</time><span>${tx(e.x)}</span>${e.y ? `<small>${tx(e.y)}</small>` : ""}</button>`).join("");
function bulle(m, id, montreNom, av) {
  const moi = m.f === "moi", k = m.k ? ` data-k="${m.k}"` : "", haut = ["foret", "tasse", "manteaux"].includes(m.p) ? " haut" : "";
  const dedans = m.p ? `<img src="img/${m.p}.jpg" alt="${tx((H.photos.find(p => p.id === m.p) || { x: "La valise rouge du tourne-disque, nouée d'une ficelle comme un cadeau, et une petite carte." }).x)}"><small>${m.t}</small>` : `${tx(m.x)}<small>${m.t}</small>`;
  return `<div class="m${moi ? " moi" : ""}">${montreNom ? `<span class="nom">${esc(nom(m.f))}</span>` : ""}${!moi && av ? avatar(m.f, nom(m.f), 1) : moi ? "" : "<span></span>"}<${id ? "button" : "span"} class="bulle${m.p ? " img" + haut : ""}${id ? marque(id) : ""}"${id ? ` data-b="${id}"` : ""}${k}>${dedans}</${id ? "button" : "span"}></div>`;
}
const ONDE = [5, 9, 14, 22, 17, 26, 12, 7, 18, 28, 21, 11, 6, 15, 24, 19, 27, 13, 8, 20, 25, 16, 10, 23, 14, 7, 18, 12, 21, 9, 5];
const lecteur = (s, nomL) => `<button class="lecteur" aria-label="${esc(nomL)}"><span class="rond">${ico.play}</span><span class="onde">${ONDE.map(h => `<i style="height:${h}px"></i>`).join("")}</span><time>${mmss(s)}</time></button>`;

let son = null;
function taire() { if (son) { son.a.pause(); son.fin(); son = null; } }
function jouer(b, fichier, s, fini) {
  if (son?.b === b) { taire(); return; }
  taire();
  const a = new Audio(`son/${fichier}.mp3`), I = [...b.querySelectorAll("i")], t = b.querySelector("time"), r = b.querySelector(".rond");
  r.innerHTML = ico.pause;
  a.ontimeupdate = () => { const p = a.currentTime / (a.duration || s); I.forEach((i, n) => i.classList.toggle("lu", n / I.length < p)); t.textContent = mmss(Math.max(0, (a.duration || s) - a.currentTime)); };
  const fin = () => { r.innerHTML = ico.play; I.forEach(i => i.classList.remove("lu")); t.textContent = mmss(s); };
  a.onended = () => { fin(); son = null; fini?.(); };
  son = { a, b, fin };
  a.play().catch(() => { taire(); dire("Le son est bloqué ici : lis le texte."); });
}

const brancher = {
  accueil: e => e.querySelectorAll("[data-app]").forEach(b => b.onclick = () => {
    if (b.dataset.app === "tel") { G.seg = "vocaux"; arriveSansBruit(); }
    aller(b.dataset.app);
  }),
  messages: e => e.querySelectorAll("[data-c]").forEach(b => b.onclick = () => aller("conv", b.dataset.c)),
  conv: (e, id) => {
    G.lus.add(id); if (id === "a" && G.arrives.has("partage")) G.lus.add("partage");
    const c = H.conversations.find(c => c.id === id);
    e.querySelectorAll("[data-b]").forEach(b => b.onclick = () => {
      const m = msgsDe(c).find(m => `${id}:${m.i}` === b.dataset.b);
      b.classList.toggle("verse", verser(b.dataset.b, `${nom(m.f)} · ${m.t}`, m.x || "Photo : " + H.photos.find(p => p.id === m.p).x));
    });
  },
  tel: e => {
    e.querySelectorAll("[data-s]").forEach(b => b.onclick = () => { taire(); G.seg = b.dataset.s; vue(); });
    e.querySelectorAll("[data-v]").forEach(d => {
      const v = H.vocaux.find(v => v.id === d.dataset.v), lu = () => { G.lus.add("v_" + v.id); if (v.k) G.vus.add(v.k); };
      d.querySelector(".lecteur").onclick = ev => { lu(); jouer(ev.currentTarget, v.son, v.s); };
      d.querySelector("[data-t]").onclick = () => { taire(); lu(); G.textes.has(v.id) ? G.textes.delete(v.id) : G.textes.add(v.id); garder(); vue(); };
      d.querySelector("[data-p]").onclick = ev => { const o = verser("v:" + v.id, `Message vocal · ${v.quand}`, v.id === "josette" && !G.vus.has("vocal") ? "Message vocal de " + v.nom : v.x); d.classList.toggle("verse", o); ev.target.textContent = o ? "Retirer du carnet" : "Verser au carnet"; };
    });
  },
  photos: e => e.querySelectorAll("[data-ph]").forEach(b => b.onclick = () => aller("photo", b.dataset.ph)),
  photo: (e, id) => { const p = H.photos.find(p => p.id === id); e.querySelector(".pin").onclick = ev => { const o = verser("p:" + id, `Photo · ${p.quand}`, p.x); ev.target.setAttribute("aria-pressed", o); ev.target.textContent = o ? "Versée au carnet" : "Verser au carnet"; }; },
  maison: e => evenements(e, H.maison, "Maison"),
  agenda: e => evenements(e, H.agenda, "Calendrier"),
  notes: e => e.querySelectorAll("[data-n]").forEach(b => b.onclick = () => aller("note", b.dataset.n)),
  note: (e, i) => { e.querySelector(".note").onclick = ev => ev.currentTarget.classList.toggle("verse", verser("n:" + i, "Note", H.notes[i].titre + " : " + H.notes[i].x.replace(/\n+/g, ", "))); },
};
function evenements(e, L, ou) { e.querySelectorAll("[data-e]").forEach(b => b.onclick = () => { const x = L[+b.dataset.e.split(":")[1]]; b.classList.toggle("verse", verser(b.dataset.e, `${ou} · ${x.t}`, x.x + (x.y ? ", " + x.y : ""))); }); }
// Ouvrir l'app Téléphone avant l'arrivée du message ne doit rien faire manquer.
function arriveSansBruit() { if (G.passe > 12) G.arrives.add("josette"); }

/* ---------- Carnet et accusation ---------- */
const DIT = k => H.conversations[0].msgs.find(m => m.k === "dit_" + k).x;
function tiroir(html, plein) {
  fermerTiroir(); taire(); garder(); avis.classList.remove("on");
  const v = document.createElement("div"); v.className = "voile"; v.innerHTML = `<div class="tiroir${plein ? " plein" : ""}" role="dialog" aria-modal="true">${html}</div>`;
  el(".tel").append(v); el(".ecran").inert = true; el(".enquete").inert = true;
  v.querySelector(".fermer")?.addEventListener("click", fermerTiroir);
  v.onclick = e => { if (e.target === v && G.reste > 0) fermerTiroir(); };
  v.querySelector("h2").tabIndex = -1; v.querySelector("h2").focus({ preventScroll: true });
  return v;
}
function fermerTiroir() { el(".voile")?.remove(); const e = el(".ecran"); if (e) { e.inert = false; el(".enquete").inert = false; } }
function carnet() {
  bruit("paper_slide", .35);
  const v = tiroir(`<div class="entete"><h2>Carnet</h2><button class="fermer" aria-label="Fermer">×</button></div>
    <div class="pieces">${[...G.versees].map(([id, p]) => `<div class="piece"><div><small>${tx(p.ou)}</small>${tx(p.texte)}</div><button data-x="${esc(id)}" aria-label="Retirer">×</button></div>`).join("") || `<p class="vide">Rien pour l'instant. Touche un message, une photo ou une ligne pour le garder ici.</p>`}</div>
    <h3 class="nt">Ce qu'ils ont dit</h3>${ORDRE.map(k => `<div class="fiche"><h3>${esc(P[k])}</h3><q>${tx(DIT(k))}</q></div>`).join("")}
    <button class="btn clair" id="conclure">Qui a menti ?</button>`, true);
  v.querySelectorAll("[data-x]").forEach(b => b.onclick = () => { G.versees.delete(b.dataset.x); garder(); vue(); carnet(); });
  v.querySelector("#conclure").onclick = () => accuser(false);
}
function accuser(fini) {
  if (fini) { el(".notif")?.remove(); bruit("notification", .3); }
  const v = tiroir(`<div class="entete"><h2>${fini ? "Temps écoulé. Qui a menti ?" : "Qui a menti ?"}</h2>${fini ? "" : `<button class="fermer" aria-label="Revenir au téléphone">×</button>`}</div>
    ${ORDRE.map(k => `<button class="fiche" data-q="${k}" aria-pressed="false"><h3>${esc(P[k])}</h3><q>${tx(DIT(k))}</q></button>`).join("")}
    <button class="btn clair tenir" id="ok" disabled><span>Choisis quelqu'un</span></button>`, true);
  const ok = v.querySelector("#ok"); let choix = null, t = null;
  v.querySelectorAll("[data-q]").forEach(b => b.onclick = () => { choix = b.dataset.q; v.querySelectorAll("[data-q]").forEach(x => x.setAttribute("aria-pressed", x === b)); ok.disabled = false; ok.firstElementChild.textContent = brut(`Maintenir : ${P[choix]} a menti`); ok.scrollIntoView({ block: "nearest" }); });
  const stop = () => { clearTimeout(t); t = null; ok.classList.remove("on"); };
  const valider = () => { stop(); if (choix) verdict(choix); };
  ok.onpointerdown = e => { if (!choix) return; try { ok.setPointerCapture(e.pointerId); } catch {} ok.classList.add("on"); t = setTimeout(valider, 900); };
  ok.onpointerup = () => { if (t) { stop(); dire("Garde le doigt appuyé."); } };
  ok.onpointercancel = stop; ok.oncontextmenu = e => e.preventDefault();
  // Clavier et lecteur d'écran : pas besoin de maintenir.
  ok.onclick = e => { if (e.detail === 0 && choix) valider(); };
}

/* ---------- La fin ---------- */
function verdict(choix) {
  G.marche = false; clearInterval(horloge); taire(); G.essais++; G.choix = choix;
  scrollTo(0, 0);
  scene.innerHTML = `<div class="machine" role="status"></div>`;
  const z = el(".machine"), T = brut(`Vérification de l'alibi {d:${choix}}…`); let i = 0;
  if (calme) { z.textContent = T; setTimeout(suite, 700); return; }
  const f = setInterval(() => { z.textContent = T.slice(0, ++i); if (i >= T.length) { clearInterval(f); setTimeout(suite, 600); } }, 34);
  function suite() { bruit("stamp", .6); choix === H.menteur ? gagne(true) : rate(choix); }
}
function rate(k) {
  scene.innerHTML = `<div class="page">${tete()}<section class="feuille"><div class="tampon non">PAS RÉSOLU</div><div class="corps">
    <h2>${tx(`Ce n'est pas ${P[k]}.`)}</h2><p>${tx(H.erreurs[k])}</p><p>${tx(H.piste)}</p>
    <div class="pile"><button class="btn" id="re">Reprendre le téléphone</button><button class="btn filet" id="voir">Voir la vérité</button></div></div></section></div>`;
  el("#re").onclick = () => { G.arrives.add("josette"); G.reste = Math.max(G.reste, H.rallonge); entrer([["accueil"]]); };
  el("#voir").onclick = () => gagne(false);
}
function gagne(trouve) {
  scrollTo(0, 0);
  const n = Object.keys(H.indices).filter(k => G.vus.has(k)).length, tot = Object.keys(H.indices).length, temps = mmss(Math.max(1, G.passe));
  const defi = trouve && G.essais === 1 ? `J'ai trouvé qui ment en ${temps}. À toi :` : "L'un d'eux a menti. Fouille le téléphone et trouve qui :";
  scene.innerHTML = `<div class="page">${tete()}
  <section class="feuille"><div class="tampon${trouve ? "" : " non"}">${trouve ? "AFFAIRE RÉSOLUE" : "LA VÉRITÉ"}</div><div class="corps">
    <h2>${tx("{a} a menti.")}</h2><p>${tx("Et voici ce qui arrive sur le téléphone {d:moi}, juste après :")}</p>
    ${trouve ? `<div class="chiffres"><div><b>${temps}</b>${G.essais > 1 ? `en ${G.essais} essais` : "du premier coup"}</div><div><b>${n} sur ${tot}</b>indices croisés</div></div>` : ""}</div></section>
  <section class="aveu" aria-label="Messages"><header>${esc(P.a)}</header><div class="fil">${H.aveu.map(m => bulle(m)).join("")}</div></section>
  <section class="feuille appli"><h2>Ici, le mensonge était gentil.</h2><div class="corps">
    ${lecteur(11, "Écouter le commandant Lacaze")}<p class="petit" id="lz">${tx("Commandant Lacaze : « Quelques minutes, un menteur. Pas mal. Moi, sur mon bureau, j'ai des affaires où personne ne ment pour faire plaisir. Quand vous voulez. »")}</p>
    <div class="marque"><img src="../logo.jpg" alt="" width="68" height="68"><div><b>${tx("CONCLUDE : Jeu d'enquête")}</b><span class="petit">Un téléphone à fouiller, mais avec des affaires complètes.</span></div></div>
    <p>${tx("Quatre suspects, huit minutes, des appels qui tombent pendant que tu cherches. Et cette fois, quelqu'un a vraiment quelque chose à cacher.")}</p>
    <div class="captures"><img src="img/appli2.jpg" alt="Le dossier d'une affaire"><img src="img/appli3.jpg" alt="Le téléphone à fouiller"><img src="img/appli5.jpg" alt="Une conversation"></div>
    <a class="btn" id="store" href="${STORE}"${ONGLET}>Télécharger sur l'App Store</a>
    <p class="petit">${tx("Gratuit. Sans pub, sans achat, sans compte. Uniquement sur iPhone, iOS 17 ou plus.")}<span id="pasios"></span></p>
    <div class="qr"><img src="img/qr.svg" alt="Code à scanner pour ouvrir l'App Store"><p class="petit">Tu es sur un ordinateur ? Scanne ce code avec l'appareil photo de ton iPhone.</p></div></div></section>
  ${PORTAIL ? "" : `<section class="feuille"><h2>Mets tes potes dedans.</h2><div class="corps"><p>La même enquête, avec vos prénoms. Tu choisis qui ment. Eux doivent le découvrir.</p>
    <form class="champs" id="potes" autocomplete="off" novalidate>
      <label for="p_moi">Ton prénom<input id="p_moi" maxlength="14" placeholder="Le téléphone sera le tien"></label>
      <label for="p_a">Qui a menti ?<input id="p_a" maxlength="14"></label>
      <label for="p_b">Un autre pote<input id="p_b" maxlength="14"></label>
      <label for="p_c">Encore un<input id="p_c" maxlength="14"></label>
      <p class="faute" id="faute" role="alert" hidden></p>
      <button class="btn">Créer le lien</button></form>
    <div id="pret" class="pile" hidden></div>
    <p class="petit">Les prénoms restent dans le lien. Rien n'est enregistré.</p></div></section>`}
  <div class="pile">${PORTAIL && !PORTAIL.lien ? "" : `<button class="btn clair" id="defier">Envoyer ce défi à quelqu'un</button>`}<button class="btn filet" id="rejouer">Rejouer</button></div>
  <section class="feuille"><h2>Comment on pouvait le savoir</h2><ul class="preuves">${Object.entries(H.indices).map(([k, t]) => `<li><span class="${G.vus.has(k) ? "vu" : "rate"}">${G.vus.has(k) ? ico.oui : ico.non}</span><span>${tx(t)}<small>${G.vus.has(k) ? "Tu l'as vu" : "Pas vu"}</small></span></li>`).join("")}</ul>
    <p>${tx("Il ne reste que {a}, qui disait dormir jusqu'à 9 h.")}</p></section>
  <footer>© 2026 Akaito Games · Histoire inventée, images et voix créées avec une IA · <a href="${PORTAIL ? "https://aizenpyth.github.io/JEU-MOBILE/confidentialite.html" : "../confidentialite.html"}"${ONGLET}>Confidentialité</a></footer></div>`;
  if (!/iPhone|iPad|iPod/.test(navigator.userAgent) && /Android/.test(navigator.userAgent)) el("#pasios").textContent = " Tu es sur Android ? Envoie-la à un pote qui a un iPhone.";
  el(".appli .lecteur").onclick = e => jouer(e.currentTarget, "lacaze", 11);
  el("#rejouer").onclick = () => { taire(); intro(); scrollTo(0, 0); };
  if (el("#defier")) el("#defier").onclick = () => partager(defi, PORTAIL ? PORTAIL.lien : location.origin + location.pathname + (recu ? location.hash : ""));
  if (el("#potes")) el("#potes").onsubmit = e => {
    e.preventDefault();
    const p = Object.fromEntries(["moi", "a", "b", "c"].map(k => [k, propre(el("#p_" + k).value)])), f = el("#faute");
    const manque = ["moi", "a", "b", "c"].find(k => !p[k]), double = new Set(Object.values(p).map(x => x.toLowerCase())).size < 4;
    f.hidden = !(manque || double); f.textContent = manque ? "Il faut quatre prénoms." : double ? "Il faut quatre prénoms différents." : "";
    if (manque) { el("#p_" + manque).focus(); return; }
    if (double) return;
    const url = location.origin + location.pathname + "#d=" + versLien(p);
    const trois = [p.a, p.b, p.c].sort((x, y) => x.localeCompare(y, "fr")), texte = brut(`Je te confie mon téléphone. ${trois[0]}, ${trois[1]} ou ${trois[2]} : l'un des trois a menti. Trouve qui :`);
    const z = el("#pret"); z.hidden = false;
    z.innerHTML = `<p>${esc(texte)}</p><p class="lien">${esc(url)}</p><a class="btn wa" target="_blank" rel="noopener" href="https://wa.me/?text=${encodeURIComponent(texte + " " + url)}">Envoyer sur WhatsApp</a><button class="btn filet" type="button" id="copier">Copier le lien</button>`;
    el("#copier").onclick = () => copier(texte + " " + url); z.scrollIntoView({ block: "center", behavior: calme ? "auto" : "smooth" });
  };
}
async function partager(texte, url) {
  if (navigator.share) { try { await navigator.share({ text: brut(texte), url }); return; } catch (e) { if (e.name === "AbortError") return; } }
  copier(brut(texte) + " " + url);
}
async function copier(t) { try { await navigator.clipboard.writeText(t); dire("Copié. Colle-le où tu veux."); } catch { dire("La copie est bloquée ici : sélectionne le lien à la main."); } }
addEventListener("hashchange", () => location.reload());
document.addEventListener("visibilitychange", () => { dernier = performance.now(); if (document.hidden) taire(); });
intro();
}
