// app.js  |  Fungsi bersama untuk laman Dashboard, Analysis, dan Eksplorasi (Kelompok 7, Penjualan Reseller).
const APP = window.APP;

// ---------- format angka ----------
const fmt = {
  rp:   v => v == null ? '–' : (v < 0 ? '−$' : '$') + Math.round(Math.abs(v)).toLocaleString('id-ID'),
  rp2:  v => v == null ? '–' : (v < 0 ? '−$' : '$') + Math.abs(v).toLocaleString('id-ID', { minimumFractionDigits: 2, maximumFractionDigits: 2 }),
  jt:   v => v == null ? '–' : (v < 0 ? '−$' : '$') + (Math.abs(v) / 1e6).toLocaleString('id-ID', { maximumFractionDigits: 2 }) + ' jt',
  rb:   v => v == null ? '–' : (v < 0 ? '−$' : '$') + Math.round(Math.abs(v) / 1e3).toLocaleString('id-ID') + ' rb',
  bil:  v => v == null ? '–' : Math.round(v).toLocaleString('id-ID'),
  pct:  v => v == null ? '–' : (v < 0 ? '−' : '') + Math.abs(v * 100).toLocaleString('id-ID', { maximumFractionDigits: 2 }) + '%',
  pct1: v => v == null ? '–' : (v < 0 ? '−' : '') + Math.abs(v * 100).toLocaleString('id-ID', { maximumFractionDigits: 1 }) + '%',
  kali: v => v == null ? '–' : v.toLocaleString('id-ID', { maximumFractionDigits: 1 }) + ' kali',
  th:   v => v == null ? '–' : String(v),
  teks: v => v == null ? '–' : String(v),
  tgl:  v => v ? new Date(v + 'T00:00:00').toLocaleDateString('id-ID', { day: 'numeric', month: 'long', year: 'numeric' }) : '–',
  bln:  v => v ? new Date(v + 'T00:00:00').toLocaleDateString('id-ID', { month: 'long', year: 'numeric' }) : '–'
};
const WARNA = ['#1D5FA6', '#D99212', '#2F7D4F', '#8A4FBF', '#B4441B', '#3C8D93', '#6B7A8F'];
const WARNA_KAT = { Bikes: '#1D5FA6', Components: '#D99212', Clothing: '#2F7D4F', Accessories: '#8A4FBF' };
const WARNA_GRUP = { 'North America': '#1D5FA6', Europe: '#D99212', Pacific: '#2F7D4F' };
const MERAH = '#B4441B';
const esc = s => String(s ?? '').replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));

// ---------- memanggil API ----------
async function api(q, param = {}) {
  const p = new URLSearchParams({ q });
  Object.entries(param).forEach(([k, v]) => { if (v !== '' && v != null) p.set(k, v); });
  const r = await fetch(APP.api + '?' + p);
  if (!r.ok) {
    let pesan = '';
    try { pesan = (await r.json()).error || ''; } catch (e) { /* abaikan */ }
    throw new Error('API ' + q + ' gagal (' + r.status + ')' + (pesan ? ': ' + pesan : ''));
  }
  return r.json();
}

// Tautan ke satu query di OLAP view
const olapLink = id => APP.olap + 'view.jsp?query=' + encodeURIComponent(id);

// ---------- navigasi empat laman (pita atas bergaya wireframe v3: logo + pill gelap) ----------
function renderNav(aktif) {
  const L = [['dashboard', 'Dashboard', 'index.html'], ['analysis', 'Analysis', 'analysis.html'],
             ['eksplorasi', 'Eksplorasi', 'eksplorasi.html'], ['olap', 'OLAP view', APP.olap]];
  document.getElementById('appnav').innerHTML =
    `<div class="navin"><a class="logo" href="index.html" aria-label="${esc(APP.judul)}, ${esc(APP.kelompok)}">${esc(APP.logo || 'K7')}</a>
     <nav class="tabs" aria-label="Laman">${L.map(([k, t, h]) =>
       `<a href="${esc(h)}" ${k === aktif ? 'aria-current="page"' : ''}>${t}</a>`).join('')}</nav></div>`;
}

// ---------- chart: buat baru atau perbarui ----------
const charts = {};
if (typeof Chart !== 'undefined') Chart.defaults.locale = 'id-ID';   // pemisah ribuan sama dengan teks
function gambar(id, type, data, options, plugins) {
  if (typeof Chart === 'undefined') {
    const el = document.getElementById(id);
    if (el && !el.dataset.pesan) { el.dataset.pesan = 1; el.insertAdjacentHTML('afterend', '<p class="err">Chart.js tidak termuat. Cek koneksi internet, lalu muat ulang halaman.</p>'); }
    return;
  }
  const opsi = Object.assign({ responsive: true, maintainAspectRatio: false }, options);
  if (charts[id]) { charts[id].data = data; charts[id].options = opsi; charts[id].update(); return; }
  charts[id] = new Chart(document.getElementById(id), { type, data, options: opsi, plugins: plugins || [] });
}

// Plugin kecil: tulis nilai di ujung batang vertikal. Nilai negatif memakai tanda minus, jadi terbaca tanpa membedakan warna.
const labelBatang = fungsi => ({
  id: 'labelBatang',
  afterDatasetsDraw(chart) {
    const { ctx } = chart;
    ctx.save();
    ctx.font = '600 12px system-ui, sans-serif';
    ctx.fillStyle = '#15233B';
    ctx.textAlign = 'center';
    chart.getDatasetMeta(0).data.forEach((bar, i) => {
      const v = chart.data.datasets[0].data[i];
      if (v == null) return;
      ctx.textBaseline = v < 0 ? 'top' : 'bottom';
      ctx.fillText(fungsi(v), bar.x, bar.y + (v < 0 ? 4 : -4));
    });
    ctx.restore();
  }
});

function tampilkanError(el, e) {
  el.textContent = 'Data gagal dimuat: ' + e.message + '. Cek api/config.php dan koneksi database.';
  el.hidden = false;
}

// ---------- tabel yang bisa diurutkan ----------
// kolom: [{k:'kunci', t:'Judul', n:1 (angka), f:fungsiFormat}]
function tabel(el, kolom, rows, aksiBaris) {
  let urut = null, turun = true;
  const render = () => {
    const r = [...rows];
    if (urut) r.sort((a, b) => (a[urut] > b[urut] ? 1 : a[urut] < b[urut] ? -1 : 0) * (turun ? -1 : 1));
    el.innerHTML = '<thead><tr>' + kolom.map(k => `<th class="sort ${k.n ? 'n' : ''}" data-k="${k.k}">${k.t}</th>`).join('') + '</tr></thead><tbody>' +
      r.map((x, i) => '<tr' + (aksiBaris ? ' class="klik" tabindex="0"' : '') + ' data-i="' + i + '">' +
        kolom.map(k => `<td class="${k.n ? 'n' : ''} ${k.neg && x[k.k] < 0 ? 'neg' : ''}">${k.f ? k.f(x[k.k]) : esc(x[k.k])}</td>`).join('') + '</tr>').join('') + '</tbody>';
    el.querySelectorAll('th').forEach(th => th.onclick = () => { turun = urut === th.dataset.k ? !turun : true; urut = th.dataset.k; render(); });
    if (aksiBaris) el.querySelectorAll('tbody tr').forEach(tr => {
      tr.onclick = () => aksiBaris(r[+tr.dataset.i], tr);
      tr.onkeydown = e => { if (e.key === 'Enter') aksiBaris(r[+tr.dataset.i], tr); };
    });
  };
  render();
}
