import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class ChecklistCategory {
  final String title;
  final IconData icon;
  final List<String> items;

  ChecklistCategory({
    required this.title,
    required this.icon,
    required this.items,
  });
}

class ChecklistData {
  static List<ChecklistCategory> getAndroidChecklist() {
    return [
      ChecklistCategory(
        title: 'Body & Frame',
        icon: LucideIcons.box,
        items: ['Retak', 'Penyok', 'Longgar', 'Bekas jatuh'],
      ),
      ChecklistCategory(
        title: 'Layar',
        icon: LucideIcons.tablet,
        items: [
          'Retak / pecah',
          'Blank',
          'Bergaris',
          'Shadow / burn-in',
          'Ghost touch',
          'Tidak respons',
          'Flicker',
        ],
      ),
      ChecklistCategory(
        title: 'Tombol',
        icon: LucideIcons.circleDot,
        items: [
          'Power',
          'Volume +',
          'Volume -',
          'Home',
          'Back',
          'Fingerprint',
          'Gesture',
          'Macet',
          'Delay',
        ],
      ),
      ChecklistCategory(
        title: 'Baterai',
        icon: LucideIcons.battery,
        items: [
          'Boros',
          'Drop cepat',
          'Menggelembung',
          'Persentase tidak stabil',
          'Mati mendadak',
        ],
      ),
      ChecklistCategory(
        title: 'Charging',
        icon: LucideIcons.zap,
        items: [
          'Tidak bisa charge',
          'Harus ditekan',
          'Lambat',
          'Overheat',
          'IC charger rusak',
        ],
      ),
      ChecklistCategory(
        title: 'Jaringan',
        icon: LucideIcons.wifi,
        items: [
          'Tidak ada sinyal',
          'Lemah',
          'Tidak bisa telepon',
          'IMEI null',
          'WiFi error',
          'Bluetooth error',
          'GPS error',
          'NFC error',
        ],
      ),
      ChecklistCategory(
        title: 'Audio',
        icon: LucideIcons.speaker,
        items: [
          'Speaker tidak bunyi',
          'Pecah',
          'Volume kecil',
          'Mic tidak berfungsi',
          'Suara kecil',
        ],
      ),
      ChecklistCategory(
        title: 'Kamera',
        icon: LucideIcons.camera,
        items: [
          'Kamera belakang buram',
          'Tidak fokus',
          'Tidak bisa buka',
          'Kamera depan buram',
          'Gelap',
        ],
      ),
      ChecklistCategory(
        title: 'Sensor',
        icon: LucideIcons.maximize,
        items: ['Proximity', 'Light', 'Gyro', 'Accelerometer', 'Compass'],
      ),
      ChecklistCategory(
        title: 'Keamanan',
        icon: LucideIcons.lock,
        items: ['Fingerprint error', 'Face unlock error', 'FRP terkunci'],
      ),
      ChecklistCategory(
        title: 'Software',
        icon: LucideIcons.terminal,
        items: [
          'Bootloop',
          'Stuck logo',
          'Restart sendiri',
          'Lemot',
          'Hang',
          'Virus',
        ],
      ),
      ChecklistCategory(
        title: 'Storage',
        icon: LucideIcons.database,
        items: ['Memori penuh', 'Tidak terbaca', 'SD tidak terdeteksi'],
      ),
      ChecklistCategory(
        title: 'Suhu',
        icon: LucideIcons.thermometer,
        items: ['Panas berlebih', 'Overheat game'],
      ),
      ChecklistCategory(
        title: 'Air',
        icon: LucideIcons.droplets,
        items: ['Bekas air', 'Korosi', 'Oksidasi'],
      ),
      ChecklistCategory(
        title: 'Kerusakan Berat',
        icon: LucideIcons.alertTriangle,
        items: ['Konslet', 'Mati total', 'IC rusak', 'Pernah bongkar'],
      ),
    ];
  }

  static List<ChecklistCategory> getIphoneChecklist() {
    return [
      ChecklistCategory(
        title: 'Layar',
        icon: LucideIcons.smartphone,
        items: [
          'Layar retak / pecah',
          'Layar tidak respons (touch error)',
          'Ghost touch (gerak sendiri)',
          'Layar bergaris',
          'Layar blank (mati total)',
          'True Tone hilang',
          'Brightness tidak stabil',
        ],
      ),
      ChecklistCategory(
        title: 'Baterai',
        icon: LucideIcons.battery,
        items: [
          'Baterai boros',
          'Battery health < 80%',
          'HP mati mendadak',
          'Persentase tidak akurat',
          'Overheat',
        ],
      ),
      ChecklistCategory(
        title: 'Charging',
        icon: LucideIcons.zap,
        items: [
          'Tidak bisa charge',
          'Harus digoyang',
          'Tidak terdeteksi iTunes',
          'Charge sangat lama',
          'Accessory Not Supported',
        ],
      ),
      ChecklistCategory(
        title: 'Sinyal',
        icon: LucideIcons.signal,
        items: [
          'No Service',
          'Searching terus',
          'IMEI hilang',
          'Baseband error',
          'Tidak bisa telepon',
        ],
      ),
      ChecklistCategory(
        title: 'WiFi & Bluetooth',
        icon: LucideIcons.wifi,
        items: [
          'WiFi abu-abu',
          'Bluetooth tidak aktif',
          'Sinyal lemah',
          'Tidak bisa connect',
        ],
      ),
      ChecklistCategory(
        title: 'Audio',
        icon: LucideIcons.speaker,
        items: [
          'Speaker tidak bunyi',
          'Suara kecil',
          'Microphone mati',
          'Voice note tidak berfungsi',
          'Tidak ada suara saat telepon',
        ],
      ),
      ChecklistCategory(
        title: 'Kamera',
        icon: LucideIcons.camera,
        items: [
          'Kamera blur',
          'Tidak fokus',
          'Kamera goyang',
          'Kamera tidak bisa dibuka',
          'Flash tidak berfungsi',
        ],
      ),
      ChecklistCategory(
        title: 'Face ID / Touch ID',
        icon: LucideIcons.scanFace,
        items: [
          'Face ID tidak berfungsi',
          'Tidak bisa setup Face ID',
          'Face ID disable',
          'Touch ID tidak terbaca',
        ],
      ),
      ChecklistCategory(
        title: 'Air',
        icon: LucideIcons.droplets,
        items: [
          'Tidak mau nyala',
          'Layar berkedip',
          'Konslet',
          'Panas berlebih',
          'Kamera berembun',
          'Korosi pada mesin',
        ],
      ),
      ChecklistCategory(
        title: 'Software / iOS',
        icon: LucideIcons.terminal,
        items: [
          'Bootloop',
          'Stuck logo Apple',
          'Restart sendiri',
          'Lemot',
          'Error update',
        ],
      ),
      ChecklistCategory(
        title: 'Lock System',
        icon: LucideIcons.shieldAlert,
        items: ['iCloud terkunci', 'Lupa Apple ID', 'Disabled iPhone', 'FRP'],
      ),
      ChecklistCategory(
        title: 'Mesin (Advance)',
        icon: LucideIcons.cpu,
        items: [
          'IC Power rusak',
          'IC Charger rusak',
          'Audio IC',
          'IC Baseband',
          'CPU / NAND bermasalah',
        ],
      ),
      ChecklistCategory(
        title: 'Tombol',
        icon: LucideIcons.circleDot,
        items: [
          'Tombol power rusak',
          'Volume tidak berfungsi',
          'Silent switch tidak jalan',
          'Tombol macet',
        ],
      ),
      ChecklistCategory(
        title: 'Overheat',
        icon: LucideIcons.thermometer,
        items: ['Cepat panas', 'Panas saat charge', 'Panas saat dipakai ringan'],
      ),
    ];
  }

  static List<ChecklistCategory> getAndroidQC() {
    return [
      ChecklistCategory(
        title: 'QC Android',
        icon: LucideIcons.checkSquare,
        items: [
          'HP normal',
          'Tidak restart',
          'Tidak panas',
          'Charging normal',
          'Semua tombol normal',
          'Semua jaringan normal',
          'Kamera normal',
          'Audio normal',
          'Sensor normal',
        ],
      ),
      ChecklistCategory(
        title: 'Validasi Air',
        icon: LucideIcons.droplets,
        items: ['Tidak ada korosi', 'PCB aman', 'Mesin bersih'],
      ),
      ChecklistCategory(
        title: 'Test Final',
        icon: LucideIcons.activity,
        items: ['Tidak short', 'Stabil'],
      ),
    ];
  }

  static List<ChecklistCategory> getIphoneQC() {
    return [
      ChecklistCategory(
        title: 'QC iPhone',
        icon: LucideIcons.checkSquare,
        items: [
          'Sistem normal',
          'iCloud aman',
          'Face ID normal',
          'Touch ID normal',
          'True Tone aktif',
          'Battery stabil',
          'Sinyal normal',
        ],
      ),
      ChecklistCategory(
        title: 'Validasi Air',
        icon: LucideIcons.droplets,
        items: ['Tidak ada korosi', 'Mesin bersih'],
      ),
    ];
  }

  static List<ChecklistCategory> getLaptopChecklist() {
    return [
      ChecklistCategory(
        title: 'PILIHAN WINDOWS',
        icon: LucideIcons.monitor,
        items: ['Windows 7', 'Windows 10', 'Windows 11'],
      ),
      ChecklistCategory(
        title: 'Detail Windows',
        icon: LucideIcons.info,
        items: ['32 Bit', '64 Bit', 'Original', 'Non-Original'],
      ),
      ChecklistCategory(
        title: 'PARTISI & STORAGE',
        icon: LucideIcons.database,
        items: [
          'Format semua data',
          'Tanpa hapus data',
          'Bagi partisi (C / D)',
          'Upgrade SSD (jika ada)',
        ],
      ),
      ChecklistCategory(
        title: 'PAKET STANDAR (Rekomendasi Konter)',
        icon: LucideIcons.package,
        items: [
          'Browser (Chrome)',
          'Microsoft Office',
          'PDF Reader',
          'WinRAR',
          'VLC Media Player',
          'Antivirus',
        ],
      ),
      ChecklistCategory(
        title: 'PAKET REQUEST CUSTOMER',
        icon: LucideIcons.user,
        items: [
          'Aplikasi desain (Photoshop/CorelDraw)',
          'Aplikasi editing video',
          'Game',
          'Software akuntansi',
          'Aplikasi sekolah/kampus',
          'Lainnya',
        ],
      ),
      ChecklistCategory(
        title: 'DRIVER & FITUR',
        icon: LucideIcons.cpu,
        items: [
          'Semua driver terinstall',
          'WiFi normal',
          'Bluetooth normal',
          'Kamera normal',
          'Speaker normal',
        ],
      ),
      ChecklistCategory(
        title: 'OPTIMASI',
        icon: LucideIcons.zap,
        items: [
          'Windows update',
          'Aktivasi Windows',
          'Setting performa',
          'Startup ringan',
          'Clean junk file',
        ],
      ),
      ChecklistCategory(
        title: 'KEAMANAN & DATA',
        icon: LucideIcons.shieldCheck,
        items: [
          'Backup data dilakukan',
          'Data dikembalikan',
          'Tanpa backup (atas izin)',
        ],
      ),
      ChecklistCategory(
        title: 'FINAL CEK',
        icon: LucideIcons.checkCircle,
        items: ['Tidak ada error', 'Semua fungsi normal', 'Sudah siap pakai'],
      ),
    ];
  }

  static List<ChecklistCategory> getLaptopQC() {
    return [
      ChecklistCategory(
        title: 'QC Laptop',
        icon: LucideIcons.checkSquare,
        items: [
          'Semua driver terinstall',
          'WiFi normal',
          'Bluetooth normal',
          'Kamera normal',
          'Speaker normal',
          'Keyboard normal',
          'Touchpad normal',
        ],
      ),
      ChecklistCategory(
        title: 'Optimasi & Final',
        icon: LucideIcons.zap,
        items: [
          'Aktivasi Windows',
          'Clean junk file',
          'Tidak ada error',
          'Semua fungsi normal',
          'Sudah siap pakai',
        ],
      ),
    ];
  }
}
