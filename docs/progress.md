# SPTM Proje İlerleme ve Manuel Test Takibi

Bu dosya, **Smart Personal Task Manager (SPTM)** projesinin faz bazlı ilerleyişini, tamamlanan PR/test kilometre taşlarını, RAD/SDD gereksinim kapsamını ve her faz sonunda yapılacak **manuel test** adımlarını özetler.

> Teknik alt görev detayları için [docs/roadmap.md](roadmap.md) dosyasına bakın.

---

## 1. Faz Özeti

| Faz | Başlık | Kapsam / Gereksinimler | Durum | PR / Test Özeti | Manuel Test |
|---|---|---|---|---|---|
| **Phase 0** | Monorepo & Tooling Bootstrap | Flutter 3.50 (SQLCipher 4, kapalı 3 katman) + Spring Boot 3.4 (Java 21, PostgreSQL, Flyway) | **Tamamlandı** | PR #1 merged · Client 2 + Server 5 test | N/A (iskelet) |
| **Phase 1** | Core Offline-First MVP | Encrypted `LocalStorage` + `ChangeLog`, `MissionManagement` (FR-1), `TaskManagement` (FR-2), `Prioritization` (FR-3), 5 temel ekran | **Tamamlandı** | PR #2 merged · Client **191/191** test, `analyze` 0 hata | [ ] Bekliyor (Windows C++ kurulumu sonrası) |
| **Phase 2** | GTD Workflow, Progress & Weekly Review | `GTDWorkflow` (FR-4), `ProgressTracking` & Raporlar (FR-6, FR-7), `WeeklyReview` (FR-8) | **Tamamlandı** | PR #3 hazır · Client **287/287** test, `analyze` 0 hata | [ ] Bekliyor |
| **Phase 3** | Sync Server, Auth & Multi-Device Sync | Flyway şeması, AES-256-GCM kolon şifreleme, JWT/Argon2id/OIDC (FR-9), Push/Pull & çakışma çözümü (DG-4) | **Tamamlandı** | PR #4 hazır · Client **370** + Server **122** = **492** test | [ ] Bekliyor |
| **Phase 4** | Calendar Integration, Reminders & Accessibility | `CalendarIntegration` (FR-5), yerel hatırlatıcılar (FR-8, FR-10), sesli giriş & erişilebilirlik (DG-7) | **Sıradaki** | — | [ ] Bekliyor |
| **Phase 5** | Verification, Performance & Demo | 5.000 görev performans testi (DG-3), `/arch-check`, uçtan uca demo senaryoları | **Beklemede** | — | [ ] Bekliyor |

---

## 2. Gereksinim Kapsama Durumu (RAD v1.1 + SDD v1.1)

| Gereksinim | Use Case | Durum | Hedef Faz |
|---|---|---|---|
| **FR-1** Mission Statement + sürüm geçmişi + Focus Areas | UC-1 | **Tamamlandı** | Phase 1 |
| **FR-2** Görev CRUD, XOR bağlantısı, Subtask, Checklist, Arşiv | UC-2 | **Tamamlandı** | Phase 1 |
| **FR-3** Covey 4-Kadran Matrisi & Öneri–Onay akışı | UC-3 | **Tamamlandı** | Phase 1 |
| **FR-4** GTD Inbox, Contexts, Next Actions | UC-4 | **Tamamlandı** | Phase 2 |
| **FR-5** Çift yönlü takvim senkronizasyonu & Randevudan görev | UC-5 | **Sıradaki** | Phase 4 |
| **FR-6** Görev durumu, süre kaydı (`TimeSpentEntry`) & İlerleme | UC-6 | **Tamamlandı** | Phase 2 |
| **FR-7** Arşiv & Görsel raporlar (Gün/Hafta/Ay) | UC-6 | **Tamamlandı** | Phase 1 & 2 |
| **FR-8** Rehberli Haftalık Gözden Geçirme (`WeeklyReview`) | UC-7 | **Tamamlandı** | Phase 2 |
| **FR-9** Kimlik doğrulama, RBAC & çoklu cihaz senkronizasyonu | Boundary | **Tamamlandı** | Phase 3 |
| **FR-10** Yaklaşan teslim tarihi hatırlatıcıları | — | **Sıradaki** | Phase 4 |

---

## 3. Uygulamayı Windows'ta Manuel Çalıştırma Ön Koşulu

Gerçek masaüstü uygulamasını (`flutter run -d windows`) açıp tıklayarak test edebilmek için tek seferlik şu iki ayar gerekir:

1. **Visual Studio Installer** üzerinden **"Desktop development with C++"** (C++ ile Masaüstü Geliştirme) iş yükünü kurun (Visual Studio Community veya Build Tools).
2. Windows **Geliştirici Modu (Developer Mode)** ayarını açın:
   ```powershell
   start ms-settings:developers
   ```
3. Yeni bir terminalde doğrulayın:
   ```powershell
   flutter doctor
   ```
   `[✓] Visual Studio - develop Windows apps` yeşil göründüğünde uygulamayı şu komutla başlatabilirsiniz:
   ```powershell
   cd client
   flutter run -d windows
   ```

---

## 4. Faz Bazlı Manuel Test Kontrol Listeleri

### Phase 1 — Core Offline-First MVP (Çalıştırılabilir!)
`cd client` → `flutter run -d windows` ile uygulamayı açıp şu akışı doğrulayın:

- [ ] **1. İlk Açılış & Mission Statement (UC-1):** Dashboard'da rehberli yönlendirme kartını gör → `Mission Statement` ekranına geç → boş metinle kaydetmeyi dene (uyarı vermeli) → v1 metni kaydet → düzenleyip v2 kaydet → `Version history` içinden v1'i salt-okunur görüntüle.
- [ ] **2. Focus Areas & Silme Koruması (UC-1 4a):** `Academic Success` ve `Health` Focus Area'larını ekle → birini yeniden adlandır → henüz görevi olmayan birini silmeyi dene (başarılı olmalı).
- [ ] **3. Görev Oluşturma & Doğrulama (UC-2 5a):** `+ New Task` tıkla → başlık ve bağlantı seçmeden kaydetmeye çalış (her iki eksik alan vurgulanmalı) → başlık, `High` öncelik, yarın için teslim tarihi ve `Academic Success` bağlantısıyla kaydet.
- [ ] **4. Covey Önerisi & Matris (UC-3):** Kayıt sonrası çıkan `ClassificationSuggestion` penceresinde **Q1** önerisini gör ve kabul et → `Covey View` ekranında görevin Q1'de göründüğünü doğrula → ikinci bir görev oluşturup öneriyi `Skip` et, bu görevin `Task List`'te görünüp `Covey View`'da görünmediğini doğrula.
- [ ] **5. Sürükle-Bırak, Subtask & Checklist:** `Covey View`'da göreve tıkla (yan panelde detaylar açılmalı), başka kadrana sürükle veya `Move to quadrant` ile taşı → görev detayından subtask ve checklist maddeleri ekleyip işaretle.
- [ ] **6. Durum Makinesi, Aktif Görev Engeli & Arşiv:** `Academic Success` altında aktif görev varken `Mission Statement` ekranında bu Focus Area'yı silmeye çalış (engellenmeli ve uyarı vermeli) → görevi `In Progress` → `Completed` → `Archive` yap → arşivli görevin `Show Archived` ile yalnızca salt-okunur açıldığını doğrula.
- [ ] **7. Yeniden Başlatma & Şifreli Kalıcılık:** Uygulamayı tamamen kapatıp `flutter run -d windows` ile tekrar aç; Mission Statement, Focus Area'lar ve görevlerin aynen geri geldiğini doğrula.

### Phase 2 — GTD, Progress & Weekly Review (Çalıştırılabilir!)
`cd client` → `flutter run -d windows` ile uygulamayı açıp şu akışı doğrulayın:

- [ ] **1. Hızlı Inbox Yakalama & Silme (UC-4):** Üst bardaki `+ Capture` butonundan tek alanla 2 fikir yakala → yan menüde `Inbox (2)` sayacının arttığını gör → `Inbox` ekranında birini sil (onay istemeli, sayaç `Inbox (1)` olmalı).
- [ ] **2. Inbox → Görev Dönüştürme & Contexts (UC-4):** `Inbox` ekranında `@computer` (veya tek tıkla `@home`/`@work`/`@phone`) Context oluştur → aynı adı tekrar eklemeye çalış (duplike uyarısı vermeli) → kalan Inbox maddesini `Convert to Task` ile göreve çevir, Context ata ve `Next Action` işaretle.
- [ ] **3. Next Actions & Context Filtreleri:** `Dashboard` üzerindeki **Next Actions** kartında yeni görevi gör ve `Context` açılır menüsüyle filtrele → aynı Context filtresini `Task List` ve `Covey View`'da dene → görevi `Deferred` yapıp Next Actions listesinden çıktığını doğrula.
- [ ] **4. Süre Kaydı (UC-6):** Bir görevin detayına (`TaskFormView`) girip `Time Spent` bölümünden 2 saat 15 dakika ekle → süreyi düzenle → ikinci bir kayıt ekleyip sil → `Covey View` yan panelinde toplam sürenin güncellendiğini gör.
- [ ] **5. Görsel Raporlar (FR-7 / UC-6):** `Reports` ekranında `Day`, `Week`, `Month` sekmeleri arasında geçiş yap → hiç süre girilmemiş Focus Area'ların grafikte `0` olarak göründüğünü ve arşivlenmiş tamamlanmış görevlerin ilerleme kartlarına dahil edildiğini doğrula.
- [ ] **6. Rehberli Haftalık Gözden Geçirme (UC-7):** `Dashboard`'daki Weekly Review hatırlatıcı kartından `Start review` ile 4 adımlı akışı başlat → ortasında `Postpone` de (hatırlatıcının Dashboard'da kaldığını gör) → tekrar başlatıp 4 adımı tamamlayarak `Finish Review` tıkla (hatırlatıcının kaybolduğunu ve `Edit schedule` ile gün/saat değiştirilebildiğini doğrula).

### Phase 3 — Sync Server & Multi-Device Auth (Çalıştırılabilir!)
Önce `.env.example` dosyasını kök dizine `.env` olarak kopyalayıp `server/` içinde `mvn spring-boot:run -Dspring-boot.run.profiles=dev` ile sunucuyu başlatın, ardından `client/` içinde `flutter run -d windows` açarak doğrulayın:

- [ ] **1. Kayıt & Offline Devralma (FR-9):** Uygulamayı ilk açışta `Continue offline` ile bir Mission Statement ve görev oluştur → Hesap menüsünden giriş/kayıt ekranına dönüp yeni hesapla kayıt ol → çevrimdışı verilerin yeni hesaba taşınıp sunucuya senkronize edildiğini doğrula.
- [ ] **2. Sunucu Kolon Şifreleme Kanıtı (DG-2):** pgAdmin veya `psql` ile PostgreSQL `sptm` veritabanındaki `task` ve `mission_statement_version` tablolarına `SELECT` at; başlık ve metin kolonlarının açık metin değil Base64 şifreli metin olduğunu gör.
- [ ] **3. Çevrimdışı Düzenleme & Yeniden Senkronizasyon (DG-1 / DG-4):** Sunucuyu durdur, istemcide yeni görev ekle (Dashboard'da bekleyen değişiklik sayısını gör) → sunucuyu tekrar başlatıp `Sync now` tıkla → bekleyen sayacın sıfırlandığını ve son senkronizasyon zamanının güncellendiğini doğrula.
- [ ] **4. Çıkış & Kilitleme (SDD 3.5.1 / 3.7.2):** Hesaptan çıkış yap (yerel verileri silmeden tekrar giriş yapabildiğini doğrula); yanlış şifreyle 5 denemede hesabın 15 dakika kilitlendiğini (`423 Locked`) gör.

### Phase 4 — Calendar, Reminders & Voice *(Phase 4 sonunda doldurulacak)*
- [ ] Randevu senkronizasyonu & çakışma penceresi, randevudan görev oluşturma, Deadline Representation, yerel bildirimler, sesli giriş.
