# Alican Loop

> **"Hocam, çalışıyorum!"** - Claude Code için otonom YZ kodlama döngüsü

[Alican Loop](https://github.com/keskinonur/alican-loop), [Ralph](https://ghuntley.com/ralph/) projesinin Türkçe temalı bir uyarlamasıdır ve [Claude Code](https://claude.ai/claude-code) kullanarak görevleri yinelemeli biçimde tamamlayan otonom bir kodlama sistemidir.

**[English README](README.md)**

---

## Alican Loop Nedir?

Alican Loop, klasik Türk komedi skeçi "Söyle bakalım Alican"dan ilham alan otonom bir kodlama sistemidir. Skeçte bir öğretmen (Hoca) sürekli tembel öğrenci Alican'a sorular sorar, Alican da her seferinde "Hocam, çalışıyorum!" diye cevap verir.

Bu metafor, otonom YZ kodlamasının özünü mükemmel şekilde yakalar:

| Karakter                 | Rol                                  | Replik                |
| ------------------------ | ------------------------------------ | --------------------- |
| **Alican** (`alican.sh`) | Görevleri sırayla yapan işçi         | "Hocam, çalışıyorum!" |
| **Hoca** (`hoca.sh`)     | Analiz edip PRD oluşturan planlayıcı | "Söyle bakalım..."    |

## Özellikler

- **Otomatik tespit** - projenizin teknoloji yığınını tespit eder
- **Yinelemeli çalıştırma** - her turda bir görev tamamlar, commit atar, tekrar eder
- **Çoklu modlar** - özellik geliştirme, hata düzeltme, düzenleme, test
- **İlerleme takibi** - oturumlar arası günlük tutar
- **YZ destekli planlama** - Hoca, Claude kullanarak analiz ve görev planı oluşturur
- **Türkçe kişilik** - eğlenceli, kültürel çıktı mesajları

## Proje-bağımsız kullanım

- Scriptleri istediğiniz yerde tutabilir, proje kökünü `--root` ile belirtebilirsiniz.
- Proje kökündeyken çalıştırırsanız `--root` vermeniz gerekmez.
- Planlar ve ilerleme dosyaları proje kökündeki `.alican/` altında tutulur.
- Planları ve logları commit etmek istemiyorsanız projenizin `.gitignore` dosyasına `.alican/` ekleyin.

## Gereksinimler

- [Claude Code CLI](https://claude.ai/claude-code) kurulu ve kimlik doğrulanmış
- JSON ayrıştırma için `jq` (macOS'ta `brew install jq`)
- `zsh` kabuğu (macOS'ta varsayılan, Linux'ta mevcut)

## Kurulum

```bash
# Depoyu klonla
git clone https://github.com/keskinonur/alican-loop.git

# İsteğe bağlı: repo yolunu PATH'e ekleyin veya mutlak yollar kullanın
```

## Hızlı Başlangıç

```bash
# 1. Proje kökünüze gidin
cd /proje/yolunuz

# 2. Hoca'nın analiz edip plan oluşturmasını sağlayın
/path/to/alican-loop/hoca.sh

# 3. Veya ne istediğinizi belirtin
/path/to/alican-loop/hoca.sh "karanlık mod ekle"

# 4. Ya da herhangi bir yerden --root ile çalıştırın
/path/to/alican-loop/hoca.sh --root /proje/yolunuz
```

## Kullanım

### Alican (İşçi)

```bash
/path/to/alican-loop/alican.sh [seçenekler] <tur_sayısı>

Seçenekler:
  -m, --mod <mod>        Çalışma modu: ozellik|hata|duzenleme|test
  -p, --plan <dosya>     Çalışılacak plan dosyası
  -r, --root <dir>       Proje kökü (varsayılan: bulunduğun dizin)
  -d, --kuru-calistir    Kuru çalıştırma (ne olacağını göster)
  -v, --ayrintili        Ayrıntılı çıktı
  -c, --devam            Son oturumdan devam et
  --tespit               Tespit edilen yığını göster
  -h, --yardim           Yardım göster

Komutlar:
  tespit, surahi         Proje yığınını tespit edip göster

Örnekler:
  /path/to/alican-loop/alican.sh 5
  /path/to/alican-loop/alican.sh --root /proje/yolunuz 3
  /path/to/alican-loop/alican.sh -p .alican/plans/kimlik.json 2
  /path/to/alican-loop/alican.sh tespit --root /proje/yolunuz
```

### Hoca (Planlayıcı)

```bash
/path/to/alican-loop/hoca.sh [seçenekler] [prompt]

Seçenekler:
  -o, --cikti <dosya>    Çıktı dosya adı
  -r, --root <dir>       Proje kökü (varsayılan: bulunduğun dizin)
  --prompt <metin>       Prompt'u zorla (tespit gibi kelimelerle başlasa bile)
  --tespit               Tespit edilen yığını göster
  -h, --yardim           Yardım göster

Komutlar:
  tespit, surahi         Proje yığınını tespit edip göster

Örnekler:
  /path/to/alican-loop/hoca.sh
  /path/to/alican-loop/hoca.sh "kullanıcı kimlik doğrulaması ekle"
  /path/to/alican-loop/hoca.sh --root /proje/yolunuz
  /path/to/alican-loop/hoca.sh --prompt "tespit raporu oluştur"
  /path/to/alican-loop/hoca.sh tespit --root /proje/yolunuz
```

## Modlar

| Mod         | Amaç                     | Tamamlanma Sinyali |
| ----------- | ------------------------ | ------------------ |
| `ozellik`   | Yeni işlevsellik uygula  | `ALL_TASKS_DONE`   |
| `hata`      | Hataları bul ve düzelt   | `NO_BUGS_FOUND`    |
| `duzenleme` | Kod kalitesini iyileştir | `CODE_CLEAN`       |
| `test`      | Test kapsamı ekle        | `TESTS_COMPLETE`   |

## Desteklenen Teknoloji Yığınları

Otomatik tespit şunları destekler:

- **Çalışma ortamları**: Bun, Node.js, Python, Rust, Go, Ruby, PHP
- **Önyüz**: React, Vue, Svelte, Angular, Next.js, Nuxt
- **Arkayüz**: Hono, Express, Fastify, FastAPI, Django, Flask, Rails
- **Veritabanları**: SQLite, PostgreSQL, MySQL, MongoDB
- **ORM'ler**: Drizzle, Prisma, TypeORM, SQLAlchemy
- **Paket yöneticileri**: bun, npm, yarn, pnpm, uv, pip, cargo

## Yapılandırma

Otomatik tespiti geçersiz kılmak için proje kökünüze `.alican-config.json` oluşturun:

```json
{
  "projectName": "my-project",
  "stack": {
    "runtime": "bun",
    "packageManager": "bun",
    "frontend": "react",
    "backend": "hono",
    "database": "sqlite",
    "orm": "drizzle"
  },
  "commands": {
    "build": "bun run build",
    "lint": "bun run lint",
    "test": "bun test"
  }
}
```

## Felsefe

> "Güzelliği şu ki Alican - teknik belirleyici olmayan bir dünyada belirleyici şekilde kötüdür."

Alican mükemmel olmayacak. Her başarısızlık bir ayarlama fırsatıdır. Bunu gitar akorduna benzer düşünün - küçük ayarlamalar uyuma yol açar.

## Katkıda Bulunanlar

- Orijinal [Ralph](https://ghuntley.com/ralph/) konsepti: Geoffrey Huntley
- [Anthropic'in uzun süreli agent'lar için rehberi](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- Türk kültürel ilhamı: "Söyle bakalım Alican" komedi skeçi

## Lisans

MIT Lisansı - Detaylar için [LICENSE](LICENSE) dosyasına bakın.
