"""Ubah laporan.typ menjadi DOCX format IEEE (A4, Times New Roman 10 pt, dua kolom).

Pakai dari folder Tugas Proyek:
    python3 laporan/sumber/buat_docx.py
Hasil: laporan/D082261017_Muh Fauzi Ramadhan Nugraha_ProyekML.docx
"""
import copy
import re
import subprocess
import tempfile
from pathlib import Path

from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_COLOR_INDEX
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor

SUMBER = Path(__file__).resolve().parent
PROYEK = SUMBER.parents[1]
KELUAR = PROYEK / "laporan" / "D082261017_Muh Fauzi Ramadhan Nugraha_ProyekML.docx"
LEBAR_KOLOM = Cm(8.6)
HITAM = RGBColor(0, 0, 0)


def romawi(n):
    angka = [(10, "X"), (9, "IX"), (5, "V"), (4, "IV"), (1, "I")]
    hasil = ""
    for nilai, huruf in angka:
        while n >= nilai:
            hasil += huruf
            n -= nilai
    return hasil


# ---------- 1. siapkan teks Typst sederhana untuk pandoc ----------
s = (SUMBER / "laporan.typ").read_text()
judul = re.search(r'#text\(size: 20pt\)\[(.*?)\]', s).group(1)
isi = s[s.index("// ---------- abstrak ----------"):]

# nomor tabel (Romawi) dan gambar (Arab) mengikuti urutan di sumber, sama seperti Typst
label = {}
lebar = set()
for m in re.finditer(r'scope: "parent",\s*\n\) <([a-z-]+)>', isi):
    lebar.add(m.group(1))
nt = ng = 0
for m in re.finditer(r"#figure\(\s*\n\s*(table|image)\((?:.|\n)*?\) <([a-z-]+)>", isi):
    if m.group(1) == "table":
        nt += 1
        label[m.group(2)] = ("Tabel", romawi(nt))
    else:
        ng += 1
        label[m.group(2)] = ("Gambar", str(ng))


def ganti_figure(m):
    blok, lab = m.group(0), m.group(2)
    jenis, nomor = label[lab]
    awal = f"{jenis} {nomor}. " if jenis == "Gambar" else f"{jenis} {nomor}: "
    blok = re.sub(r"caption: \[", f"caption: [{awal}", blok, count=1)
    blok = re.sub(r",?\s*placement: top,\s*scope: \"parent\",", ",", blok)
    return blok[: blok.rindex("<")].rstrip()


isi = re.sub(r"#figure\(\s*\n\s*(table|image)\((?:.|\n)*?\) <([a-z-]+)>", ganti_figure, isi)
isi = re.sub(r"@([a-z]+-[a-z-]+)", lambda m: " ".join(label[m.group(1)]), isi)
isi = isi.replace('image("../../outputs/', f'image("{PROYEK}/outputs/')

# nomor bab dan subbab ditulis langsung
b1 = b2 = 0
baris = []
for l in isi.split("\n"):
    if l.startswith("== "):
        b2 += 1
        l = f"== {chr(64 + b2)}. {l[3:]}"
    elif l.startswith("= "):
        b1 += 1
        b2 = 0
        l = f"= {romawi(b1)}. {l[2:]}"
    baris.append(l)
isi = "\n".join(baris)
isi = isi.replace("#heading(numbering: none)[Daftar Pustaka]", "= Daftar Pustaka")
isi = isi.replace("#heading(numbering: none)[Lampiran: Deklarasi Penggunaan Alat AI]",
                  "= Lampiran: Deklarasi Penggunaan Alat AI")
isi = isi.replace("#colbreak(weak: true)\n", "")
# daftar pustaka: grid -> paragraf bernomor
blok_pustaka = re.search(r"#let pustaka = \((?:.|\n)*?\n\)\n", isi).group(0)
entri = re.findall(r"^  \[(.*)\],$", blok_pustaka, flags=re.M)
isi = isi.replace(blok_pustaka, "")
isi = re.sub(r"#grid\(columns: \(2\.2em, 1fr\)(?:.|\n)*?\.flatten\(\)\)",
             "\n\n".join(f"\\[{i}\\] {e}" for i, e in enumerate(entri, 1)), isi)

pre = '#let garis(n) = table.hline(stroke: n)\n#set table(stroke: none)\n'
pre += f"\nJUDUL: {judul}\n\nPENULIS: Muh. Fauzi Ramadhan Nugraha\n\n"
pre += "AFILIASI: Magister Teknik Informatika, Universitas Hasanuddin · NIM D082261017 · Proyek Mata Kuliah Pembelajaran Mesin\n\n"
with tempfile.TemporaryDirectory() as tmp:
    sumber_sederhana = Path(tmp) / "laporan_docx.typ"
    sumber_sederhana.write_text(pre + isi)
    mentah = Path(tmp) / "mentah.docx"
    subprocess.run(["pandoc", "-f", "typst", str(sumber_sederhana), "-o", str(mentah)], check=True)
    doc = Document(mentah)

# ---------- 2. rapikan format ----------
nama_gaya = [st.name for st in doc.styles]
for nama in ["Normal", "Body Text", "First Paragraph", "Compact", "Caption", "Image Caption", "Table Caption"]:
    if nama in nama_gaya:
        st = doc.styles[nama]
        st.font.name = "Times New Roman"
        st.font.size = Pt(10)
        st.font.color.rgb = HITAM
        rpr = st.element.get_or_add_rPr()
        rfonts = rpr.find(qn("w:rFonts"))
        if rfonts is None:
            rfonts = OxmlElement("w:rFonts")
            rpr.append(rfonts)
        for a in ["w:ascii", "w:hAnsi", "w:cs", "w:eastAsia"]:
            rfonts.set(qn(a), "Times New Roman")


def huruf(par, size=None, bold=None, italic=None):
    for r in par.runs:
        r.font.name = "Times New Roman"
        r.font.color.rgb = HITAM
        if size:
            r.font.size = Pt(size)
        if bold is not None:
            r.font.bold = bold
        if italic is not None:
            r.font.italic = italic


def jarak(par, before=0, after=2, indent=None):
    pf = par.paragraph_format
    pf.space_before = Pt(before)
    pf.space_after = Pt(after)
    pf.line_spacing = 1.0
    if indent is not None:
        pf.first_line_indent = indent


sec = doc.sections[0]
sec.page_width, sec.page_height = Cm(21.0), Cm(29.7)
sec.left_margin = sec.right_margin = Cm(1.65)
sec.top_margin, sec.bottom_margin = Cm(1.9), Cm(2.1)

batas_dua_kolom = None
di_pustaka = di_lampiran = False
for par in list(doc.paragraphs):
    t = par.text.strip()
    gaya = par.style.name
    if t.startswith("JUDUL: "):
        for r in par.runs:
            r.text = r.text.replace("JUDUL: ", "")
        par.alignment = WD_ALIGN_PARAGRAPH.CENTER
        huruf(par, 20, bold=False)
        jarak(par, 0, 8, Cm(0))
    elif t.startswith("PENULIS: "):
        for r in par.runs:
            r.text = r.text.replace("PENULIS: ", "")
        par.alignment = WD_ALIGN_PARAGRAPH.CENTER
        huruf(par, 11)
        jarak(par, 0, 1, Cm(0))
    elif t.startswith("AFILIASI: "):
        for r in par.runs:
            r.text = r.text.replace("AFILIASI: ", "")
        par.alignment = WD_ALIGN_PARAGRAPH.CENTER
        huruf(par, 9, italic=True)
        jarak(par, 0, 12, Cm(0))
    elif t.startswith("Abstrak") or t.startswith("Kata kunci"):
        par.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
        huruf(par, 9, bold=True)
        jarak(par, 0, 4, Cm(0))
        if t.startswith("Kata kunci"):
            batas_dua_kolom = par
    elif gaya.startswith("Heading 1"):
        par.style = doc.styles["Normal"]
        par.alignment = WD_ALIGN_PARAGRAPH.CENTER
        teks = par.text
        for r in par.runs[1:]:
            r.text = ""
        par.runs[0].text = teks
        huruf(par, 10, bold=False, italic=False)
        for r in par.runs:
            r.font.small_caps = True
        jarak(par, 8, 3, Cm(0))
        par.paragraph_format.keep_with_next = True
        di_pustaka = teks.startswith("Daftar Pustaka")
        di_lampiran = teks.startswith("Lampiran")
    elif gaya.startswith("Heading 2"):
        par.style = doc.styles["Normal"]
        par.alignment = WD_ALIGN_PARAGRAPH.LEFT
        huruf(par, 10, bold=False, italic=True)
        jarak(par, 4, 2, Cm(0))
        par.paragraph_format.keep_with_next = True
    elif t.startswith("Tabel ") and ": " in t[:12]:
        nomor, keterangan = t.split(": ", 1)
        for r in par.runs:
            r.text = ""
        r1 = par.runs[0] if par.runs else par.add_run()
        r1.text = nomor.upper()
        par.add_run().add_break()
        par.add_run(keterangan)
        par.alignment = WD_ALIGN_PARAGRAPH.CENTER
        huruf(par, 8)
        jarak(par, 6, 2, Cm(0))
        par.paragraph_format.keep_with_next = True
    elif t.startswith("Gambar ") and ". " in t[:11] and gaya not in ("Body Text", "First Paragraph"):
        par.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
        huruf(par, 8, italic=False)
        jarak(par, 2, 6, Cm(0))
    elif di_pustaka and re.match(r"\[\d+\]", t):
        par.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
        huruf(par, 8)
        jarak(par, 0, 2, Cm(0))
        par.paragraph_format.left_indent = Cm(0.6)
        par.paragraph_format.first_line_indent = Cm(-0.6)
    elif t:
        par.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
        huruf(par)
        jarak(par, 0, 2, Cm(0) if di_lampiran else Cm(0.35))
    # gambar: lebar satu kolom, rata tengah
    for r in par.runs:
        for ext in r._element.findall(".//" + qn("wp:extent")):
            cx, cy = int(ext.get("cx")), int(ext.get("cy"))
            skala = LEBAR_KOLOM / cx
            ext.set("cx", str(int(cx * skala)))
            ext.set("cy", str(int(cy * skala)))
            for e in r._element.findall(".//" + qn("a:ext")):
                e.set("cx", str(int(cx * skala)))
                e.set("cy", str(int(cy * skala)))
            par.alignment = WD_ALIGN_PARAGRAPH.CENTER
            jarak(par, 4, 0, Cm(0))
    # tempat tautan repo diberi stabilo kuning
    for r in par.runs:
        if "TAUTAN REPO" in r.text:
            r.font.highlight_color = WD_COLOR_INDEX.YELLOW


# tabel: garis atas/bawah saja, huruf 8 pt
def garis_tabel(tbl):
    tblPr = tbl._tbl.tblPr
    lama = tblPr.find(qn("w:tblBorders"))
    if lama is not None:
        tblPr.remove(lama)
    b = OxmlElement("w:tblBorders")
    for sisi in ["top", "bottom", "insideH"]:
        e = OxmlElement(f"w:{sisi}")
        e.set(qn("w:val"), "single")
        e.set(qn("w:sz"), "6" if sisi != "insideH" else "2")
        e.set(qn("w:color"), "000000")
        b.append(e)
    for sisi in ["left", "right", "insideV"]:
        e = OxmlElement(f"w:{sisi}")
        e.set(qn("w:val"), "nil")
        b.append(e)
    tblPr.append(b)


for tbl in doc.tables:
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    garis_tabel(tbl)
    for row in tbl.rows:
        for cell in row.cells:
            for p in cell.paragraphs:
                huruf(p, 8)
                jarak(p, 0, 0, Cm(0))

# dua kolom mulai setelah kata kunci
if batas_dua_kolom is not None:
    # paragraf kosong pembawa section break satu kolom
    pemisah = copy.deepcopy(batas_dua_kolom._p)
    for r in pemisah.findall(qn("w:r")):
        pemisah.remove(r)
    batas_dua_kolom._p.addnext(pemisah)
    pPr = pemisah.get_or_add_pPr()
    sect1 = copy.deepcopy(doc.sections[0]._sectPr)
    jenis = sect1.find(qn("w:type"))
    if jenis is None:
        jenis = OxmlElement("w:type")
        sect1.insert(0, jenis)
    jenis.set(qn("w:val"), "continuous")
    cols = sect1.find(qn("w:cols"))
    if cols is None:
        cols = OxmlElement("w:cols")
        sect1.append(cols)
    cols.set(qn("w:num"), "1")
    pPr.append(sect1)
    akhir = doc.sections[-1]
    akhir.start_type = WD_SECTION.CONTINUOUS
    cols2 = akhir._sectPr.find(qn("w:cols"))
    if cols2 is None:
        cols2 = OxmlElement("w:cols")
        akhir._sectPr.append(cols2)
    cols2.set(qn("w:num"), "2")
    cols2.set(qn("w:space"), str(int(Cm(0.55).twips if hasattr(Cm(0.55), 'twips') else 312)))

# gambar dan tabel lebar: section satu kolom selebar halaman
awal_lebar = {f"{label[l][0]} {label[l][1]}" for l in lebar}
LEBAR_HALAMAN = Cm(17.6)


def sect(kolom):
    e = copy.deepcopy(doc.element.body.sectPr)
    for anak in list(e):
        if anak.tag in (qn("w:headerReference"), qn("w:footerReference")):
            e.remove(anak)
    jenis = e.find(qn("w:type"))
    if jenis is None:
        jenis = OxmlElement("w:type")
        e.insert(0, jenis)
    jenis.set(qn("w:val"), "continuous")
    c = e.find(qn("w:cols"))
    if c is None:
        c = OxmlElement("w:cols")
        e.append(c)
    c.set(qn("w:num"), str(kolom))
    c.set(qn("w:space"), "312")
    return e


def paragraf_kosong_sebelum(el, kolom):
    baru = OxmlElement("w:p")
    pPr = OxmlElement("w:pPr")
    pPr.append(sect(kolom))
    baru.append(pPr)
    el.addprevious(baru)


def paragraf_kosong_sesudah(el, kolom):
    baru = OxmlElement("w:p")
    pPr = OxmlElement("w:pPr")
    pPr.append(sect(kolom))
    baru.append(pPr)
    el.addnext(baru)


pars = doc.paragraphs
for i, par in enumerate(pars):
    t = par.text.strip()
    # gambar lebar: paragraf gambar diikuti keterangan "Gambar N."
    if t.startswith("Gambar ") and t.split(". ")[0] in awal_lebar and i > 0:
        gbr = pars[i - 1]
        for r in gbr.runs:
            for ext in r._element.findall(".//" + qn("wp:extent")) + r._element.findall(".//" + qn("a:ext")):
                cx, cy = int(ext.get("cx")), int(ext.get("cy"))
                ext.set("cx", str(int(LEBAR_HALAMAN)))
                ext.set("cy", str(int(cy * LEBAR_HALAMAN / cx)))
        paragraf_kosong_sebelum(gbr._p, 2)
        par.alignment = WD_ALIGN_PARAGRAPH.CENTER
        pPr = par._p.get_or_add_pPr()
        pPr.append(sect(1))
    # tabel lebar: keterangan "TABEL X" lalu tabel
    if t.startswith("TABEL ") and ("Tabel " + t.split()[1].split("\n")[0]).strip() in awal_lebar:
        paragraf_kosong_sebelum(par._p, 2)
        tbl = par._p.getnext()
        while tbl is not None and tbl.tag != qn("w:tbl"):
            tbl = tbl.getnext()
        if tbl is not None:
            paragraf_kosong_sesudah(tbl, 1)

# tabel selebar kolomnya
for tbl in doc.tables:
    tblPr = tbl._tbl.tblPr
    w = tblPr.find(qn("w:tblW"))
    if w is None:
        w = OxmlElement("w:tblW")
        tblPr.append(w)
    w.set(qn("w:type"), "pct")
    w.set(qn("w:w"), "5000")

# nomor halaman di footer
for sct in doc.sections:
    fp = sct.footer.paragraphs[0] if sct.footer.paragraphs else sct.footer.add_paragraph()
    fp.alignment = WD_ALIGN_PARAGRAPH.CENTER
    r = fp.add_run()
    for tag, teks in [("begin", None), (None, "PAGE"), ("end", None)]:
        if tag:
            e = OxmlElement("w:fldChar")
            e.set(qn("w:fldCharType"), tag)
        else:
            e = OxmlElement("w:instrText")
            e.set(qn("xml:space"), "preserve")
            e.text = teks
        r._r.append(e)
    r.font.size = Pt(9)
    r.font.name = "Times New Roman"
    break

doc.save(KELUAR)
print("DOCX:", KELUAR)
