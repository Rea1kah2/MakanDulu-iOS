# Catatan Submission 2 — MakanDulu v2 (Menjadi iOS Developer Expert)

Halo Tim Reviewer Dicoding! Terima kasih atas review dan saran yang sangat membantu pada Submission 1. Berikut adalah pengembangan **MakanDulu v2** untuk Submission 2 yang telah menuntaskan **seluruh 7 poin feedback reviewer**, menerapkan **Modularization 8 Modul (Hybrid SPM + Generic Protocol)**, **GitHub Actions CI**, **Localization ID/EN**, serta **4 fitur baru v2**.

---

## Tautan Penting untuk Reviewer
- **Repository Utama (Aplikasi + CI)**: https://github.com/Rea1kah2/MakanDulu-iOS
- **Link Continuous Integration (GitHub Actions)**: https://github.com/Rea1kah2/MakanDulu-iOS/actions
- **Repository Modul Core (Published Remote SPM `1.0.0`)**: https://github.com/Rea1kah2/MakanDuluCore
- **CI Modul Core**: https://github.com/Rea1kah2/MakanDuluCore/actions

> Catatan: Salinan lokal `MakanDuluCore` sudah dihapus sepenuhnya; proyek meng-consume `https://github.com/Rea1kah2/MakanDuluCore.git` versi exact `1.0.0` melalui Swift Package Manager.

---

## Tujuh Perbaikan dari Feedback Reviewer Submission 1

| # | Feedback Reviewer | Perbaikan di Submission 2 | Lokasi File & Uji Regresi |
| :-: | :--- | :--- | :--- |
| 1 | Retain cycle `assign(to:on: self)` pada `DetailViewModel`, `AboutViewModel`, dan `FavoriteViewModel` | Diganti ke `assign(to: &$property)` (varian non-retaining iOS 14+) termasuk di `SearchViewModel` | `Modules/{Detail,Favorite,About,Search}/Sources/.../*ViewModel.swift` + weak-self deallocation tests (`XCTAssertNil(weakVM)`) |
| 2 | `.urlQueryAllowed` tidak meng-encode `&` di `APIEndpoints.swift` | Menggunakan `URLQueryBuilder` berbasis `URLComponents` dengan strict RFC 3986 percent-encoding (`&` -> `%26`, `+`, `#`, `?`, `=`) | `MakanDuluCore/.../URLQueryBuilder.swift`, `Modules/Restaurant/.../APIEndpoints.swift` + unit test `"Mie & Kopi"` |
| 3 | `performImmediateSearch` berjalan di luar `switchToLatest` | Menyatukan `retryTrigger: PassthroughSubject<Void, Never>` ke `Publishers.Merge(typedQueries, retryQueries)` -> `.switchToLatest()` | `Modules/Search/.../SearchViewModel.swift` + stale-retry cancellation test |
| 4 | Duplikasi blok `tryMap` di 4 request `RemoteDataSource` | Diekstrak menjadi satu fungsi generik `executeRequest<Response: Decodable & APIResponseProtocol, Output>(...)` | `Modules/Restaurant/.../RemoteDataSource.swift` + `RemoteDataSourceTests` (`StubURLProtocol`) |
| 5 | Profil default ditulis dua kali di `UserProfileModel` dan `ProfileLocalDataSource` | Satu sumber tunggal `UserProfileModel.defaultProfile`; `ProfileLocalDataSource` mengembalikan `UserProfileStorageDTO?` dan `ProfileRepository` fallback ke default | `Modules/Restaurant/.../ProfileLocalDataSource.swift` & `RestaurantRepositories.swift` |
| 6 | URL gambar API disusun di Domain Layer | Seluruh host/URL API dihapus dari `RestaurantModel` & `RestaurantDetailModel`; `URL?` gambar dibangun murni di Data Layer (`APIEndpoints` + `RestaurantMapper`) | `Modules/Restaurant/Sources/RestaurantModule/Data/Mapper/RestaurantMapper.swift` |
| 7 | Warning SwiftLint 0.65.0 `static_over_final_class` di Core Data entities | Mengganti `@nonobjc class func fetchRequest()` menjadi `@nonobjc public static func fetchRequest()` pada `CachedRestaurantEntity` dan `FavoriteRestaurantEntity` | `Modules/Restaurant/.../Data/Local/*Entity.swift` + verified di GitHub Actions SwiftLint terbaru |

---

## Pemenuhan Kriteria Wajib Submission 2

1. **Continuous Integration (GitHub Actions)** — `.github/workflows/ci.yml`
   - Terdiri dari 3 job: `Code Style (SwiftLint)`, `Security & Architecture Audit`, dan `Build, XCTest & Code Coverage` (`xcodebuild test -enableCodeCoverage YES` + tabel ringkasan `xcrun xccov` di Job Summary).
   - Badge status CI juga terpasang di `README.md`.
2. **Modularization (8 Modul — Hybrid SPM)**
   - **Remote GitHub SPM**: `MakanDuluCore` (`1.0.0`, pure Swift `Foundation` + `Combine`, bebas `.h` dan `.docc`).
   - **Local Swift Packages (`Modules/`, bebas `.h` dan `.docc`)**:
     - `MakanDuluCommon` (Localization `id.lproj`/`en.lproj` via `Bundle.module` + Warm Culinary HIG UI + `Kingfisher 7.9.1`)
     - `RestaurantModule` (Domain murni + Data Layer + Core Data + `Alamofire 5.6.4`)
     - `HomeFeature`, `SearchFeature`, `DetailFeature`, `FavoriteFeature`, `AboutFeature`
   - **Main App**: `MakanDulu` (`Swinject 2.8.4` Composition Root di `Core/DI/Injection.swift`, shared scheme di `xcshareddata/xcschemes/MakanDulu.xcscheme`).
3. **Mempertahankan Seluruh Syarat Submission 1**
   - Halaman Utama (`Home`), `Search`, `Detail`, `Favorite`, dan `About` (foto asli **M. Ariel Afriza** dari `Assets.xcassets/ProfilePhoto.imageset`).
   - Clean Architecture, Dependency Injection (Swinject), dan Reactive Programming (Combine) terjaga penuh.
4. **Perubahan Rancangan Lo-Fi Wireframe v2**
   - Tersedia di `Wireframe/MakanDulu-LoFi-Wireframe-v2.png` dan `Wireframe/MakanDulu-LoFi-Wireframe-v2.pdf`, menandai seluruh 4 fitur baru `[NEW v2]` dan 7 perbaikan feedback reviewer.

---

## Saran Bintang 5 yang Diterapkan (8/8 Saran)

1. **Tampilan Menarik Sesuai Apple iOS HIG** — *Warm Culinary HIG* (aksen Terracotta `#D9532F` / `#EB6A45`), Light & Dark Mode adaptif, tap target `>= 44pt`, Shimmer skeleton, Empty & Error states, aksesibilitas VoiceOver & Reduce Motion.
2. **Fitur Tambahan Baru v2**
   - **Filter Rating Minimal (`Semua` / `4.0+` / `4.5+`)** di Home (`CombineLatest4` bersama Filter Kota & Sortir).
   - **Riwayat Pencarian Terakhir (*Recent Searches*)** persisten di `UserDefaults` dengan deduplikasi & tombol Hapus di tab Search.
   - **Bagikan Restoran (`ShareLink`)** native iOS 16 di Navigation Bar halaman Detail.
   - **Pengaturan Bahasa In-App (`Indonesia ↔ English`)** secara langsung di tab About.
3. **Pendekatan Generic Protocol dalam Modularization** — `DataSource`, `LocaleDataSource`, `Repository`, `Mapper`, `DomainMapper`, `UseCase`, `Interactor<Request, Response, Repo>`, dan `AnyUseCase` di `MakanDuluCore`.
4. **Localization dalam Modul Common** — `id.lproj` & `en.lproj` (`Localizable.strings` via `Bundle.module`) + `LanguageManager` di `MakanDuluCommon`.
5. **Pengujian TDD dengan XCTest di Setiap Modul** — `MakanDuluCoreTests` (9), `MakanDuluCommonTests` (3), `RestaurantModuleTests` (9), `HomeFeatureTests` (2), `SearchFeatureTests` (2), `DetailFeatureTests` (2), `FavoriteFeatureTests` (2), `AboutFeatureTests` (2), dan `MakanDuluTests` (2) — total: **33 tests across 9 suites, 0 failures**.
6. **CI dengan Analisis Tambahan** — SwiftLint strict (`0.65+`), Static Security & Vulnerability Scan (hardcoded secret, insecure HTTP, `as!`/`try!`, `.h`/`.docc`, integritas `Package.resolved`), dan Code Coverage (`xcrun xccov` — lokal: `MakanDulu.app` **90.52%**, `MakanDuluCore` **80.36%**, `MakanDuluTests.xctest` **100%**).
7. **SwiftLint Linter** — `.swiftlint.yml` ketat dengan **0 violations & 0 warnings**.
8. **Gambar Hubungan Antar Modul** — `Architecture/MakanDulu-Module-Diagram.png` dan `Architecture/MakanDulu-Module-Diagram.pdf` (dan di-embed pada `README.md`).

---

## Struktur Folder Submission 2
```
MakanDulu-Submission-2/
├── .github/workflows/ci.yml
├── .swiftlint.yml
├── README.md
├── SUBMISSION_NOTES.md
├── Architecture/
│   ├── MakanDulu-Module-Diagram.png
│   └── MakanDulu-Module-Diagram.pdf
├── Wireframe/
│   ├── MakanDulu-LoFi-Wireframe-v2.png
│   └── MakanDulu-LoFi-Wireframe-v2.pdf
├── MakanDulu.xcodeproj/
├── MakanDulu/
├── MakanDuluTests/
└── Modules/
    ├── Common/
    ├── Restaurant/
    ├── Home/
    ├── Search/
    ├── Detail/
    ├── Favorite/
    └── About/
```
