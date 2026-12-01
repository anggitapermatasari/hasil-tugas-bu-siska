-- ============================================================
-- Database: db_presensi_siswa  (Sistem Presensi & Izin/Sakit Siswa)
-- Cara pakai: phpMyAdmin > Import > pilih file ini > Go
-- ============================================================

CREATE DATABASE IF NOT EXISTS db_presensi_siswa CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE db_presensi_siswa;

-- ---------- STRUKTUR TABEL ----------

CREATE TABLE IF NOT EXISTS kelas (
  id_kelas INT AUTO_INCREMENT PRIMARY KEY,
  nama_kelas VARCHAR(30) NOT NULL,
  jurusan VARCHAR(60) NOT NULL DEFAULT 'PPLG'
);

CREATE TABLE IF NOT EXISTS tahun_ajaran (
  id_tahun INT AUTO_INCREMENT PRIMARY KEY,
  nama_tahun VARCHAR(20) NOT NULL,
  status ENUM('Aktif','Tidak Aktif') DEFAULT 'Aktif'
);

CREATE TABLE IF NOT EXISTS users (
  id_user INT AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(100) NOT NULL,
  username VARCHAR(50) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  role ENUM('admin','wali_kelas','piket','siswa') NOT NULL DEFAULT 'siswa',
  id_kelas INT NULL,
  id_tahun INT NULL,
  FOREIGN KEY (id_kelas) REFERENCES kelas(id_kelas) ON DELETE SET NULL,
  FOREIGN KEY (id_tahun) REFERENCES tahun_ajaran(id_tahun) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS jadwal_pelajaran (
  id_jadwal INT AUTO_INCREMENT PRIMARY KEY,
  id_kelas INT NOT NULL,
  hari ENUM('Senin','Selasa','Rabu','Kamis','Jumat','Sabtu') NOT NULL,
  mata_pelajaran VARCHAR(100) NOT NULL,
  jam_mulai TIME NOT NULL,
  jam_selesai TIME NOT NULL,
  FOREIGN KEY (id_kelas) REFERENCES kelas(id_kelas) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS pengajuan_izin (
  id_izin INT AUTO_INCREMENT PRIMARY KEY,
  id_user INT NOT NULL,
  tanggal_mulai DATE NOT NULL,
  tanggal_selesai DATE NOT NULL,
  jenis ENUM('Izin','Sakit') NOT NULL,
  alasan TEXT NOT NULL,
  bukti_file VARCHAR(255) NULL,
  status ENUM('Menunggu','Disetujui','Ditolak') DEFAULT 'Menunggu',
  disetujui_oleh INT NULL,
  dibuat_pada TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_user) REFERENCES users(id_user) ON DELETE CASCADE,
  FOREIGN KEY (disetujui_oleh) REFERENCES users(id_user) ON DELETE SET NULL
);

CREATE TABLE IF NOT EXISTS presensi (
  id_presensi INT AUTO_INCREMENT PRIMARY KEY,
  id_user INT NOT NULL,
  id_jadwal INT NULL,
  tanggal DATE NOT NULL,
  status ENUM('Hadir','Izin','Sakit','Alpa') NOT NULL DEFAULT 'Hadir',
  keterangan VARCHAR(255) NULL,
  dicatat_oleh INT NULL,
  dibuat_pada TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY unik_presensi (id_user, id_jadwal, tanggal),
  FOREIGN KEY (id_user) REFERENCES users(id_user) ON DELETE CASCADE,
  FOREIGN KEY (id_jadwal) REFERENCES jadwal_pelajaran(id_jadwal) ON DELETE SET NULL,
  FOREIGN KEY (dicatat_oleh) REFERENCES users(id_user) ON DELETE SET NULL
);

-- ---------- DATA AWAL ----------

INSERT INTO kelas (id_kelas, nama_kelas, jurusan) VALUES
  (1,'XI PPLG 1','PPLG'),
  (2,'XI PPLG 2','PPLG');

INSERT INTO tahun_ajaran (id_tahun, nama_tahun, status) VALUES
  (1,'2026/2027','Aktif');

INSERT INTO jadwal_pelajaran (id_kelas, hari, mata_pelajaran, jam_mulai, jam_selesai) VALUES
  (1,'Senin','Pemrograman Web','07:00:00','08:30:00'),
  (1,'Senin','Basis Data','08:30:00','10:00:00');

-- ---------- AKUN CONTOH (password sudah di-hash bcrypt) ----------
-- admin   / Admin123!
-- wali1   / Wali123!
-- piket1  / Piket123!
-- siswa1, siswa2, siswa3 / Siswa123!
-- Ganti semua password ini sebelum dipakai sungguhan.

INSERT INTO users (id_user, nama, username, password, role, id_kelas, id_tahun) VALUES
  (1,'Administrator','admin','$2b$10$4e0LeLQH/BSZKVuIeYGrluDjO1yaNS80VIr0m96EyDR.lLh.jGI02','admin',NULL,1),
  (2,'Wali Kelas XI PPLG 1','wali1','$2b$10$u5HjstXzJuJ9K52R6QK7CuNPYPkGdv6OengNlZFpceLxU88rDl6aS','wali_kelas',1,1),
  (3,'Petugas Piket','piket1','$2b$10$CfxIFWTm2TVTXRkRNwbQMes7UmCehTmsyofU4bpJI20ldt4WmL9L.','piket',NULL,1),
  (4,'Siswa Contoh 1','siswa1','$2b$10$Do9PuV8yfaqTFYZaTcR9g.qfsvHA6Nqlf.dvVw2ehpDw5ugkXgK1K','siswa',1,1),
  (5,'Siswa Contoh 2','siswa2','$2b$10$Do9PuV8yfaqTFYZaTcR9g.qfsvHA6Nqlf.dvVw2ehpDw5ugkXgK1K','siswa',1,1),
  (6,'Siswa Contoh 3','siswa3','$2b$10$Do9PuV8yfaqTFYZaTcR9g.qfsvHA6Nqlf.dvVw2ehpDw5ugkXgK1K','siswa',2,1);
