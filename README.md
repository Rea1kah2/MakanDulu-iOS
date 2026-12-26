# MakanDulu v2 (iOS Developer Expert Capstone)

[![MakanDulu iOS CI](https://github.com/Rea1kah2/MakanDulu-iOS/actions/workflows/ci.yml/badge.svg)](https://github.com/Rea1kah2/MakanDulu-iOS/actions/workflows/ci.yml)
[![MakanDuluCore](https://img.shields.io/badge/MakanDuluCore-v1.0.0-orange.svg)](https://github.com/Rea1kah2/MakanDuluCore)
![Platform](https://img.shields.io/badge/iOS-16.0+-blue.svg)
![Swift](https://img.shields.io/badge/Swift-5.7+-orange.svg)

Aplikasi iOS native **MakanDulu v2** untuk eksplorasi & ulasan restoran Indonesia menggunakan [Dicoding Restaurant API](https://restaurant-api.dicoding.dev). Dibangun dengan **8-Modul Hybrid Swift Package Manager**, **Generic Clean Architecture Protocols**, **Combine**, **Swinject DI**, **Alamofire**, **Core Data**, **Kingfisher**, dan **GitHub Actions CI**.

---

## Arsitektur Modular (8 Modul)

![Module Dependency Diagram](Architecture/MakanDulu-Module-Diagram.png)

- **Remote GitHub SPM**: [`MakanDuluCore`](https://github.com/Rea1kah2/MakanDuluCore) (`exact: 1.0.0` — salinan lokal dihapus setelah publish)
- **Shared Local SPMs (`Modules/`)**: `MakanDuluCommon` (Localization ID/EN via `Bundle.module` + Warm Culinary HIG UI), `RestaurantModule` (Domain murni tanpa API URL + generic `RemoteDataSource` + Core Data + `URLComponents` + mapper)
- **Feature Local SPMs (`Modules/`)**: `HomeFeature`, `SearchFeature`, `DetailFeature`, `FavoriteFeature`, `AboutFeature`

## Fitur Baru v2
1. **Filter Rating Minimal (`Semua` / `4.0+` / `4.5+`)** di Home terhubung reaktif via `CombineLatest4`.
2. **Riwayat Pencarian Terakhir (*Recent Searches*)** persisten dengan deduplikasi & tombol Hapus di Search.
3. **Bagikan Restoran (`ShareLink`)** native iOS 16 di halaman Detail.
4. **Localization Penuh (`Indonesia ↔ English`)** di `MakanDuluCommon` dengan **switch bahasa langsung di tab About**.

## 7 Perbaikan dari Feedback Reviewer Submission 1
1. Menghilangkan retain cycle `assign(to:on: self)` -> `assign(to: &$property)` di `DetailViewModel`, `FavoriteViewModel`, `AboutViewModel`, dan `SearchViewModel` (diuji dengan weak-self deallocation tests).
2. Encoding query pencarian karakter khusus (`&` -> `%26`) memakai `URLComponents` via `MakanDuluCore.URLQueryBuilder`.
3. Menyatukan tombol *Coba Lagi* pada Search ke pipeline utama `Publishers.Merge` -> `.switchToLatest()`.
4. Mengekstrak penanganan response berulang di `RemoteDataSource` ke satu fungsi generik `executeRequest`.
5. Satu sumber tunggal profil default (`UserProfileModel.defaultProfile`); storage mengembalikan `DTO?`.
6. Memindahkan penyusunan URL gambar API dari Domain Layer ke Data Layer (`APIEndpoints` + `RestaurantMapper`).
7. Mengganti `class func fetchRequest()` menjadi `static func fetchRequest()` pada entity Core Data (bebas warning `static_over_final_class` SwiftLint `0.65+`).

## Wireframe v2
Lihat [Wireframe/MakanDulu-LoFi-Wireframe-v2.png](Wireframe/MakanDulu-LoFi-Wireframe-v2.png) dan [Wireframe/MakanDulu-LoFi-Wireframe-v2.pdf](Wireframe/MakanDulu-LoFi-Wireframe-v2.pdf).

## Menjalankan Proyek
1. Buka `MakanDulu.xcodeproj` di Xcode 14.2 atau lebih baru.
2. Tunggu Swift Package Manager mengunduh `MakanDuluCore 1.0.0`, `Alamofire 5.6.4`, `Kingfisher 7.9.1`, dan `Swinject 2.8.4`.
3. Jalankan scheme `MakanDulu` (`Cmd+R`) atau suite pengujian (`Cmd+U`).
