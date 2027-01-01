// Macht aus den Listen von tests/kirmesspiel/bild.luau Bilder in Handygröße: die Karte grob in 3D, darüber die echte Oberfläche.
// Näherung, kein Bild aus Roblox: einfache Klötze statt 3D-Modellen, andere Schrift, vereinfachtes Licht.
// Start: node karte/kirmes/schirm.mjs <Ordner mit .json> <three.min.js>   (die Bilder landen daneben als .png)
import { createRequire } from "node:module"
import fs from "node:fs"
import path from "node:path"
const { chromium } = createRequire(import.meta.url)("playwright")
const [ordner, three, nur] = process.argv.slice(2)
const wurzel = path.join(path.dirname(new URL(import.meta.url).pathname), "../..")
const B = 844, H = 390
const bild = (n) => "data:image/png;base64," + fs.readFileSync(path.join(wurzel, "symbole", n)).toString("base64")
const SYMBOLE = { 72876607774501: bild("symbole.png"), 84756142948440: bild("symbole2.png"), 89544460104468: bild("symbole3.png") }

function male({ d, SYMBOLE, B, H }) {
	document.body.style.cssText = "margin:0;background:#000;overflow:hidden"
	// Welt
	for (const k of ["teile", "lichter"]) if (!Array.isArray(d[k])) d[k] = []
	const T = THREE
	const szene = new T.Scene()
	const nacht = new T.Color(0.012, 0.016, 0.026)
	szene.background = nacht
	szene.fog = new T.FogExp2(nacht, 0.02)
	szene.add(new T.AmbientLight(0x8090b0, 0.14))
	const lage = (o, c) => {
		const m = new T.Matrix4().set(c[3], c[4], c[5], c[0], c[6], c[7], c[8], c[1], c[9], c[10], c[11], c[2], 0, 0, 0, 1)
		o.matrixAutoUpdate = false
		o.matrix.copy(m)
		o.updateMatrixWorld(true)
	}
	for (const t of d.teile) {
		const [x, y, z] = t.mass
		const k = new T.Color().setRGB(...(t.farbe || [0.6, 0.6, 0.6]), T.SRGBColorSpace)
		const g = t.form === "Ball" ? new T.SphereGeometry(Math.min(x, y, z) / 2, 20, 14)
			: t.form === "Cylinder" ? new T.CylinderGeometry(Math.min(y, z) / 2, Math.min(y, z) / 2, x, 18).rotateZ(Math.PI / 2)
			: new T.BoxGeometry(x, y, z)
		const m = new T.Mesh(g, t.neon ? new T.MeshBasicMaterial({ color: k }) : new T.MeshStandardMaterial({ color: k, roughness: 0.85 }))
		lage(m, t.ort)
		szene.add(m)
	}
	const c = d.kamera
	const kamera = new T.PerspectiveCamera(d.winkel, B / H, 0.1, 400)
	lage(kamera, c)
	const ort = new T.Vector3(c[0], c[1], c[2])
	d.lichter.sort((a, b) => ort.distanceTo(new T.Vector3(...a.ort)) - ort.distanceTo(new T.Vector3(...b.ort)))
	for (const l of d.lichter.slice(0, 14)) {
		const p = new T.PointLight(new T.Color(...l.farbe), l.hell * 16, l.weite, 1.6)
		p.position.set(...l.ort)
		szene.add(p)
	}
	if (d.lampe) {
		const s = new T.SpotLight(0xffe2b8, 110, 60, 0.73, 0.7, 1.5)
		s.position.copy(ort)
		s.target.position.copy(ort).add(new T.Vector3(-c[5], -c[8], -c[11]))
		szene.add(s, s.target)
	}
	const r = new T.WebGLRenderer({ antialias: true, preserveDrawingBuffer: true })
	r.setPixelRatio(2)
	r.setSize(B, H)
	r.toneMapping = T.ACESFilmicToneMapping
	document.body.append(r.domElement)
	r.render(szene, kamera)

	// Oberfläche
	const px = (v) => v + "px", f = (k, a) => `rgba(${k.map((v) => Math.round(v * 255))},${a})`
	const mess = document.createElement("canvas").getContext("2d")
	const SCHRIFT = "Inter,'DejaVu Sans',sans-serif"
	let wohin = document.body
	const geh = (o, x, y, b, h, z, sicht = 1) => {
		o.kinder = Array.isArray(o.kinder) ? o.kinder : [] // leere Listen kommen als {} an
		if (o.ClassName === "SurfaceGui") {
		} else if (o.ClassName === "ScreenGui") {
			if (o.ScreenInsets === "DeviceSafeInsets") { x += 47; b -= 94 }
		} else if (Array.isArray(o.Size) && o.Size.length === 4) {
			const g = o.Size, p = o.Position || [0, 0, 0, 0], a = o.AnchorPoint || [0, 0]
			let nb = g[0] * b + g[1], nh = g[2] * (o.SizeConstraint === "RelativeXX" ? b : h) + g[3]
			for (const k of o.kinder) if (k.ClassName === "UISizeConstraint") {
				if (k.MinSize) nb = Math.max(nb, k.MinSize[0])
				if (k.MaxSize) nb = Math.min(nb, k.MaxSize[0])
			}
			x += p[0] * b + p[1] - a[0] * nb
			y += p[2] * h + p[3] - a[1] * nh
			b = nb; h = nh
			const e = document.createElement("div"), s = e.style
			s.cssText = `position:absolute;box-sizing:border-box;left:${px(x)};top:${px(y)};width:${px(b)};height:${px(h)};z-index:${z}`
			if (o.BackgroundTransparency < 1) s.background = f(o.BackgroundColor3, 1 - (o.BackgroundTransparency || 0))
			sicht *= 1 - (o.GroupTransparency || 0)
			s.opacity = sicht
			let verlauf = false, grenze = [9, 100]
			for (const k of o.kinder) {
				if (k.ClassName === "UICorner") s.borderRadius = px(Math.min(k.CornerRadius[0] * Math.min(b, h) + k.CornerRadius[1], Math.min(b, h) / 2))
				if (k.ClassName === "UIStroke") s.boxShadow = `0 0 0 ${k.Thickness}px ${f(k.Color, 1 - (k.Transparency || 0))}`
				if (k.ClassName === "UIGradient") verlauf = true
				if (k.ClassName === "UITextSizeConstraint") grenze = [k.MinTextSize, k.MaxTextSize]
			}
			if (verlauf && o.Name === "Aufgabe") s.maskImage = s.webkitMaskImage = "linear-gradient(90deg,transparent,#000 13%,#000 87%,transparent)"
			if (o.Image) {
				const nr = o.Image.match(/\d+/), q = o.ImageRectOffset || [0, 0], feld = b / 256
				if (SYMBOLE[nr]) {
					s.maskImage = s.webkitMaskImage = `url(${SYMBOLE[nr]})`
					s.maskSize = s.webkitMaskSize = `${(nr == 84756142948440 ? 512 : 768) * feld}px auto`
					s.maskPosition = s.webkitMaskPosition = `${-q[0] * feld}px ${-q[1] * feld}px`
					s.background = f(o.ImageColor3, 1 - (o.ImageTransparency || 0))
				}
			}
			if (/^Text/.test(o.ClassName) && o.Text && !(o.TextTransparency >= 1)) {
				const fett = /Bold/.test(o.Font) ? 700 : 500
				const zeilen = (n) => {
					mess.font = `${fett} ${n * 0.95}px ${SCHRIFT}`
					const breit = mess.measureText(o.Text).width
					return o.TextWrapped ? (Math.ceil(breit / b) * n * 1.15 <= h) : breit <= b && n <= h
				}
				let n = o.TextSize || 14
				if (o.TextScaled) { n = Math.min(grenze[1], h); while (n > grenze[0] && !zeilen(n)) n -= 0.5 }
				const sitzt = zeilen(n)
				if (!sitzt) window.zuEng = (window.zuEng || []).concat(o.Text)
				const ausrichten = { Left: "flex-start", Right: "flex-end" }[o.TextXAlignment] || "center"
				s.display = "flex"; s.alignItems = "center"; s.justifyContent = ausrichten; s.textAlign = "center"
				s.font = `${fett} ${n * 0.95}px ${SCHRIFT}`
				s.whiteSpace = o.TextWrapped ? "normal" : "nowrap"
				s.color = f(o.TextColor3, 1 - (o.TextTransparency || 0))
				if (o.TextStrokeTransparency < 1) s.textShadow = `0 0 3px rgba(0,0,0,${1.2 - o.TextStrokeTransparency}),0 0 2px #000`
				e.append(Object.assign(document.createElement("span"), { textContent: o.Text }))
				window.klein = Math.min(window.klein || 99, n)
			}
			if (o.Rotation) s.transform = `rotate(${o.Rotation}deg)`
			wohin.append(e)
			if (o.Rotation) { // Kinder drehen sich mit
				const alt = wohin; wohin = e
				for (const k of o.kinder) geh(k, 0, 0, b, h, z + 1, 1)
				wohin = alt
				return
			}
		}
		for (const k of o.kinder) geh(k, x, y, b, h, z + 1, sicht)
	}
	// Flächen in der Welt: die vordere Seite des Teils perspektivisch auf den Schirm gelegt (Verdeckung wird nicht beachtet)
	for (const o of Array.isArray(d.flaechen) ? d.flaechen : []) {
		const [W, H2] = o.feld, [sx, sy, sz] = o.mass
		const teil = new T.Object3D()
		lage(teil, o.ort)
		const lokal = new T.Matrix4().set(-sx / W, 0, 0, sx / 2, 0, -sy / H2, 0, sy / 2, 0, 0, 1, -sz / 2, 0, 0, 0, 1)
		const schirm = new T.Matrix4().set(B / 2, 0, 0, B / 2, 0, -H / 2, 0, H / 2, 0, 0, 1, 0, 0, 0, 0, 1)
		const mitte = new T.Vector3(o.ort[0], o.ort[1], o.ort[2])
		if (mitte.clone().applyMatrix4(kamera.matrixWorldInverse).z > -1) continue
		const normal = new T.Vector3(-o.ort[5], -o.ort[8], -o.ort[11])
		if (normal.dot(ort.clone().sub(mitte)) < 0) continue
		const m = schirm.multiply(kamera.projectionMatrix).multiply(kamera.matrixWorldInverse).multiply(teil.matrixWorld).multiply(lokal)
		m.elements[2] = m.elements[6] = m.elements[14] = 0; m.elements[10] = 1
		wohin = document.createElement("div")
		wohin.style.cssText = `position:absolute;left:0;top:0;width:${W}px;height:${H2}px;z-index:1;transform-origin:0 0;transform:matrix3d(${m.elements.join()})`
		document.body.append(wohin)
		geh(o, 0, 0, W, H2, 1)
	}
	wohin = document.body
	d.gui.sort((a, b) => (a.DisplayOrder || 0) - (b.DisplayOrder || 0)).forEach((g, i) => geh(g, 0, 0, B, H, 10 + i * 50))
	return { zuEng: window.zuEng || [], klein: window.klein }
}

const browser = await chromium.launch({ args: ["--use-gl=swiftshader", "--enable-unsafe-swiftshader"] })
const dateien = fs.readdirSync(ordner).filter((n) => n.endsWith(".json") && (!nur || n.includes(nur)))
await Promise.all([0, 1, 2, 3].map(async (nr) => {
	for (let i = nr; i < dateien.length; i += 4) {
		const name = dateien[i]
		const seite = await browser.newPage({ viewport: { width: B, height: H }, deviceScaleFactor: 2 })
		await seite.addScriptTag({ path: three })
		const d = JSON.parse(fs.readFileSync(path.join(ordner, name), "utf8"))
		const e = await seite.evaluate(male, { d, SYMBOLE, B, H })
		await seite.screenshot({ path: path.join(ordner, name.replace(".json", ".png")) })
		console.log(name, "kleinste Schrift", e.klein, e.zuEng.length ? "ZU ENG: " + e.zuEng.join(" | ") : "")
		await seite.close()
	}
}))
await browser.close()
