import textwrap, html, pathlib
H = pathlib.Path(__file__).parent
paras = H.joinpath("m1_rabin.txt").read_text().strip().split("\n")
lines = []
for p in paras:
    w = textwrap.wrap(p, 76)
    lines += w
rows = "".join(f'<tr><td class="ln">{i if i % 5 == 0 else ""}</td><td>{html.escape(l)}</td></tr>' for i, l in enumerate(lines, 1))
CSS = """@page{size:A4;margin:18mm 18mm 16mm}body{font-family:'Liberation Sans',Arial,sans-serif;font-size:11pt;line-height:1.45;color:#111}
.kopf{display:flex;justify-content:space-between;border-bottom:1.5px solid #000;padding-bottom:4px;margin-bottom:10px}
.meta{font-size:10.5pt;margin:6px 0 10px}h1{font-size:14pt;text-align:center;text-decoration:underline;margin:10px 0}
h2{font-size:12pt;margin:14px 0 6px}ol li{margin-bottom:7px}table{border-collapse:collapse}td{vertical-align:top;padding:0}
td.ln{width:30px;font-size:9.5pt;color:#444;padding-right:10px;text-align:right}.q{font-size:9pt;font-style:italic;margin-top:6px}
.page{break-after:page}img{width:100%;border:1px solid #888}.kl{font-size:10pt}
.eh td,.eh th{border:1px solid #444;padding:5px 7px;font-size:10pt}.eh{width:100%}.eh th{background:#eee}"""
KOPF = '<div class="kopf"><span>LK G 13</span><span><b>Probeklausur</b></span><span>Übung, 18.11.26</span></div>'
aufg = """<h1>Thema: Der Oslo-Friedensprozess</h1>
<h2>Arbeitsaufträge:</h2><ol>
<li>Präsentieren Sie die vorliegende Quelle M1. (AFB I) <i>[10 P.]</i></li>
<li>Analysieren Sie die Quelle M1 unter Berücksichtigung der sprachlichen Gestaltung. (AFB II) <i>[20 P.]</i></li>
<li>Erläutern Sie die Absichten des Redners vor dem Hintergrund des historischen Kontextes. (AFB II) <i>[25 P.]</i></li>
<li>Präsentieren und analysieren Sie die Quelle M2, indem Sie primär auf die Darstellung und Wirkung eingehen. (AFB I/II) <i>[20 P.]</i></li>
<li>Beurteilen Sie, inwiefern die in M1 und M2 zum Ausdruck kommende Hoffnung auf Frieden aus heutiger Sicht berechtigt war. (AFB III) <i>[25 P.]</i></li></ol>
<p class="kl">Zeit: 3 Schulstunden (135 min) · Hilfsmittel: Duden · Zeitplan: 15 min Lesen · 10 · 30 · 30 · 20 · 30 min</p>"""
m1 = f"""<h2>M1: Rede des israelischen Ministerpräsidenten Jitzchak Rabin bei der Unterzeichnung der Grundsatzerklärung (Oslo I) am 13. September 1993 in Washington (Auszug)</h2>
<table>{rows}</table>
<p class="q">Übersetzung (gekürzt) nach der englischen Fassung der Rede: Economic Cooperation Foundation, „Israeli PM Rabin's Speech at the Signing of the Declaration of Principles (1993)“, https://content.ecf.org.il/files/M00878_RabinDOPSpeech1993English.pdf, zuletzt abgerufen am 17.11.26. Eigene Übersetzung für Übungszwecke.</p>"""
m2 = """<h2>M2: Foto von der Unterzeichnung der Grundsatzerklärung vor dem Weißen Haus in Washington, 13. September 1993</h2>
<img src="handschlag.jpg">
<p class="q">Fotograf: Vince Musi / The White House. Gemeinfrei (Werk der US-Regierung). Entnommen aus: Wikimedia Commons, „Bill Clinton, Yitzhak Rabin, Yasser Arafat at the White House 1993-09-13.jpg“, zuletzt abgerufen am 17.11.26.</p>
<p style="text-align:center;margin-top:30px"><b>Viel Erfolg!</b></p>"""
H.joinpath("probeklausur.html").write_text(f'<!doctype html><html lang="de"><head><meta charset="utf-8"><style>{CSS}</style></head><body><div class="page">{KOPF}{aufg}{m1}</div><div>{KOPF}{m2}</div></body></html>')
eh = H.joinpath("erwartungshorizont.html.part").read_text()
H.joinpath("erwartungshorizont.html").write_text(f'<!doctype html><html lang="de"><head><meta charset="utf-8"><style>{CSS}</style></head><body><div class="kopf"><span>LK G 13</span><span><b>Erwartungshorizont Probeklausur</b></span><span>Oslo 1993</span></div>{eh}</body></html>')
print(len(lines), "Zeilen")
