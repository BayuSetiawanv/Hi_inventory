# 📦 Honoris Inventory App

Aplikasi inventory management untuk PT. Honoris Industry yang dibangun dengan Flutter.

## 🏗️ Struktur Project

```
lib/
├── main.dart                 # Entry point aplikasi
├── models/                   # Data models
│   ├── product.dart         # Model untuk produk/barang
│   └── transaction.dart     # Model untuk transaksi masuk/keluar
├── pages/                   # Halaman-halaman aplikasi
│   ├── home_page.dart      # Halaman dashboard utama
│   ├── pemasukan_barang_page.dart  # Halaman pemasukan barang
│   ├── pengeluaran_barang_page.dart # Halaman pengeluaran barang
│   ├── laporan_wip_page.dart       # Halaman laporan WIP
│   └── stock_opname_page.dart      # Halaman stock opname
├── services/                # Services untuk database dan API
│   └── database_service.dart        # Service untuk operasi database
└── widgets/                 # Reusable widgets
    └── form_fields.dart    # Custom form fields
```

## 🎯 Fitur Utama

### 🏠 **Dashboard**
- Overview statistik inventory
- Total produk, stok rendah, transaksi hari ini
- Quick access ke fitur utama

### 📊 **Pemasukan Barang**
- Filter berdasarkan tanggal, jenis dokumen, nomor BC
- Tabel data pemasukan dengan pagination
- Export ke Excel
- Form input pemasukan barang baru

### 📈 **Pengeluaran Barang**
- Filter berdasarkan tanggal, jenis keluar, nomor dokumen
- Tabel data pengeluaran
- Export ke Excel
- Form input pengeluaran barang

### 📋 **Laporan WIP (Work in Progress)**
- Monitoring produk yang sedang dalam proses
- Status tracking (In Progress, Pending, Complete)
- Search dan filter WIP

### 🔍 **Stock Opname**
- Pengecekan stok fisik vs sistem
- Barcode scanning (ready to implement)
- Laporan selisih stok
- History stock opname

## 🛠️ Setup Database

### 📝 **TODO: Implementasi Database**

File `services/database_service.dart` sudah disiapkan dengan struktur methods yang diperlukan. Anda tinggal mengganti placeholder dengan implementasi database sebenarnya:

#### **Option 1: SQLite (Local Database)**
```dart
// Tambahkan dependency di pubspec.yaml:
// sqflite: ^2.3.0
// path: ^1.8.3

// Implement di database_service.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
```

#### **Option 2: MySQL/PostgreSQL**
```dart
// Tambahkan dependency:
// mysql1: ^0.20.0
// atau postgres: ^2.6.2
```

#### **Option 3: Firebase**
```dart
// Tambahkan dependency:
// cloud_firestore: ^4.9.1
// firebase_core: ^2.15.1
```

## 🚀 Cara Menjalankan

1. **Clone repository**
   ```bash
   git clone [repository-url]
   cd honoris_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Setup database** (pilih salah satu option di atas)

4. **Jalankan aplikasi**
   ```bash
   flutter run
   ```

## 🔗 Database Schema (Recommended)

### **Table: products**
```sql
CREATE TABLE products (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    kode_barang VARCHAR(50) UNIQUE NOT NULL,
    nama_barang VARCHAR(255) NOT NULL,
    kategori VARCHAR(100),
    stok_awal INTEGER DEFAULT 0,
    stok_saat_ini INTEGER DEFAULT 0,
    harga_satuan DECIMAL(15,2) DEFAULT 0,
    satuan VARCHAR(20),
    stok_minimum INTEGER DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
```

### **Table: pemasukan_barang**
```sql
CREATE TABLE pemasukan_barang (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    jenis_doc VARCHAR(50),
    no_bc VARCHAR(100),
    tanggal_bc DATE,
    kode_barang VARCHAR(50),
    nama_barang VARCHAR(255),
    jumlah INTEGER,
    nilai_barang DECIMAL(15,2),
    supplier VARCHAR(255),
    keterangan TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
```

### **Table: pengeluaran_barang**
```sql
CREATE TABLE pengeluaran_barang (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    jenis_keluar VARCHAR(50),
    no_dokumen VARCHAR(100),
    tanggal DATE,
    kode_barang VARCHAR(50),
    nama_barang VARCHAR(255),
    jumlah INTEGER,
    tujuan VARCHAR(255),
    keterangan TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
```

## 📱 Screenshots

- [Tambahkan screenshots aplikasi di sini]

## 🔧 Kustomisasi

### **Menambah Halaman Baru**
1. Buat file di folder `pages/`
2. Import di `main.dart`
3. Tambahkan case baru di `_buildMainContent()`

### **Menambah Model Data**
1. Buat file di folder `models/`
2. Tambahkan methods di `database_service.dart`

### **Styling & Theme**
- Edit `ThemeData` di `main.dart`
- Customize colors, fonts, dll

## 📞 Support

Untuk pertanyaan atau bantuan:
- Email: [your-email]
- Phone: [your-phone]

## 📄 License

MIT License - silakan gunakan dan modifikasi sesuai kebutuhan.

---

**PT. HONORIS INDUSTRY**
*"SEMUA YANG TIDAK MUNGKIN, AKAN MENJADI MUNGKIN..."*
