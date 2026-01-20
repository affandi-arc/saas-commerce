
# Rust E-Commerce Backend (SaaS Ready)

Proyek ini adalah backend layanan E-Commerce B2C yang dikhususkan untuk brand pakaian (clothing), jaket, dan aksesoris. Dibangun menggunakan bahasa pemrograman Rust dengan pendekatan **Clean Architecture**, sistem ini dirancang untuk performa tinggi, keamanan tipe data (type-safety), dan fleksibilitas infrastruktur (database agnostic).

Aplikasi ini dioptimalkan untuk berjalan di lingkungan **Serverless (Vercel)** namun tetap dapat di-deploy sebagai layanan mandiri (VPS/Docker).

## Teknologi yang Digunakan

* **Bahasa Utama:** Rust (Edition 2021)
* **Web Framework:** Axum (atau vercel_runtime untuk serverless)
* **Database:** PostgreSQL (via Supabase)
* **Authentication:** Supabase Auth (Stateless JWT Verification)
* **Payment Gateway:** Midtrans (Snap API)
* **Serialization:** Serde (JSON Handling)
* **Deployment:** Vercel Serverless Functions

## Arsitektur Sistem

Proyek ini menerapkan **Repository Pattern** dan **Dependency Injection** menggunakan Rust Traits. Hal ini memungkinkan logika bisnis terisolasi dari detail implementasi infrastruktur.

### Struktur Layer

1. **Domain Layer:** Berisi entitas bisnis (Product, Order, Variant) dan definisi Trait (Interface). Layer ini tidak memiliki ketergantungan pada library eksternal.
2. **Service Layer:** Berisi logika bisnis utama (Use Cases), seperti proses checkout dan validasi stok.
3. **Infrastructure Layer:** Implementasi konkret dari Trait, seperti koneksi ke Supabase, panggilan API ke Midtrans, dll.

Tujuan desain ini adalah agar database atau penyedia layanan pihak ketiga dapat diganti dengan mudah tanpa mengubah kode logika bisnis utama.

## Struktur Database

Menggunakan PostgreSQL dengan fitur JSONB untuk fleksibilitas varian produk (ukuran dan warna).

### Tabel: Categories

Menyimpan pengelompokan produk.

| Kolom | Tipe Data | Deskripsi |
| :--- | :--- | :--- |
| `id` | UUID (PK) | ID Unik Kategori |
| `name` | TEXT | Nama Kategori (contoh: Jackets) |
| `slug` | TEXT | URL Friendly (contoh: jackets) |

### Tabel: Products

Menyimpan data produk utama.

| Kolom | Tipe Data | Deskripsi |
| :--- | :--- | :--- |
| `id` | UUID (PK) | ID Unik Produk |
| `category_id` | UUID (FK) | Relasi ke tabel Categories |
| `name` | TEXT | Nama Produk |
| `slug` | TEXT | URL Friendly |
| `base_price` | NUMERIC | Harga dasar produk |
| `variants` | JSONB | Array varian stok & atribut |

**Struktur JSONB `variants`:**

```json
[
  {
    "sku": "JKT-BLK-M",
    "detail": "Fit body",
    "size": "M",
    "color": "Black",
    "stock": 10
  }
]
```

### Tabel: Orders

Menyimpan data transaksi.

| Kolom | Tipe Data | Deskripsi |
| :--- | :--- | :--- |
| `id` | UUID (PK) | ID Order |
| `user_id` | UUID | ID User dari Supabase Auth |
| `total_amount` | NUMERIC | Total pembayaran |
| `status` | VARCHAR | PENDING, PAID, CANCELLED |
| `snap_token` | TEXT | Token transaksi Midtrans |

## Spesifikasi API

Base URL: `/api/v1`

### Authentication

Menggunakan Bearer Token (JWT) yang didapatkan dari Supabase Auth di sisi klien.

### Endpoints

#### 1. Produk & Kategori (Public)

* `GET /categories` - Mengambil daftar kategori.
* `GET /products` - Mengambil daftar produk (mendukung filter `category`, `search`, `sort`).
* `GET /products/:slug` - Mengambil detail produk beserta varian.

#### 2. Manajemen Produk (Admin)

* `POST /products` - Menambah produk baru.
* `PUT /products/:id/stock` - Memperbarui stok varian.

#### 3. Transaksi (Authenticated)

* `POST /cart` - Menambah item ke keranjang (disimpan di DB).
* `POST /checkout` - Memproses pesanan dan menghasilkan **Snap Token** Midtrans.
* `GET /orders/me` - Melihat riwayat pesanan user.

#### 4. Webhooks (Callback)

* `POST /webhooks/midtrans` - Menangani notifikasi status pembayaran HTTP dari Midtrans.
    * **Logika:** Memvalidasi *Signature Key* (SHA512), memperbarui status order secara real-time, dan memicu penyesuaian stok otomatis (commit/rollback) berdasarkan keberhasilan pembayaran.

## Instalasi & Menjalankan Lokal

### Prasyarat

* Rust & Cargo terinstal.
* Akun Supabase (untuk Database & Auth).
* Akun Midtrans (Sandbox/Production).

### Langkah-langkah

1. **Clone Repository**
   ```bash
   git clone [https://github.com/username/project-name.git](https://github.com/username/project-name.git)
   cd project-name
   ```

2. **Konfigurasi Environment**
   Salin file `.env.example` menjadi `.env` dan isi variabel yang diperlukan:
   ```env
   DATABASE_URL=postgres://user:pass@db.supabase.co:5432/postgres
   SUPABASE_URL=[https://xyz.supabase.co](https://xyz.supabase.co)
   SUPABASE_ANON_KEY=ey...
   MIDTRANS_SERVER_KEY=SB-Mid-server-...
   MIDTRANS_IS_PRODUCTION=false
   ```

3. **Setup Database**
   Jalankan script SQL yang tersedia di folder `migrations/` pada Query Editor Supabase untuk membuat tabel dan indeks yang diperlukan.

4. **Menjalankan Server**
   ```bash
   cargo run
   ```
   Server akan berjalan di `http://localhost:3000`.

## Deployment (Vercel)

Proyek ini dikonfigurasi untuk Vercel menggunakan `vercel_runtime`.

1. Pastikan file `vercel.json` sudah tersedia di root direktori.
2. Install Vercel CLI: `npm i -g vercel`.
3. Login ke Vercel: `vercel login`.
4. Deploy proyek:
   ```bash
   vercel
   ```

## Lisensi

Proyek ini dilisensikan di bawah MIT License.
