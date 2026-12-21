"""
Generator Gambar Teknik AutoCAD (.dxf) Lengkap
IPAL Domestik Perumahan - Sistem Biofilter Anaerob-Aerob Tangki FRP
Kapasitas : 45 m3/hari (60 Unit Rumah / 220 Jiwa)
Lahan     : 4,00 m x 10,00 m (4000 mm x 10000 mm)
Unit      : Milimeter (1 unit = 1 mm, Skala 1:1 di Model Space)

Lembar Gambar:
  IPAL-01 (A3, Skala 1:50) : Denah Tata Letak (Site Plan) & Potongan Memanjang A-A
  IPAL-02 (A3, Skala 1:50) : Potongan Melintang B-B, C-C, Diagram Alir (PFD) & Profil Hidrolis
  IPAL-03 (A3, Skala 1:25) : Detail Konstruksi (Grease Trap, Manhole/Anti-Apung FRP, Piping/Vent, Bak Indikator)
  IPAL-04 (A3, Tabel/NTS)  : Kriteria Desain, Spesifikasi Tangki FRP, Daftar Peralatan M&E & Catatan Umum
"""

import math
import os
import ezdxf
from ezdxf.enums import TextEntityAlignment


# =============================================================================
# 1. SETUP DOKUMEN, LAYER, DIMSTYLE, DAN UTILITAS GAMBAR
# =============================================================================

def create_document():
    doc = ezdxf.new("R2010", setup=True)
    doc.header["$INSUNITS"] = 4       # Millimeters
    doc.header["$MEASUREMENT"] = 1    # Metric
    doc.header["$LTSCALE"] = 50.0     # Global linetype scale for 1:50 readability

    # Text style
    if "ISO_TEXT" not in doc.styles:
        doc.styles.add("ISO_TEXT", font="arial.ttf")

    # Layers: (name, color ACI, lineweight [1/100 mm], linetype)
    layers = [
        ("0-BORDER",        7,   50, "Continuous"),
        ("0-TITLE",         7,   25, "Continuous"),
        ("A-SITE-BOUNDARY", 1,   50, "DASHDOT"),
        ("A-FENCE",         8,   30, "Continuous"),
        ("S-CONC",          3,   35, "Continuous"),
        ("S-CONC-HATCH",    9,   13, "Continuous"),
        ("S-EARTH",         34,  20, "Continuous"),
        ("S-EARTH-HATCH",   252, 13, "Continuous"),
        ("E-FRP-TANK",      4,   50, "Continuous"),
        ("E-FRP-MEDIA",     30,  18, "Continuous"),
        ("E-EQUIP",         6,   30, "Continuous"),
        ("P-WASTE-IN",      40,  40, "Continuous"),
        ("P-WASTE-OUT",     5,   40, "Continuous"),
        ("P-AIR",           140, 25, "Continuous"),
        ("P-VENT",          90,  25, "Continuous"),
        ("P-WATER-LVL",     150, 18, "DASHED"),
        ("G-CENTER",        1,   13, "CENTER"),
        ("G-SECTION",       2,   50, "PHANTOM"),
        ("G-DIM",           2,   18, "Continuous"),
        ("G-TEXT",          7,   18, "Continuous"),
        ("G-FLOW",          130, 25, "Continuous"),
        ("G-GRID",          8,   13, "Continuous"),
    ]
    for name, color, lw, ltype in layers:
        if name not in doc.layers:
            lt = ltype if ltype in doc.linetypes else "Continuous"
            doc.layers.add(name, color=color, lineweight=lw, linetype=lt)

    # Dimension styles
    for ds_name, scale in [("DIM_50", 50.0), ("DIM_25", 25.0)]:
        if ds_name not in doc.dimstyles:
            ds = doc.dimstyles.new(ds_name)
            ds.dxf.dimtxsty = "ISO_TEXT"
            ds.dxf.dimtxt = 2.2 * scale       # 110 mm @ 1:50, 55 mm @ 1:25
            ds.dxf.dimasz = 1.8 * scale       # Arrow size
            ds.dxf.dimexe = 1.2 * scale       # Extension line beyond dim line
            ds.dxf.dimexo = 1.0 * scale       # Extension line offset
            ds.dxf.dimgap = 0.8 * scale       # Gap between dim line and text
            ds.dxf.dimdec = 0                 # Integer mm
            ds.dxf.dimclrd = 2
            ds.dxf.dimclre = 2
            ds.dxf.dimclrt = 2
            ds.dxf.dimtad = 1                 # Text above dim line
            ds.dxf.dimtih = 0                 # Aligned text
            ds.dxf.dimtoh = 0

    return doc


def add_rect(msp, x, y, w, h, layer, closed=True):
    pts = [(x, y), (x + w, y), (x + w, y + h), (x, y + h)]
    return msp.add_lwpolyline(pts, close=closed, dxfattribs={"layer": layer})


def add_hatch_rect(msp, x, y, w, h, layer, pattern="ANSI31", scale=10.0, angle=0.0):
    hatch = msp.add_hatch(dxfattribs={"layer": layer})
    hatch.set_pattern_fill(pattern, scale=scale, angle=angle)
    hatch.paths.add_polyline_path(
        [(x, y), (x + w, y), (x + w, y + h), (x, y + h)], is_closed=True
    )
    return hatch


def add_hatch_poly(msp, pts, layer, pattern="ANSI31", scale=10.0, angle=0.0):
    hatch = msp.add_hatch(dxfattribs={"layer": layer})
    hatch.set_pattern_fill(pattern, scale=scale, angle=angle)
    hatch.paths.add_polyline_path(pts, is_closed=True)
    return hatch


def add_text(msp, text, pos, height, layer="G-TEXT", align=TextEntityAlignment.MIDDLE_CENTER, rotation=0.0):
    t = msp.add_text(
        text,
        dxfattribs={
            "layer": layer,
            "style": "ISO_TEXT",
            "height": height,
            "rotation": rotation,
        },
    )
    t.set_placement(pos, align=align)
    return t


def add_mtext(msp, text, pos, height, width, layer="G-TEXT", attachment=1):
    mt = msp.add_mtext(
        text,
        dxfattribs={
            "layer": layer,
            "style": "ISO_TEXT",
            "char_height": height,
            "width": width,
            "attachment_point": attachment,
        },
    )
    mt.set_location(pos)
    return mt


def add_arrow(msp, p1, p2, head_len=160, head_w=70, layer="G-FLOW"):
    """Draw a line with filled arrowhead from p1 to p2."""
    x1, y1 = p1
    x2, y2 = p2
    msp.add_line(p1, p2, dxfattribs={"layer": layer})
    dx, dy = x2 - x1, y2 - y1
    dist = math.hypot(dx, dy)
    if dist < 1e-6:
        return
    ux, uy = dx / dist, dy / dist
    px, py = -uy, ux
    b1 = (x2 - ux * head_len + px * (head_w / 2), y2 - uy * head_len + py * (head_w / 2))
    b2 = (x2 - ux * head_len - px * (head_w / 2), y2 - uy * head_len - py * (head_w / 2))
    msp.add_solid([p2, b1, b2, p2], dxfattribs={"layer": layer})


def add_water_symbol(msp, x, y, scale=1.0, label=None, layer="P-WATER-LVL"):
    """Standard inverted triangle water level marker."""
    s = 120 * scale
    p0 = (x, y)
    p1 = (x - s * 0.6, y + s)
    p2 = (x + s * 0.6, y + s)
    msp.add_lwpolyline([p0, p1, p2], close=True, dxfattribs={"layer": layer})
    msp.add_line((x - s * 0.7, y - s * 0.25), (x + s * 0.7, y - s * 0.25), dxfattribs={"layer": layer})
    msp.add_line((x - s * 0.4, y - s * 0.50), (x + s * 0.4, y - s * 0.50), dxfattribs={"layer": layer})
    if label:
        add_text(msp, label, (x + s * 0.8, y + s * 0.5), 95 * scale, layer="G-TEXT",
                 align=TextEntityAlignment.MIDDLE_LEFT)


def add_callout(msp, target, knee, text_lines, scale=1.0, side="right"):
    """Draw clean leader line with dot and stacked text labels."""
    tx, ty = target
    kx, ky = knee
    char_h = 105 * scale
    max_chars = max(len(line) for line in text_lines)
    shelf_len = max(650 * scale, max_chars * char_h * 0.68)
    ex = kx + shelf_len if side == "right" else kx - shelf_len

    msp.add_circle(target, radius=32 * scale, dxfattribs={"layer": "G-TEXT"})
    msp.add_lwpolyline([target, knee, (ex, ky)], dxfattribs={"layer": "G-TEXT"})

    align = TextEntityAlignment.BOTTOM_LEFT if side == "right" else TextEntityAlignment.BOTTOM_RIGHT
    tx_pos = kx + 45 * scale if side == "right" else kx - 45 * scale
    for i, line in enumerate(reversed(text_lines)):
        y_off = ky + 35 * scale + i * (char_h * 1.45)
        add_text(msp, line, (tx_pos, y_off), char_h, layer="G-TEXT", align=align)


def add_dim_h(msp, x1, x2, y_base, y_dim, dimstyle="DIM_50", text_override=None):
    dim = msp.add_linear_dim(
        base=(0.5 * (x1 + x2), y_dim),
        p1=(x1, y_base),
        p2=(x2, y_base),
        angle=0,
        dimstyle=dimstyle,
        dxfattribs={"layer": "G-DIM"},
    )
    if text_override is not None:
        dim.dxf.text = text_override
    dim.render()
    return dim


def add_dim_v(msp, y1, y2, x_base, x_dim, dimstyle="DIM_50", text_override=None):
    dim = msp.add_linear_dim(
        base=(x_dim, 0.5 * (y1 + y2)),
        p1=(x_base, y1),
        p2=(x_base, y2),
        angle=90,
        dimstyle=dimstyle,
        dxfattribs={"layer": "G-DIM"},
    )
    if text_override is not None:
        dim.dxf.text = text_override
    dim.render()
    return dim


def add_north_arrow(msp, cx, cy, r=420):
    msp.add_circle((cx, cy), radius=r, dxfattribs={"layer": "0-TITLE"})
    top = (cx, cy + r * 1.25)
    left = (cx - r * 0.45, cy - r * 0.65)
    right = (cx + r * 0.45, cy - r * 0.65)
    mid = (cx, cy - r * 0.20)
    msp.add_solid([top, left, mid, top], dxfattribs={"layer": "0-TITLE"})
    msp.add_lwpolyline([top, right, mid], dxfattribs={"layer": "0-TITLE"})
    add_text(msp, "U", (cx, cy + r * 1.6), r * 0.55, layer="0-TITLE")


def draw_a3_sheet_frame(msp, ox, oy, scale, sheet_no, sheet_title, scale_label):
    """
    Draw an A3 landscape border (420 x 297 mm * scale) with Indonesian civil
    engineering title block (Kop Gambar) on the right side.
    Returns (draw_x, draw_y, draw_w, draw_h) for the usable drawing area.
    """
    W = 420.0 * scale
    H = 297.0 * scale
    m_left = 15.0 * scale
    m_other = 8.0 * scale
    tb_w = 72.0 * scale  # Right-hand title block column

    # Outer cut border
    add_rect(msp, ox, oy, W, H, "0-BORDER")
    # Inner neat frame
    ix = ox + m_left
    iy = oy + m_other
    iw = W - m_left - m_other
    ih = H - 2 * m_other
    add_rect(msp, ix, iy, iw, ih, "0-BORDER")

    # Title block box on right
    tb_x = ix + iw - tb_w
    tb_y = iy
    tb_h = ih
    add_rect(msp, tb_x, tb_y, tb_w, tb_h, "0-BORDER")

    # Horizontal dividers inside title block (from top to bottom)
    # Heights in paper mm summing to 281 mm (297 - 16)
    sections = [
        ("HEADER",   38.0),
        ("PROJECT",  44.0),
        ("CAPACITY", 46.0),
        ("DRAWING",  52.0),
        ("LEGEND",   55.0),
        ("META",     46.0),
    ]
    curr_y = tb_y + tb_h
    s = scale
    cx = tb_x + tb_w / 2.0

    # 1. HEADER
    h1 = sections[0][1] * s
    curr_y -= h1
    msp.add_line((tb_x, curr_y), (tb_x + tb_w, curr_y), dxfattribs={"layer": "0-BORDER"})
    add_text(msp, "GAMBAR TEKNIS PERENCANAAN", (cx, curr_y + h1 * 0.72), 3.0 * s, "0-TITLE")
    add_text(msp, "IPAL DOMESTIK PERUMAHAN", (cx, curr_y + h1 * 0.45), 3.4 * s, "0-TITLE")
    add_text(msp, "SISTEM BIOFILTER TANGKI FRP", (cx, curr_y + h1 * 0.20), 2.8 * s, "0-TITLE")

    # 2. PROJECT INFO
    h2 = sections[1][1] * s
    curr_y -= h2
    msp.add_line((tb_x, curr_y), (tb_x + tb_w, curr_y), dxfattribs={"layer": "0-BORDER"})
    add_text(msp, "PEKERJAAN :", (tb_x + 3 * s, curr_y + h2 - 5 * s), 2.3 * s, "0-TITLE",
             TextEntityAlignment.MIDDLE_LEFT)
    add_text(msp, "PEMBANGUNAN IPAL KOMUNAL", (cx, curr_y + h2 * 0.58), 2.9 * s, "0-TITLE")
    add_text(msp, "KAWASAN PERUMAHAN (60 UNIT)", (cx, curr_y + h2 * 0.36), 2.7 * s, "0-TITLE")
    add_text(msp, "LOKASI LAHAN : 4,00 m x 10,00 m", (cx, curr_y + h2 * 0.14), 2.4 * s, "0-TITLE")

    # 3. CAPACITY SUMMARY
    h3 = sections[2][1] * s
    curr_y -= h3
    msp.add_line((tb_x, curr_y), (tb_x + tb_w, curr_y), dxfattribs={"layer": "0-BORDER"})
    cap_lines = [
        "DATA PERENCANAAN :",
        "- Layanan   : 60 Rumah / 220 Jiwa",
        "- Kapasitas : Q = 45 m3/hari",
        "- Tipe Unit : Tangki FRP Biofilter",
        "- Dimensi   : Dia. 2,60 m x P 6,30 m",
        "- Baku Mutu : Permen LHK 68/2016",
    ]
    for idx, line in enumerate(cap_lines):
        add_text(
            msp, line,
            (tb_x + 3 * s, curr_y + h3 - (6.0 + idx * 6.5) * s),
            2.2 * s, "0-TITLE", TextEntityAlignment.MIDDLE_LEFT,
        )

    # 4. DRAWING TITLE
    h4 = sections[3][1] * s
    curr_y -= h4
    msp.add_line((tb_x, curr_y), (tb_x + tb_w, curr_y), dxfattribs={"layer": "0-BORDER"})
    add_text(msp, "JUDUL GAMBAR :", (tb_x + 3 * s, curr_y + h4 - 5 * s), 2.3 * s, "0-TITLE",
             TextEntityAlignment.MIDDLE_LEFT)
    n_tl = len(sheet_title)
    start_y = curr_y + h4 * 0.68 if n_tl <= 2 else curr_y + h4 * 0.72
    step_y = 8.0 * s if n_tl <= 2 else 6.8 * s
    for idx, tline in enumerate(sheet_title):
        add_text(
            msp, tline,
            (cx, start_y - idx * step_y),
            2.45 * s, "0-TITLE",
        )

    # 5. LEGEND / SIMBOL SINGKAT
    h5 = sections[4][1] * s
    curr_y -= h5
    msp.add_line((tb_x, curr_y), (tb_x + tb_w, curr_y), dxfattribs={"layer": "0-BORDER"})
    add_text(msp, "LEGENDA WARNA / LAYER :", (tb_x + 3 * s, curr_y + h5 - 5 * s), 2.2 * s, "0-TITLE",
             TextEntityAlignment.MIDDLE_LEFT)
    leg_items = [
        ("E-FRP-TANK",  "Tangki IPAL FRP"),
        ("S-CONC",      "Struktur Beton K-250"),
        ("E-FRP-MEDIA", "Media Biofilter"),
        ("P-WASTE-IN",  "Pipa Air Limbah"),
        ("P-WASTE-OUT", "Pipa Air Olahan"),
        ("P-AIR",       "Pipa Udara / Airlift"),
        ("E-EQUIP",     "Peralatan M&E"),
    ]
    for idx, (lay, desc) in enumerate(leg_items):
        ly = curr_y + h5 - (11.5 + idx * 6.2) * s
        msp.add_line((tb_x + 3 * s, ly), (tb_x + 14 * s, ly), dxfattribs={"layer": lay})
        add_text(msp, desc, (tb_x + 17 * s, ly), 2.1 * s, "0-TITLE", TextEntityAlignment.MIDDLE_LEFT)

    # 6. META (SCALE, UNITS, SHEET NO)
    h6 = curr_y - tb_y
    mid_x = tb_x + tb_w * 0.5
    row_h = h6 / 3.0
    msp.add_line((tb_x, tb_y + row_h), (tb_x + tb_w, tb_y + row_h), dxfattribs={"layer": "0-BORDER"})
    msp.add_line((tb_x, tb_y + 2 * row_h), (tb_x + tb_w, tb_y + 2 * row_h), dxfattribs={"layer": "0-BORDER"})
    msp.add_line((mid_x, tb_y), (mid_x, tb_y + h6), dxfattribs={"layer": "0-BORDER"})

    add_text(msp, "SKALA", (tb_x + tb_w * 0.25, tb_y + h6 - 3.5 * s), 2.0 * s, "0-TITLE")
    add_text(msp, scale_label, (tb_x + tb_w * 0.25, tb_y + 2 * row_h + 4.5 * s), 2.8 * s, "0-TITLE")
    add_text(msp, "SATUAN", (tb_x + tb_w * 0.75, tb_y + h6 - 3.5 * s), 2.0 * s, "0-TITLE")
    add_text(msp, "MILIMETER (mm)", (tb_x + tb_w * 0.75, tb_y + 2 * row_h + 4.5 * s), 2.4 * s, "0-TITLE")

    add_text(msp, "UKURAN KERTAS", (tb_x + tb_w * 0.25, tb_y + 2 * row_h - 3.5 * s), 1.9 * s, "0-TITLE")
    add_text(msp, "A3 (420x297)", (tb_x + tb_w * 0.25, tb_y + row_h + 4.5 * s), 2.4 * s, "0-TITLE")
    add_text(msp, "STATUS", (tb_x + tb_w * 0.75, tb_y + 2 * row_h - 3.5 * s), 1.9 * s, "0-TITLE")
    add_text(msp, "DRAF DESAIN", (tb_x + tb_w * 0.75, tb_y + row_h + 4.5 * s), 2.4 * s, "0-TITLE")

    add_text(msp, "KODE GAMBAR", (tb_x + tb_w * 0.25, tb_y + row_h - 3.5 * s), 1.9 * s, "0-TITLE")
    add_text(msp, f"IPAL-0{sheet_no}", (tb_x + tb_w * 0.25, tb_y + 4.5 * s), 3.2 * s, "0-TITLE")
    add_text(msp, "LEMBAR", (tb_x + tb_w * 0.75, tb_y + row_h - 3.5 * s), 1.9 * s, "0-TITLE")
    add_text(msp, f"0{sheet_no} / 04", (tb_x + tb_w * 0.75, tb_y + 4.5 * s), 3.2 * s, "0-TITLE")

    return (ix, iy, iw - tb_w, ih)


def draw_dished_tank_outline(msp, x_left, y_center, length, diameter, dish_depth=400.0, layer="E-FRP-TANK"):
    """Draw horizontal cylindrical FRP tank with ellipsoidal dished ends (plan or longitudinal section)."""
    r = diameter / 2.0
    x_cyl_l = x_left + dish_depth
    x_cyl_r = x_left + length - dish_depth

    pts = []
    # Right dished end (top to bottom)
    n = 16
    for i in range(n + 1):
        ang = math.pi / 2.0 - math.pi * (i / n)
        pts.append((x_cyl_r + dish_depth * math.cos(ang), y_center + r * math.sin(ang)))
    # Left dished end (bottom to top)
    for i in range(n + 1):
        ang = -math.pi / 2.0 - math.pi * (i / n)
        pts.append((x_cyl_l + dish_depth * math.cos(ang), y_center + r * math.sin(ang)))
    return msp.add_lwpolyline(pts, close=True, dxfattribs={"layer": layer})


# =============================================================================
# 2. LEMBAR 01 (IPAL-01): DENAH TATA LETAK (SITE PLAN) & POTONGAN MEMANJANG A-A
# =============================================================================

def draw_sheet_01(msp, ox, oy):
    scale = 50.0
    dx, dy, dw, dh = draw_a3_sheet_frame(
        msp, ox, oy, scale, 1,
        ["DENAH TATA LETAK", "(SITE PLAN) & POTONGAN", "MEMANJANG A - A"],
        "1 : 50",
    )

    # Origin for the 10000 x 4000 mm site plan inside Sheet 1 (upper half)
    px = dx + 2300.0
    py = dy + 8100.0
    # Origin for Section A-A directly aligned in X (lower half), GL = EL. 0.00 at sy
    sx = px
    sy = dy + 4650.0

    # -------------------------------------------------------------------------
    # A. DENAH TATA LETAK (SITE PLAN) - 10000 x 4000 mm
    # -------------------------------------------------------------------------
    add_text(msp, "DENAH TATA LETAK (SITE PLAN) IPAL FRP — LAHAN 4,00 m x 10,00 m",
             (px + 5000, py + 5200), 210, "0-TITLE")
    add_text(msp, "SKALA 1 : 50  |  KAPASITAS 45 m3/HARI (60 RUMAH / 220 JIWA)",
             (px + 5000, py + 4850), 130, "G-TEXT")

    # North Arrow
    add_north_arrow(msp, dx + 1150, py + 3700, r=360)

    # Site Boundary (10000 x 4000 mm)
    add_rect(msp, px, py, 10000, 4000, "A-SITE-BOUNDARY")

    # Perimeter Fence / Wall (150 mm thick) with South Entrance Gate (X = 4400..5600)
    t_wall = 150
    # North wall
    add_rect(msp, px, py + 4000 - t_wall, 10000, t_wall, "A-FENCE")
    # West wall
    add_rect(msp, px, py, t_wall, 4000, "A-FENCE")
    # East wall
    add_rect(msp, px + 10000 - t_wall, py, t_wall, 4000, "A-FENCE")
    # South wall left & right of gate
    add_rect(msp, px, py, 4400, t_wall, "A-FENCE")
    add_rect(msp, px + 5600, py, 4400, t_wall, "A-FENCE")
    # Gate leaf & swing arc (X = 4400..5600, Y = 0)
    msp.add_line((px + 4400, py + 75), (px + 4400, py - 950), dxfattribs={"layer": "A-FENCE"})
    msp.add_arc((px + 4400, py + 75), radius=1025, start_angle=270, end_angle=360, dxfattribs={"layer": "A-FENCE"})
    add_text(msp, "PINTU AKSES L=1200", (px + 5000, py + 290), 90, "G-TEXT")

    # Centerline (Y = 2000)
    msp.add_line((px - 800, py + 2000), (px + 10800, py + 2000), dxfattribs={"layer": "G-CENTER"})

    # Section Cut Lines A-A (Horizontal) & B-B (Vertical through Aerob) & C-C (Vertical through Eq)
    # Section A-A arrows
    msp.add_line((px - 750, py + 2000), (px - 250, py + 2000), dxfattribs={"layer": "G-SECTION"})
    msp.add_line((px + 10250, py + 2000), (px + 10750, py + 2000), dxfattribs={"layer": "G-SECTION"})
    add_arrow(msp, (px - 500, py + 2000), (px - 500, py + 1500), 160, 90, "G-SECTION")
    add_arrow(msp, (px + 10500, py + 2000), (px + 10500, py + 1500), 160, 90, "G-SECTION")
    add_text(msp, "A", (px - 500, py + 2250), 210, "G-SECTION")
    add_text(msp, "A", (px + 10500, py + 2250), 210, "G-SECTION")

    # Section B-B at X = 6325 (center of Aerob compartment)
    xb = px + 6325
    msp.add_line((xb, py - 450), (xb, py + 4450), dxfattribs={"layer": "G-SECTION"})
    add_arrow(msp, (xb, py + 4400), (xb + 380, py + 4400), 150, 80, "G-SECTION")
    add_arrow(msp, (xb, py - 400), (xb + 380, py - 400), 150, 80, "G-SECTION")
    add_text(msp, "B", (xb - 180, py + 4400), 190, "G-SECTION")
    add_text(msp, "B", (xb - 180, py - 400), 190, "G-SECTION")

    # Section C-C at X = 1900 (center of Equalization tank)
    xc = px + 1900
    msp.add_line((xc, py - 450), (xc, py + 4450), dxfattribs={"layer": "G-SECTION"})
    add_arrow(msp, (xc, py + 4400), (xc + 380, py + 4400), 150, 80, "G-SECTION")
    add_arrow(msp, (xc, py - 400), (xc + 380, py - 400), 150, 80, "G-SECTION")
    add_text(msp, "C", (xc - 180, py + 4400), 190, "G-SECTION")
    add_text(msp, "C", (xc - 180, py - 400), 190, "G-SECTION")

    # 1. Inlet Pipe from Housing (PVC AW Dia 150 mm)
    msp.add_line((px - 1050, py + 2075), (px + 200, py + 2075), dxfattribs={"layer": "P-WASTE-IN"})
    msp.add_line((px - 1050, py + 1925), (px + 200, py + 1925), dxfattribs={"layer": "P-WASTE-IN"})
    add_arrow(msp, (px - 950, py + 2000), (px - 200, py + 2000), 180, 90, "G-FLOW")
    add_text(msp, "INLET PERUMAHAN", (px - 800, py + 1250), 95, "G-TEXT")
    add_text(msp, "PVC AW Ø150 (S=1,5%)", (px - 800, py + 1050), 88, "G-TEXT")

    # 2. Unit 1: Bak Bar Screen & Grease Trap (X = 200..1250, Y = 1100..2900)
    add_rect(msp, px + 200, py + 1100, 1050, 1800, "S-CONC")
    add_rect(msp, px + 320, py + 1220, 810, 1560, "S-CONC")
    # Internal baffle separating Bar Screen (300 mm) & Grease Trap (510 mm)
    msp.add_line((px + 620, py + 1220), (px + 620, py + 2780), dxfattribs={"layer": "S-CONC"})
    # Bar screen grating lines
    for gy in range(1320, 2720, 140):
        msp.add_line((px + 420, py + gy), (px + 540, py + gy), dxfattribs={"layer": "E-EQUIP"})
    # Manhole cover 600x600
    add_rect(msp, px + 425, py + 1700, 600, 600, "E-EQUIP")
    msp.add_line((px + 425, py + 1700), (px + 1025, py + 2300), dxfattribs={"layer": "E-EQUIP"})
    add_text(msp, "U1", (px + 725, py + 1450), 115, "G-TEXT")

    # 3. Unit 2: Bak Ekualisasi (X = 1250..2550, Y = 500..3500)
    add_rect(msp, px + 1250, py + 500, 1300, 3000, "S-CONC")
    add_rect(msp, px + 1400, py + 650, 1000, 2700, "S-CONC")
    # 2 Submersible Transfer Pumps (Duty / Standby)
    msp.add_circle((px + 1900, py + 1400), radius=190, dxfattribs={"layer": "E-EQUIP"})
    msp.add_circle((px + 1900, py + 2600), radius=190, dxfattribs={"layer": "E-EQUIP"})
    add_text(msp, "P1", (px + 1900, py + 1400), 100, "E-EQUIP")
    add_text(msp, "P2", (px + 1900, py + 2600), 100, "E-EQUIP")
    # Manhole 600x600 on Equalization
    add_rect(msp, px + 1600, py + 1700, 600, 600, "E-EQUIP")
    msp.add_line((px + 1600, py + 1700), (px + 2200, py + 2300), dxfattribs={"layer": "E-EQUIP"})
    # Pressure pipe from pumps to FRP tank (PVC AW Ø63)
    msp.add_lwpolyline([(px + 1900, py + 1400), (px + 2300, py + 1400), (px + 2300, py + 2000), (px + 2800, py + 2000)],
                       dxfattribs={"layer": "P-WASTE-IN"})
    msp.add_lwpolyline([(px + 1900, py + 2600), (px + 2300, py + 2600), (px + 2300, py + 2000)],
                       dxfattribs={"layer": "P-WASTE-IN"})
    add_text(msp, "U2", (px + 1900, py + 920), 115, "G-TEXT")

    # 4. Unit 3: Tangki IPAL Biofilter FRP (X = 2750..9050, Y = 700..3300, D=2600, L=6300)
    # Concrete base pad outline (dashed / concrete) slightly wider than tank
    add_rect(msp, px + 2650, py + 450, 6500, 3100, "S-CONC")
    # Outer & inner wall of FRP tank
    draw_dished_tank_outline(msp, px + 2750, py + 2000, 6300, 2600, dish_depth=400, layer="E-FRP-TANK")
    draw_dished_tank_outline(msp, px + 2790, py + 2000, 6220, 2520, dish_depth=380, layer="E-FRP-TANK")

    # Internal compartment baffles (X = 3900, 5350, 7300, 8350)
    baffles_x = [3900, 5350, 7300, 8350]
    for bx in baffles_x:
        msp.add_line((px + bx, py + 740), (px + bx, py + 3260), dxfattribs={"layer": "E-FRP-TANK"})
        msp.add_line((px + bx + 25, py + 740), (px + bx + 25, py + 3260), dxfattribs={"layer": "E-FRP-TANK"})

    # Anti-buoyancy anchor straps (4 straps across tank)
    for ax in [3500, 4900, 6700, 8100]:
        msp.add_line((px + ax, py + 480), (px + ax, py + 3520), dxfattribs={"layer": "E-EQUIP"})

    # Media hatching indication in Plan (Komp. 2 Anaerob & Komp. 3 Aerob)
    add_hatch_rect(msp, px + 3980, py + 840, 1300, 2320, "E-FRP-MEDIA", pattern="ANSI37", scale=28.0)
    add_hatch_rect(msp, px + 5430, py + 840, 1800, 2320, "E-FRP-MEDIA", pattern="DOTS", scale=35.0)

    # 5 Manholes Dia 600 mm along centerline (centered in each compartment)
    mh_xs = [3400, 4625, 6325, 7825, 8680]
    comp_tags = ["K1", "K2", "K3", "K4", "K5"]
    for mx, tag in zip(mh_xs, comp_tags):
        msp.add_circle((px + mx, py + 2000), radius=300, dxfattribs={"layer": "E-FRP-TANK"})
        msp.add_circle((px + mx, py + 2000), radius=260, dxfattribs={"layer": "E-EQUIP"})
        add_text(msp, "MH", (px + mx, py + 2050), 95, "G-TEXT")
        add_text(msp, tag, (px + mx, py + 1880), 95, "G-TEXT")

    # Flow arrows inside FRP tank
    for fx in [3720, 5170, 7120, 8170]:
        add_arrow(msp, (px + fx, py + 2000), (px + fx + 360, py + 2000), 120, 65, "G-FLOW")

    # 5. Unit 4: Bak Indikator / Sampling (X = 9200..9850, Y = 1300..2700)
    add_rect(msp, px + 9200, py + 1300, 650, 1400, "S-CONC")
    add_rect(msp, px + 9300, py + 1400, 450, 1200, "S-CONC")
    # Pipe FRP -> Bak Indikator & Outlet to Drain (PVC AW Ø150)
    msp.add_line((px + 9030, py + 2075), (px + 9300, py + 2075), dxfattribs={"layer": "P-WASTE-OUT"})
    msp.add_line((px + 9030, py + 1925), (px + 9300, py + 1925), dxfattribs={"layer": "P-WASTE-OUT"})
    msp.add_line((px + 9750, py + 2075), (px + 10900, py + 2075), dxfattribs={"layer": "P-WASTE-OUT"})
    msp.add_line((px + 9750, py + 1925), (px + 10900, py + 1925), dxfattribs={"layer": "P-WASTE-OUT"})
    add_arrow(msp, (px + 10100, py + 2000), (px + 10850, py + 2000), 180, 90, "G-FLOW")
    add_text(msp, "U4", (px + 9525, py + 1620), 105, "G-TEXT")
    add_text(msp, "OUTLET KE DRAINASE", (px + 11100, py + 2550), 95, "G-TEXT", TextEntityAlignment.MIDDLE_LEFT)
    add_text(msp, "PVC AW Ø150 (EL.-1.15)", (px + 11100, py + 2350), 88, "G-TEXT", TextEntityAlignment.MIDDLE_LEFT)

    # 6. Rumah Blower & Panel Kontrol (Northwest corner: X = 200..1250, Y = 3050..3800)
    add_rect(msp, px + 200, py + 3050, 1050, 750, "S-CONC")
    # 2 Blowers (B1, B2) + Control Panel (CP)
    add_rect(msp, px + 280, py + 3150, 260, 260, "E-EQUIP")
    add_rect(msp, px + 600, py + 3150, 260, 260, "E-EQUIP")
    add_rect(msp, px + 930, py + 3150, 250, 520, "E-EQUIP")
    add_text(msp, "B1", (px + 410, py + 3280), 85, "E-EQUIP")
    add_text(msp, "B2", (px + 730, py + 3280), 85, "E-EQUIP")
    add_text(msp, "CP", (px + 1055, py + 3410), 85, "E-EQUIP")

    # Air Header Pipe (GI/PVC AW Ø50) from Blower House along North side to K3 & K4
    msp.add_lwpolyline([
        (px + 570, py + 3550),
        (px + 7825, py + 3550),
        (px + 7825, py + 2500),
    ], dxfattribs={"layer": "P-AIR"})
    msp.add_line((px + 6325, py + 3550), (px + 6325, py + 2500), dxfattribs={"layer": "P-AIR"})
    add_text(msp, "PIPA UDARA Ø50 mm (BLOWER -> AEROB & AIRLIFT)", (px + 4100, py + 3700), 88, "P-AIR")

    # Vent Pipes (PVC AW Ø75) from K1 & K2 to North wall
    msp.add_lwpolyline([(px + 3400, py + 2950), (px + 3400, py + 3750)], dxfattribs={"layer": "P-VENT"})
    msp.add_lwpolyline([(px + 4625, py + 2950), (px + 4625, py + 3750)], dxfattribs={"layer": "P-VENT"})
    msp.add_circle((px + 3400, py + 3750), radius=55, dxfattribs={"layer": "P-VENT"})
    msp.add_circle((px + 4625, py + 3750), radius=55, dxfattribs={"layer": "P-VENT"})
    add_text(msp, "VENT Ø75", (px + 3050, py + 3750), 80, "P-VENT", TextEntityAlignment.MIDDLE_RIGHT)

    # Plan Dimensions (clean non-overlapping chain)
    add_dim_h(msp, px, px + 10000, py + 4000, py + 4550, "DIM_50")
    add_dim_h(msp, px, px + 1250, py, py - 580, "DIM_50")
    add_dim_h(msp, px + 1250, px + 2550, py, py - 580, "DIM_50")
    add_dim_h(msp, px + 2550, px + 2750, py, py - 580, "DIM_50")
    add_dim_h(msp, px + 2750, px + 9050, py, py - 580, "DIM_50")
    add_dim_h(msp, px + 9050, px + 10000, py, py - 580, "DIM_50")

    add_dim_v(msp, py, py + 4000, px, px - 1450, "DIM_50")
    add_dim_v(msp, py, py + 700, px + 10000, px + 10600, "DIM_50")
    add_dim_v(msp, py + 700, py + 3300, px + 10000, px + 10600, "DIM_50")
    add_dim_v(msp, py + 3300, py + 4000, px + 10000, px + 10600, "DIM_50")

    # Plan Unit Callouts (below & above plan clearly spaced)
    add_text(msp, "U1: BAR SCREEN & GREASE TRAP  |  U2: BAK EKUALISASI  |  K1-K5: TANGKI IPAL FRP (Ø2,6x6,3m)  |  U4: BAK INDIKATOR",
             (px + 5000, py - 1020), 98, "G-TEXT")
    add_text(msp, "B1/B2: RING BLOWER (DUTY/STANDBY)  |  CP: PANEL KONTROL  |  P1/P2: POMPA SUBMERSIBLE",
             (px + 5000, py - 1240), 94, "G-TEXT")

    # -------------------------------------------------------------------------
    # B. POTONGAN MEMANJANG A-A (Aligned directly below Plan, GL = sy)
    # -------------------------------------------------------------------------
    add_text(msp, "POTONGAN MEMANJANG A - A (SISTEM PENGOLAHAN BIOFILTER ANAEROB - AEROB)",
             (sx + 5000, sy + 1850), 210, "0-TITLE")
    add_text(msp, "SKALA 1 : 50  |  ELEVASI ACUAN MUKA TANAH ASLI (GL) = EL. ±0,00",
             (sx + 5000, sy + 1500), 125, "G-TEXT")

    # Ground line (EL. 0.00) & Top Concrete Protection Slab (EL. 0.00 to +0.15)
    msp.add_line((sx - 1000, sy), (sx + 11000, sy), dxfattribs={"layer": "S-EARTH"})
    add_rect(msp, sx, sy, 10000, 150, "S-CONC")
    add_hatch_rect(msp, sx, sy, 10000, 150, "S-CONC-HATCH", pattern="ANSI31", scale=14.0)

    # Perimeter Fence Walls in Section (EL. 0.00 to +1.20)
    add_rect(msp, sx, sy + 150, 150, 1050, "A-FENCE")
    add_rect(msp, sx + 9850, sy + 150, 150, 1050, "A-FENCE")

    # Earth fill / excavation boundary around underground structures
    msp.add_lwpolyline([
        (sx - 900, sy), (sx - 900, sy - 3700), (sx + 10900, sy - 3700), (sx + 10900, sy)
    ], dxfattribs={"layer": "S-EARTH"})

    # 1. Inlet Pipe (EL. -0.60 invert -> center -0.525, top -0.45)
    msp.add_line((sx - 1050, sy - 450), (sx + 320, sy - 450), dxfattribs={"layer": "P-WASTE-IN"})
    msp.add_line((sx - 1050, sy - 600), (sx + 320, sy - 600), dxfattribs={"layer": "P-WASTE-IN"})
    add_arrow(msp, (sx - 950, sy - 525), (sx - 200, sy - 525), 160, 75, "G-FLOW")
    add_text(msp, "INLET Ø150", (sx - 980, sy - 250), 95, "G-TEXT", TextEntityAlignment.MIDDLE_LEFT)
    add_text(msp, "EL.-0.60", (sx - 980, sy - 800), 90, "G-TEXT", TextEntityAlignment.MIDDLE_LEFT)

    # 2. Bak Bar Screen & Grease Trap (X = 200..1250, bottom inside -1.80, slab -2.00)
    add_rect(msp, sx + 200, sy - 2000, 1050, 2000, "S-CONC")
    add_rect(msp, sx + 320, sy - 1800, 810, 1800, "S-CONC")
    # Bar screen inclined rack
    msp.add_line((sx + 440, sy - 1750), (sx + 560, sy - 300), dxfattribs={"layer": "E-EQUIP"})
    # Grease trap baffle wall (hanging baffle for oil/grease retention)
    msp.add_line((sx + 680, sy - 300), (sx + 680, sy - 1400), dxfattribs={"layer": "S-CONC"})
    msp.add_line((sx + 730, sy - 300), (sx + 730, sy - 1400), dxfattribs={"layer": "S-CONC"})
    # Outlet tee to Equalization
    msp.add_line((sx + 1020, sy - 1250), (sx + 1020, sy - 550), dxfattribs={"layer": "P-WASTE-IN"})
    msp.add_line((sx + 1020, sy - 700), (sx + 1400, sy - 700), dxfattribs={"layer": "P-WASTE-IN"})
    msp.add_line((sx + 1020, sy - 820), (sx + 1400, sy - 820), dxfattribs={"layer": "P-WASTE-IN"})
    # Water level EL -0.65
    msp.add_line((sx + 320, sy - 650), (sx + 1130, sy - 650), dxfattribs={"layer": "P-WATER-LVL"})
    add_water_symbol(msp, sx + 880, sy - 650, scale=0.75)
    # Manhole riser above slab
    add_rect(msp, sx + 425, sy + 150, 600, 80, "E-EQUIP")

    # 3. Bak Ekualisasi (X = 1250..2550, bottom inside -3.10, base slab -3.35)
    add_rect(msp, sx + 1250, sy - 3350, 1300, 3350, "S-CONC")
    add_rect(msp, sx + 1400, sy - 3100, 1000, 3100, "S-CONC")
    # Water level max EL -0.80 & min EL -2.60
    msp.add_line((sx + 1400, sy - 800), (sx + 2400, sy - 800), dxfattribs={"layer": "P-WATER-LVL"})
    msp.add_line((sx + 1400, sy - 2600), (sx + 2400, sy - 2600), dxfattribs={"layer": "P-WATER-LVL"})
    add_water_symbol(msp, sx + 1700, sy - 800, scale=0.75)
    # Submersible pump + discharge pipe Ø63 mm up & into FRP tank K1
    add_rect(msp, sx + 1850, sy - 3050, 260, 420, "E-EQUIP")
    msp.add_lwpolyline([
        (sx + 1980, sy - 2630),
        (sx + 1980, sy - 780),
        (sx + 2950, sy - 780),
        (sx + 2950, sy - 1450),
    ], dxfattribs={"layer": "P-WASTE-IN"})
    add_text(msp, "POMPA", (sx + 1980, sy - 2850), 75, "E-EQUIP")
    # Manhole cover
    add_rect(msp, sx + 1600, sy + 150, 600, 80, "E-EQUIP")

    # 4. Fondasi Pelat Beton Anti-Apung & Pasir Urug di bawah Tangki FRP (X = 2650..9150)
    # Pasir urug t=100 (EL -3.10 to -3.20)
    add_rect(msp, sx + 2650, sy - 3200, 6500, 100, "S-EARTH")
    add_hatch_rect(msp, sx + 2650, sy - 3200, 6500, 100, "S-EARTH-HATCH", pattern="DOTS", scale=15.0)
    # Pelat beton bertulang K-250 t=200 (EL -3.20 to -3.40)
    add_rect(msp, sx + 2650, sy - 3400, 6500, 200, "S-CONC")
    add_hatch_rect(msp, sx + 2650, sy - 3400, 6500, 200, "S-CONC-HATCH", pattern="ANSI31", scale=15.0)
    # Lantai kerja t=50 (EL -3.40 to -3.45)
    add_rect(msp, sx + 2650, sy - 3450, 6500, 50, "S-CONC")

    # 5. Tangki IPAL FRP (X = 2750..9050, center EL. -1.80 -> sy - 1800, D=2600 -> top -500, bot -3100)
    cy_tank = sy - 1800
    draw_dished_tank_outline(msp, sx + 2750, cy_tank, 6300, 2600, dish_depth=400, layer="E-FRP-TANK")
    draw_dished_tank_outline(msp, sx + 2790, cy_tank, 6220, 2520, dish_depth=380, layer="E-FRP-TANK")

    # Internal compartment baffles (with flow openings / transfer pipes)
    # Baffle 1 (X=3900): K1 -> K2 via submerged transfer pipe / bottom underflow slot
    msp.add_line((sx + 3900, sy - 540), (sx + 3900, sy - 2750), dxfattribs={"layer": "E-FRP-TANK"})
    msp.add_line((sx + 3930, sy - 540), (sx + 3930, sy - 2750), dxfattribs={"layer": "E-FRP-TANK"})
    # Baffle 2 (X=5350): K2 -> K3 via upper weir pipe (EL -0.90)
    msp.add_line((sx + 5350, sy - 920), (sx + 5350, sy - 3060), dxfattribs={"layer": "E-FRP-TANK"})
    msp.add_line((sx + 5380, sy - 920), (sx + 5380, sy - 3060), dxfattribs={"layer": "E-FRP-TANK"})
    # Baffle 3 (X=7300): K3 -> K4 via mid-depth transfer slot
    msp.add_line((sx + 7300, sy - 540), (sx + 7300, sy - 2100), dxfattribs={"layer": "E-FRP-TANK"})
    msp.add_line((sx + 7300, sy - 2500), (sx + 7300, sy - 3060), dxfattribs={"layer": "E-FRP-TANK"})
    msp.add_line((sx + 7330, sy - 540), (sx + 7330, sy - 2100), dxfattribs={"layer": "E-FRP-TANK"})
    msp.add_line((sx + 7330, sy - 2500), (sx + 7330, sy - 3060), dxfattribs={"layer": "E-FRP-TANK"})
    # Baffle 4 (X=8350): K4 -> K5 via overflow weir (EL -1.00)
    msp.add_line((sx + 8350, sy - 1020), (sx + 8350, sy - 3060), dxfattribs={"layer": "E-FRP-TANK"})
    msp.add_line((sx + 8380, sy - 1020), (sx + 8380, sy - 3060), dxfattribs={"layer": "E-FRP-TANK"})

    # Media Biofilter Anaerob (K2: X = 3980..5300, Z = -1.25 to -2.65)
    add_rect(msp, sx + 3980, sy - 2650, 1320, 1400, "E-FRP-MEDIA")
    add_hatch_rect(msp, sx + 3980, sy - 2650, 1320, 1400, "E-FRP-MEDIA", pattern="ANSI37", scale=22.0)
    # Media support grating at bottom of K2
    msp.add_line((sx + 3940, sy - 2660), (sx + 5340, sy - 2660), dxfattribs={"layer": "E-EQUIP"})

    # Media Biofilter Aerob - Bioball (K3: X = 5430..7250, Z = -1.25 to -2.55)
    add_rect(msp, sx + 5430, sy - 2550, 1820, 1300, "E-FRP-MEDIA")
    add_hatch_rect(msp, sx + 5430, sy - 2550, 1820, 1300, "E-FRP-MEDIA", pattern="DOTS", scale=30.0)
    # Fine bubble diffuser manifold at bottom of K3 (Z = -2.85)
    msp.add_line((sx + 5580, sy - 2850), (sx + 7120, sy - 2850), dxfattribs={"layer": "P-AIR"})
    for dx_d in [5750, 6130, 6520, 6900]:
        add_rect(msp, sx + dx_d - 90, sy - 2850, 180, 75, "E-EQUIP")
        # Rising air bubbles
        for by in [-2700, -2450, -2200, -1950, -1700, -1450]:
            msp.add_circle((sx + dx_d, sy + by), radius=24, dxfattribs={"layer": "P-AIR"})
    # Air drop pipe from top into K3 diffuser
    msp.add_lwpolyline([(sx + 6325, sy + 50), (sx + 6325, sy - 2850)], dxfattribs={"layer": "P-AIR"})

    # Airlift Return Sludge Pipe (K4 bottom -> K1 top)
    msp.add_lwpolyline([
        (sx + 7825, sy - 2950),
        (sx + 7825, sy - 700),
        (sx + 3350, sy - 700),
        (sx + 3350, sy - 1150),
    ], dxfattribs={"layer": "P-AIR"})
    add_arrow(msp, (sx + 6200, sy - 700), (sx + 5500, sy - 700), 130, 60, "P-AIR")

    # Chlorine Tablet Feeder in K5
    add_rect(msp, sx + 8550, sy - 1350, 180, 1450, "E-EQUIP")

    # Water Levels in K1..K5
    wl_data = [
        (2860, 3890, -850,  "EL.-0.85"),
        (3940, 5340, -900,  "EL.-0.90"),
        (5390, 7290, -950,  "EL.-0.95"),
        (7340, 8340, -1000, "EL.-1.00"),
        (8390, 8960, -1050, "EL.-1.05"),
    ]
    for x1, x2, wz, _ in wl_data:
        msp.add_line((sx + x1, sy + wz), (sx + x2, sy + wz), dxfattribs={"layer": "P-WATER-LVL"})
        add_water_symbol(msp, sx + 0.5 * (x1 + x2), sy + wz, scale=0.65)

    # 5 Manhole Risers (EL. -0.50 up to EL. +0.22)
    for mx in mh_xs:
        add_rect(msp, sx + mx - 300, sy - 500, 600, 700, "E-FRP-TANK")
        add_rect(msp, sx + mx - 340, sy + 150, 680, 80, "E-EQUIP")

    # Vent Pipe rising to EL. +1.35 above ground
    msp.add_lwpolyline([(sx + 3650, sy - 500), (sx + 3650, sy + 1150), (sx + 3800, sy + 1150), (sx + 3800, sy + 1020)],
                       dxfattribs={"layer": "P-VENT"})
    add_text(msp, "VENT Ø75", (sx + 3650, sy + 1320), 85, "P-VENT")

    # Flow Arrows inside Section A-A
    add_arrow(msp, (sx + 3750, sy - 2880), (sx + 4120, sy - 2880), 120, 60, "G-FLOW")
    add_arrow(msp, (sx + 4625, sy - 2300), (sx + 4625, sy - 1600), 120, 60, "G-FLOW")
    add_arrow(msp, (sx + 5180, sy - 920), (sx + 5550, sy - 920), 120, 60, "G-FLOW")
    add_arrow(msp, (sx + 7120, sy - 2300), (sx + 7500, sy - 2300), 120, 60, "G-FLOW")
    add_arrow(msp, (sx + 8180, sy - 1030), (sx + 8550, sy - 1030), 120, 60, "G-FLOW")

    # 6. Unit 4: Bak Indikator / Sampling (X = 9200..9850, bottom inside -2.10, slab -2.30)
    add_rect(msp, sx + 9200, sy - 2300, 650, 2300, "S-CONC")
    add_rect(msp, sx + 9300, sy - 2100, 450, 2100, "S-CONC")
    # Pipe K5 -> Bak Indikator (invert EL -1.10)
    msp.add_line((sx + 8940, sy - 950), (sx + 9300, sy - 950), dxfattribs={"layer": "P-WASTE-OUT"})
    msp.add_line((sx + 8940, sy - 1100), (sx + 9300, sy - 1100), dxfattribs={"layer": "P-WASTE-OUT"})
    # Water level in Bak Indikator (EL -1.10)
    msp.add_line((sx + 9300, sy - 1100), (sx + 9750, sy - 1100), dxfattribs={"layer": "P-WATER-LVL"})
    # Outlet pipe (invert EL -1.15)
    msp.add_line((sx + 9750, sy - 1000), (sx + 10900, sy - 1000), dxfattribs={"layer": "P-WASTE-OUT"})
    msp.add_line((sx + 9750, sy - 1150), (sx + 10900, sy - 1150), dxfattribs={"layer": "P-WASTE-OUT"})
    add_arrow(msp, (sx + 10100, sy - 1075), (sx + 10850, sy - 1075), 160, 75, "G-FLOW")
    add_text(msp, "OUTLET Ø150", (sx + 10950, sy - 950), 95, "G-TEXT", TextEntityAlignment.MIDDLE_LEFT)
    add_text(msp, "EL.-1.15", (sx + 10950, sy - 1180), 90, "G-TEXT", TextEntityAlignment.MIDDLE_LEFT)

    # Compartment Labels beneath Section A-A (stacked concisely for wide spacing)
    sec_labels = [
        (725,  ["U1: SCREEN &", "GREASE TRAP"]),
        (1900, ["U2: BAK", "EKUALISASI"]),
        (3325, ["K1: PENGENDAP", "AWAL"]),
        (4625, ["K2: BIOFILTER", "ANAEROB", "(SARANG TAWON)"]),
        (6325, ["K3: BIOFILTER", "AEROB", "(BIOBALL+DIFFUSER)"]),
        (7825, ["K4: PENGENDAP", "AKHIR+AIRLIFT"]),
        (8700, ["K5:", "KLORIN"]),
        (9525, ["U4: BAK", "INDIKATOR"]),
    ]
    for lx, lines in sec_labels:
        for i, txt in enumerate(lines):
            add_text(msp, txt, (sx + lx, sy - 3920 - i * 165), 78, "G-TEXT")

    # Section A-A Horizontal Compartment Dimensions (top of tank)
    add_dim_h(msp, sx + 2750, sx + 3900, sy + 230, sy + 720, "DIM_50")
    add_dim_h(msp, sx + 3900, sx + 5350, sy + 230, sy + 720, "DIM_50")
    add_dim_h(msp, sx + 5350, sx + 7300, sy + 230, sy + 720, "DIM_50")
    add_dim_h(msp, sx + 7300, sx + 8350, sy + 230, sy + 720, "DIM_50")
    add_dim_h(msp, sx + 8350, sx + 9050, sy + 230, sy + 720, "DIM_50")

    # Section A-A Vertical Depth Dimensions (left side)
    add_dim_v(msp, sy - 500, sy + 150, sx, sx - 1350, "DIM_50")
    add_dim_v(msp, sy - 3100, sy - 500, sx, sx - 1350, "DIM_50")
    add_dim_v(msp, sy - 3450, sy - 3100, sx, sx - 1350, "DIM_50")
    add_dim_v(msp, sy - 3450, sy + 150, sx, sx - 1950, "DIM_50")

    # Elevation tags on right side of Section A-A
    elevs = [
        (sy + 150,  "EL. +0.15 (SLAB ATAS)"),
        (sy,        "EL. ±0.00 (MUKA TANAH)"),
        (sy - 500,  "EL. -0.50 (PUNCAK FRP)"),
        (sy - 1800, "EL. -1.80 (SUMBU FRP)"),
        (sy - 3100, "EL. -3.10 (DASAR FRP)"),
        (sy - 3450, "EL. -3.45 (DASAR FONDASI)"),
    ]
    for ey, etxt in elevs:
        msp.add_line((sx + 10050, ey), (sx + 10350, ey), dxfattribs={"layer": "G-DIM"})
        add_text(msp, etxt, (sx + 10420, ey), 85, "G-TEXT", TextEntityAlignment.MIDDLE_LEFT)


# =============================================================================
# 3. LEMBAR 02 (IPAL-02): POTONGAN B-B, C-C, DIAGRAM ALIR & PROFIL HIDROLIS
# =============================================================================

def draw_sheet_02(msp, ox, oy):
    scale = 50.0
    dx, dy, dw, dh = draw_a3_sheet_frame(
        msp, ox, oy, scale, 2,
        ["POTONGAN MELINTANG", "B-B & C-C, DIAGRAM ALIR", "& PROFIL HIDROLIS"],
        "1 : 50 / NTS",
    )

    # -------------------------------------------------------------------------
    # A. POTONGAN MELINTANG B-B (Top Left: Tangki IPAL FRP Ruang Aerob, 1:50)
    # -------------------------------------------------------------------------
    bx = dx + 1950.0
    by = dy + 11200.0  # EL. ±0.00
    add_text(msp, "POTONGAN MELINTANG B - B (TANGKI FRP Ø2,60 m)",
             (bx + 2200, by + 2150), 165, "0-TITLE")
    add_text(msp, "RUANG BIOFILTER AEROB  |  SKALA 1 : 50", (bx + 2200, by + 1850), 110, "G-TEXT")

    # Ground line & Top Slab (4000 mm wide: Y = 0..4000)
    msp.add_line((bx - 600, by), (bx + 4600, by), dxfattribs={"layer": "S-EARTH"})
    add_rect(msp, bx, by, 4000, 150, "S-CONC")
    add_hatch_rect(msp, bx, by, 4000, 150, "S-CONC-HATCH", pattern="ANSI31", scale=14.0)
    # Perimeter fence walls (left = South, right = North)
    add_rect(msp, bx, by + 150, 150, 1050, "A-FENCE")
    add_rect(msp, bx + 3850, by + 150, 150, 1050, "A-FENCE")

    # Foundation Slab + Lean Concrete + Sand Bedding
    add_rect(msp, bx + 450, by - 3200, 3100, 100, "S-EARTH")
    add_hatch_rect(msp, bx + 450, by - 3200, 3100, 100, "S-EARTH-HATCH", pattern="DOTS", scale=14.0)
    add_rect(msp, bx + 450, by - 3400, 3100, 200, "S-CONC")
    add_hatch_rect(msp, bx + 450, by - 3400, 3100, 200, "S-CONC-HATCH", pattern="ANSI31", scale=14.0)
    add_rect(msp, bx + 450, by - 3450, 3100, 50, "S-CONC")

    # Circular FRP Tank (Center at bx+2000, by-1800, R=1300)
    tcx, tcy = bx + 2000, by - 1800
    msp.add_circle((tcx, tcy), radius=1300, dxfattribs={"layer": "E-FRP-TANK"})
    msp.add_circle((tcx, tcy), radius=1260, dxfattribs={"layer": "E-FRP-TANK"})
    # Stiffener rib outer ring
    msp.add_circle((tcx, tcy), radius=1345, dxfattribs={"layer": "E-FRP-TANK"})
    # Centerlines
    msp.add_line((tcx - 1650, tcy), (tcx + 1650, tcy), dxfattribs={"layer": "G-CENTER"})
    msp.add_line((tcx, by + 600), (tcx, by - 3650), dxfattribs={"layer": "G-CENTER"})

    # Anti-buoyancy anchor straps connecting tank crown tangents to base slab anchor bolts
    msp.add_line((tcx - 1320, tcy), (bx + 620, by - 3200), dxfattribs={"layer": "E-EQUIP"})
    msp.add_line((tcx + 1320, tcy), (bx + 3380, by - 3200), dxfattribs={"layer": "E-EQUIP"})
    add_rect(msp, bx + 560, by - 3250, 120, 100, "E-EQUIP")
    add_rect(msp, bx + 3320, by - 3250, 120, 100, "E-EQUIP")

    # Manhole riser at top of circular tank
    add_rect(msp, tcx - 300, by - 520, 600, 720, "E-FRP-TANK")
    add_rect(msp, tcx - 350, by + 150, 700, 80, "E-EQUIP")

    # Water level EL -0.95 inside circle
    hw = math.sqrt(1260**2 - (1800 - 950)**2)
    msp.add_line((tcx - hw, by - 950), (tcx + hw, by - 950), dxfattribs={"layer": "P-WATER-LVL"})
    add_water_symbol(msp, tcx - 450, by - 950, scale=0.75, label="WL -0.95")

    # Bioball media cage inside tank
    add_rect(msp, tcx - 950, by - 2550, 1900, 1280, "E-FRP-MEDIA")
    add_hatch_rect(msp, tcx - 950, by - 2550, 1900, 1280, "E-FRP-MEDIA", pattern="DOTS", scale=28.0)

    # Fine bubble diffuser + air drop pipe from north header
    msp.add_line((tcx - 650, by - 2850), (tcx + 650, by - 2850), dxfattribs={"layer": "P-AIR"})
    for ox_d in [-420, 0, 420]:
        add_rect(msp, tcx + ox_d - 90, by - 2850, 180, 70, "E-EQUIP")
    msp.add_lwpolyline([
        (bx + 3550, by - 220),
        (tcx + 480, by - 220),
        (tcx + 480, by - 2850),
    ], dxfattribs={"layer": "P-AIR"})

    # Callouts for Section B-B
    add_callout(msp, (tcx + 1280, by - 1400), (bx + 4450, by - 1050),
                ["TANGKI FRP Ø2600 mm", "TEBAL DINDING 12 mm + RIB"], scale=0.85, side="right")
    add_callout(msp, (tcx + 650, by - 1950), (bx + 4450, by - 1850),
                ["MEDIA BIOBALL (BIOFILTER AEROB)", "+ FINE BUBBLE DIFFUSER"], scale=0.85, side="right")
    add_callout(msp, (bx + 3380, by - 3050), (bx + 4450, by - 2750),
                ["SABUK ANGKUR ANTI-APUNG", "& PELAT BETON K-250 t=200"], scale=0.85, side="right")

    # Dimensions for Section B-B
    add_dim_h(msp, bx, bx + 4000, by + 1200, by + 1500, "DIM_50")
    add_dim_h(msp, tcx - 1300, tcx + 1300, by - 3450, by - 3950, "DIM_50")
    add_dim_h(msp, bx + 450, bx + 3550, by - 3450, by - 4450, "DIM_50")
    add_dim_v(msp, by - 3450, by + 150, bx, bx - 950, "DIM_50")

    # -------------------------------------------------------------------------
    # B. POTONGAN MELINTANG C-C (Top Right: Bak Ekualisasi Beton, 1:50)
    # -------------------------------------------------------------------------
    cx0 = dx + 10100.0
    cy0 = by
    add_text(msp, "POTONGAN MELINTANG C - C (BAK EKUALISASI)",
             (cx0 + 2000, cy0 + 2150), 175, "0-TITLE")
    add_text(msp, "SKALA 1 : 50  |  2 POMPA SUBMERSIBLE (DUTY/STANDBY)",
             (cx0 + 2000, cy0 + 1850), 110, "G-TEXT")

    # Ground line & slab (Y = 0..4000)
    msp.add_line((cx0 - 500, cy0), (cx0 + 4500, cy0), dxfattribs={"layer": "S-EARTH"})
    add_rect(msp, cx0, cy0, 4000, 150, "S-CONC")
    add_rect(msp, cx0, cy0 + 150, 150, 1050, "A-FENCE")
    add_rect(msp, cx0 + 3850, cy0 + 150, 150, 1050, "A-FENCE")

    # Equalization Tank concrete walls (Y = 500..3500, walls 150, base slab 250)
    add_rect(msp, cx0 + 500, cy0 - 3350, 3000, 3350, "S-CONC")
    add_rect(msp, cx0 + 650, cy0 - 3100, 2700, 3100, "S-CONC")
    # Concrete wall hatch (left, right, bottom)
    add_hatch_rect(msp, cx0 + 500, cy0 - 3350, 150, 3350, "S-CONC-HATCH", pattern="ANSI31", scale=14.0)
    add_hatch_rect(msp, cx0 + 3350, cy0 - 3350, 150, 3350, "S-CONC-HATCH", pattern="ANSI31", scale=14.0)
    add_hatch_rect(msp, cx0 + 500, cy0 - 3350, 3000, 250, "S-CONC-HATCH", pattern="ANSI31", scale=14.0)

    # Water levels (Max -0.80, Min -2.60)
    msp.add_line((cx0 + 650, cy0 - 800), (cx0 + 3350, cy0 - 800), dxfattribs={"layer": "P-WATER-LVL"})
    msp.add_line((cx0 + 650, cy0 - 2600), (cx0 + 3350, cy0 - 2600), dxfattribs={"layer": "P-WATER-LVL"})
    add_water_symbol(msp, cx0 + 1100, cy0 - 800, scale=0.7, label="HWL -0.80")
    add_water_symbol(msp, cx0 + 1100, cy0 - 2600, scale=0.7, label="LWL -2.60")

    # 2 Submersible Pumps + Discharge Risers + Valves + Float Switch
    for px_p, lbl in [(cx0 + 1400, "P1"), (cx0 + 2600, "P2")]:
        add_rect(msp, px_p - 150, cy0 - 3050, 300, 440, "E-EQUIP")
        add_text(msp, lbl, (px_p, cy0 - 2830), 95, "E-EQUIP")
        msp.add_lwpolyline([(px_p, cy0 - 2610), (px_p, cy0 - 450), (cx0 + 2000, cy0 - 450)],
                           dxfattribs={"layer": "P-WASTE-IN"})
        # Check valve & gate valve symbol
        msp.add_circle((px_p, cy0 - 1150), radius=70, dxfattribs={"layer": "E-EQUIP"})

    # Float level switches
    msp.add_line((cx0 + 3050, cy0), (cx0 + 3050, cy0 - 2650), dxfattribs={"layer": "E-EQUIP"})
    for fy in [-800, -1700, -2600]:
        msp.add_circle((cx0 + 3050, cy0 + fy), radius=60, dxfattribs={"layer": "E-EQUIP"})
    add_text(msp, "FLOAT SWITCH", (cx0 + 2800, cy0 - 1400), 80, "G-TEXT")

    # Manhole cover
    add_rect(msp, cx0 + 1700, cy0 + 150, 600, 80, "E-EQUIP")

    # Dimensions for Section C-C
    add_dim_h(msp, cx0 + 650, cx0 + 3350, cy0 - 3350, cy0 - 3900, "DIM_50")
    add_dim_h(msp, cx0 + 500, cx0 + 3500, cy0 - 3350, cy0 - 4400, "DIM_50")
    add_dim_v(msp, cy0 - 3100, cy0, cx0 + 3500, cx0 + 4400, "DIM_50")

    # -------------------------------------------------------------------------
    # C. DIAGRAM ALIR PROSES (PFD) & PROFIL HIDROLIS (Bottom Half of Sheet 2)
    # -------------------------------------------------------------------------
    fx = dx + 1100.0
    fy = dy + 4480.0
    add_text(msp, "DIAGRAM ALIR PROSES (PROCESS FLOW DIAGRAM) & PROFIL HIDROLIS",
             (dx + dw / 2.0, fy + 1580), 190, "0-TITLE")
    add_text(msp, "DEBIT DESAIN Q = 45 m3/HARI  |  TOTAL HRT ≈ 19,1 JAM  |  EFISIENSI PENYISIHAN BOD/COD ≥ 85-90%",
             (dx + dw / 2.0, fy + 1250), 112, "G-TEXT")

    # Process Flow Boxes (8 stages left to right)
    stages = [
        ("INFLUENT",     ["60 Rumah / 220 Jiwa", "Q = 45 m3/hari", "BOD ~280 mg/L"], "P-WASTE-IN"),
        ("GREASE TRAP",  ["Bar Screen &", "Perangkap Lemak", "WL -0.65 m"],          "S-CONC"),
        ("EKUALISASI",   ["Homogenisasi &", "2 Pompa Transfer", "WL -0.80 m"],       "S-CONC"),
        ("PENGENDAP 1",  ["Tangki FRP K1", "Sedimentasi Awal", "WL -0.85 m"],        "E-FRP-TANK"),
        ("ANAEROB",      ["Tangki FRP K2", "Media Sarang Tawon", "WL -0.90 m"],      "E-FRP-MEDIA"),
        ("AEROB",        ["Tangki FRP K3", "Bioball + Blower", "WL -0.95 m"],        "E-FRP-MEDIA"),
        ("PENGENDAP 2",  ["Tangki FRP K4", "Clarifier + Airlift", "WL -1.00 m"],     "E-FRP-TANK"),
        ("KLORIN & OUT", ["K5 + Bak Indikator", "BOD ≤ 30 mg/L", "WL -1.15 m"],      "P-WASTE-OUT"),
    ]
    bw = 1500.0
    bh = 1020.0
    gap = 215.0
    for i, (title, lines, lay) in enumerate(stages):
        bx_i = fx + i * (bw + gap)
        add_rect(msp, bx_i, fy, bw, bh, lay)
        msp.add_line((bx_i, fy + bh - 270), (bx_i + bw, fy + bh - 270), dxfattribs={"layer": lay})
        add_text(msp, title, (bx_i + bw / 2, fy + bh - 135), 96, "0-TITLE")
        for j, ltxt in enumerate(lines):
            add_text(msp, ltxt, (bx_i + bw / 2, fy + bh - 435 - j * 210), 84, "G-TEXT")
        if i < len(stages) - 1:
            add_arrow(msp, (bx_i + bw, fy + bh / 2), (bx_i + bw + gap, fy + bh / 2), 105, 58, "G-FLOW")

    # Return sludge loop arrow from PENGENDAP 2 (i=6) back to PENGENDAP 1 (i=3)
    x_k4 = fx + 6 * (bw + gap) + bw / 2
    x_k1 = fx + 3 * (bw + gap) + bw / 2
    msp.add_lwpolyline([(x_k4, fy), (x_k4, fy - 330), (x_k1, fy - 330)], dxfattribs={"layer": "P-AIR"})
    add_arrow(msp, (x_k1, fy - 330), (x_k1, fy), 115, 62, "P-AIR")
    add_text(msp, "RESIRKULASI LUMPUR AKTIF (AIRLIFT RETURN SLUDGE)",
             (0.5 * (x_k1 + x_k4), fy - 485), 88, "P-AIR")

    # Blower feed arrow into AEROB (i=5)
    x_k3 = fx + 5 * (bw + gap) + bw / 2
    add_rect(msp, x_k3 - 640, fy - 1020, 1280, 340, "E-EQUIP")
    add_text(msp, "RING BLOWER (2 UNIT)", (x_k3, fy - 850), 88, "E-EQUIP")
    add_arrow(msp, (x_k3, fy - 680), (x_k3, fy), 110, 58, "P-AIR")

    # Schematic Hydraulic Profile Bar Chart (Bottom)
    hy = dy + 820.0
    hx = dx + 1350.0
    hw_tot = 13400.0
    add_text(msp, "PROFIL ELEVASI MUKA AIR (HYDRAULIC GRADE LINE — SKALA VERTIKAL DIPERBESAR)",
             (dx + dw / 2.0, hy + 1850), 122, "0-TITLE")

    # Datum line (EL. -2.00) and GL line (EL. 0.00)
    msp.add_line((hx, hy + 1500), (hx + hw_tot, hy + 1500), dxfattribs={"layer": "S-EARTH"})
    msp.add_line((hx, hy), (hx + hw_tot, hy), dxfattribs={"layer": "G-GRID"})
    add_text(msp, "GL ±0.00", (hx - 120, hy + 1500), 88, "G-TEXT", TextEntityAlignment.MIDDLE_RIGHT)
    add_text(msp, "EL.-1.50", (hx - 120, hy), 88, "G-TEXT", TextEntityAlignment.MIDDLE_RIGHT)

    hgl_pts = [
        (0.00, -0.60, "INLET -0.60"),
        (0.14, -0.65, "U1 -0.65"),
        (0.28, -0.80, "U2 -0.80"),
        (0.42, -0.85, "K1 -0.85"),
        (0.56, -0.90, "K2 -0.90"),
        (0.70, -0.95, "K3 -0.95"),
        (0.82, -1.00, "K4 -1.00"),
        (0.91, -1.05, "K5 -1.05"),
        (1.00, -1.15, "OUT -1.15"),
    ]
    poly_hgl = []
    for frac, el, lbl in hgl_pts:
        px_h = hx + frac * hw_tot
        py_h = hy + 1500 + el * 1000.0  # 1 m = 1000 mm vertical exaggeration
        poly_hgl.append((px_h, py_h))
        msp.add_line((px_h, hy), (px_h, py_h), dxfattribs={"layer": "G-GRID"})
        msp.add_circle((px_h, py_h), radius=55, dxfattribs={"layer": "P-WATER-LVL"})
        add_text(msp, lbl, (px_h, hy - 220), 82, "G-TEXT")
    msp.add_lwpolyline(poly_hgl, dxfattribs={"layer": "P-WATER-LVL"})


# =============================================================================
# 4. LEMBAR 03 (IPAL-03): DETAIL KONSTRUKSI (SKALA 1:25, TRUE 1:1 mm)
# =============================================================================

def draw_sheet_03(msp, ox, oy):
    scale = 25.0
    dx, dy, dw, dh = draw_a3_sheet_frame(
        msp, ox, oy, scale, 3,
        ["DETAIL KONSTRUKSI", "GREASE TRAP, MANHOLE", "& PERPIPAAN IPAL"],
        "1 : 25",
    )

    # 2x2 Grid of 4 Detailed Drawings inside usable area (dw ≈ 8125, dh ≈ 7025)
    # Quadrant centers / base coordinates
    # -------------------------------------------------------------------------
    # DETAIL 1 (Top-Left): BAK BAR SCREEN & GREASE TRAP (1:25, true 1:1 mm)
    # -------------------------------------------------------------------------
    d1x = dx + 650.0
    d1y = dy + 5750.0  # EL. ±0.00
    add_text(msp, "DETAIL 1 : BAK BAR SCREEN & GREASE TRAP", (d1x + 950, d1y + 850), 100, "0-TITLE")
    add_text(msp, "SKALA 1 : 25  (BETON BERTULANG K-250 KEDAP AIR)", (d1x + 950, d1y + 680), 65, "G-TEXT")

    # Outer & inner concrete walls (1050 x 2000)
    add_rect(msp, d1x + 400, d1y - 2000, 1050, 2000, "S-CONC")
    add_rect(msp, d1x + 520, d1y - 1800, 810, 1800, "S-CONC")
    add_hatch_rect(msp, d1x + 400, d1y - 2000, 120, 2000, "S-CONC-HATCH", pattern="ANSI31", scale=8.0)
    add_hatch_rect(msp, d1x + 1330, d1y - 2000, 120, 2000, "S-CONC-HATCH", pattern="ANSI31", scale=8.0)
    add_hatch_rect(msp, d1x + 400, d1y - 2000, 1050, 200, "S-CONC-HATCH", pattern="ANSI31", scale=8.0)
    # Top removable concrete/FRP cover + handle
    add_rect(msp, d1x + 450, d1y, 950, 120, "E-EQUIP")
    # Inlet pipe Ø150 with elbow
    msp.add_line((d1x, d1y - 450), (d1x + 560, d1y - 450), dxfattribs={"layer": "P-WASTE-IN"})
    msp.add_line((d1x, d1y - 600), (d1x + 560, d1y - 600), dxfattribs={"layer": "P-WASTE-IN"})
    # Bar screen stainless steel (spacing 15 mm, angle 60 deg)
    msp.add_line((d1x + 630, d1y - 1750), (d1x + 760, d1y - 250), dxfattribs={"layer": "E-EQUIP"})
    # Hanging grease baffle
    add_rect(msp, d1x + 880, d1y - 1400, 60, 1180, "S-CONC")
    # Floating grease/oil layer hatch
    add_hatch_rect(msp, d1x + 530, d1y - 760, 340, 110, "E-FRP-MEDIA", pattern="ANSI31", scale=6.0)
    # Outlet Tee Ø150 to Equalization
    msp.add_line((d1x + 1180, d1y - 1300), (d1x + 1180, d1y - 450), dxfattribs={"layer": "P-WASTE-IN"})
    msp.add_line((d1x + 1180, d1y - 650), (d1x + 1750, d1y - 650), dxfattribs={"layer": "P-WASTE-IN"})
    msp.add_line((d1x + 1180, d1y - 800), (d1x + 1750, d1y - 800), dxfattribs={"layer": "P-WASTE-IN"})
    # Water level
    msp.add_line((d1x + 520, d1y - 650), (d1x + 1330, d1y - 650), dxfattribs={"layer": "P-WATER-LVL"})
    add_water_symbol(msp, d1x + 1060, d1y - 650, scale=0.42)

    add_callout(msp, (d1x + 720, d1y - 850), (d1x + 1850, d1y - 250),
                ["BAR SCREEN SS304", "JARAK KISI 15 mm"], scale=0.48, side="right")
    add_callout(msp, (d1x + 910, d1y - 1150), (d1x + 1850, d1y - 1050),
                ["SEKAT PENAHAN", "MINYAK & LEMAK"], scale=0.48, side="right")
    add_callout(msp, (d1x + 1180, d1y - 1250), (d1x + 1850, d1y - 1650),
                ["PIPA OUTLET TEE Ø150", "AMBIL AIR DI TENGAH"], scale=0.48, side="right")

    add_dim_h(msp, d1x + 400, d1x + 1450, d1y + 120, d1y + 380, "DIM_25")
    add_dim_v(msp, d1y - 2000, d1y, d1x + 400, d1x + 140, "DIM_25")

    # -------------------------------------------------------------------------
    # DETAIL 2 (Top-Right): MANHOLE AKSES Ø600 & PENGANGKURAN ANTI-APUNG FRP
    # -------------------------------------------------------------------------
    d2x = dx + 4200.0
    d2y = dy + 5750.0
    add_text(msp, "DETAIL 2 : MANHOLE Ø600 & ANGKUR ANTI-APUNG FRP", (d2x + 1500, d2y + 850), 95, "0-TITLE")
    add_text(msp, "SKALA 1 : 25  (PERLINDUNGAN BEBAN & DAYA APUNG AIR TANAH)", (d2x + 1500, d2y + 680), 62, "G-TEXT")

    # Top slab (EL 0.00 to +0.15) with manhole opening
    add_rect(msp, d2x + 200, d2y, 850, 150, "S-CONC")
    add_rect(msp, d2x + 1750, d2y, 850, 150, "S-CONC")
    add_hatch_rect(msp, d2x + 200, d2y, 850, 150, "S-CONC-HATCH", pattern="ANSI31", scale=8.0)
    add_hatch_rect(msp, d2x + 1750, d2y, 850, 150, "S-CONC-HATCH", pattern="ANSI31", scale=8.0)

    # Manhole collar + cover (EL +0.15 to +0.23, Dia 600 inside, 700 cover)
    add_rect(msp, d2x + 1050, d2y - 520, 700, 670, "E-FRP-TANK")
    add_rect(msp, d2x + 1100, d2y - 520, 600, 670, "E-FRP-TANK")
    add_rect(msp, d2x + 1020, d2y + 150, 760, 80, "E-EQUIP")

    # Upper arc of FRP tank crown (R=1300 centered at d2x+1400, d2y-1800)
    msp.add_arc((d2x + 1400, d2y - 1800), radius=1300, start_angle=35, end_angle=145, dxfattribs={"layer": "E-FRP-TANK"})
    msp.add_arc((d2x + 1400, d2y - 1800), radius=1260, start_angle=35, end_angle=145, dxfattribs={"layer": "E-FRP-TANK"})

    # Lower inset: Anti-buoyancy anchor detail (turnbuckle + strap + concrete footing)
    by2 = d2y - 1950
    add_rect(msp, d2x + 300, by2 - 250, 2200, 200, "S-CONC")
    add_hatch_rect(msp, d2x + 300, by2 - 250, 2200, 200, "S-CONC-HATCH", pattern="ANSI31", scale=8.0)
    add_rect(msp, d2x + 300, by2 - 50, 2200, 100, "S-EARTH")
    add_hatch_rect(msp, d2x + 300, by2 - 50, 2200, 100, "S-EARTH-HATCH", pattern="DOTS", scale=10.0)
    # Anchor eye bolt + strap
    add_rect(msp, d2x + 520, by2 - 150, 80, 250, "E-EQUIP")
    add_rect(msp, d2x + 2200, by2 - 150, 80, 250, "E-EQUIP")
    msp.add_line((d2x + 560, by2 + 100), (d2x + 680, by2 + 650), dxfattribs={"layer": "E-EQUIP"})
    msp.add_line((d2x + 2240, by2 + 100), (d2x + 2120, by2 + 650), dxfattribs={"layer": "E-EQUIP"})

    add_callout(msp, (d2x + 1400, d2y + 210), (d2x + 2450, d2y + 340),
                ["TUTUP MANHOLE Ø600", "CAST IRON / FRP"], scale=0.44, side="right")
    add_callout(msp, (d2x + 1750, d2y - 260), (d2x + 2450, d2y - 440),
                ["URUGAN PASIR PADAT", "DI SAMPING TANGKI"], scale=0.44, side="right")
    add_callout(msp, (d2x + 2240, by2 + 100), (d2x + 2450, by2 - 120),
                ["SABUK ANTI-APUNG", "+ DYNABOLT M16 K-250"], scale=0.44, side="right")

    add_dim_h(msp, d2x + 1100, d2x + 1700, d2y + 230, d2y + 420, "DIM_25")
    add_dim_v(msp, d2y - 500, d2y + 150, d2x + 200, d2x - 80, "DIM_25")

    # -------------------------------------------------------------------------
    # DETAIL 3 (Bottom-Left): SAMBUNGAN PIPA INLET/OUTLET TEE & VENTILASI
    # -------------------------------------------------------------------------
    d3x = dx + 650.0
    d3y = dy + 2350.0
    add_text(msp, "DETAIL 3 : PIPA TRANSFER TEE & VENTILASI UDARA", (d3x + 1350, d3y + 720), 95, "0-TITLE")
    add_text(msp, "SKALA 1 : 25  (MENCEGAH SCUM & SHORT-CIRCUITING)", (d3x + 1350, d3y + 550), 62, "G-TEXT")

    # FRP baffle wall vertical
    add_rect(msp, d3x + 1050, d3y - 1650, 40, 1750, "E-FRP-TANK")
    # Water level line
    msp.add_line((d3x + 200, d3y - 350), (d3x + 2000, d3y - 350), dxfattribs={"layer": "P-WATER-LVL"})
    add_water_symbol(msp, d3x + 520, d3y - 350, scale=0.40, label="WL")

    # Sanitary Tee through baffle wall (Ø150 mm)
    add_rect(msp, d3x + 700, d3y - 500, 740, 150, "P-WASTE-IN")
    add_rect(msp, d3x + 700, d3y - 1050, 150, 900, "P-WASTE-IN")
    add_rect(msp, d3x + 1290, d3y - 1050, 150, 900, "P-WASTE-IN")
    add_arrow(msp, (d3x + 775, d3y - 980), (d3x + 775, d3y - 450), 90, 45, "G-FLOW")
    add_arrow(msp, (d3x + 880, d3y - 425), (d3x + 1250, d3y - 425), 90, 45, "G-FLOW")
    add_arrow(msp, (d3x + 1365, d3y - 450), (d3x + 1365, d3y - 980), 90, 45, "G-FLOW")

    # Vent pipe with goose-neck & mesh screen (spaced clearly to the right)
    vx = d3x + 2450
    msp.add_lwpolyline([(vx, d3y - 1500), (vx, d3y + 180), (vx + 220, d3y + 180), (vx + 220, d3y + 20)],
                       dxfattribs={"layer": "P-VENT"})
    msp.add_lwpolyline([(vx + 75, d3y - 1500), (vx + 75, d3y + 105), (vx + 145, d3y + 105), (vx + 145, d3y + 20)],
                       dxfattribs={"layer": "P-VENT"})
    add_text(msp, "VENT CAP Ø75", (vx + 110, d3y + 340), 58, "P-VENT")
    add_text(msp, "+ KASA NYAMUK", (vx + 110, d3y + 245), 52, "G-TEXT")

    add_callout(msp, (d3x + 1070, d3y - 100), (d3x + 560, d3y + 150),
                ["SEKAT FRP t=10 mm", "+ RUBBER FLANGE"], scale=0.44, side="left")
    add_callout(msp, (d3x + 1365, d3y - 950), (d3x + 1600, d3y - 1250),
                ["PIPA TEE PVC Ø150", "500 mm DI BAWAH WL"], scale=0.44, side="right")
    add_dim_v(msp, d3y - 1050, d3y - 350, d3x + 700, d3x + 280, "DIM_25")

    # -------------------------------------------------------------------------
    # DETAIL 4 (Bottom-Right): BAK INDIKATOR (KOLAM IKAN) & CHLORINE FEEDER
    # -------------------------------------------------------------------------
    d4x = dx + 4250.0
    d4y = dy + 2350.0
    add_text(msp, "DETAIL 4 : BAK INDIKATOR (SAMPLING) & KLORINASI", (d4x + 1450, d4y + 720), 95, "0-TITLE")
    add_text(msp, "SKALA 1 : 25  (UJI BIOLOGIS IKAN & TITIK SAMPLING UJI LAB)", (d4x + 1450, d4y + 550), 62, "G-TEXT")

    # Concrete Tank (1400 wide x 1800 deep)
    add_rect(msp, d4x + 550, d4y - 1800, 1400, 1800, "S-CONC")
    add_rect(msp, d4x + 670, d4y - 1650, 1160, 1650, "S-CONC")
    add_hatch_rect(msp, d4x + 550, d4y - 1800, 120, 1800, "S-CONC-HATCH", pattern="ANSI31", scale=8.0)
    add_hatch_rect(msp, d4x + 1830, d4y - 1800, 120, 1800, "S-CONC-HATCH", pattern="ANSI31", scale=8.0)
    add_hatch_rect(msp, d4x + 550, d4y - 1800, 1400, 150, "S-CONC-HATCH", pattern="ANSI31", scale=8.0)

    # Removable grating cover for sunlight & observation
    add_rect(msp, d4x + 600, d4y, 1300, 60, "E-EQUIP")
    # Inlet from K5 (left, EL -1.10) & Outlet to Drain (right, EL -1.15)
    msp.add_line((d4x + 100, d4y - 500), (d4x + 670, d4y - 500), dxfattribs={"layer": "P-WASTE-OUT"})
    msp.add_line((d4x + 100, d4y - 650), (d4x + 670, d4y - 650), dxfattribs={"layer": "P-WASTE-OUT"})
    msp.add_line((d4x + 1830, d4y - 550), (d4x + 2350, d4y - 550), dxfattribs={"layer": "P-WASTE-OUT"})
    msp.add_line((d4x + 1830, d4y - 700), (d4x + 2350, d4y - 700), dxfattribs={"layer": "P-WASTE-OUT"})

    # V-Notch Weir / Sampling Divider
    add_rect(msp, d4x + 1480, d4y - 1650, 40, 1020, "E-EQUIP")
    # Water level
    msp.add_line((d4x + 670, d4y - 630), (d4x + 1830, d4y - 630), dxfattribs={"layer": "P-WATER-LVL"})
    add_water_symbol(msp, d4x + 1050, d4y - 630, scale=0.40, label="WL -1.10")
    add_text(msp, "KOLAM IKAN UJI", (d4x + 1075, d4y - 1150), 58, "G-TEXT")
    add_text(msp, "(INDIKATOR HAYATI)", (d4x + 1075, d4y - 1280), 52, "G-TEXT")
    add_callout(msp, (d4x + 1650, d4y - 1050), (d4x + 2250, d4y - 1250),
                ["TITIK SAMPLING LAB", "& V-NOTCH WEIR"], scale=0.44, side="right")

    add_dim_h(msp, d4x + 550, d4x + 1950, d4y + 60, d4y + 320, "DIM_25")
    add_dim_v(msp, d4y - 1800, d4y, d4x + 550, d4x + 280, "DIM_25")


# =============================================================================
# 5. LEMBAR 04 (IPAL-04): KRITERIA DESAIN, SPESIFIKASI TEKNIS & BOQ M&E
# =============================================================================

def draw_table(msp, x, y_top, col_widths, row_h, title, headers, rows, text_h=58.0):
    total_w = sum(col_widths)
    # Title bar
    title_h = row_h * 1.25
    add_rect(msp, x, y_top - title_h, total_w, title_h, "0-BORDER")
    add_text(msp, title, (x + total_w / 2, y_top - title_h / 2), text_h * 1.2, "0-TITLE")

    curr_y = y_top - title_h
    # Header row
    add_rect(msp, x, curr_y - row_h, total_w, row_h, "0-BORDER")
    cx = x
    for w, htxt in zip(col_widths, headers):
        msp.add_line((cx, curr_y), (cx, curr_y - row_h), dxfattribs={"layer": "0-BORDER"})
        add_text(msp, htxt, (cx + w / 2, curr_y - row_h / 2), text_h * 1.02, "0-TITLE")
        cx += w
    curr_y -= row_h

    # Data rows
    for r in rows:
        add_rect(msp, x, curr_y - row_h, total_w, row_h, "G-GRID")
        cx = x
        for idx, (w, val) in enumerate(zip(col_widths, r)):
            msp.add_line((cx, curr_y), (cx, curr_y - row_h), dxfattribs={"layer": "G-GRID"})
            if idx == 0 and len(col_widths) >= 3 and w <= 500:
                add_text(msp, val, (cx + w / 2, curr_y - row_h / 2), text_h, "G-TEXT")
            else:
                add_text(msp, val, (cx + 60, curr_y - row_h / 2), text_h, "G-TEXT",
                         TextEntityAlignment.MIDDLE_LEFT)
            cx += w
        curr_y -= row_h
    return curr_y


def draw_sheet_04(msp, ox, oy):
    scale = 25.0
    dx, dy, dw, dh = draw_a3_sheet_frame(
        msp, ox, oy, scale, 4,
        ["KRITERIA DESAIN,", "SPESIFIKASI TEKNIS", "& DAFTAR M&E"],
        "TABEL / NTS",
    )

    tx = dx + 220.0
    ty = dy + dh - 260.0

    # Table 1 (Top-Left): Kriteria Desain & Kapasitas
    y_after_t1 = draw_table(
        msp, tx, ty,
        col_widths=[1950, 1850],
        row_h=215,
        title="1. KRITERIA DESAIN & PERHITUNGAN RINGKAS",
        headers=["PARAMETER DESAIN", "NILAI / SPESIFIKASI"],
        rows=[
            ["Jumlah Layanan Perumahan",     "60 Unit Rumah (220 Jiwa)"],
            ["Debit Desain IPAL (Q)",        "45,0 m3/hari (1,875 m3/jam)"],
            ["Faktor Puncak (Peak Factor)",  "2,5 x Q rata-rata (4,69 m3/jam)"],
            ["Luas Lahan Tersedia",          "4,00 m x 10,00 m (40,0 m2)"],
            ["Vol. Efektif Bak Ekualisasi",  "6,2 m3 (HRT ≈ 3,3 jam)"],
            ["Vol. Tangki IPAL FRP",         "32,0 m3 Bruto / 27,2 m3 Efektif"],
            ["Total Waktu Tinggal (HRT)",    "± 19,1 Jam (Sistem Lengkap)"],
            ["Influent Desain (Domestik)",   "BOD 280 | COD 450 | TSS 200 mg/L"],
            ["Baku Mutu Effluent (LHK 68)",  "BOD ≤30 | COD ≤100 | TSS ≤30 mg/L"],
            ["Minyak & Lemak / pH Effluent", "M&L ≤ 5 mg/L | pH 6,0 - 9,0"],
        ],
        text_h=54.0,
    )

    # Table 2 (Bottom-Left): Spesifikasi Tangki FRP & Struktur Sipil
    draw_table(
        msp, tx, y_after_t1 - 220,
        col_widths=[1550, 2250],
        row_h=215,
        title="2. SPESIFIKASI TANGKI FRP & PEKERJAAN SIPIL",
        headers=["KOMPONEN", "SPESIFIKASI TEKNIS"],
        rows=[
            ["Dimensi Tangki IPAL FRP",   "Horizontal Silinder Ø2600 x P 6300 mm"],
            ["Material & Tebal Dinding",  "FRP Resin Isophthalic, t = 10-12 mm + Rib"],
            ["Kompartemen Internal",      "5 Ruang: Sed1, Anaerob, Aerob, Sed2, Klorin"],
            ["Media Biofilter Anaerob",   "Sarang Tawon PVC (150-200 m2/m3)"],
            ["Media Biofilter Aerob",     "Bioball HDPE Ø30 mm (>200 m2/m3)"],
            ["Manhole Akses Tangki",      "5 Unit Ø600 mm + Tutup Cast Iron / FRP"],
            ["Fondasi Anti-Apung",        "Pelat Beton Bertulang K-250 t=200 + Angkur SS"],
            ["Pelat Penutup Atas",        "Beton K-250 t=150 mm (Beban Pejalan Kaki)"],
            ["Bak Ekualisasi & Screen",   "Beton Bertulang K-250 Kedap Air (Waterproofing)"],
            ["Pagar & Rumah Blower",      "Pagar Keliling t=1,2 m + Shelter Blower IP55"],
        ],
        text_h=52.0,
    )

    # Table 3 (Top-Right): Daftar Peralatan Mekanikal & Elektrikal (M&E)
    tx2 = tx + 4020.0
    y_after_t3 = draw_table(
        msp, tx2, ty,
        col_widths=[360, 1400, 1480, 560],
        row_h=215,
        title="3. DAFTAR PERALATAN MEKANIKAL & ELEKTRIKAL (M&E)",
        headers=["NO", "PERALATAN", "SPESIFIKASI UTAMA", "JML"],
        rows=[
            ["1", "Pompa Transfer Submersible", "Q=3 m3/jam, H=6m, 0.4kW, Non-Clog",   "2 Unit"],
            ["2", "Ring / Root Blower",         "Q=0.7 m3/mnt, 30kPa, 0.75kW, D/S",    "2 Unit"],
            ["3", "Fine Bubble Diffuser",       "Membran EPDM Ø9\"/Ø10\", SS Clamp",   "12 Bh"],
            ["4", "Bar Screen Manual",          "Stainless Steel 304, Kisi 15 mm",     "1 Set"],
            ["5", "Chlorine Tablet Feeder",     "PVC/FRP Inline + Tablet Kaporit 90%", "1 Unit"],
            ["6", "Float Level Switch",         "3 Titik (Low, High, Alarm), Kabel 5m","1 Set"],
            ["7", "Panel Kontrol IPAL",         "Box IP55, Timer Alternator, MCB/TOR", "1 Unit"],
            ["8", "Pipa Inlet & Outlet",        "PVC AW Ø150 mm (6\"), Slope 1,5%",    "1 Lot"],
            ["9", "Pipa Udara & Airlift",       "GI / PVC AW Ø50 mm + Ball Valve",     "1 Lot"],
            ["10","Pipa Ventilasi Udara",       "PVC AW Ø75 mm + Vent Cap & Kasa",     "2 Unit"],
        ],
        text_h=51.0,
    )

    # Notes Box (Bottom-Right): Catatan Umum Pelaksanaan & Operasional
    ny = y_after_t3 - 220
    nw = 3800.0
    nh = 2365.0
    add_rect(msp, tx2, ny - nh, nw, nh, "0-BORDER")
    add_rect(msp, tx2, ny - 265, nw, 265, "0-BORDER")
    add_text(msp, "4. CATATAN UMUM PELAKSANAAN & OPERASIONAL", (tx2 + nw / 2, ny - 132), 64, "0-TITLE")

    notes = [
        "1. Semua dimensi dalam satuan MILIMETER (mm), kecuali elevasi dalam METER (m).",
        "2. Sebelum pemasangan tangki FRP, lakukan dewatering apabila muka air tanah",
        "   tinggi; pasang sabuk anti-apung dan isi tangki dengan air bersih bertahap",
        "   bersamaan dengan pemadatan pasir urug di sekeliling dinding tangki.",
        "3. Uji kebocoran (hydrotest) bak beton & tangki FRP wajib dilakukan selama",
        "   24 jam sebelum penimbunan akhir.",
        "4. Jaringan perpipaan rumah tangga wajib memisahkan air hujan (drainase)",
        "   dari air limbah domestik (black water & grey water) agar IPAL tidak overload.",
        "5. Pompa submersible (P1/P2) dan blower (B1/B2) beroperasi bergantian",
        "   (duty/standby otomatis via timer panel kontrol) untuk umur pakai optimal.",
        "6. Perawatan rutin: pembersihan bar screen & grease trap (mingguan), isi",
        "   ulang tablet klorin (mingguan), pengecekan ikan indikator (harian),",
        "   pengurasan lumpur berlebih di K1 (6-12 bulan sekali) & uji lab berkala.",
        "7. Gambar ini merupakan draf perencanaan teknis; perhitungan detail struktur",
        "   fondasi & izin lingkungan agar diverifikasi engineer berlisensi di lokasi.",
    ]
    for i, nline in enumerate(notes):
        add_text(msp, nline, (tx2 + 75, ny - 370 - i * 130), 50.0, "G-TEXT",
                 TextEntityAlignment.MIDDLE_LEFT)


# =============================================================================
# 6. PAPER SPACE LAYOUTS (A3 VIEWPORTS) & MAIN ENTRYPOINT
# =============================================================================

def setup_paper_space_layouts(doc, sheet_specs):
    """Create A3 Landscape Paper Space layouts zoomed directly to each sheet."""
    for name, ox, oy, scale in sheet_specs:
        layout = doc.layouts.new(name)
        layout.page_setup(size=(420, 297), margins=(0, 0, 0, 0), units="mm")
        # Model Space extents of this sheet
        cx = ox + 210.0 * scale
        cy = oy + 148.5 * scale
        vp = layout.add_viewport(
            center=(210.0, 148.5),
            size=(420.0, 297.0),
            view_center_point=(cx, cy),
            view_height=297.0 * scale,
        )
        vp.dxf.status = 1


def main():
    out_dir = os.path.dirname(os.path.abspath(__file__))
    out_dxf = os.path.join(out_dir, "IPAL_Perumahan_FRP_45m3.dxf")

    doc = create_document()
    msp = doc.modelspace()

    # Arrange 4 A3 sheets neatly in Model Space with clear spacing
    # Sheet 1 & 2: A3 @ 1:50 (21000 x 14850 mm)
    # Sheet 3 & 4: A3 @ 1:25 (10500 x 7425 mm)
    sheet_specs = [
        ("IPAL-01", 0.0,     0.0, 50.0),
        ("IPAL-02", 23000.0, 0.0, 50.0),
        ("IPAL-03", 46000.0, 7425.0, 25.0),
        ("IPAL-04", 46000.0, 0.0,    25.0),
    ]

    draw_sheet_01(msp, sheet_specs[0][1], sheet_specs[0][2])
    draw_sheet_02(msp, sheet_specs[1][1], sheet_specs[1][2])
    draw_sheet_03(msp, sheet_specs[2][1], sheet_specs[2][2])
    draw_sheet_04(msp, sheet_specs[3][1], sheet_specs[3][2])

    setup_paper_space_layouts(doc, sheet_specs)

    doc.saveas(out_dxf)
    print(f"DXF berhasil dibuat: {out_dxf}")
    print(f"Total entitas Model Space: {len(msp)}")


if __name__ == "__main__":
    main()
