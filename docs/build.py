#!/usr/bin/env python3
"""Génère le site dans docs/public, depuis le dépôt lui-même.

    python3 docs/build.py

- Modules : lus dans omarchy-post-install/modules et macos/modules (2e ligne :
  description, « # Désactivé par défaut » en 3e ligne), comme les setup.sh.
- Dates et derniers changements : lus dans git (il faut l'historique complet).
- Raccourcis et commandes : docs/contenu.json. Chaque ligne cite un texte qui
  doit exister dans son fichier source ; sinon la génération échoue, pour ne
  pas documenter ce qui n'existe plus.

docs/page.html est un string.Template : $nom y est remplacé, un $ littéral
s'écrit $$.

Python seul, sans dépendance.
"""

import json
import re
import subprocess
import sys
from datetime import date
from html import escape
from pathlib import Path
from string import Template
from urllib.parse import quote

DOCS = Path(__file__).resolve().parent
ROOT = DOCS.parent
GITHUB = "https://github.com/c4software/dotarchy"
SETUPS = [
    ("omarchy", "Omarchy", "omarchy-post-install"),
    ("macos", "macOS", "macos"),
]
VIVANT = ["omarchy-post-install", "common-no-omarchy", "macos"]
MOIS = "janv. févr. mars avr. mai juin juil. août sept. oct. nov. déc.".split()


def git(*args):
    return subprocess.run(
        ["git", "-C", str(ROOT), *args], check=True, capture_output=True, encoding="utf-8"
    ).stdout


def date_fr(iso):
    d = date.fromisoformat(iso)
    jour = "1er" if d.day == 1 else d.day
    return f"{jour} {MOIS[d.month - 1]} {d.year}"


def temps(iso):
    return f'<time datetime="{iso}">{date_fr(iso)}</time>'


def blob(chemin):
    return f"{GITHUB}/blob/main/{quote(chemin)}"


def lire_modules(cle, dossier):
    modules = []
    for fichier in sorted((ROOT / dossier / "modules").glob("[0-9]*.sh")):
        lignes = fichier.read_text(encoding="utf-8").splitlines() + [""] * 3
        chemin = str(fichier.relative_to(ROOT))
        modules.append({
            "nom": re.sub(r"^[0-9]+-", "", fichier.stem),
            "ancre": quote(f"{cle}-" + re.sub(r"^[0-9]+-", "", fichier.stem)),
            "description": lignes[1].removeprefix("# "),
            "actif": lignes[2] != "# Désactivé par défaut",
            "chemin": chemin,
            "date": git("log", "-1", "--format=%cs", "--", chemin).strip(),
        })
    return modules


def html_carres(modules):
    sortie = []
    for m in modules:
        etat = "actif" if m["actif"] else "inactif"
        texte = escape(f"{m['nom']} : " + ("coché" if m["actif"] else "désactivé par défaut"))
        sortie.append(
            f'<li><a href="#{m["ancre"]}" data-etat="{etat}" title="{texte}" aria-label="{texte}"></a></li>'
        )
    return "".join(sortie)


def html_modules(modules):
    sortie = []
    for m in modules:
        puce = "" if m["actif"] else '<span class="chip">désactivé par défaut</span>'
        sortie.append(
            f'<li id="{m["ancre"]}">{puce}'
            f'<h3><a href="{blob(m["chemin"])}">{escape(m["nom"])}</a></h3>'
            f'<p>{escape(m["description"])}</p>'
            f'<p class="date">{temps(m["date"]) if m["date"] else ""}</p></li>'
        )
    return "".join(sortie)


def html_tables(groupes, balise):
    """Un tableau par groupe ; vérifie que chaque ligne existe dans sa source."""
    sortie, erreurs = [], []
    for g in groupes:
        rangs = []
        for nom, description, preuve, *autre in g["lignes"]:
            source = autre[0] if autre else g["source"]
            fichier = ROOT / source
            if not fichier.is_file() or preuve not in fichier.read_text(encoding="utf-8"):
                erreurs.append(f"« {nom} » : {preuve!r} introuvable dans {source}")
            rangs.append(
                f'<tr><th scope="row"><a href="{blob(source)}"><{balise}>{escape(nom)}</{balise}></a></th>'
                f"<td>{escape(description)}</td></tr>"
            )
        note = f'<p class="muted">{escape(g["note"])}</p>' if "note" in g else ""
        sortie.append(f'<div><h3>{escape(g["titre"])}</h3>{note}<table>{"".join(rangs)}</table></div>')
    return "".join(sortie), erreurs


def couper_sujet(sujet):
    """(titre, détail) : à « — », sinon, pour un sujet long, à la première
    virgule ou parenthèse qui laisse un titre lisible."""
    titre, tiret, detail = sujet.partition(" — ")
    if not tiret and len(sujet) > 90:
        coupe = re.search(r", | (?=\()", sujet[30:])
        if coupe:
            titre = sujet[: 30 + coupe.start()]
            detail = sujet[30 + coupe.end():]
    return titre, detail[:1].upper() + detail[1:]


def espaces_fr(page):
    """Espaces insécables de la ponctuation française, dans le texte affiché
    seulement : ni balises et attributs, ni <head>, ni commandes à copier."""
    tete, body, corps = page.partition("<body>")
    intact = r"(<(pre|code|kbd)\b.*?</\2>|<[^>]*>)"
    sortie, fin = [], 0
    for balise in re.finditer(intact, corps, re.S):
        sortie += [insecables(corps[fin:balise.start()]), balise.group()]
        fin = balise.end()
    return tete + body + "".join(sortie) + insecables(corps[fin:])


def insecables(texte):
    return re.sub(r" ([:;!?»])", "\u00a0\\1", texte).replace("« ", "«\u00a0")


def html_changements(recents, anciens):
    """(tuiles des derniers commits, journal des précédents, leur nombre)"""
    tuiles, journal = [], []
    lignes = git(
        "log", f"-{recents + anciens}", "--no-merges", "--format=%H%x09%cs%x09%s", "--", *VIVANT
    ).strip().split("\n")
    for i, ligne in enumerate(lignes):
        commit, jour, sujet = ligne.split("\t", 2)
        # Le journal n'affiche pas le détail : il ne coupe qu'au tiret
        titre, detail = couper_sujet(sujet) if i < recents else (sujet.partition(" — ")[0], "")
        lien = f'<a href="{GITHUB}/commit/{commit}">{escape(titre)}</a>'
        if i < recents:
            detail = f"<p>{escape(detail)}</p>" if detail else ""
            tuiles.append(f'<li><p class="date">{temps(jour)}</p><h3>{lien}</h3>{detail}</li>')
        else:
            journal.append(f'<li><span class="muted">{temps(jour)}</span><span>{lien}</span></li>')
    return "".join(tuiles), "".join(journal), len(journal)


def main():
    if git("rev-parse", "--is-shallow-repository").strip() == "true":
        sys.exit("Historique git incomplet : les dates seraient fausses (fetch-depth: 0).")

    contenu = json.loads((DOCS / "contenu.json").read_text(encoding="utf-8"))
    raccourcis, erreurs = html_tables(contenu["raccourcis"], "kbd")
    commandes, erreurs_commandes = html_tables(contenu["commandes"], "code")
    erreurs += erreurs_commandes
    if erreurs:
        sys.exit("docs/contenu.json n'est plus à jour :\n- " + "\n- ".join(erreurs))

    valeurs = {"github": GITHUB, "raccourcis": raccourcis, "commandes": commandes}
    tous, inactifs = [], []
    for cle, systeme, dossier in SETUPS:
        modules = lire_modules(cle, dossier)
        tous += modules
        inactifs += [
            f'<a href="#{m["ancre"]}">{escape(m["nom"])}</a> ({systeme})'
            for m in modules if not m["actif"]
        ]
        valeurs[f"{cle}_nombre"] = len(modules)
        valeurs[f"{cle}_carres"] = html_carres(modules)
        valeurs[f"{cle}_modules"] = html_modules(modules)
    valeurs["actifs"] = sum(m["actif"] for m in tous)
    valeurs["inactifs"] = len(tous) - valeurs["actifs"]
    valeurs["total"] = len(tous)
    valeurs["liste_inactifs"] = ", ".join(inactifs)
    valeurs["changements"], valeurs["journal"], valeurs["journal_nombre"] = html_changements(6, 24)
    valeurs["maj"] = temps(git("log", "-1", "--format=%cs", "--", *VIVANT).strip())

    public = DOCS / "public"
    public.mkdir(exist_ok=True)
    page = espaces_fr(Template((DOCS / "page.html").read_text(encoding="utf-8")).substitute(valeurs))
    (public / "index.html").write_text(page, encoding="utf-8")
    # Les anciennes adresses (/docs/keybindings/…) tombent ici
    (public / "404.html").write_text((DOCS / "404.html").read_text(encoding="utf-8"), encoding="utf-8")
    print(f"{public / 'index.html'} : {len(tous)} modules, {len(page) // 1024} Kio")


if __name__ == "__main__":
    main()
