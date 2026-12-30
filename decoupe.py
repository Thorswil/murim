# Découpe la planche des emblèmes : python3 decoupe.py planche.jpg sortie/
# sortie/transparent/<Cle>.png : emblème seul ; sortie/<Cle>.png : médaillon ivoire, l'image à envoyer sur Roblox
import sys, os
import numpy as np
from PIL import Image, ImageDraw
KEYS = "Shaolin MontHua Peng Namgung Tang Murong Zhuge Culte Wudang Kunlun Emei Kongtong Qingcheng Zhongnan Mendiants ForetVerte CoursDeau HallMort Sang Glace Bete Soleil Potala Hao".split()
IVORY = np.array([246, 239, 222.0]); GOLD = (186, 146, 66, 255)
src, out = Image.open(sys.argv[1]).convert("RGB"), sys.argv[2]
os.makedirs(out + "/transparent", exist_ok=True)
W, H = src.size; cw, ch = W / 6, H / 4
for n, key in enumerate(KEYS):
    c, r = n % 6, n // 6
    cell = src.crop((round(c * cw + 6), round(r * ch + 26 * W / 2576), round((c + 1) * cw - 6), round(r * ch + 302 * W / 2576)))
    a = np.asarray(cell).astype(float)
    bg = np.median(np.concatenate([a[:, :12].reshape(-1, 3), a[:, -12:].reshape(-1, 3)]), axis=0)
    # Fond clair et neutre : on retrouve l'opacité, puis la couleur sans le blanc
    alpha = np.clip((np.max(bg - a, axis=2) - 9) / 60, 0, 1)
    fg = np.where(alpha[..., None] > 0, (a - bg * (1 - alpha[..., None])) / np.maximum(alpha[..., None], 0.05), 0).clip(0, 255)
    ys, xs = np.where(alpha > 0.3)
    x0, x1, y0, y1 = xs.min() - 2, xs.max() + 3, ys.min() - 2, ys.max() + 3
    art = Image.fromarray(np.dstack([fg, alpha * 255]).astype("uint8"), "RGBA").crop((x0, y0, x1, y1))
    print(key, art.size, (cell.size[0] - x1, x0, y0, cell.size[1] - y1))
    def fit(size, box):
        k = box / max(art.size); s = art.resize((round(art.width * k), round(art.height * k)), Image.LANCZOS)
        page = Image.new("RGBA", (size, size), (0, 0, 0, 0)); page.alpha_composite(s, ((size - s.width) // 2, (size - s.height) // 2)); return page
    fit(512, 496).save(f"{out}/transparent/{key}.png")
    k = 3; d = Image.new("RGBA", (512 * k, 512 * k), (0, 0, 0, 0)); p = ImageDraw.Draw(d)
    p.ellipse((3 * k, 3 * k, 509 * k, 509 * k), fill=GOLD); p.ellipse((15 * k, 15 * k, 497 * k, 497 * k), fill=(*IVORY.astype(int), 255))
    d = d.resize((512, 512), Image.LANCZOS)
    half = np.hypot(art.width, art.height)
    # le plus grand rayon réellement dessiné, pour remplir le disque sans toucher l'anneau
    yy, xx = np.where(np.asarray(art)[..., 3] > 60); rad = np.hypot(xx - art.width / 2, yy - art.height / 2).max()
    d.alpha_composite(fit(512, max(art.size) * 222 / rad)); d.save(f"{out}/{key}.png")
