import 'package:flutter/widgets.dart';
import 'package:material_symbols_icons/symbols.dart';

class TipGroup {
  const TipGroup(this.heading, this.items);
  final String heading;
  final List<String> items;
}

class TipSection {
  const TipSection({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.groups,
    this.expanded = false,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<TipGroup> groups;
  final bool expanded;
}

/// Panduan gempa dan tsunami disarikan dari BMKG dan BNPB.
/// Panduan cuaca ekstrem bersifat umum.
const tipSections = <TipSection>[
  TipSection(
    title: 'Gempa bumi',
    subtitle: 'Sebelum, saat, dan sesudah gempa',
    icon: Symbols.crisis_alert,
    expanded: true,
    groups: [
      TipGroup('Sebelum gempa', [
        'Kenali letak pintu keluar, tangga darurat, dan tempat berlindung yang aman di rumah, sekolah, atau kantor.',
        'Biasakan berlatih merunduk, melindungi kepala, dan berpegangan, atau berlindung di bawah meja.',
        'Siapkan tas siaga, alat pemadam kebakaran, dan persediaan obat-obatan.',
      ]),
      TipGroup('Saat gempa', [
        'Lindungi kepala dan badan dari reruntuhan.',
        'Di dalam gedung: berlindung di bawah meja yang kokoh, lalu keluar ke area terbuka jika memungkinkan.',
        'Jangan memakai lift, gunakan tangga darurat. Jika terjebak di dalam lift, tekan semua tombol.',
        'Di luar ruangan: jauhi gedung, tiang listrik, dan pohon besar.',
        'Di dalam kendaraan: berhenti di tempat aman. Jika jalan bergeser atau ada tanda kebakaran, keluar dan menjauh.',
      ]),
      TipGroup('Sesudah gempa', [
        'Tetap waspada terhadap gempa susulan.',
        'Keluar dengan hati-hati. Perhatikan reruntuhan dan sumber api.',
        'Pantau informasi resmi BMKG tentang magnitudo, pusat gempa, kedalaman, dan potensi tsunami.',
      ]),
    ],
  ),
  TipSection(
    title: 'Tsunami',
    subtitle: 'Jika kamu berada di dekat pantai',
    icon: Symbols.tsunami,
    groups: [
      TipGroup('Kenali tandanya', [
        'Gempa terasa kuat, atau terasa lemah tetapi berlangsung lama (lebih dari 20 detik).',
        'Air laut surut secara tidak biasa.',
        'Terdengar suara gemuruh dari arah laut.',
      ]),
      TipGroup('Yang harus dilakukan', [
        'Segera menjauh dari pantai dan muara sungai menuju tempat tinggi, seperti bukit atau bangunan tinggi yang kokoh.',
        'Jangan menunggu peringatan resmi, dan jangan menunggu gelombang terlihat.',
        'Ketahui jalur evakuasi tercepat di sekitarmu sebelum gempa terjadi.',
        'Tetap di tempat evakuasi sampai ada arahan dari pihak berwenang.',
      ]),
    ],
  ),
  TipSection(
    title: 'Cuaca ekstrem',
    subtitle: 'Panduan umum hujan lebat, petir, dan angin kencang',
    icon: Symbols.thunderstorm,
    groups: [
      TipGroup('Hujan lebat dan banjir', [
        'Pantau prakiraan dan peringatan cuaca dari BMKG.',
        'Jangan menerobos genangan atau arus air yang deras.',
        'Matikan listrik jika air mulai masuk ke rumah.',
        'Pindahkan dokumen dan barang penting ke tempat yang lebih tinggi.',
      ]),
      TipGroup('Petir dan angin kencang', [
        'Hindari berteduh di bawah pohon besar atau tiang, dan jauhi area terbuka saat ada petir.',
        'Tunda bepergian dengan sepeda motor saat angin kencang jika tidak mendesak.',
        'Amankan benda-benda yang mudah terbang atau roboh.',
      ]),
    ],
  ),
];

class TasSiagaItem {
  const TasSiagaItem(this.id, this.label);
  final String id;
  final String label;
}

/// Contoh isi tas siaga bencana.
const tasSiagaItems = <TasSiagaItem>[
  TasSiagaItem('air', 'Air minum dan makanan tahan lama'),
  TasSiagaItem('p3k', 'Obat pribadi dan kotak P3K'),
  TasSiagaItem('senter', 'Senter dan baterai cadangan'),
  TasSiagaItem('daya', 'Power bank dan pengisi daya'),
  TasSiagaItem('peluit', 'Peluit untuk memberi tanda'),
  TasSiagaItem('dokumen', 'Salinan dokumen penting (KTP, KK) dalam plastik kedap air'),
  TasSiagaItem('uang', 'Uang tunai secukupnya'),
  TasSiagaItem('pakaian', 'Pakaian ganti, selimut, dan masker'),
  TasSiagaItem('kontak', 'Daftar nomor kontak keluarga yang ditulis di kertas'),
];

class EmergencyNumber {
  const EmergencyNumber(this.number, this.name, this.note, {this.dial});
  final String number; // yang ditampilkan
  final String name;
  final String note;
  final String? dial; // yang dihubungi (jika berbeda dari tampilan)
}

/// Nomor darurat nasional.
const emergencyNumbers = <EmergencyNumber>[
  EmergencyNumber('112', 'Panggilan darurat', 'Nomor darurat nasional, terhubung ke layanan lain'),
  EmergencyNumber('110', 'Polisi', 'Kejahatan dan kecelakaan lalu lintas'),
  EmergencyNumber('113', 'Pemadam kebakaran', 'Kebakaran dan penyelamatan'),
  EmergencyNumber('118 / 119', 'Ambulans', 'Pertolongan medis darurat', dial: '119'),
  EmergencyNumber('115', 'Basarnas', 'Pencarian dan pertolongan (SAR)'),
  EmergencyNumber('117', 'BNPB', 'Penanggulangan bencana'),
  EmergencyNumber('123', 'PLN', 'Gangguan listrik'),
];
