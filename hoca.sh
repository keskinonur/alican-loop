#!/usr/bin/env zsh
#
# hoca.sh - Yapay Zeka Destekli PRD Üreteci
# "Söyle bakalım, ne yapacağız?" - Hoca
#
# Kullanım: ./hoca.sh [seçenekler] [prompt]
#
# Seçenekler:
#   -o, --cikti <dosya>    Çıktı dosya adı (varsayılan: otomatik)
#   -r, --root <dir>       Proje kökü (varsayılan: bulunduğun dizin)
#   --tespit               Proje yığınını göster ve çık
#   -h, --yardim           Bu yardım mesajını göster
#
# Örnekler:
#   ./hoca.sh                                    # YZ eksikleri analiz eder
#   ./hoca.sh --root /path/to/project            # Belirli proje kökü ile analiz
#   ./hoca.sh "kullanıcı kimlik doğrulaması ekle" # Belirli özelliği analiz et
#   ./hoca.sh --tespit                           # Teknoloji yığınını göster
#
# Bu script Claude YZ'yi kullanarak projenizi analiz eder ve
# Alican'ın uygulayacağı detaylı, uygulanabilir PRD oluşturur.

set -euo pipefail

# Renkler
readonly KIRMIZI='\033[0;31m'
readonly YESIL='\033[0;32m'
readonly SARI='\033[1;33m'
readonly MAVI='\033[0;34m'
readonly CAMGOBEGI='\033[0;36m'
readonly MAGENTA='\033[0;35m'
readonly KALIN='\033[1m'
readonly NC='\033[0m'

# Yapılandırma
readonly SCRIPT_DIR="${0:A:h}"
PROJECT_ROOT=""
ALICAN_DIR=""
PLANS_DIR=""
CONFIG_FILE=""
readonly TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

# Seçenekler
OUTPUT_FILE=""
SADECE_TESPIT=false
PROMPT=""
PROJECT_ROOT_OVERRIDE=""

# Tespit edilen yığın
STACK_JSON=""
PROJECT_NAME=""
PKG_MANAGER=""
RUNTIME=""
FRONTEND=""
BACKEND=""
DATABASE=""
ORM=""
BUILD_CMD=""
LINT_CMD=""
TEST_CMD=""
HAS_CLAUDE_MD=""
TYPESCRIPT=""
I18N=""

# PRD verileri
PRD_TITLE=""
PRD_DESCRIPTION=""
PRD_DOMAIN=""
PRD_PRIORITY=""
PRD_ACCEPTANCE_CRITERIA=()
PRD_TASKS=()
PRD_TECHNICAL_NOTES=""
PRD_AFFECTED_FILES=()

# Hoca replikleri
readonly REPLIKLER=(
    "Söyle bakalım, ne yapacağız?"
    "Bakalım, dur bir inceleyelim..."
    "Hmm, şöyle yapalım..."
    "Dikkat et Alican!"
    "Tamam, plan hazır!"
    "Ödevini iyi yap Alican!"
)

# Rastgele replik seç
rastgele_replik() {
    echo "${REPLIKLER[$((RANDOM % ${#REPLIKLER[@]} + 1))]}"
}

# Log fonksiyonları
log_bilgi() { echo -e "${MAVI}[BİLGİ]${NC} $1"; }
log_tamam() { echo -e "${YESIL}[TAMAM]${NC} $1"; }
log_hata() { echo -e "${KIRMIZI}[HATA]${NC} $1" >&2; }
log_hoca() { echo -e "${MAGENTA}[HOCA]${NC} $(rastgele_replik)"; }

# Yardım göster
show_help() {
    cat << 'EOF'
Kullanım:
  ./hoca.sh [seçenekler] [prompt]
  ./hoca.sh tespit [--root <dir>]

Seçenekler:
  -o, --cikti <dosya>    Çıktı dosya adı (varsayılan: otomatik)
  -r, --root <dir>       Proje kökü (varsayılan: bulunduğun dizin)
  --prompt <metin>       Prompt'u zorla (tespit gibi kelimelerle başlasa bile)
  --tespit               Proje yığınını göster ve çık
  -h, --yardim           Bu yardım mesajını göster

Komutlar:
  tespit, surahi         Proje yığınını tespit edip göster
  help, yardim           Yardım göster

Örnekler:
  ./hoca.sh
  ./hoca.sh --root /path/to/project
  ./hoca.sh "kullanıcı kimlik doğrulaması ekle"
  ./hoca.sh --prompt "tespit raporu oluştur"
  ./hoca.sh tespit --root /path/to/project
EOF
    exit 0
}

# Argümanları ayrıştır
parse_args() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            -o|--cikti|--output)
                OUTPUT_FILE="$2"
                shift 2
                ;;
            -r|--root|--project)
                PROJECT_ROOT_OVERRIDE="$2"
                shift 2
                ;;
            --prompt)
                shift
                PROMPT="$*"
                break
                ;;
            --)
                shift
                PROMPT="$*"
                break
                ;;
            tespit|detect|surahi)
                SADECE_TESPIT=true
                shift
                ;;
            help|yardim)
                show_help
                ;;
            --tespit|--detect)
                SADECE_TESPIT=true
                shift
                ;;
            -h|--yardim|--help)
                show_help
                ;;
            -*)
                log_hata "Bilinmeyen seçenek: $1"
                exit 1
                ;;
            *)
                # Kalan argümanları prompt olarak al
                PROMPT="$*"
                break
                ;;
        esac
    done
}

# Proje kökünü ayarla
resolve_project_root() {
    local root="${PROJECT_ROOT_OVERRIDE:-$PWD}"

    if [[ ! -d "$root" ]]; then
        log_hata "Proje kökü bulunamadı: $root"
        exit 1
    fi

    local resolved_root
    resolved_root="$(cd "$root" && pwd)"
    if [[ -z "$PROJECT_ROOT_OVERRIDE" && "$resolved_root" == "$SCRIPT_DIR" ]]; then
        root="$SCRIPT_DIR/.."
    else
        root="$resolved_root"
    fi

    PROJECT_ROOT="$(cd "$root" && pwd)"
    ALICAN_DIR="$PROJECT_ROOT/.alican"
    PLANS_DIR="$ALICAN_DIR/plans"

    if [[ -f "$PROJECT_ROOT/.alican-config.json" ]]; then
        CONFIG_FILE="$PROJECT_ROOT/.alican-config.json"
    elif [[ -f "$PROJECT_ROOT/.ralph-config.json" ]]; then
        CONFIG_FILE="$PROJECT_ROOT/.ralph-config.json"
    else
        CONFIG_FILE=""
    fi
}

# Tespit scriptini yükle
source "$SCRIPT_DIR/surahi.sh"

# Proje yığınını tespit et ve ayrıştır
detect_stack() {
    log_bilgi "Proje yığını tespit ediliyor..."

    if [[ -n "$CONFIG_FILE" && -f "$CONFIG_FILE" ]]; then
        log_bilgi "$(basename "$CONFIG_FILE") bulundu"
        STACK_JSON=$(cat "$CONFIG_FILE")
    else
        STACK_JSON=$(detect_project_stack "$PROJECT_ROOT")
    fi

    # JSON'u jq ile ayrıştır
    PROJECT_NAME=$(echo "$STACK_JSON" | jq -r '.projectName')
    PKG_MANAGER=$(echo "$STACK_JSON" | jq -r '.stack.packageManager')
    RUNTIME=$(echo "$STACK_JSON" | jq -r '.stack.runtime')
    FRONTEND=$(echo "$STACK_JSON" | jq -r '.stack.frontend')
    BACKEND=$(echo "$STACK_JSON" | jq -r '.stack.backend')
    DATABASE=$(echo "$STACK_JSON" | jq -r '.stack.database')
    ORM=$(echo "$STACK_JSON" | jq -r '.stack.orm')
    BUILD_CMD=$(echo "$STACK_JSON" | jq -r '.commands.build')
    LINT_CMD=$(echo "$STACK_JSON" | jq -r '.commands.lint')
    TEST_CMD=$(echo "$STACK_JSON" | jq -r '.commands.test')
    HAS_CLAUDE_MD=$(echo "$STACK_JSON" | jq -r '.hasClaudeMd')
    TYPESCRIPT=$(echo "$STACK_JSON" | jq -r '.stack.typescript')
    I18N=$(echo "$STACK_JSON" | jq -r '.stack.i18n')

    log_tamam "Tespit edildi: $PROJECT_NAME ($RUNTIME + $FRONTEND + $BACKEND)"
}

# Yığın bilgisini göster
display_stack() {
    echo ""
    echo -e "${KALIN}${CAMGOBEGI}Tespit Edilen Teknoloji Yığını${NC}"
    echo "═══════════════════════════════════════════════════════════"
    echo ""
    echo -e "  ${KALIN}Proje:${NC}          $PROJECT_NAME"
    echo -e "  ${KALIN}Çalışma Ortamı:${NC} $RUNTIME ($PKG_MANAGER)"
    echo -e "  ${KALIN}TypeScript:${NC}     $TYPESCRIPT"
    echo ""
    echo -e "  ${KALIN}Önyüz:${NC}          $FRONTEND"
    echo -e "  ${KALIN}Arkayüz:${NC}        $BACKEND"
    echo -e "  ${KALIN}Veritabanı:${NC}     $DATABASE ($ORM)"
    echo -e "  ${KALIN}i18n:${NC}           $I18N"
    echo ""
    echo -e "  ${KALIN}Komutlar:${NC}"
    [[ -n "$BUILD_CMD" && "$BUILD_CMD" != "null" ]] && echo -e "    Derleme: ${CAMGOBEGI}$BUILD_CMD${NC}"
    [[ -n "$LINT_CMD" && "$LINT_CMD" != "null" ]] && echo -e "    Lint:    ${CAMGOBEGI}$LINT_CMD${NC}"
    [[ -n "$TEST_CMD" && "$TEST_CMD" != "null" ]] && echo -e "    Test:    ${CAMGOBEGI}$TEST_CMD${NC}"
    echo ""
    echo -e "  ${KALIN}CLAUDE.md:${NC}      $HAS_CLAUDE_MD"
    echo ""
    echo "═══════════════════════════════════════════════════════════"
}

# Evet/hayır sorusu
prompt_yn() {
    local prompt="$1"
    local default="${2:-e}"
    local yn_hint="[E/h]"
    [[ "$default" == "h" ]] && yn_hint="[e/H]"

    echo -ne "${MAGENTA}[?]${NC} $prompt $yn_hint: " >/dev/tty
    read -r response </dev/tty
    response=${response:-$default}
    [[ "${(L)response}" == "e" || "${(L)response}" == "evet" || "${(L)response}" == "y" || "${(L)response}" == "yes" ]]
}

# Girdi sorusu
prompt_input() {
    local prompt="$1"
    local default="${2:-}"
    local result

    if [[ -n "$default" ]]; then
        echo -ne "${MAGENTA}[?]${NC} $prompt ${CAMGOBEGI}[$default]${NC}: " >/dev/tty
    else
        echo -ne "${MAGENTA}[?]${NC} $prompt: " >/dev/tty
    fi

    read -r result </dev/tty
    echo "${result:-$default}"
}

# Varsayılan kabul kriterleri oluştur
build_default_criteria() {
    local criteria=("Özellik açıklandığı gibi çalışıyor")
    [[ -n "$LINT_CMD" && "$LINT_CMD" != "null" ]] && criteria+=("Kod lint kontrolünden geçiyor")
    [[ -n "$BUILD_CMD" && "$BUILD_CMD" != "null" ]] && criteria+=("Proje başarıyla derleniyor")
    [[ "$TYPESCRIPT" == "true" ]] && criteria+=("TypeScript hatası yok")
    [[ "$I18N" != "none" && "$I18N" != "null" ]] && criteria+=("i18n stringleri dışarıda tanımlı")
    criteria+=("Mevcut işlevsellikte kırılma yok")
    printf '%s\n' "${criteria[@]}"
}

# YZ analizi
analyze_with_ai() {
    echo ""
    echo -e "${KALIN}${CAMGOBEGI}Yapay Zeka Analizi${NC}"
    echo "═══════════════════════════════════════════════════════════"
    echo ""
    log_hoca

    local analysis_request
    if [[ -n "$PROMPT" ]]; then
        analysis_request="KULLANICI İSTEĞİ: $PROMPT"
        log_bilgi "Analiz ediliyor: $PROMPT"
    else
        analysis_request="Bu projede eksik veya tamamlanmamış özellikleri analiz et."
        log_bilgi "Proje eksik özellikler için analiz ediliyor..."
    fi
    echo ""

    local ai_prompt="$PROJECT_NAME projesini analiz edip detaylı uygulama planı oluşturuyorsun.

PROJE BAĞLAMI:
- Çalışma Ortamı: $RUNTIME ($PKG_MANAGER)
- Önyüz: $FRONTEND
- Arkayüz: $BACKEND
- Veritabanı: $DATABASE ($ORM)
- i18n: $I18N

$analysis_request

TALİMATLAR:
1. Proje gereksinimlerini ve mimarisini anlamak için @CLAUDE.md oku
2. Neyin mevcut olduğunu görmek için kod tabanını analiz et
3. Gereksinimler ve uygulama arasındaki boşlukları belirle
4. Odaklı, uygulanabilir görev listesi oluştur

ÇIKTI FORMATI - SADECE bu JSON'u döndür, başka metin yok:
{
  \"title\": \"Kısa açıklayıcı başlık\",
  \"description\": \"1-2 cümlelik özet\",
  \"domain\": \"API/Routes, UI/Components, Database/Models, Authentication, General alanlarından biri\",
  \"priority\": \"P0|P1|P2|P3\",
  \"tasks\": [
    \"Belirli görev 1 (~30 dk tamamlanabilir)\",
    \"Belirli görev 2\",
    \"Belirli görev 3\"
  ],
  \"acceptance_criteria\": [
    \"Kriter 1\",
    \"Kriter 2\"
  ],
  \"technical_notes\": \"Önemli teknik dikkat noktaları\",
  \"affected_files\": [\"dosya/yolu1\", \"klasor/yolu/\"]
}

ÖNEMLİ:
- Her görev belirli ve tek kodlama oturumunda tamamlanabilir olmalı
- Görevler bağımlılık sırasına göre sıralanmalı
- Dosya yolları ve bileşen adları hakkında spesifik ol
- SADECE geçerli JSON çıktı ver, markdown veya açıklama yok"

    # Claude'u çağır
    local result
    cd "$PROJECT_ROOT"
    result=$(claude -p "$ai_prompt" 2>&1) || {
        log_hata "Claude analizi başarısız"
        echo "$result"
        return 1
    }

    # Yanıttan JSON'u çıkar
    local json_result

    if echo "$result" | grep -q '```json'; then
        json_result=$(echo "$result" | sed -n '/```json/,/```/p' | sed '1d;$d')
    elif echo "$result" | grep -q '```'; then
        json_result=$(echo "$result" | sed -n '/```/,/```/p' | sed '1d;$d')
    else
        json_result=$(echo "$result" | sed -n '/{/,/}/p')
    fi

    [[ -z "$json_result" ]] && json_result="$result"

    # JSON'u doğrula
    if ! echo "$json_result" | jq . >/dev/null 2>&1; then
        log_hata "Claude'dan geçersiz JSON yanıtı"
        echo ""
        echo "Ham yanıt:"
        echo "$result"
        return 1
    fi

    # Yanıtı ayrıştır
    PRD_TITLE=$(echo "$json_result" | jq -r '.title // "Başlıksız"')
    PRD_DESCRIPTION=$(echo "$json_result" | jq -r '.description // ""')
    PRD_DOMAIN=$(echo "$json_result" | jq -r '.domain // "General"')
    PRD_PRIORITY=$(echo "$json_result" | jq -r '.priority // "P1"')
    PRD_TECHNICAL_NOTES=$(echo "$json_result" | jq -r '.technical_notes // ""')

    PRD_TASKS=()
    while IFS= read -r task; do
        [[ -n "$task" ]] && PRD_TASKS+=("$task")
    done < <(echo "$json_result" | jq -r '.tasks[]? // empty')

    PRD_ACCEPTANCE_CRITERIA=()
    while IFS= read -r criterion; do
        [[ -n "$criterion" ]] && PRD_ACCEPTANCE_CRITERIA+=("$criterion")
    done < <(echo "$json_result" | jq -r '.acceptance_criteria[]? // empty')

    PRD_AFFECTED_FILES=()
    while IFS= read -r file; do
        [[ -n "$file" ]] && PRD_AFFECTED_FILES+=("$file")
    done < <(echo "$json_result" | jq -r '.affected_files[]? // empty')

    # Boşsa varsayılanları ekle
    [[ ${#PRD_ACCEPTANCE_CRITERIA[@]} -eq 0 ]] && PRD_ACCEPTANCE_CRITERIA=("${(@f)$(build_default_criteria)}")
    [[ ${#PRD_TASKS[@]} -eq 0 ]] && PRD_TASKS=("$PRD_TITLE uygula")

    log_tamam "Analiz tamamlandı!"
    echo ""

    # Sonuçları göster
    echo -e "${KALIN}Oluşturulan Plan:${NC}"
    echo "─────────────────────────────────────────"
    echo -e "  ${KALIN}Başlık:${NC}   $PRD_TITLE"
    echo -e "  ${KALIN}Alan:${NC}     $PRD_DOMAIN"
    echo -e "  ${KALIN}Öncelik:${NC}  $PRD_PRIORITY"
    echo -e "  ${KALIN}Görevler:${NC} ${#PRD_TASKS[@]}"
    echo ""

    echo -e "${KALIN}Görevler:${NC}"
    local i=1
    for task in "${PRD_TASKS[@]}"; do
        echo -e "  ${CAMGOBEGI}$i.${NC} $task"
        ((i++))
    done
    echo ""

    # Onayla
    if ! prompt_yn "Bu planı kullanmak istiyor musun?"; then
        log_bilgi "Plan reddedildi. Farklı prompt ile tekrar çalıştır."
        exit 0
    fi
}

# JSON dosyası oluştur
generate_json() {
    local output_file="$1"

    local acceptance_json=$(printf '%s\n' "${PRD_ACCEPTANCE_CRITERIA[@]}" | jq -R . | jq -s .)

    local tasks_json="["
    local first=true
    for task in "${PRD_TASKS[@]}"; do
        $first && first=false || tasks_json+=","
        tasks_json+="{\"description\":$(echo "$task" | jq -R .),\"status\":\"pending\",\"passes\":false}"
    done
    tasks_json+="]"

    local affected_json="[]"
    [[ ${#PRD_AFFECTED_FILES[@]} -gt 0 ]] && affected_json=$(printf '%s\n' "${PRD_AFFECTED_FILES[@]}" | jq -R . | jq -s .)

    cat > "$output_file" << EOF
{
  "version": "1.0",
  "type": "feature",
  "createdAt": "$(date -Iseconds)",
  "project": {
    "name": "$PROJECT_NAME",
    "runtime": "$RUNTIME",
    "frontend": "$FRONTEND",
    "backend": "$BACKEND",
    "database": "$DATABASE"
  },
  "metadata": {
    "title": $(echo "$PRD_TITLE" | jq -R .),
    "description": $(echo "$PRD_DESCRIPTION" | jq -R .),
    "domain": "$PRD_DOMAIN",
    "priority": "$PRD_PRIORITY",
    "estimatedIterations": ${#PRD_TASKS[@]}
  },
  "acceptanceCriteria": $acceptance_json,
  "tasks": $tasks_json,
  "technicalNotes": $(echo "$PRD_TECHNICAL_NOTES" | jq -R .),
  "affectedFiles": $affected_json,
  "progress": {
    "completedTasks": 0,
    "totalTasks": ${#PRD_TASKS[@]},
    "lastUpdated": null
  }
}
EOF

    # Formatla
    local temp_file=$(mktemp)
    jq '.' "$output_file" > "$temp_file" && mv "$temp_file" "$output_file"
}

# Özet göster
show_summary() {
    local output_file="$1"

    echo ""
    echo -e "${KALIN}${YESIL}PRD Oluşturuldu${NC}"
    echo "═══════════════════════════════════════════════════════════"
    echo ""
    echo -e "${KALIN}Başlık:${NC}      $PRD_TITLE"
    echo -e "${KALIN}Görevler:${NC}    ${#PRD_TASKS[@]}"
    echo -e "${KALIN}Dosya:${NC}       $output_file"
    echo ""
    echo "═══════════════════════════════════════════════════════════"
}

# Ana fonksiyon
main() {
    parse_args "$@"
    resolve_project_root

    echo ""
    echo -e "${CAMGOBEGI}╔═══════════════════════════════════════════════════════╗${NC}"
    echo -e "${CAMGOBEGI}║${NC}     ${SARI}HOCA${NC} - Yapay Zeka PRD Üreteci                    ${CAMGOBEGI}║${NC}"
    echo -e "${CAMGOBEGI}║${NC}     \"Söyle bakalım, ne yapacağız?\"                    ${CAMGOBEGI}║${NC}"
    echo -e "${CAMGOBEGI}╚═══════════════════════════════════════════════════════╝${NC}"
    echo ""

    # Bağımlılıkları kontrol et
    if ! command -v jq &> /dev/null; then
        log_hata "jq gerekli. Kurulum: brew install jq"
        exit 1
    fi

    if ! command -v claude &> /dev/null; then
        log_hata "Claude CLI bulunamadı. Kurulum: npm install -g @anthropic-ai/claude-code"
        exit 1
    fi

    # Yığını tespit et
    detect_stack

    # İstenirse yığını göster ve çık
    if $SADECE_TESPIT; then
        display_stack
        exit 0
    fi

    # Plans klasörünü oluştur
    mkdir -p "$PLANS_DIR"

    # YZ analizini çalıştır
    analyze_with_ai

    # Dosya adı oluştur
    if [[ -z "$OUTPUT_FILE" ]]; then
        local safe_title="${(L)PRD_TITLE}"
        safe_title="${safe_title// /-}"
        safe_title="${safe_title//[^a-zA-Z0-9-]/}"
        OUTPUT_FILE="$PLANS_DIR/ozellik-${safe_title}-${TIMESTAMP}.json"
    elif [[ "$OUTPUT_FILE" != /* ]]; then
        OUTPUT_FILE="$PLANS_DIR/$OUTPUT_FILE"
    fi
    [[ "$OUTPUT_FILE" != *.json ]] && OUTPUT_FILE="${OUTPUT_FILE}.json"

    # Oluştur ve göster
    generate_json "$OUTPUT_FILE"
    show_summary "$OUTPUT_FILE"

    # Alican'ı başlatmayı öner
    echo ""
    if prompt_yn "Alican'ı bu planla başlatmak ister misin?"; then
        echo ""
        local iterations=$(prompt_input "Kaç tur?" "${#PRD_TASKS[@]}")
        echo ""
        log_bilgi "Alican başlatılıyor..."
        echo -e "${MAGENTA}[HOCA]${NC} Haydi Alican, çalışmaya başla!"
        exec "$SCRIPT_DIR/alican.sh" --root "$PROJECT_ROOT" -p "$OUTPUT_FILE" "$iterations"
    else
        echo ""
        log_bilgi "Alican'ı manuel başlatmak için:"
        echo -e "  ${CAMGOBEGI}\"$SCRIPT_DIR/alican.sh\" --root \"$PROJECT_ROOT\" -p \"$OUTPUT_FILE\" ${#PRD_TASKS[@]}${NC}"
        echo ""
    fi
}

main "$@"
