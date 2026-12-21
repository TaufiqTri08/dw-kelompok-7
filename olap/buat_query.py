#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
buat_query.py  |  Membuat berkas OLAP view (JSP) dari olap/queries.json. Kelompok 7, Penjualan Reseller.

Yang dibuat (default di folder olap/web, yang nanti disalin ke Tomcat webapps/olap):
  index.jsp                         daftar query per bagian (mengikuti bagian di laman Analysis)
  WEB-INF/nav.jspf                  navigasi empat laman (Dashboard, Analysis, Eksplorasi, OLAP view) dan alamat dasarnya
  WEB-INF/daftar.jspf               daftar semua query (kolom kiri view.jsp), query yang sedang dibuka ditandai
  WEB-INF/queries/<id>.jsp          satu berkas per query: koneksi, schema, MDX awal, judul
  WEB-INF/queries/schema-reseller.xml   salinan olap/schema.xml (satu-satunya sumber schema adalah olap/schema.xml)

Contoh:
  python buat_query.py                                  # hasil di olap/web, kata sandi masih placeholder
  python buat_query.py --sandi rahasia123               # langsung isi kata sandi (jangan di-commit hasilnya)
  python buat_query.py --keluar "C:\\tomcat9\\webapps\\olap" --sandi rahasia123
  python buat_query.py --web http://localhost:8000/     # alamat Dashboard, Analysis, Eksplorasi (default)
  python buat_query.py --web /                          # di server dengan VirtualHost (alamat relatif)

Pilihan koneksi (cocokkan dengan driver JDBC yang ada di WEB-INF/lib):
  --driver com.mysql.jdbc.Driver   (default; jalan di Connector/J 5.1 dan 8)   atau  com.mysql.cj.jdbc.Driver (Connector/J 8, nama baru)
                                       atau  org.mariadb.jdbc.Driver (MariaDB Connector/J)
  --url    jdbc:mysql://localhost:3306/dw_kelompok_7   (tanpa parameter; parameter ditambahkan otomatis)
"""
import argparse, html, json, os, shutil, sys
import xml.etree.ElementTree as ET

HERE = os.path.dirname(os.path.abspath(__file__))

def baca_json():
    with open(os.path.join(HERE, 'queries.json'), encoding='utf-8') as f:
        return json.load(f)

def jsp_query(q, kelompok, bagian, halaman, nama_halaman, cfg, koneksi):
    mdx = '\n'.join(q['mdx'])
    url = koneksi['url'] + '?user=' + koneksi['user'] + '&password=' + koneksi['sandi'] + koneksi['param']
    return f'''<%@ page session="true" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://www.tonbeller.com/jpivot" prefix="jp" %>
<%@ taglib uri="http://java.sun.com/jstl/core" prefix="c" %>
<%-- Dibuat oleh buat_query.py dari queries.json. Jangan diedit langsung; ubah queries.json lalu jalankan ulang. --%>

<jp:mondrianQuery id="query01" jdbcDriver="{koneksi['driver']}"
  jdbcUrl="{url}"
  catalogUri="/WEB-INF/queries/{cfg['bagian_schema']}">
{mdx}
</jp:mondrianQuery>

<c:set var="title01" scope="session">{q['judul']}</c:set>
<c:set var="desc01" scope="session">{q['deskripsi']}</c:set>
<c:set var="banding01" scope="session">{q['banding']}</c:set>
<c:set var="kodeQuery01" scope="session">{q['id']}</c:set>
<c:set var="namaKelompok01" scope="session">{kelompok}</c:set>
<c:set var="bagian01" scope="session">{bagian}</c:set>
<c:set var="halaman01" scope="session">{halaman}</c:set>
<c:set var="namaHalaman01" scope="session">{nama_halaman}</c:set>
'''

AGREGAT = {'sum': 'jumlah', 'avg': 'rata-rata', 'count': 'hitung baris', 'distinct-count': 'hitung unik', 'min': 'terkecil', 'max': 'terbesar'}

def struktur_cube():
    """Membaca olap/schema.xml: dimensi (dengan jalur levelnya), measure, dan calculated member. Satu-satunya sumber tetap schema.xml."""
    root = ET.parse(os.path.join(HERE, 'schema.xml')).getroot()
    bersama = {d.get('name'): d for d in root.findall('Dimension')}
    def jalur(d):
        hasil = []
        for h in d.findall('Hierarchy'):
            teks = ' › '.join(l.get('name') for l in h.iter('Level'))
            hasil.append(teks if not hasil else f"{h.get('name')}: {teks}")
        return ' · '.join(hasil)
    cube = next(root.iter('Cube'))
    dimensi = []
    for d in cube:
        if d.tag == 'DimensionUsage':
            sumber = bersama[d.get('source')]
            catatan = f"peran dari dimensi {d.get('source')}" if d.get('source') != d.get('name') else ''
            dimensi.append((d.get('name'), jalur(sumber), catatan))
        elif d.tag == 'Dimension':
            dimensi.append((d.get('name'), jalur(d), ''))
    ukuran = [(m.get('name'), AGREGAT.get(m.get('aggregator'), m.get('aggregator'))) for m in cube.findall('Measure')]
    hitung = [m.get('name') for m in cube.findall('CalculatedMember')]
    return dimensi, ukuran, hitung

def jsp_index(cfg):
    total = sum(len(k['queries']) for k in cfg['kelompok'])
    dimensi, ukuran, hitung = struktur_cube()
    e = html.escape
    nomor = 0
    tautan = ['<a href="#struktur"><span class="n">&#9671;</span>Isi cube</a>']
    bagian = []
    for i, k in enumerate(cfg['kelompok'], 1):
        tautan.append(f'<a href="#{k["bagian"]}"><span class="n">{i:02d}</span>{e(k["judul"])}<small>{len(k["queries"])}</small></a>')
        asal = e(k.get('nama_halaman', 'Analysis'))
        baris = []
        for q in k['queries']:
            nomor += 1
            baris.append(
                f'        <li><a class="pv-baris" href="view.jsp?query={q["id"]}"><b class="pv-q">{nomor:02d}</b>'
                f'<span class="pv-teks"><strong>{e(q["judul"])}</strong><span>{e(q["deskripsi"])}</span></span>'
                f'<span class="pv-asal">{asal}</span><em>Buka</em></a></li>')
        bagian.append(f'''  <section class="pv-lembar pv-group" id="{k['bagian']}">
    <div class="pv-group-head"><span class="pv-no">{i:02d}</span><h2>{e(k['judul'])}</h2><span class="pv-count">{len(k['queries'])} query</span></div>
    <ol class="pv-daftar">
{chr(10).join(baris)}
    </ol>
  </section>''')
    tautan.append('<a href="#cara-pakai"><span class="n">?</span>Cara pakai</a>')
    dim_li = '\n'.join(
        f'          <li><b>{e(n)}</b><span>{e(j)}</span>' + (f'<small>{e(c)}</small>' if c else '') + '</li>' for n, j, c in dimensi)
    uk_li = '\n'.join(f'          <li><b>{e(n)}</b><span>{e(a)}</span></li>' for n, a in ukuran)
    hit_li = '\n'.join(f'          <li><b>{e(n)}</b><span>dihitung</span></li>' for n in hitung)
    return f'''<%@ page session="true" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jstl/core" prefix="c" %>
<%-- Dibuat oleh buat_query.py dari queries.json dan schema.xml. Jangan diedit langsung. --%>
<!doctype html>
<html lang="id">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>{e(cfg['judul_situs'])}</title>
  <link rel="stylesheet" href="css/olap-view.css">
</head>
<body class="pv-home">
<header class="pv-header"><div class="wrap">
  <a class="pv-brand" href="./" aria-label="{e(cfg['judul_situs'])}, Kelompok 7">K7</a>
  <%@ include file="/WEB-INF/nav.jspf" %>
</div></header>

<section class="pv-hero"><div class="wrap">
  <div class="pv-hero-isi">
    <div class="pv-hero-teks">
      <span class="pv-eyebrow">OLAP view · Mondrian dan JPivot · Kelompok 7</span>
      <h1 class="pv-title">Telusuri cube sendiri</h1>
      <p class="pv-sub">Setiap query membuka tabel pivot dari cube <b>{e(cfg['cube'])}</b>. Tabel bisa di-drill, diputar, difilter, dan diekspor.
        Query mengikuti bagian di laman Analysis dan grafik di laman Eksplorasi, dan angkanya sama dengan Dashboard dan Analysis.</p>
    </div>
    <dl class="pv-angka" aria-label="Isi OLAP view">
      <div><dt>Query</dt><dd>{total}</dd></div>
      <div><dt>Kelompok</dt><dd>{len(cfg['kelompok'])}</dd></div>
      <div><dt>Dimensi</dt><dd>{len(dimensi)}</dd></div>
      <div><dt>Ukuran</dt><dd>{len(ukuran) + len(hitung)}</dd></div>
    </dl>
  </div>
</div></section>

<main class="wrap pv-lay pv-lay-home">
  <nav class="pv-isi" aria-label="Isi laman"><span class="pv-isi-judul">Isi laman</span>
    {chr(10).join('    ' + t if n else t for n, t in enumerate(tautan))}
  </nav>

  <div class="pv-konten">
  <section class="pv-lembar" id="struktur">
    <div class="pv-group-head"><span class="pv-no">Cube</span><h2>Isi cube {e(cfg['cube'])}</h2></div>
    <p class="pv-ket">Dimensi dan ukuran yang bisa dipakai di semua query. Daftar ini dibaca langsung dari <code>olap/schema.xml</code>.</p>
    <div class="pv-cubegrid">
      <div>
        <h3>Dimensi <small>{len(dimensi)}</small></h3>
        <ul class="pv-dim">
{dim_li}
        </ul>
      </div>
      <div>
        <h3>Measure <small>{len(ukuran)}</small></h3>
        <ul class="pv-ukur">
{uk_li}
        </ul>
        <h3>Calculated member <small>{len(hitung)}</small></h3>
        <ul class="pv-ukur pv-hitung">
{hit_li}
        </ul>
      </div>
    </div>
  </section>

{chr(10).join(bagian)}

  <section class="pv-lembar pv-tips" id="cara-pakai">
    <div class="pv-group-head"><span class="pv-no">?</span><h2>Cara pakai singkat</h2></div>
    <ol class="pv-langkah">
      <li>Klik tanda <b>+</b> atau <b>&minus;</b> di judul baris atau kolom untuk drill down atau menutup kembali.</li>
      <li>Tombol <b>kubus</b> di toolbar membuka navigator: pindahkan dimensi ke baris, kolom, atau filter (mis. ganti tahun).</li>
      <li>Tombol <b>tukar sumbu</b> memutar tabel. Tombol <b>grafik</b> menampilkan chart dari tabel yang sama.</li>
      <li>Ikon <b>Excel</b> dan <b>PDF</b> mengekspor tampilan saat ini.</li>
    </ol>
  </section>
  </div>
</main>
<footer class="pv-footer">Sumber: data warehouse Kelompok 7, schema <code>/WEB-INF/queries/{cfg['bagian_schema']}</code> (salinan <code>olap/schema.xml</code>). Mondrian dan JPivot.</footer>
</body>
</html>
'''

def daftar_jspf(cfg):
    """Daftar query untuk kolom kiri view.jsp. Query yang sedang dibuka ditandai lewat variabel sesi kodeQuery01
    (diisi di tiap WEB-INF/queries/<id>.jsp). Hanya <c:if> yang dipakai, tanpa ${} telanjang di teks."""
    e = html.escape
    grup = []
    for k in cfg['kelompok']:
        item = '\n'.join(
            f'  <a href="view.jsp?query={q["id"]}"<c:if test="${{kodeQuery01 == \'{q["id"]}\'}}"> aria-current="page"</c:if>>{e(q["judul"])}</a>'
            for q in k['queries'])
        grup.append(f'<div class="pv-side-grup"><span class="pv-side-nama">{e(k["judul"])}</span>\n{item}\n</div>')
    return '<%-- Dibuat oleh buat_query.py. Disisipkan ke view.jsp (kolom kiri). Jangan diedit langsung. --%>\n' + '\n'.join(grup) + '\n'

def nav_jspf(web, aktif_olap=True):
    web = web if web.endswith('/') else web + '/'
    return f'''<%-- Dibuat oleh buat_query.py. Disisipkan ke index.jsp dan view.jsp. --%>
<%-- Alamat dasar Dashboard, Analysis, dan Eksplorasi. Laptop: http://localhost:8000/  Server dengan VirtualHost: / --%>
<c:set var="webDasar" value="{web}"/>
<c:set var="analysisUrl" value="{web}analysis.html"/>
<c:set var="dashboardUrl" value="{web}index.html"/>
<nav class="pv-nav" aria-label="Laman">
  <a href="{web}index.html">Dashboard</a>
  <a href="{web}analysis.html">Analysis</a>
  <a href="{web}eksplorasi.html">Eksplorasi</a>
  <a href="./" aria-current="page">OLAP view</a>
</nav>
'''

def main():
    ap = argparse.ArgumentParser(description='Buat berkas OLAP view dari queries.json')
    ap.add_argument('--keluar', default=os.path.join(HERE, 'web'), help='folder tujuan (default: olap/web)')
    ap.add_argument('--sandi', default='GANTI_KATA_SANDI', help='kata sandi akun baca (default: placeholder)')
    ap.add_argument('--user', default='dw_baca')
    ap.add_argument('--driver', default='com.mysql.jdbc.Driver')
    ap.add_argument('--url', default='jdbc:mysql://localhost:3306/dw_kelompok_7')
    ap.add_argument('--web', default='http://localhost:8000/', help='alamat dasar Dashboard, Analysis, dan Eksplorasi')
    a = ap.parse_args()

    cfg = baca_json()
    param = '&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC&characterEncoding=UTF-8'
    if a.driver.startswith('org.mariadb'):
        param = ''
    koneksi = {'driver': a.driver, 'url': a.url, 'user': a.user, 'sandi': a.sandi, 'param': param}

    qdir = os.path.join(a.keluar, 'WEB-INF', 'queries')
    os.makedirs(qdir, exist_ok=True)
    shutil.copyfile(os.path.join(HERE, 'schema.xml'), os.path.join(qdir, cfg['bagian_schema']))

    ids = set()
    for k in cfg['kelompok']:
        for q in k['queries']:
            assert q['id'] not in ids, 'id ganda: ' + q['id']
            ids.add(q['id'])
            with open(os.path.join(qdir, q['id'] + '.jsp'), 'w', encoding='utf-8', newline='\n') as f:
                f.write(jsp_query(q, k['judul'], q.get('anker', k['bagian']), k.get('halaman', 'analysis.html'),
                                  k.get('nama_halaman', 'Analysis'), cfg, koneksi))
    with open(os.path.join(a.keluar, 'index.jsp'), 'w', encoding='utf-8', newline='\n') as f:
        f.write(jsp_index(cfg))
    with open(os.path.join(a.keluar, 'WEB-INF', 'nav.jspf'), 'w', encoding='utf-8', newline='\n') as f:
        f.write(nav_jspf(a.web))
    with open(os.path.join(a.keluar, 'WEB-INF', 'daftar.jspf'), 'w', encoding='utf-8', newline='\n') as f:
        f.write(daftar_jspf(cfg))
    print(f'{len(ids)} query ditulis ke {a.keluar}')
    if a.sandi == 'GANTI_KATA_SANDI':
        print('Catatan: kata sandi masih placeholder (GANTI_KATA_SANDI). Isi dengan --sandi sebelum dipakai.')

if __name__ == '__main__':
    sys.exit(main())
