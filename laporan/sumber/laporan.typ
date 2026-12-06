// Laporan akhir Proyek Pembelajaran Mesin, format artikel IEEE dua kolom.
// Build dari folder Tugas Proyek:
//   typst compile --root . laporan/sumber/laporan.typ "laporan/D082261017_Muh Fauzi Ramadhan Nugraha_ProyekML.pdf"

#set document(title: "Segmentasi Pelanggan Ritel Daring Menggunakan K-Means pada Fitur RFM", author: "Muh. Fauzi Ramadhan Nugraha")
#set page(paper: "a4", margin: (x: 1.65cm, top: 1.9cm, bottom: 2.1cm), columns: 2, numbering: "1")
#set columns(gutter: 0.55cm)
#set text(font: "Times New Roman", size: 10pt, lang: "id")
#set par(justify: true, leading: 0.52em, spacing: 0.55em, first-line-indent: (amount: 1em, all: true))

#set heading(numbering: (..n) => {
  let n = n.pos()
  if n.len() == 1 { numbering("I.", n.at(0)) } else { numbering("A.", n.at(1)) }
})
#show heading.where(level: 1): it => {
  set align(center)
  set text(size: 10pt, weight: "regular")
  v(6pt)
  block(smallcaps[#if it.numbering != none [#counter(heading).display() #h(3pt)]#it.body])
  v(2pt)
}
#show heading.where(level: 2): it => {
  set text(size: 10pt, weight: "regular", style: "italic")
  v(3pt)
  block[#counter(heading).display() #h(3pt) #it.body]
  v(1pt)
}

#show figure.where(kind: table): set figure.caption(position: top)
#show figure.where(kind: table): set figure(supplement: [Tabel], numbering: "I")
#show figure.where(kind: image): set figure(supplement: [Gambar])
#show figure.caption: set text(size: 8pt)
#show figure.caption.where(kind: table): it => {
  set align(center)
  smallcaps[#it.supplement #context it.counter.display(it.numbering)]
  linebreak()
  it.body
}
#show figure.where(kind: table): set block(above: 8pt, below: 8pt)
#set figure(gap: 4pt)
#set table(stroke: none, inset: (x: 3pt, y: 2.2pt))
#show table: set text(size: 8pt)
#show table: set par(justify: false, first-line-indent: 0pt)

#let garis(n) = table.hline(stroke: n)

// ---------- judul ----------
#place(top + center, float: true, scope: "parent", clearance: 14pt)[
  #set par(first-line-indent: 0pt)
  #text(size: 20pt)[Segmentasi Pelanggan Ritel Daring Menggunakan K-Means pada Fitur RFM dengan Validasi Berbasis Waktu]
  #v(10pt)
  #text(size: 11pt)[Muh. Fauzi Ramadhan Nugraha]
  #v(1pt)
  #text(size: 9pt)[_Magister Teknik Informatika, Universitas Hasanuddin_ \ NIM D082261017 · Proyek Mata Kuliah Pembelajaran Mesin]
]

// ---------- abstrak ----------
#set par(first-line-indent: 0pt)
#text(size: 9pt, weight: "bold")[_Abstrak_---Toko daring yang mengirim promosi yang sama ke semua pelanggan ikut menghabiskan anggaran untuk pelanggan yang tetap belanja tanpa diskon. Penelitian ini mengelompokkan pelanggan dataset Online Retail II berdasarkan Recency, Frequency, dan Monetary (RFM) agar tim pemasaran dapat memilih promosi untuk tiap kelompok. Data dibagi berdasarkan waktu, yakni 4.224 pelanggan latih dan 4.316 pelanggan uji, lalu belanja enam bulan sesudah titik potong digunakan untuk membaca segmen. Baseline berupa segmentasi RFM berbasis aturan, sedangkan model lanjutan yang dibandingkan adalah K-Means dan Gaussian Mixture. Model final, yakni K-Means dengan log1p dan standardisasi pada k = 4, mencapai silhouette 0,340 di data latih dan 0,376 di data uji, sekitar dua kali baseline (0,172 dan 0,217), dengan ARI kestabilan 0,955. Silhouette tersebut tergolong lemah, tetapi data yang kolomnya diacak sudah mencapai 0,262, dan 31 cara peningkatan tidak menghasilkan angka yang lebih tinggi untuk semua pelanggan. Oleh karena itu, penulis menilai bahwa batasnya berasal dari data. Empat segmen yang terbentuk mempertahankan urutan peluang belanja lagi di periode uji, dan 17% pelanggan menyumbang 64% belanja.]

#v(3pt)
#text(size: 9pt, weight: "bold")[_Kata kunci_---segmentasi pelanggan, RFM, K-Means, silhouette, validasi berbasis waktu]
#v(4pt)
#set par(first-line-indent: (amount: 1em, all: true))

= Pendahuluan

Toko daring yang menjual barang hadiah di Inggris pada dataset Online Retail II memiliki ribuan pelanggan dengan pola belanja yang sangat berbeda, mulai dari pembeli perorangan yang belanja sekali sampai pedagang grosir yang memesan setiap minggu [1], [2]. Tanpa segmentasi, promosi yang sama dikirim ke semua pelanggan, sehingga anggaran diskon ikut terpakai untuk pelanggan yang sebenarnya tetap belanja tanpa diskon. Di sisi lain, pelanggan yang mulai hilang tidak mendapat perhatian khusus.

Data transaksi ini tidak memiliki label segmen. Oleh karena itu, tugas ini termasuk pembelajaran tanpa label (_unsupervised learning_), yakni _clustering_. Rumusan masalah penelitian ini adalah sebagai berikut. Model membantu tim pemasaran toko menentukan promosi yang sesuai bagi tiap kelompok pelanggan dengan mengelompokkan pelanggan berdasarkan Recency, Frequency, dan Monetary. Kesalahan paling mahal adalah kelompok yang tidak terpisah jelas atau berubah-ubah saat model dilatih ulang, sehingga metrik utama penelitian ini adalah silhouette yang didukung uji kestabilan dengan _adjusted Rand index_ (ARI).

Kontribusi penelitian ini ada tiga. Pertama, penelitian ini menggunakan hold-out berbasis waktu, sehingga segmen dinilai pada periode yang belum dilihat model dan dibaca melalui belanja enam bulan berikutnya. Kedua, penelitian ini menjelaskan silhouette yang rendah dengan pembanding data acak dan 31 cara peningkatan silhouette, bukan dengan membuang pelanggan. Ketiga, penelitian ini menghasilkan empat segmen beserta usulan tindakan yang dapat digunakan tim pemasaran.

= Tinjauan Pustaka

Chen dkk. [1] adalah pembuat dataset Online Retail yang menjadi asal Online Retail II. Mereka menghitung RFM untuk pelanggan tahun 2011, menskalakan fitur dengan _min-max_, memisahkan nilai yang jarang, lalu memilih k = 5 untuk K-Means berdasarkan pertimbangan bisnis tanpa metrik validasi. Menurut penulis, pengaturan ini wajar untuk studi kasus, tetapi belum menunjukkan apakah klaster yang terbentuk stabil atau berlaku untuk periode berikutnya. Oleh karena itu, pengaturan Chen dkk. digunakan sebagai titik awal model di penelitian ini.

John dkk. [3] membandingkan K-Means, Gaussian Mixture Model (GMM), DBSCAN, _agglomerative clustering_, dan BIRCH pada data ritel daring Inggris dari UCI dengan kerangka RFM. Fauzan dan Alfian [4] membandingkan K-Means dengan K-Medoids dan Fuzzy C-Means pada data _e-commerce_ dan melaporkan K-Means sebagai yang terbaik dengan silhouette 0,673 untuk tiga segmen. Sementara itu, Ozcan [5] memperluas RFM dengan dimensi perilaku, seperti kepekaan harga, keteraturan belanja, dan kedalaman keranjang, karena tiga fitur RFM dinilai belum cukup menggambarkan pelanggan. Ketiga penelitian ini menunjukkan bahwa RFM dengan K-Means masih menjadi pendekatan yang umum. Namun, penulis belum menemukan penelitian pada dataset ini yang menguji segmen pada periode waktu yang terpisah.

Silhouette mengukur seberapa dekat satu titik dengan klasternya sendiri dibandingkan klaster terdekat lain [7]. Kaufman dan Rousseeuw [8] membagi rata-rata silhouette menjadi kategori kuat (di atas 0,70), wajar (0,51--0,70), lemah (0,26--0,50), dan tidak ada struktur (di bawah 0,26). Silhouette yang tinggi tidak selalu berarti data memiliki kelompok alami, karena algoritma _clustering_ tetap membagi data yang tidak berkelompok sekalipun [15]. Dolnicar dkk. [6] membedakan segmentasi _natural_, _reproducible_, dan _constructive_. Pada segmentasi _reproducible_, data tidak memiliki kelompok alami yang tegas, tetapi hasil pengelompokan tetap sama apabila diulang, sehingga kestabilan menjadi ukuran utama. Kerangka inilah yang digunakan penulis untuk membaca hasil penelitian ini.

= Data dan Metodologi

== Dataset

Online Retail II [2] berisi 1.067.371 baris transaksi dari 5.942 pelanggan pada periode Desember 2009 sampai Desember 2011 dalam dua _sheet_. Setiap baris memuat nomor faktur, kode barang, deskripsi, jumlah, tanggal, harga satuan, Customer ID, dan negara. Pelanggan berasal dari 41 negara, tetapi Inggris mencakup 90,96% pelanggan dan 83,71% pendapatan. Penjualan memuncak setiap September sampai November, yakni menjelang musim belanja akhir tahun (@gbr-bulanan). Pola musiman ini memengaruhi pilihan panjang jendela fitur pada subbagian B.

#figure(
  image("../../outputs/figures/02_pola_bulanan.png", width: 100%),
  caption: [Pola penjualan bulanan Desember 2009 sampai Desember 2011],
) <gbr-bulanan>

== Praproses

@tab-corong menunjukkan tahap pembersihan data. Salinan periode 1--9 Desember 2010 pada _sheet_ pertama dibuang karena periode ini tercatat identik di kedua _sheet_. Baris tanpa Customer ID juga dibuang, karena RFM dihitung per pelanggan. Faktur retur dipisahkan, sedangkan baris berkode non-produk seperti ongkos kirim dan voucher dibuang karena bukan pembelian barang. Data bersih berisi 776.596 baris dari 5.852 pelanggan.

#figure(
  table(
    columns: (1fr, auto, auto),
    align: (left, right, right),
    garis(0.8pt),
    [*Langkah*], [*Baris*], [*Pelanggan*],
    garis(0.4pt),
    [Data mentah (2 _sheet_)], [1.067.371], [5.942],
    [Buang irisan 1--9 Des 2010], [1.044.848], [5.942],
    [Buang duplikat persis], [1.033.036], [5.942],
    [Buang Customer ID kosong], [797.885], [5.942],
    [Pisahkan faktur retur], [779.495], [5.881],
    [Buang Quantity atau Price ≤ 0], [779.425], [5.878],
    [Buang kode non-produk], [776.596], [5.852],
    garis(0.8pt),
  ),
  caption: [Tahap pembersihan data],
) <tab-corong>

Sebanyak 2.572 pelanggan (44,0%) pernah melakukan retur dengan nilai 6,4% dari penjualan. Oleh karena itu, Monetary dihitung sebagai penjualan dikurangi retur, dan pelanggan dengan Monetary bersih nol atau negatif dikeluarkan. Transaksi terbesar, yakni 80.995 unit senilai £168.469,60, dibatalkan lagi lewat retur, sehingga transaksi ini menjadi netral tanpa perlu dibuang. Pembeli grosir juga tidak dibuang sebagai _outlier_, karena mereka adalah pelanggan nyata. Kemencengan nilainya diredam dengan transformasi log1p, lalu ketiga fitur distandardisasi. Kedua langkah ini berada di dalam `Pipeline` scikit-learn [12] dan dipelajari ulang setiap kali model dilatih.

Recency adalah jumlah hari sejak belanja terakhir sampai titik potong, Frequency adalah jumlah faktur unik dalam 12 bulan sebelum titik potong, dan Monetary adalah belanja bersih dalam jendela yang sama. Jendela 12 bulan dipilih agar setiap pelanggan memiliki panjang riwayat yang sama dan satu musim belanja penuh masuk ke dalam fitur. Sebagai ilustrasi, pelanggan 13085 memiliki enam faktur dalam jendela latih, dan faktur terakhirnya tercatat pada 29 Januari 2010. Recency pelanggan ini adalah 305 hari, Frequency 6 faktur, dan Monetary £2.017,20. Pelanggan ini juga memiliki satu retur senilai £830,12, tetapi retur tersebut berkode penyesuaian manual, sehingga tidak mengurangi Monetary.

== Eksplorasi Fitur RFM

Ketiga fitur RFM di data latih sangat menceng ke kanan. Median Recency adalah 47 hari, Frequency 2 faktur, dan Monetary £666,8, tetapi Monetary terbesar mencapai £318.751,3 dan Frequency terbesar 175 faktur. Koefisien kemencengan Monetary turun dari 24,09 menjadi 0,25 setelah log1p, sedangkan Frequency turun dari 9,41 menjadi 1,19. @gbr-rfm memperlihatkan perubahan bentuk sebaran tersebut. Tanpa log, jarak antarpelanggan didominasi segelintir pembeli grosir, sehingga K-Means akan membentuk klaster dari pelanggan ekstrem saja.

#figure(
  image("../../outputs/figures/03_distribusi_rfm.png", width: 100%),
  caption: [Sebaran Recency, Frequency, dan Monetary data latih sebelum (atas) dan sesudah log1p (bawah)],
  placement: top,
  scope: "parent",
) <gbr-rfm>

Korelasi Spearman antara Frequency dan Monetary adalah 0,82, sedangkan korelasi Recency dengan kedua fitur lain adalah −0,48 dan −0,44. Artinya, pelanggan yang sering belanja umumnya juga belanja lebih besar, dan ketiga fitur tidak sepenuhnya saling bebas. Sebanyak 48,4% pelanggan latih belanja lagi dalam enam bulan sesudah titik potong.

== Skema Validasi

Data dibagi berdasarkan waktu, bukan dengan mengambil pelanggan secara acak, karena model akan digunakan untuk pelanggan pada periode berikutnya. Data latih menggunakan titik potong 1 Desember 2010, dengan jendela fitur Desember 2009 sampai November 2010. Data uji menggunakan titik potong 1 Juni 2011, dengan jendela fitur Juni 2010 sampai Mei 2011. Data latih berisi 4.224 pelanggan, sedangkan data uji berisi 4.316 pelanggan. Pembagian ini dapat digunakan karena 2.721 dari 5.852 pelanggan bersih aktif pada kedua tahun data.

Belanja dalam enam bulan sesudah titik potong dicatat sebagai hasil, tetapi tidak pernah dijadikan fitur. Hasil ini hanya digunakan untuk membaca klaster, yakni persentase pelanggan yang belanja lagi dan akurasi tebakan belanja lagi. Tebakan dibuat dengan aturan sederhana, yakni seluruh anggota klaster ditebak belanja lagi apabila lebih dari 50% anggotanya di data latih belanja lagi. Data uji disimpan setelah dihitung dan baru dibuka sekali pada evaluasi final. Ambang kuantil baseline juga dihitung dari data latih, lalu ambang yang sama diterapkan ke data uji.

== Baseline dan Model Lanjutan

Baseline adalah segmentasi RFM berbasis aturan tanpa _machine learning_. Setiap fitur diberi skor kuantil 1--5, skor Recency dibalik, lalu skor F dan M dirata-rata menjadi FM. Enam aturan _if-else_ pada @tab-aturan membagi pelanggan menjadi enam segmen. Aturan diperiksa berurutan, dan pelanggan masuk ke segmen pertama yang cocok. Baseline ini tidak dilatih, karena ambang kuantilnya cukup dihitung sekali dari data latih.

#figure(
  table(
    columns: (auto, 1fr),
    align: (left, left),
    garis(0.8pt),
    [*Aturan*], [*Segmen*],
    garis(0.4pt),
    [R ≥ 4 dan FM ≥ 4], [Pelanggan andalan],
    [R ≥ 4 dan FM < 3], [Pendatang baru],
    [R ≤ 2 dan FM ≥ 3], [Mulai menjauh],
    [R ≤ 2], [Lama tidak kembali],
    [FM ≥ 3], [Pelanggan rutin],
    [Sisanya], [Pembeli sesekali],
    garis(0.8pt),
  ),
  caption: [Aturan segmentasi RFM baseline (skor 1--5)],
) <tab-aturan>

Model lanjutan pertama adalah K-Means [13] dengan inisialisasi k-means++ [11] dan 10 kali inisialisasi. K-Means dicoba dengan pengaturan Chen dkk. [1] sebagai titik awal, lalu di-_tuning_ dengan log1p dan standardisasi pada k = 2 sampai 10. Model lanjutan kedua adalah GMM [14] dengan kovarians _full_ dan _diag_ pada k yang sama, yakni 18 konfigurasi. GMM dipilih karena dapat membentuk klaster yang tidak bulat, sedangkan K-Means mengasumsikan klaster yang kira-kira bulat dan berukuran mirip.

== Metrik dan Aturan Pemilihan Model

Silhouette [7] menjadi metrik utama, sedangkan ARI [9] dan indeks Davies--Bouldin [10] menjadi metrik pendukung. Silhouette dihitung rata-rata pada sub-sampel data latih. ARI dihitung dengan melatih ulang model pada 20 sub-sampel 80% data latih, lalu membandingkan label sub-sampel dengan label model penuh. Semua silhouette dihitung di ruang log1p dan standardisasi yang sama, karena silhouette di ruang fitur yang berbeda tidak dapat dibandingkan langsung.

Aturan pemilihan ditetapkan sebelum hasil model lanjutan dilihat. Kandidat tiap model adalah konfigurasi dengan k ≥ 3 dan ARI rata-rata ≥ 0,8 yang memiliki silhouette tertinggi. Kandidat tersebut harus memiliki silhouette di atas baseline (0,172), dan model final adalah kandidat lolos dengan silhouette tertinggi. Batas k ≥ 3 digunakan karena k = 2 hanya memisahkan pelanggan aktif dan tidak aktif, sedangkan batas ARI ≥ 0,8 digunakan karena tim pemasaran perlu nama segmen yang sama setiap kali model dilatih ulang. Segmentasi dianggap gagal apabila ARI di bawah 0,8 atau silhouette tidak melampaui baseline.

#let repo = "https://github.com/oocengg/Machine_Learning_Project_Muh_Fauzi_Ramadhan_Nugraha"
Seluruh kode, notebook, dan hasil penelitian ini tersedia di repositori #link(repo, text(size: 9pt, repo.replace("_", "_\u{200B}").replace("/", "/\u{200B}"))).

= Hasil

== Hasil Baseline

@tab-baseline dan @gbr-baseline menunjukkan profil keenam segmen baseline di data latih. Persentase pelanggan yang belanja lagi mengikuti urutan segmen, mulai dari Pelanggan andalan (85,4%) sampai Lama tidak kembali (21,8%). Belanja juga terpusat, karena Pelanggan andalan yang mencakup 21,1% pelanggan menyumbang 63,3% belanja. Namun, dua pasang segmen hampir tidak berbeda, yakni Pendatang baru (35,2%) dengan Pembeli sesekali (33,1%), serta Mulai menjauh (48,4%) dengan Pelanggan rutin (57,9%). Silhouette baseline hanya 0,172 dengan Davies--Bouldin 1,428, sehingga menurut kategori Kaufman dan Rousseeuw [8] baseline tidak membentuk struktur kelompok. Menurut penulis, aturan kuantil berguna untuk mengurutkan pelanggan, tetapi batas segmennya ditentukan oleh ambang yang tetap, bukan oleh kemiripan antarpelanggan.

#figure(
  image("../../outputs/figures/05_beli_lagi_per_segmen.png", width: 100%),
  caption: [Persentase pelanggan baseline yang belanja lagi dalam enam bulan berikutnya per segmen (data latih)],
) <gbr-baseline>

#figure(
  table(
    columns: (1.5fr, 0.8fr, 0.8fr, 0.8fr),
    align: (left, right, right, right),
    garis(0.8pt),
    [*Segmen*], [*Pelanggan*], [*Porsi belanja*], [*Belanja lagi*],
    garis(0.4pt),
    [Pelanggan andalan], [21,1%], [63,3%], [85,4%],
    [Pelanggan rutin], [19,4%], [15,8%], [57,9%],
    [Mulai menjauh], [13,9%], [13,1%], [48,4%],
    [Pendatang baru], [10,9%], [2,0%], [35,2%],
    [Pembeli sesekali], [8,6%], [1,6%], [33,1%],
    [Lama tidak kembali], [26,1%], [4,1%], [21,8%],
    garis(0.8pt),
  ),
  caption: [Profil segmen baseline di data latih],
) <tab-baseline>

== Perbandingan Model

@tab-model merangkum hasil semua model di data latih. Pengaturan Chen dkk. menghasilkan silhouette 0,133, bahkan di bawah baseline, karena tanpa log klaster terbentuk oleh segelintir pelanggan bernilai besar. Setelah log1p dan standardisasi, silhouette K-Means tertinggi diperoleh pada k = 2 (0,414), tetapi k = 2 tidak memenuhi aturan k ≥ 3. Di antara konfigurasi yang lolos, K-Means k = 4 memiliki silhouette tertinggi, yakni 0,340 ± 0,002 dengan ARI 0,955 ± 0,029.

#figure(
  table(
    columns: (1.6fr, 0.4fr, 0.7fr, 0.6fr, 0.5fr),
    align: (left, center, right, right, right),
    garis(0.8pt),
    [*Model*], [*k*], [*Silhouette*], [*ARI*], [*DB*],
    garis(0.4pt),
    [Baseline aturan RFM], [6], [0,172], [--], [1,428],
    [K-Means pengaturan Chen dkk.], [5], [0,133], [0,939], [1,858],
    [K-Means log1p + standar], [4], [*0,340*], [0,955], [0,978],
    [GMM _diag_], [3], [0,258], [0,980], [1,283],
    garis(0.8pt),
  ),
  caption: [Perbandingan model di data latih (DB = Davies--Bouldin)],
) <tab-model>

GMM _diag_ k = 3 adalah kandidat GMM terbaik dan paling stabil (ARI 0,980), tetapi silhouette-nya hanya 0,258. @gbr-tuning memperlihatkan bahwa silhouette GMM turun tajam setelah k = 3 dan berada di bawah baseline mulai k = 4. BIC pada GMM terus turun sampai k = 9, tetapi BIC tidak digunakan untuk memilih k karena cenderung memilih banyak komponen kecil. Oleh karena itu, K-Means k = 4 ditetapkan sebagai model final. Kemiripan label K-Means final dengan baseline hanya ARI 0,48. Artinya, K-Means membentuk pengelompokan yang cukup berbeda dari aturan RFM.

#figure(
  image("../../outputs/figures/06_kurva_tuning.png", width: 100%),
  caption: [Silhouette sub-sampel dan ARI K-Means dan GMM pada k = 2--10. Garis putus-putus kiri adalah silhouette baseline (0,172), sedangkan garis putus-putus kanan adalah batas ARI 0,8.],
  placement: top,
  scope: "parent",
) <gbr-tuning>

== Learning Curve

_Clustering_ tidak memiliki label, sehingga _learning curve_ dibuat dengan membandingkan silhouette pada data yang digunakan untuk melatih dan silhouette pada sisa data latih. Porsi data latih divariasikan dari 10% sampai 90% dengan lima ulangan. @gbr-lc menunjukkan bahwa kedua kurva berimpit di sekitar 0,33--0,34 pada semua porsi. Sementara itu, kemiripan label dengan model final naik dari ARI 0,83 pada 10% data menjadi 0,98 pada 90% data.

#figure(
  image("../../outputs/figures/07_learning_curve.png", width: 100%),
  caption: [_Learning curve_ versi _clustering_. Kiri: silhouette data yang dilatih dan sisa data latih. Kanan: ARI terhadap model final. Titik adalah rata-rata lima ulangan, garis vertikal adalah simpangan baku.],
  placement: top,
  scope: "parent",
) <gbr-lc>

== Metrik pada Data Uji

Model final dan baseline diterapkan ke data uji tanpa perubahan apa pun. @tab-uji menunjukkan bahwa silhouette K-Means naik dari 0,340 menjadi 0,376, sedangkan baseline naik dari 0,172 menjadi 0,217. Akurasi tebakan belanja lagi K-Means adalah 67,2%, lebih tinggi daripada baseline (63,6%) dan tebakan mayoritas (58,1%). Recall K-Means juga lebih tinggi (60,4% dibandingkan 44,2%), sedangkan presisi baseline lebih tinggi (86,6% dibandingkan 78,2%) karena baseline hanya menebak belanja lagi untuk sedikit pelanggan.

#figure(
  table(
    columns: (1.5fr, 0.8fr, 0.8fr, 0.8fr, 0.8fr),
    align: (left, right, right, right, right),
    garis(0.8pt),
    table.cell(rowspan: 2, align: horizon)[*Metrik*], table.cell(colspan: 2, align: center)[*K-Means k = 4*], table.cell(colspan: 2, align: center)[*Baseline*],
    [Latih], [Uji], [Latih], [Uji],
    garis(0.4pt),
    [Silhouette], [0,340], [0,376], [0,172], [0,217],
    [Davies--Bouldin], [0,978], [0,925], [1,428], [1,390],
    [Akurasi belanja lagi], [68,8%], [67,2%], [69,6%], [63,6%],
    [Tebakan mayoritas], [51,6%], [58,1%], [51,6%], [58,1%],
    [Presisi], [69,2%], [78,2%], [72,2%], [86,6%],
    [Recall], [63,9%], [60,4%], [60,5%], [44,2%],
    garis(0.8pt),
  ),
  caption: [Metrik model final dan baseline di data latih dan data uji],
) <tab-uji>

Akurasi baseline di data uji turun lebih banyak daripada K-Means. Titik potong uji jatuh pada bulan Juni, sehingga belanja musim September--November tercatat lebih dari enam bulan sebelumnya dan Recency banyak pelanggan menjadi lebih besar. Akibatnya, porsi Lama tidak kembali pada baseline naik dari 26,1% menjadi 35,5%, dan porsi Mulai menjauh naik dari 13,9% menjadi 27,4%. Ambang kuantil tetap diambil dari data latih, dan pergeseran ini dilaporkan sebagai keterbatasan. Selain itu, ARI antara label model final dan model yang dilatih ulang di data uji adalah 0,732, yang menunjukkan bahwa batas klaster di periode baru sedikit bergeser.

= Pembahasan

== Diagnosis Bias--Varians

Silhouette pada data yang dilatih dan pada sisa data hampir sama di semua porsi, sehingga penulis tidak melihat tanda _overfitting_. Kedua kurva juga tidak naik seiring bertambahnya data, sehingga pola yang terlihat adalah _underfitting_, yakni model sudah berhenti membaik pada tingkat yang rendah. Kestabilan model justru terus naik, dan mulai 40% data latih (sekitar 1.700 pelanggan) ARI sudah mencapai 0,955.

Bias dan varians juga terlihat dari perubahan k pada @tab-k. Pada k = 2, silhouette paling tinggi (0,414), tetapi model hanya memisahkan pelanggan aktif dan tidak aktif, sehingga terlalu sederhana untuk memilih promosi. Pada k besar, ARI turun dan berfluktuasi, misalnya 0,853 ± 0,188 pada k = 7 dan 0,613 pada k = 9, karena klaster kecil mudah berubah saat data latih diganti. Hasil model final juga tidak bergantung pada seed, karena pergantian 10 seed menghasilkan ARI rata-rata 0,997 dengan nilai minimum 0,993.

#figure(
  table(
    columns: (0.4fr, 0.9fr, 1.1fr, 1fr),
    align: (center, right, right, right),
    garis(0.8pt),
    [*k*], [*Silhouette*], [*ARI*], [*Klaster terkecil*],
    garis(0.4pt),
    [2], [0,414], [0,988 ± 0,012], [1.608],
    [3], [0,318], [0,943 ± 0,040], [831],
    [*4*], [*0,340*], [*0,955 ± 0,029*], [*709*],
    [5], [0,326], [0,978 ± 0,007], [390],
    [6], [0,306], [0,954 ± 0,026], [286],
    [7], [0,295], [0,853 ± 0,188], [204],
    [8], [0,289], [0,840 ± 0,141], [174],
    [9], [0,282], [0,613 ± 0,189], [143],
    [10], [0,274], [0,773 ± 0,134], [74],
    garis(0.8pt),
  ),
  caption: [Silhouette, ARI, dan ukuran klaster terkecil K-Means pada k = 2--10 (data latih)],
) <tab-k>

== Tindak Lanjut Umpan Balik dan Silhouette Rendah

Pada presentasi progres, dosen menilai silhouette 0,34 terlalu rendah dan scatter plot klaster tampak tumpang tindih. Menurut kategori Kaufman dan Rousseeuw [8], nilai ini memang tergolong lemah. Panduan tindakan untuk _underfitting_ ada tiga, yakni model yang lebih kompleks, fitur yang lebih baik, dan data yang lebih banyak. Penulis menguji ketiganya di data latih dalam 31 cara, dan setiap cara dinilai dengan aturan pemilihan yang sama ditambah syarat mencakup semua pelanggan. @tab-upaya merangkum hasilnya.

#figure(
  table(
    columns: (1.05fr, 0.35fr, 0.75fr, 2.1fr),
    align: (left, center, center, left),
    garis(0.8pt),
    [*Jenis uji*], [*Cara*], [*Tertinggi lolos*], [*Temuan*],
    garis(0.4pt),
    [_Tuning_ K-Means], [2], [0,340], [Inisialisasi acak 200 kali menghasilkan pusat yang sama],
    [Algoritma lain], [13], [0,333], [Angka 0,36--0,38 menaruh 62--99% pelanggan di satu klaster atau membuang 27% pelanggan],
    [Transformasi], [4], [0,316], [Angka 0,50--0,61 (tanpa log atau _quantile transform_) turun ke 0,05--0,24 di ruang yang sama],
    [Fitur], [6], [0,340], [PCA, skor kuantil, dan t-SNE tinggi hanya di ruangnya sendiri],
    [Pemilihan data], [6], [--], [Semua membuang sebagian pelanggan],
    garis(0.8pt),
  ),
  caption: [Ringkasan 31 cara peningkatan silhouette (silhouette di ruang log1p + standar, data latih)],
) <tab-upaya>

Model yang lebih kompleks tidak menaikkan silhouette. Di antara 13 algoritma lain, yang tertinggi dan lolos adalah GMM _spherical_ (0,333). Tiga algoritma memang mencapai 0,36--0,38, tetapi _agglomerative average_ dan Mean Shift menaruh 62--99% pelanggan di satu klaster, sedangkan HDBSCAN membuang 27% pelanggan sebagai _noise_. Fitur yang lebih baik juga tidak menolong. Silhouette 0,385 pada PCA dua komponen dan 0,383 pada gabungan Recency dengan nilai belanja hanya muncul di ruang dua dimensi, sedangkan di ruang yang sama dengan model final nilainya 0,340 dan 0,331. Data acak dua dimensi pun sudah mendapat 0,35, jadi klasternya tidak lebih terpisah.

Data yang lebih banyak juga tidak mengubah hasil. Silhouette pada sampel acak 10 ribu, 50 ribu, 100 ribu, dan 300 ribu baris transaksi adalah 0,323, 0,329, 0,333, dan 0,340, sedangkan seluruh 385.443 baris jendela latih menghasilkan 0,340 (@gbr-ukuran). Silhouette data acak dengan jumlah baris yang sama tetap sekitar 0,26--0,28, dan selisihnya tidak melebar. Sebaliknya, data yang lebih sedikit justru membuat Frequency banyak pelanggan menjadi 1.

#figure(
  image("../../outputs/figures/07_ukuran_data.png", width: 100%),
  caption: [Silhouette K-Means k = 4 terhadap jumlah baris transaksi jendela latih (rata-rata lima sampel acak)],
) <gbr-ukuran>

Pertanyaan berikutnya adalah apakah data ini memiliki kelompok alami. Untuk menjawabnya, penulis membuat pembanding berupa data latih yang setiap kolomnya diacak terpisah, sehingga sebaran tiap fitur tetap sama tetapi hubungan antarfitur hilang [15]. @gbr-acak menunjukkan bahwa data acak ini sudah mendapat silhouette 0,262 pada k = 4, hanya selisih 0,078 dari model final. Pada k = 2 sampai 10, selisihnya hanya 0,03--0,17.

#figure(
  image("../../outputs/figures/07_data_acak.png", width: 92%),
  caption: [Silhouette K-Means pada data latih dan pada data yang setiap kolomnya diacak terpisah],
) <gbr-acak>

Menurut penulis, temuan ini menjelaskan mengapa silhouette sulit naik. Pelanggan tersebar secara bersambung dari yang sangat aktif sampai yang tidak kembali, sehingga K-Means lebih banyak membagi sebaran tersebut daripada menemukan kelompok yang terpisah tegas. Silhouette tinggi yang dilaporkan sebagian penelitian, misalnya 0,673 pada Fauzan dan Alfian [4], dapat muncul dari praproses yang berbeda. Pada data penelitian ini, angka 0,41--0,61 hanya muncul tanpa log, yang menaruh 74% pelanggan di satu klaster, atau dengan membuang _outlier_ IQR tanpa log, yang menghapus 14,7% pelanggan pemegang sekitar 61% belanja. Pada kedua cara tersebut, data acak dengan praproses yang sama juga mendapat angka tinggi (0,580 dan 0,405). Oleh karena itu, penulis tidak mengejar target silhouette 0,7. Hasil ini sesuai dengan segmentasi _reproducible_ menurut Dolnicar dkk. [6], karena kelompok alaminya tidak tegas tetapi hasilnya stabil (ARI 0,955 dan 0,997 antar-seed). Untuk segmentasi seperti ini, nilai model dilihat dari kestabilan dan kegunaannya, bukan dari silhouette yang tinggi.

== Interpretasi Segmen

@gbr-scatter dan @tab-segmen menunjukkan profil keempat segmen. Pelanggan andalan belanja 8 hari sebelum titik potong dengan median 10 faktur, sedangkan median Recency Lama tidak kembali sudah 162,5 hari dan hanya memiliki satu faktur. Pelanggan rutin dan Pendatang baru berada di antaranya, yakni rutin dengan Recency sedang dan frekuensi menengah, sedangkan pendatang baru baru saja belanja tetapi baru dua kali. Belanja sangat terpusat, karena Pelanggan andalan yang hanya 16,8% pelanggan menyumbang 63,9% belanja, sedangkan Lama tidak kembali yang mencakup 35,6% pelanggan hanya menyumbang 5,5% belanja. @gbr-snake memperlihatkan pola yang sama dalam bentuk rata-rata terstandar, yakni Pelanggan andalan tinggi pada Frequency dan Monetary, sedangkan Lama tidak kembali tinggi pada Recency dan rendah pada keduanya.


#figure(
  image("../../outputs/figures/09_scatter_klaster.png", width: 100%),
  caption: [Sebaran pelanggan latih per klaster model final (sumbu skala log). Klaster 2 = Pelanggan andalan, 3 = Pelanggan rutin, 0 = Pendatang baru, 1 = Lama tidak kembali.],
  placement: top,
  scope: "parent",
) <gbr-scatter>

#figure(
  table(
    columns: (1.15fr, 1.25fr, 0.85fr, 0.85fr, 1.9fr),
    align: (left, left, center, center, left),
    garis(0.8pt),
    [*Segmen*], [*Median R, F, M*], [*Pelanggan / belanja*], [*Belanja lagi latih → uji*], [*Usulan tindakan*],
    garis(0.4pt),
    [Pelanggan andalan], [8 hari, 10 faktur, £3.531], [16,8% / 63,9%], [91% → 96%], [Layanan prioritas dan harga khusus grosir, tanpa diskon besar],
    [Pelanggan rutin], [58 hari, 4 faktur, £1.294], [27,8% / 24,1%], [56% → 71%], [Pengingat pesan ulang sebelum dua bulan dan paket produk musiman],
    [Pendatang baru], [12 hari, 2 faktur, £522], [19,8% / 6,5%], [44% → 69%], [Penawaran untuk pembelian kedua],
    [Lama tidak kembali], [162,5 hari, 1 faktur, £259], [35,6% / 5,5%], [24% → 36%], [Satu kali email reaktivasi berbiaya rendah],
    garis(0.8pt),
  ),
  caption: [Profil empat segmen model final dan usulan tindakan],
  placement: top,
  scope: "parent",
) <tab-segmen>

#figure(
  image("../../outputs/figures/09_snake_plot.png", width: 88%),
  caption: [Rata-rata terstandar log1p RFM tiap klaster model final],
) <gbr-snake>

Persentase pelanggan yang belanja lagi dalam enam bulan berikutnya mengikuti urutan segmen, yakni 90,7%, 56,3%, 44,4%, dan 24,4% di data latih. Di data uji, persentasenya naik menjadi 96%, 71%, 69%, dan 36%, tetapi urutannya tetap sama. Artinya, segmen yang dibentuk dari data 2009--2010 masih membedakan peluang belanja pelanggan pada 2011. Uji permutasi menunjukkan bahwa Recency paling menentukan label, karena label berubah pada 71,2% pelanggan apabila Recency diacak, disusul Monetary (68,1%) dan Frequency (62,2%).

== Analisis Kesalahan

Hanya 2,5% pelanggan latih yang memiliki silhouette negatif, yakni lebih dekat ke klaster lain daripada klasternya sendiri. Porsi terbesar ada di Pelanggan andalan (7,6%) dan Pendatang baru (5,5%), yang berbatasan dengan Pelanggan rutin pada @gbr-scatter. Kesalahan tebakan belanja lagi juga menumpuk pada dua segmen. Pada Pendatang baru, 69,0% pelanggan ditebak tidak belanja tetapi ternyata belanja, sedangkan pada Pelanggan rutin, 29,4% pelanggan ditebak belanja tetapi ternyata tidak.

Pelanggan yang ditebak tidak belanja tetapi ternyata belanja memiliki median Recency 135 hari, satu faktur, dan belanja £369,7. Menurut penulis, pelanggan ini sulit dibedakan hanya dengan RFM, karena riwayat satu faktur tidak cukup menunjukkan apakah pelanggan akan kembali. Oleh karena itu, Pendatang baru perlu diprioritaskan untuk penawaran pembelian kedua, karena kesalahan yang paling banyak justru melewatkan pelanggan yang sebenarnya akan kembali. Di sisi lain, 43 pelanggan teratas menyumbang 28,5% belanja, 42 di antaranya masuk Pelanggan andalan, dan 93,0% dari mereka belanja lagi. Artinya, model tidak salah menempatkan pelanggan bernilai terbesar.

= Etika dan Keterbatasan

Kinerja model berbeda antarwilayah. Di data uji, silhouette pelanggan Inggris adalah 0,380, sedangkan pelanggan luar Inggris 0,336. Akurasi tebakan belanja lagi berada 9,5 poin di atas tebakan mayoritas untuk pelanggan Inggris, tetapi hanya 4,6 poin untuk pelanggan luar Inggris. Karena pelanggan luar Inggris hanya 365 orang, segmen lebih banyak mencerminkan pelanggan Inggris. Meskipun demikian, @tab-wilayah menunjukkan bahwa K-Means tetap lebih baik daripada baseline di kedua wilayah.

#figure(
  table(
    columns: (1.1fr, 0.9fr, 0.9fr, 0.9fr, 0.9fr),
    align: (left, right, right, right, right),
    garis(0.8pt),
    table.cell(rowspan: 2, align: horizon)[*Metrik (uji)*], table.cell(colspan: 2, align: center)[*K-Means*], table.cell(colspan: 2, align: center)[*Baseline*],
    [Inggris], [Luar], [Inggris], [Luar],
    garis(0.4pt),
    [Pelanggan], [3.951], [365], [3.951], [365],
    [Silhouette], [0,380], [0,336], [0,223], [0,170],
    [Akurasi], [67,4%], [64,9%], [63,7%], [62,2%],
    [Mayoritas], [57,9%], [60,3%], [57,9%], [60,3%],
    [Recall], [60,1%], [63,6%], [44,2%], [44,1%],
    garis(0.8pt),
  ),
  caption: [Kinerja di data uji per wilayah pelanggan],
) <tab-wilayah>

Pihak yang paling dirugikan apabila model salah adalah Pendatang baru yang ditebak tidak belanja, karena mereka dapat kehilangan penawaran pembelian kedua. Promosi untuk Pelanggan rutin yang ternyata tidak belanja juga menjadi biaya yang terbuang. Model hanya menggunakan RFM, dan negara tidak dijadikan fitur. Namun, Monetary berkaitan dengan ukuran usaha pembeli, sehingga pedagang grosir lebih mudah masuk Pelanggan andalan daripada pembeli perorangan. Oleh karena itu, model ini diposisikan sebagai alat bantu, dan keputusan jenis serta besar promosi tetap berada di tim pemasaran.

Penelitian ini memiliki beberapa keterbatasan. Model hanya menggunakan tiga fitur dari satu toko di Inggris pada 2009--2011, sehingga hasilnya belum tentu berlaku untuk toko lain atau masa kini. Sebanyak 22,77% baris mentah tidak memiliki Customer ID, sehingga pembeli tanpa akun tidak ikut tersegmentasi. Titik potong latih (Desember) dan uji (Juni) jatuh pada musim yang berbeda, dan hal ini membuat Recency di data uji lebih besar. Ambang 50% untuk tebakan belanja lagi dipilih dari data latih, sehingga akurasi di data latih sedikit optimistis. Terakhir, efek promosi per segmen belum terbukti karena penelitian ini tidak menguji promosi secara langsung.

= Kesimpulan dan Saran

Penelitian ini menjawab apakah model dapat membantu tim pemasaran memilih promosi untuk tiap kelompok pelanggan. Menurut penulis, jawabannya adalah ya. K-Means dengan log1p dan standardisasi pada k = 4 menghasilkan silhouette 0,340 di data latih dan 0,376 di data uji, sekitar dua kali baseline aturan RFM. Model ini juga stabil, dengan ARI 0,955 pada 20 sub-sampel dan 0,997 antar-seed, sehingga kriteria gagal tidak terpenuhi. Empat segmen yang terbentuk mempertahankan urutan peluang belanja lagi di periode uji, dan Pelanggan andalan yang hanya 17% pelanggan menyumbang 64% belanja.

Silhouette 0,34 tergolong lemah, tetapi penulis tidak menilai angka ini sebagai kegagalan model. Data yang kolomnya diacak sudah mencapai 0,262, dan 31 cara peningkatan tidak menghasilkan silhouette yang lebih tinggi untuk semua pelanggan. Artinya, pelanggan memang tersebar secara bersambung, sehingga segmentasi ini lebih tepat dinilai dari kestabilan dan kegunaannya.

Penulis menyarankan empat hal untuk pengembangan berikutnya. Uji A/B promosi per segmen perlu dilakukan agar efek promosi dapat diukur secara langsung. Fitur kategori produk dan jarak antarpembelian dapat ditambahkan untuk menaikkan daya beda, seperti perluasan RFM pada Ozcan [5]. Model perlu dilatih ulang setiap kuartal pada bulan titik potong yang sama, karena ARI dengan model data uji hanya 0,732 dan musim belanja memengaruhi Recency. Kinerja juga perlu dipantau per wilayah, karena pelanggan luar Inggris masih sedikit.

#heading(numbering: none)[Daftar Pustaka]

#set par(first-line-indent: 0pt, justify: true)
#set text(size: 8pt)
#let pustaka = (
  [D. Chen, S. L. Sain, dan K. Guo, "Data mining for the online retail industry: A case study of RFM model-based customer segmentation using data mining," _J. Database Marketing & Customer Strategy Management_, vol. 19, no. 3, hlm. 197--208, 2012, doi: 10.1057/dbm.2012.17.],
  [D. Chen, "Online Retail II," UCI Machine Learning Repository, 2019, doi: 10.24432/C5CG6D.],
  [J. M. John, O. Shobayo, dan B. Ogunleye, "An exploration of clustering algorithms for customer segmentation in the UK retail market," _Analytics_, vol. 2, no. 4, hlm. 809--823, 2023, doi: 10.3390/analytics2040042.],
  [R. M. Fauzan dan G. Alfian, "Segmentasi pelanggan e-commerce menggunakan fitur Recency, Frequency, Monetary (RFM) dan algoritma klasterisasi K-Means," _JISKA (Jurnal Informatika Sunan Kalijaga)_, vol. 9, no. 3, hlm. 170--177, 2024, doi: 10.14421/jiska.2024.9.3.170-177.],
  [T. Ozcan, "Customer segmentation using an extended RFM model and clustering algorithms in e-commerce," _J. Theoretical and Applied Electronic Commerce Research_, vol. 21, no. 5, art. 142, 2026, doi: 10.3390/jtaer21050142.],
  [S. Dolnicar, B. Grün, dan F. Leisch, _Market Segmentation Analysis: Understanding It, Doing It, and Making It Useful_. Singapore: Springer, 2018.],
  [P. J. Rousseeuw, "Silhouettes: A graphical aid to the interpretation and validation of cluster analysis," _J. Computational and Applied Mathematics_, vol. 20, hlm. 53--65, 1987.],
  [L. Kaufman dan P. J. Rousseeuw, _Finding Groups in Data: An Introduction to Cluster Analysis_. New York: Wiley, 1990.],
  [L. Hubert dan P. Arabie, "Comparing partitions," _J. Classification_, vol. 2, no. 1, hlm. 193--218, 1985.],
  [D. L. Davies dan D. W. Bouldin, "A cluster separation measure," _IEEE Trans. Pattern Analysis and Machine Intelligence_, vol. PAMI-1, no. 2, hlm. 224--227, 1979.],
  [D. Arthur dan S. Vassilvitskii, "k-means++: The advantages of careful seeding," dalam _Proc. 18th Annual ACM-SIAM Symp. Discrete Algorithms (SODA)_, 2007, hlm. 1027--1035.],
  [F. Pedregosa dkk., "Scikit-learn: Machine learning in Python," _J. Machine Learning Research_, vol. 12, hlm. 2825--2830, 2011.],
  [S. P. Lloyd, "Least squares quantization in PCM," _IEEE Trans. Information Theory_, vol. 28, no. 2, hlm. 129--137, 1982.],
  [D. Reynolds, "Gaussian mixture models," dalam _Encyclopedia of Biometrics_. Boston: Springer, 2009, hlm. 659--663.],
  [A. Adolfsson, M. Ackerman, dan N. C. Brownstein, "To cluster, or not to cluster: An analysis of clusterability methods," _Pattern Recognition_, vol. 88, hlm. 13--26, 2019.],
)
#grid(columns: (2.2em, 1fr), row-gutter: 3pt,
  ..pustaka.enumerate().map(((i, p)) => ([[#(i + 1)]], p)).flatten())

#set text(size: 10pt)
#colbreak(weak: true)
#heading(numbering: none)[Lampiran: Deklarasi Penggunaan Alat AI]

#set par(first-line-indent: 0pt)
Sesuai panduan tugas, berikut penggunaan alat AI dalam proyek ini. Alat yang digunakan adalah Claude Code (Anthropic).

#v(3pt)
#table(
  columns: (0.9fr, 2fr),
  align: (left, left),
  garis(0.8pt),
  [*Bagian*], [*Bentuk bantuan*],
  garis(0.4pt),
  [Persiapan dan EDA], [Ringkasan panduan, struktur folder, kode EDA tingkat transaksi, corong pembersihan, dan _dashboard_ hasil EDA],
  [Notebook section 1--10], [Kode hampir semua sel (RFM, hold-out berbasis waktu, baseline, K-Means, GMM, diagnosis, evaluasi final, analisis kesalahan, kinerja per wilayah) dan sebagian tabel catatan, atas arahan penulis],
  [Uji tambahan], [Skrip dan hitungan uji data acak, 31 cara peningkatan silhouette, ukuran data, dan fitur perilaku; ide uji ukuran data dan fitur perilaku berasal dari penulis],
  [Slide presentasi P13 dan P15], [Tata letak, grafik, animasi, dan sebagian besar teks slide],
  [Laporan ini], [Draf teks seluruh bab disusun dari hasil notebook dan slide atas permintaan penulis; data bibliografi rujukan dicek melalui Crossref dan halaman jurnal],
  garis(0.8pt),
)

#v(3pt)
Keputusan topik, dataset, keputusan desain praproses dan validasi, pemilihan model final, serta bagian yang dibuang dari notebook diambil oleh penulis.
