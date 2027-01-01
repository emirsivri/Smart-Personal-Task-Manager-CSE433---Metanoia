# Smart Personal Task Manager (SPTM)

Ders: **CSE443 - Object-Oriented Analysis and Design**  
Grup: **Metanoia**  
Grup Üyeleri:
- Hüseyin Elyesa Yeşilyurt
- Cemal Gümüş
- Muhammed Emir Sivri
- Emre İlhan Şenel

## Açıklama
**Smart Personal Task Manager (SPTM)**, Stephen Covey'nin *Kişisel Misyon Bildirgesi & 4 Kadranlı Zaman Yönetimi Matrisi* ile David Allen'ın *Getting Things Done (GTD)* metodolojisini tek bir **offline-first** çoklu platform uygulamasında birleştiren görev, randevu ve ilerleme takip sistemidir.

- **İstemci (`client/`):** Flutter (Dart) — Windows, macOS, Linux, Android, iOS; SQLite + SQLCipher yerel şifreli veritabanı; kapalı 3 katmanlı mimari (`Presentation → Application → Infrastructure`).
- **Sunucu (`server/`):** Spring Boot (Java 21) + PostgreSQL 16 — Stateless REST kimlik doğrulama ve senkronizasyon servisi.

## Dizin Yapısı
```text
├── CLAUDE.md                  # Claude Code mimari kuralları ve proje anayasası
├── .claude/commands/          # Özel Claude Code komutları (/next-phase, /arch-check)
├── docker-compose.yml         # Lokal geliştirme için PostgreSQL 16
├── .env.example               # Örnek sunucu ortam değişkenleri
├── client/                    # Flutter istemci uygulaması
├── server/                    # Spring Boot senkronizasyon sunucusu
└── docs/
    ├── progress.md            # Faz bazlı ilerleme özeti ve manuel test rehberi
    ├── roadmap.md             # Faz faz (Phase 0–5) uygulama ve test planı
    ├── spec/                  # Kodlama için yapılandırılmış teknik spesifikasyonlar
    │   ├── architecture.md
    │   ├── domain-and-rules.md
    │   ├── database-schema.md
    │   ├── api-and-sync.md
    │   └── ui-screens.md
    └── deliverables/          # Ders teslim belgeleri (RAD, SDD, Problem Statement, diyagramlar)
```

## Ders Belgeleri (`docs/deliverables/`)
- **Problem Statement:** [Smart Personal Task Manager.docx](docs/deliverables/Smart%20Personal%20Task%20Manager.docx)
- **RAD v1.1:** [CSE443_METANOIA_SPTM_RAD_v1.1.pdf](docs/deliverables/CSE443_METANOIA_SPTM_RAD_v1.1.pdf)
- **SDD v1.1:** [CSE443_METANOIA_SPTM_SDD_v1.1.pdf](docs/deliverables/CSE443_METANOIA_SPTM_SDD_v1.1.pdf) ([Word](docs/deliverables/CSE443_METANOIA_SPTM_SDD_v1.1.docx))
- **SDD Diyagramları (PNG ve DOT/PUML kaynakları):** [SDD_diagrams.zip](docs/deliverables/SDD_diagrams.zip)

## Geliştirme Ortamı Kurulumu (Özet)
1. `.env.example` dosyasını `.env` olarak kopyalayın (`.env` git'e eklenmez).
2. Lokal PostgreSQL 16 veritabanını başlatın:
   ```bash
   docker compose up -d
   ```
3. Uygulama adımları için [docs/roadmap.md](docs/roadmap.md) dosyasını izleyin. Claude Code içinde `/next-phase` ile sıradaki göreve başlayabilir, `/arch-check` ile mimari uyumluluğu denetleyebilirsiniz.
