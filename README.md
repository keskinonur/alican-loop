# Alican Loop

> **"Hocam, çalışıyorum!"** - Autonomous AI coding loop for Claude Code

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

Turkish fork of [Ralph](https://ghuntley.com/ralph/) - an autonomous AI coding system that iteratively completes tasks using [Claude Code](https://claude.ai/claude-code).

---

**[English](#english)** | **[Türkçe](#türkçe)**

---

## English

### What is Alican Loop?

Alican Loop is an autonomous coding system inspired by the classic Turkish comedy sketch "Söyle bakalım Alican" (Tell me, Alican). In the sketch, a teacher (Hoca) constantly asks questions to a lazy student (Alican), who always responds with "Hocam, çalışıyorum!" (Teacher, I'm working on it!).

This metaphor perfectly captures the essence of autonomous AI coding:

| Character                | Role                                      | Catchphrase           |
| ------------------------ | ----------------------------------------- | --------------------- |
| **Alican** (`alican.sh`) | The worker who does tasks iteratively     | "Hocam, çalışıyorum!" |
| **Hoca** (`hoca.sh`)     | The planner who analyzes and creates PRDs | "Söyle bakalım..."    |

### Features

- **Auto-detects** your project's tech stack (runtime, frameworks, database, etc.)
- **Iterative execution** - completes one task per iteration, commits, repeats
- **Multiple modes** - feature development, bugfix, refactoring, testing
- **Progress tracking** - maintains a log across sessions
- **AI-powered planning** - Hoca uses Claude to analyze and create task plans
- **Turkish personality** - fun, culturally-rich output messages

### Prerequisites

- [Claude Code CLI](https://claude.ai/claude-code) installed and authenticated
- `jq` for JSON parsing (`brew install jq` on macOS)
- `zsh` shell (default on macOS, available on Linux)

### Installation

```bash
# Clone the repository
git clone https://github.com/keskinonur/alican-loop.git

# Copy to your project's docs folder (recommended)
cp -r alican-loop /path/to/your/project/docs-tr

# Or use directly from any location
cd alican-loop
```

### Quick Start

```bash
# 1. Navigate to your project root
cd /path/to/your/project

# 2. Let Hoca analyze and create a plan
./docs-tr/hoca.sh

# 3. Or specify what you want
./docs-tr/hoca.sh "add dark mode toggle"

# 4. Hoca will offer to start Alican automatically
```

### Usage

#### Alican (Worker)

```bash
./alican.sh [options] <iterations>

Options:
  -m, --mod <mode>     Work mode: ozellik|hata|duzenleme|test
  -p, --plan <file>    Specific plan file to work on
  -d, --kuru-calistir  Dry run (show what would happen)
  -v, --ayrintili      Verbose output
  -c, --devam          Continue from last session
  --tespit             Show detected tech stack
  -h, --yardim         Show help

Examples:
  ./alican.sh 5                    # Run 5 iterations
  ./alican.sh -m hata 3            # Fix bugs for 3 iterations
  ./alican.sh -p plans/auth.json 2 # Work on specific plan
  ./alican.sh --tespit             # Show detected stack
```

#### Hoca (Planner)

```bash
./hoca.sh [options] [prompt]

Options:
  -o, --cikti <file>   Output filename
  --tespit             Show detected tech stack
  -h, --yardim         Show help

Examples:
  ./hoca.sh                              # Analyze for missing features
  ./hoca.sh "add user authentication"    # Plan specific feature
  ./hoca.sh --tespit                     # Show detected stack
```

### Modes

| Mode       | Turkish     | Purpose              | Completion Signal |
| ---------- | ----------- | -------------------- | ----------------- |
| `feature`  | `ozellik`   | New functionality    | `ALL_TASKS_DONE`  |
| `bugfix`   | `hata`      | Find and fix bugs    | `NO_BUGS_FOUND`   |
| `refactor` | `duzenleme` | Improve code quality | `CODE_CLEAN`      |
| `test`     | `test`      | Add test coverage    | `TESTS_COMPLETE`  |

### Supported Tech Stacks

Auto-detection supports:

- **Runtimes**: Bun, Node.js, Python, Rust, Go, Ruby, PHP
- **Frontend**: React, Vue, Svelte, Angular, Next.js, Nuxt
- **Backend**: Hono, Express, Fastify, FastAPI, Django, Flask, Rails
- **Databases**: SQLite, PostgreSQL, MySQL, MongoDB
- **ORMs**: Drizzle, Prisma, TypeORM, SQLAlchemy
- **Package Managers**: bun, npm, yarn, pnpm, uv, pip, cargo

### Configuration

Override auto-detection by creating `.alican-config.json` in your project root:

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

### Credits

- Original [Ralph](https://ghuntley.com/ralph/) concept by Geoffrey Huntley
- [Anthropic's guide on effective harnesses for long-running agents](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- Turkish cultural inspiration from "Söyle bakalım Alican" comedy sketch

---

## Türkçe

### Alican Loop Nedir?

Alican Loop, klasik Türk komedi skeçi "Söyle bakalım Alican"dan ilham alan otonom bir kodlama sistemidir. Skeçte bir öğretmen (Hoca) sürekli tembel öğrenci Alican'a sorular sorar, Alican da her seferinde "Hocam, çalışıyorum!" diye cevap verir.

Bu metafor, otonom YZ kodlamasının özünü mükemmel şekilde yakalar:

| Karakter                 | Rol                                  | Replik                |
| ------------------------ | ------------------------------------ | --------------------- |
| **Alican** (`alican.sh`) | Görevleri sırayla yapan işçi         | "Hocam, çalışıyorum!" |
| **Hoca** (`hoca.sh`)     | Analiz edip PRD oluşturan planlayıcı | "Söyle bakalım..."    |

### Özellikler

- **Otomatik tespit** - projenizin teknoloji yığınını tespit eder
- **Yinelemeli çalıştırma** - her turda bir görev tamamlar, commit atar, tekrar eder
- **Çoklu modlar** - özellik geliştirme, hata düzeltme, düzenleme, test
- **İlerleme takibi** - oturumlar arası günlük tutar
- **YZ destekli planlama** - Hoca, Claude kullanarak analiz ve görev planı oluşturur
- **Türkçe kişilik** - eğlenceli, kültürel çıktı mesajları

### Gereksinimler

- [Claude Code CLI](https://claude.ai/claude-code) kurulu ve kimlik doğrulanmış
- JSON ayrıştırma için `jq` (macOS'ta `brew install jq`)
- `zsh` kabuğu (macOS'ta varsayılan, Linux'ta mevcut)

### Kurulum

```bash
# Depoyu klonla
git clone https://github.com/keskinonur/alican-loop.git

# Projenizin docs klasörüne kopyalayın (önerilen)
cp -r alican-loop /proje/yolunuz/docs-tr

# Veya herhangi bir konumdan doğrudan kullanın
cd alican-loop
```

### Hızlı Başlangıç

```bash
# 1. Proje kökünüze gidin
cd /proje/yolunuz

# 2. Hoca'nın analiz edip plan oluşturmasını sağlayın
./docs-tr/hoca.sh

# 3. Veya ne istediğinizi belirtin
./docs-tr/hoca.sh "karanlık mod ekle"

# 4. Hoca, Alican'ı otomatik başlatmayı önerecek
```

### Kullanım

#### Alican (İşçi)

```bash
./alican.sh [seçenekler] <tur_sayısı>

Seçenekler:
  -m, --mod <mod>        Çalışma modu: ozellik|hata|duzenleme|test
  -p, --plan <dosya>     Çalışılacak plan dosyası
  -d, --kuru-calistir    Kuru çalıştırma (ne olacağını göster)
  -v, --ayrintili        Ayrıntılı çıktı
  -c, --devam            Son oturumdan devam et
  --tespit               Tespit edilen yığını göster
  -h, --yardim           Yardım göster

Örnekler:
  ./alican.sh 5                       # 5 tur çalıştır
  ./alican.sh -m hata 3               # 3 tur hata düzelt
  ./alican.sh -p plans/kimlik.json 2  # Belirli plan üzerinde çalış
  ./alican.sh --tespit                # Tespit edilen yığını göster
```

#### Hoca (Planlayıcı)

```bash
./hoca.sh [seçenekler] [prompt]

Seçenekler:
  -o, --cikti <dosya>    Çıktı dosya adı
  --tespit               Tespit edilen yığını göster
  -h, --yardim           Yardım göster

Örnekler:
  ./hoca.sh                                      # Eksik özellikleri analiz et
  ./hoca.sh "kullanıcı kimlik doğrulaması ekle"  # Belirli özelliği planla
  ./hoca.sh --tespit                             # Tespit edilen yığını göster
```

### Modlar

| Mod         | Amaç                     | Tamamlanma Sinyali |
| ----------- | ------------------------ | ------------------ |
| `ozellik`   | Yeni işlevsellik uygula  | `ALL_TASKS_DONE`   |
| `hata`      | Hataları bul ve düzelt   | `NO_BUGS_FOUND`    |
| `duzenleme` | Kod kalitesini iyileştir | `CODE_CLEAN`       |
| `test`      | Test kapsamı ekle        | `TESTS_COMPLETE`   |

### Felsefe

> "Güzelliği şu ki Alican - teknik belirleyici olmayan bir dünyada belirleyici şekilde kötüdür."

Alican mükemmel olmayacak. Her başarısızlık bir ayarlama fırsatıdır. Bunu gitar akorduna benzer düşünün - küçük ayarlamalar uyuma yol açar.

### Katkıda Bulunanlar

- Orijinal [Ralph](https://ghuntley.com/ralph/) konsepti: Geoffrey Huntley
- [Anthropic'in uzun süreli agent'lar için rehberi](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- Türk kültürel ilhamı: "Söyle bakalım Alican" komedi skeçi

---

## License / Lisans

MIT License - See [LICENSE](LICENSE) file for details.

MIT Lisansı - Detaylar için [LICENSE](LICENSE) dosyasına bakın.
