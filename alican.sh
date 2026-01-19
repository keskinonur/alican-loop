#!/usr/bin/env zsh
#
# alican.sh - Otonom Yapay Zeka Kodlama Döngüsü (Proje Farkındalıklı)
# Alican karakterinden ilham alındı - "Hocam, çalışıyorum!"
#
# Kullanım: ./alican.sh [seçenekler] <tur_sayısı>
#
# Seçenekler:
#   -m, --mod <mod>        Çalışma modu: ozellik|hata|duzenleme|test (varsayılan: ozellik)
#   -p, --plan <dosya>     Çalışılacak plan dosyası (varsayılan: otomatik)
#   -r, --root <dir>       Proje kökü (varsayılan: bulunduğun dizin)
#   -d, --kuru-calistir    Çalıştırmadan ne yapılacağını göster
#   -v, --ayrintili        Ayrıntılı çıktı
#   -c, --devam            Son oturumdan devam et
#   --tespit               Proje teknoloji yığınını tespit edip göster
#   -h, --yardim           Bu yardım mesajını göster
#
# Örnekler:
#   ./alican.sh 5                       # 5 tur özellik modu
#   ./alican.sh -m hata 3               # 3 tur hata düzeltme
#   ./alican.sh -r /path/to/project 3   # Belirli proje kökü, 3 tur
#   ./alican.sh -p .alican/plans/kimlik.json 2  # Belirli plan, 2 tur
#   ./alican.sh --tespit                # Teknoloji yığınını göster
#
# Kaynak: https://ghuntley.com/ralph/
# Ayrıca: https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents

set -euo pipefail

# Çıktı renkleri
readonly KIRMIZI='\033[0;31m'
readonly YESIL='\033[0;32m'
readonly SARI='\033[1;33m'
readonly MAVI='\033[0;34m'
readonly CAMGOBEGI='\033[0;36m'
readonly MAGENTA='\033[0;35m'
readonly KALIN='\033[1m'
readonly NC='\033[0m' # Renk yok

# Yapılandırma
readonly SCRIPT_DIR="${0:A:h}"
PROJECT_ROOT=""
ALICAN_DIR=""
PLANS_DIR=""
PROGRESS_FILE=""
CONFIG_FILE=""
readonly TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")

# Varsayılan değerler
MOD="ozellik"
PLAN_FILE=""
PROJECT_ROOT_OVERRIDE=""
KURU_CALISTIR=false
AYRINTILI=false
DEVAM=false
SADECE_TESPIT=false
TUR_SAYISI=1

# Tespit edilen yığın (detect_stack ile doldurulur)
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

# Alican replikeri
readonly REPLIKLER=(
    "Hocam, çalışıyorum!"
    "Bir dakika hocam..."
    "Hemen hallederim hocam!"
    "Bakıyorum hocam!"
    "Düzeltiyorum hocam!"
    "Tamam hocam, anladım!"
)

# Rastgele replik seç
rastgele_replik() {
    echo "${REPLIKLER[$((RANDOM % ${#REPLIKLER[@]} + 1))]}"
}

# Log fonksiyonları
log_bilgi() { echo -e "${MAVI}[BİLGİ]${NC} $1"; }
log_tamam() { echo -e "${YESIL}[TAMAM]${NC} $1"; }
log_uyari() { echo -e "${SARI}[UYARI]${NC} $1"; }
log_hata() { echo -e "${KIRMIZI}[HATA]${NC} $1" >&2; }
log_adim() { echo -e "${CAMGOBEGI}[ADIM]${NC} $1"; }
log_tespit() { echo -e "${MAGENTA}[TESPİT]${NC} $1"; }
log_alican() { echo -e "${SARI}[ALİCAN]${NC} $(rastgele_replik)"; }

# Yardım göster
show_help() {
    cat << 'EOF'
Kullanım:
  ./alican.sh [seçenekler] <tur_sayısı>
  ./alican.sh tespit [--root <dir>]

Seçenekler:
  -m, --mod <mod>        Çalışma modu: ozellik|hata|duzenleme|test (varsayılan: ozellik)
  -p, --plan <dosya>     Çalışılacak plan dosyası (varsayılan: otomatik)
  -r, --root <dir>       Proje kökü (varsayılan: bulunduğun dizin)
  -d, --kuru-calistir    Çalıştırmadan ne yapılacağını göster
  -v, --ayrintili        Ayrıntılı çıktı
  -c, --devam            Son oturumdan devam et
  --tespit               Proje teknoloji yığınını tespit edip göster
  -h, --yardim           Bu yardım mesajını göster

Komutlar:
  tespit, surahi         Proje yığınını tespit edip göster
  help, yardim           Yardım göster

Örnekler:
  ./alican.sh 5
  ./alican.sh -m hata 3
  ./alican.sh -r /path/to/project 3
  ./alican.sh -p .alican/plans/kimlik.json 2
  ./alican.sh tespit --root /path/to/project
EOF
    exit 0
}

# Argümanları ayrıştır
parse_args() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            -m|--mod)
                MOD="$2"
                shift 2
                ;;
            -p|--plan)
                PLAN_FILE="$2"
                shift 2
                ;;
            -r|--root|--project)
                PROJECT_ROOT_OVERRIDE="$2"
                shift 2
                ;;
            -d|--kuru-calistir)
                KURU_CALISTIR=true
                shift
                ;;
            -v|--ayrintili)
                AYRINTILI=true
                shift
                ;;
            -c|--devam)
                DEVAM=true
                shift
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
            *)
                if [[ "$1" =~ ^[0-9]+$ ]]; then
                    TUR_SAYISI="$1"
                else
                    log_hata "Bilinmeyen seçenek: $1"
                    exit 1
                fi
                shift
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
    PROGRESS_FILE="$ALICAN_DIR/progress.txt"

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
    log_adim "Proje yığını tespit ediliyor..."

    # Önce yapılandırma dosyasını kontrol et
    if [[ -n "$CONFIG_FILE" && -f "$CONFIG_FILE" ]]; then
        log_bilgi "$(basename "$CONFIG_FILE") bulundu, özel ayarlar kullanılıyor"
        STACK_JSON=$(cat "$CONFIG_FILE")
    else
        STACK_JSON=$(detect_project_stack "$PROJECT_ROOT")
    fi

    # JSON ayrıştır (jq varsa kullan, yoksa grep/sed)
    if command -v jq &> /dev/null; then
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
    else
        # jq olmadan yedek ayrıştırma
        PROJECT_NAME=$(echo "$STACK_JSON" | grep -o '"projectName"[[:space:]]*:[[:space:]]*"[^"]*"' | sed 's/.*: *"//' | sed 's/".*//')
        PKG_MANAGER=$(echo "$STACK_JSON" | grep -o '"packageManager"[[:space:]]*:[[:space:]]*"[^"]*"' | sed 's/.*: *"//' | sed 's/".*//')
        RUNTIME=$(echo "$STACK_JSON" | grep -o '"runtime"[[:space:]]*:[[:space:]]*"[^"]*"' | sed 's/.*: *"//' | sed 's/".*//')
        FRONTEND=$(echo "$STACK_JSON" | grep -o '"frontend"[[:space:]]*:[[:space:]]*"[^"]*"' | sed 's/.*: *"//' | sed 's/".*//')
        BACKEND=$(echo "$STACK_JSON" | grep -o '"backend"[[:space:]]*:[[:space:]]*"[^"]*"' | sed 's/.*: *"//' | sed 's/".*//')
        DATABASE=$(echo "$STACK_JSON" | grep -o '"database"[[:space:]]*:[[:space:]]*"[^"]*"' | sed 's/.*: *"//' | sed 's/".*//')
        ORM=$(echo "$STACK_JSON" | grep -o '"orm"[[:space:]]*:[[:space:]]*"[^"]*"' | sed 's/.*: *"//' | sed 's/".*//')
        BUILD_CMD=$(echo "$STACK_JSON" | grep -o '"build"[[:space:]]*:[[:space:]]*"[^"]*"' | sed 's/.*: *"//' | sed 's/".*//')
        LINT_CMD=$(echo "$STACK_JSON" | grep -o '"lint"[[:space:]]*:[[:space:]]*"[^"]*"' | sed 's/.*: *"//' | sed 's/".*//')
        TEST_CMD=$(echo "$STACK_JSON" | grep -o '"test"[[:space:]]*:[[:space:]]*"[^"]*"' | sed 's/.*: *"//' | sed 's/".*//')
        HAS_CLAUDE_MD=$(echo "$STACK_JSON" | grep -o '"hasClaudeMd"[[:space:]]*:[[:space:]]*[a-z]*' | sed 's/.*: *//')
        TYPESCRIPT=$(echo "$STACK_JSON" | grep -o '"typescript"[[:space:]]*:[[:space:]]*[a-z]*' | sed 's/.*: *//')
        I18N=$(echo "$STACK_JSON" | grep -o '"i18n"[[:space:]]*:[[:space:]]*"[^"]*"' | sed 's/.*: *"//' | sed 's/".*//')
    fi

    log_tamam "Tespit edildi: $PROJECT_NAME"
}

# Tespit edilen yığını göster
display_stack() {
    echo ""
    echo -e "${KALIN}${CAMGOBEGI}Tespit Edilen Teknoloji Yığını${NC}"
    echo "═══════════════════════════════════════════════════════════"
    echo ""
    echo -e "  ${KALIN}Proje:${NC}          $PROJECT_NAME"
    echo -e "  ${KALIN}Çalışma Ortamı:${NC} $RUNTIME"
    echo -e "  ${KALIN}Paket Yöneticisi:${NC} $PKG_MANAGER"
    echo -e "  ${KALIN}TypeScript:${NC}     $TYPESCRIPT"
    echo ""
    echo -e "  ${KALIN}Önyüz:${NC}          $FRONTEND"
    echo -e "  ${KALIN}Arkayüz:${NC}        $BACKEND"
    echo -e "  ${KALIN}Veritabanı:${NC}     $DATABASE"
    echo -e "  ${KALIN}ORM:${NC}            $ORM"
    echo -e "  ${KALIN}i18n:${NC}           $I18N"
    echo ""
    echo -e "  ${KALIN}Komutlar:${NC}"
    [[ -n "$BUILD_CMD" ]] && echo -e "    Derleme: ${CAMGOBEGI}$BUILD_CMD${NC}"
    [[ -n "$LINT_CMD" ]] && echo -e "    Lint:    ${CAMGOBEGI}$LINT_CMD${NC}"
    [[ -n "$TEST_CMD" ]] && echo -e "    Test:    ${CAMGOBEGI}$TEST_CMD${NC}"
    echo ""
    echo -e "  ${KALIN}CLAUDE.md:${NC}      $HAS_CLAUDE_MD"
    echo ""
    echo "═══════════════════════════════════════════════════════════"
    echo ""
}

# Ortamı doğrula
validate_env() {
    log_adim "Ortam doğrulanıyor..."

    # Claude CLI var mı kontrol et
    if ! command -v claude &> /dev/null; then
        log_hata "Claude CLI bulunamadı. Kurulum: npm install -g @anthropic-ai/claude-code"
        exit 1
    fi

    # Proje kökü var mı kontrol et
    if [[ ! -d "$PROJECT_ROOT" ]]; then
        log_hata "Proje kökü bulunamadı: $PROJECT_ROOT"
        exit 1
    fi

    # Plans klasörünü oluştur
    mkdir -p "$PLANS_DIR"

    # İlerleme dosyasını oluştur
    if [[ ! -f "$PROGRESS_FILE" ]]; then
        cat > "$PROGRESS_FILE" << EOF
# $PROJECT_NAME İlerleme Günlüğü
# Bu dosya Alican oturumları arasında ilerlemeyi takip eder
# Format: [ZAMAN] [MOD] [DURUM] - Açıklama

================================================================================
OTURUM GEÇMİŞİ
================================================================================

EOF
        log_bilgi "Yeni ilerleme dosyası oluşturuldu"
    fi

    log_tamam "Ortam doğrulandı"
}

# Çalışılacak en iyi planı bul
find_plan() {
    if [[ -n "$PLAN_FILE" ]]; then
        if [[ -f "$PLAN_FILE" ]]; then
            echo "$PLAN_FILE"
            return
        fi

        if [[ "$PLAN_FILE" != /* ]]; then
            if [[ -f "$PROJECT_ROOT/$PLAN_FILE" ]]; then
                echo "$PROJECT_ROOT/$PLAN_FILE"
                return
            fi

            if [[ "$PLAN_FILE" == plans/* ]]; then
                local mapped_plan="$PLANS_DIR/${PLAN_FILE#plans/}"
                if [[ -f "$mapped_plan" ]]; then
                    echo "$mapped_plan"
                    return
                fi
            fi
        fi

        if [[ -f "$PLANS_DIR/$PLAN_FILE" ]]; then
            echo "$PLANS_DIR/$PLAN_FILE"
            return
        fi

        log_hata "Plan dosyası bulunamadı: $PLAN_FILE"
        exit 1
    fi

    # En son plan dosyasını bul
    setopt local_options null_glob
    local plans=("$PLANS_DIR"/*.json)
    local filtered_plans=()
    local plan
    local plan_file

    for plan_file in "${plans[@]}"; do
        [[ "$plan_file" == *example* ]] || filtered_plans+=("$plan_file")
    done

    if (( ${#filtered_plans[@]} > 0 )); then
        plan=$(ls -t -- "${filtered_plans[@]}" 2>/dev/null | head -1)
    fi

    if [[ -z "$plan" ]]; then
        log_uyari "$PLANS_DIR içinde plan dosyası bulunamadı"
        log_bilgi "Oluşturmak için: \"$SCRIPT_DIR/hoca.sh\" --root \"$PROJECT_ROOT\""
        echo ""
        return
    fi

    echo "$plan"
}

# Yığına özgü teknoloji bağlamı oluştur
build_tech_context() {
    local context=""

    context+="TEKNOLOJİ YIĞINI:\n"
    context+="- Çalışma Ortamı: $RUNTIME ($PKG_MANAGER)\n"
    [[ "$FRONTEND" != "none" ]] && context+="- Önyüz: $FRONTEND\n"
    [[ "$BACKEND" != "none" ]] && context+="- Arkayüz: $BACKEND\n"
    [[ "$DATABASE" != "unknown" ]] && context+="- Veritabanı: $DATABASE"
    [[ "$ORM" != "none" ]] && context+=" ($ORM ORM ile)"
    context+="\n"
    [[ "$TYPESCRIPT" == "true" ]] && context+="- Dil: TypeScript\n"
    [[ "$I18N" != "none" ]] && context+="- i18n: $I18N\n"

    echo -e "$context"
}

# Yığına özgü doğrulama komutları oluştur
build_verification_commands() {
    local commands=""

    if [[ -n "$LINT_CMD" ]]; then
        commands+="- Commit öncesi '$LINT_CMD' çalıştır\n"
    fi

    if [[ -n "$BUILD_CMD" ]]; then
        commands+="- Uygulamanın derlenmesini sağla: '$BUILD_CMD'\n"
    fi

    if [[ -n "$TEST_CMD" ]]; then
        commands+="- Gerekirse testleri çalıştır: '$TEST_CMD'\n"
    fi

    echo -e "$commands"
}

# Mod ve tespit edilen yığına göre prompt oluştur
build_prompt() {
    local plan="$1"
    local iteration="$2"

    local tech_context=$(build_tech_context)
    local verification=$(build_verification_commands)

    local base_prompt=""

    # Ortak bağlam başlığı
    local context_files="OKUNACAK BAĞLAM DOSYALARI:\n"
    local plan_display="$plan"
    local progress_display="$PROGRESS_FILE"
    [[ -n "$plan" && "$plan" == "$PROJECT_ROOT/"* ]] && plan_display="${plan#$PROJECT_ROOT/}"
    [[ -n "$PROGRESS_FILE" && "$PROGRESS_FILE" == "$PROJECT_ROOT/"* ]] && progress_display="${PROGRESS_FILE#$PROJECT_ROOT/}"

    [[ "$HAS_CLAUDE_MD" == "true" ]] && context_files+="- @CLAUDE.md (proje dokümantasyonu)\n"
    [[ -f "$PROJECT_ROOT/todo.md" ]] && context_files+="- @todo.md (proje yapılacaklar listesi)\n"
    [[ -n "$plan" ]] && context_files+="- @$plan_display (özellik planı)\n"
    [[ -f "$PROGRESS_FILE" ]] && context_files+="- @$progress_display (oturum geçmişi)\n"

    # Mod adını İngilizce'ye çevir (Claude için)
    local mode_en="feature"
    case $MOD in
        ozellik) mode_en="feature" ;;
        hata) mode_en="bugfix" ;;
        duzenleme) mode_en="refactor" ;;
        test) mode_en="test" ;;
        *) mode_en="$MOD" ;;
    esac

    case $MOD in
        ozellik|feature)
            base_prompt="$PROJECT_NAME projesi üzerinde çalışıyorsun.

$tech_context

$(echo -e "$context_files")

GÖREVİN (Tur $iteration):
1. İlerleme dosyasını inceleyerek önceki oturumlarda ne yapıldığını anla
2. Bağlam için git status ve son commitleri kontrol et
3. TEK en yüksek öncelikli tamamlanmamış görevi bul
4. SADECE o görevi tamamen uygula
5. Gerekirse testler yaz
6. progress.txt'i başardıklarınla güncelle
7. Odaklı bir git commit yap

DOĞRULAMA:
$(echo -e "$verification")

KISITLAMALAR:
- Her turda TEK görev üzerinde çalış - her şeyi bitirmeye çalışma
- Engelleyici sorunlarla karşılaşırsan progress.txt'e belgele
- Tüm görevler tamamlandıysa çıktı: <complete>ALL_TASKS_DONE</complete>"
            ;;
        hata|bugfix)
            base_prompt="$PROJECT_NAME projesinde hata düzeltiyorsun.

$tech_context

BAĞLAM DOSYALARI:
$(echo -e "$context_files")

GÖREVİN (Tur $iteration):
1. Sorunları bulmak için lint/tip kontrollerini çalıştır
2. Çalışma zamanı hatalarını kontrol et
3. Bulduğun EN KRİTİK hatayı düzelt
4. Düzeltmeyi progress.txt'e belgele
5. Düzeltme ile git commit yap

DOĞRULAMA:
$(echo -e "$verification")

KISITLAMALAR:
- Her seferinde TEK hata düzelt
- Düzeltmenin diğer işlevleri bozmadığından emin ol
- Mümkünse regresyon testi ekle
- Hata bulunamazsa çıktı: <complete>NO_BUGS_FOUND</complete>"
            ;;
        duzenleme|refactor)
            base_prompt="$PROJECT_NAME kodunu düzenliyorsun (refactoring).

$tech_context

BAĞLAM DOSYALARI:
$(echo -e "$context_files")

GÖREVİN (Tur $iteration):
1. Düzenleme gerektiren kodu belirle (tekrarlama, karmaşıklık vb.)
2. TEK düzenleme fırsatı seç
3. İşlevselliği koruyarak düzenlemeyi uygula
4. Mevcut tüm işlevlerin hala çalıştığından emin ol
5. Değişiklikleri progress.txt'e belgele
6. Git commit yap

DOĞRULAMA:
$(echo -e "$verification")

KISITLAMALAR:
- Her turda TEK düzenleme
- İşlevsellik değişikliği yok
- Kod temizse çıktı: <complete>CODE_CLEAN</complete>"
            ;;
        test)
            base_prompt="$PROJECT_NAME projesine testler ekliyorsun.

$tech_context

BAĞLAM DOSYALARI:
$(echo -e "$context_files")

GÖREVİN (Tur $iteration):
1. Test edilmemiş kod veya eksik test kapsamı bul
2. TEK bileşen/fonksiyon için testler yaz
3. Testlerin geçtiğinden emin ol
4. progress.txt'e belgele
5. Git commit yap

DOĞRULAMA:
$(echo -e "$verification")

KISITLAMALAR:
- Her turda TEK test paketi
- Testler gerçekten davranışı test etmeli
- Mevcut test kalıplarını takip et
- Kapsam tamamsa çıktı: <complete>TESTS_COMPLETE</complete>"
            ;;
        *)
            log_hata "Bilinmeyen mod: $MOD"
            exit 1
            ;;
    esac

    echo "$base_prompt"
}

# Oturum başlangıcını logla
log_session_start() {
    local plan="$1"

    cat >> "$PROGRESS_FILE" << EOF

--------------------------------------------------------------------------------
[$TIMESTAMP] OTURUM BAŞLADI
Proje: $PROJECT_NAME | Mod: $MOD | Tur: $TUR_SAYISI | Plan: ${plan:-yok}
Yığın: $RUNTIME + $FRONTEND + $BACKEND + $DATABASE
--------------------------------------------------------------------------------

EOF
}

# Turu logla
log_iteration() {
    local iteration="$1"
    local iter_status="$2"

    echo "[$TIMESTAMP] [Tur $iteration] [$MOD] $iter_status" >> "$PROGRESS_FILE"
}

# Tek tur çalıştır
run_iteration() {
    local iteration="$1"
    local plan="$2"

    echo ""
    log_adim "=========================================="
    log_adim "TUR $iteration / $TUR_SAYISI"
    log_adim "=========================================="
    echo ""
    log_alican

    local prompt=$(build_prompt "$plan" "$iteration")

    if $AYRINTILI; then
        echo -e "${CAMGOBEGI}Prompt:${NC}"
        echo "$prompt"
        echo ""
    fi

    if $KURU_CALISTIR; then
        log_uyari "[KURU ÇALIŞTIRMA] Yukarıdaki prompt ile claude çalıştırılacaktı"
        return 0
    fi

    # Proje köküne geç
    cd "$PROJECT_ROOT"

    # Claude'u çalıştır
    local result
    result=$(claude -p --permission-mode acceptEdits "$prompt" 2>&1) || true

    echo "$result"

    # Tamamlanma sinyallerini kontrol et
    if [[ "$result" == *"<complete>ALL_TASKS_DONE</complete>"* ]]; then
        log_tamam "Tüm ödevler bitti!"
        log_iteration "$iteration" "TAMAMLANDI - Tüm görevler bitti"
        return 1  # Durma sinyali
    fi

    if [[ "$result" == *"<complete>NO_BUGS_FOUND</complete>"* ]]; then
        log_tamam "Hata bulunamadı!"
        log_iteration "$iteration" "TAMAMLANDI - Hata bulunamadı"
        return 1
    fi

    if [[ "$result" == *"<complete>CODE_CLEAN</complete>"* ]]; then
        log_tamam "Kod temiz!"
        log_iteration "$iteration" "TAMAMLANDI - Kod temiz"
        return 1
    fi

    if [[ "$result" == *"<complete>TESTS_COMPLETE</complete>"* ]]; then
        log_tamam "Test kapsamı tamamlandı!"
        log_iteration "$iteration" "TAMAMLANDI - Testler tamam"
        return 1
    fi

    log_iteration "$iteration" "BİTTİ - Tur tamamlandı"
    return 0
}

# Ana çalıştırma
main() {
    parse_args "$@"
    resolve_project_root

    # Önce proje yığınını tespit et
    detect_stack

    # Sadece tespit isteniyorsa göster ve çık
    if $SADECE_TESPIT; then
        display_stack
        exit 0
    fi

    echo ""
    echo -e "${CAMGOBEGI}╔═══════════════════════════════════════════════╗${NC}"
    echo -e "${CAMGOBEGI}║${NC}     ${SARI}ALİCAN${NC} - Otonom Kodlama Döngüsü         ${CAMGOBEGI}║${NC}"
    echo -e "${CAMGOBEGI}║${NC}         \"Hocam, çalışıyorum!\"               ${CAMGOBEGI}║${NC}"
    echo -e "${CAMGOBEGI}╚═══════════════════════════════════════════════╝${NC}"
    echo ""

    log_bilgi "Proje: $PROJECT_NAME"
    log_bilgi "Yığın: $RUNTIME + ${FRONTEND:-yok} + ${BACKEND:-yok}"
    log_bilgi "Mod: $MOD"
    log_bilgi "Tur Sayısı: $TUR_SAYISI"
    $KURU_CALISTIR && log_uyari "KURU ÇALIŞTIRMA MODU"

    validate_env

    local plan=$(find_plan)
    [[ -n "$plan" ]] && log_bilgi "Plan: $plan"

    if ! $DEVAM; then
        log_session_start "$plan"
    fi

    for ((i=1; i<=TUR_SAYISI; i++)); do
        if ! run_iteration "$i" "$plan"; then
            log_tamam "Erken durduruluyor - tamamlanma sinyali alındı"
            break
        fi

        if ((i < TUR_SAYISI)); then
            log_bilgi "2 saniye bekleniyor..."
            sleep 2
        fi
    done

    echo ""
    log_tamam "Alican oturumu tamamlandı!"
    echo -e "${SARI}[ALİCAN]${NC} Hocam, bitti! Başka ödev var mı?"
    echo ""
}

main "$@"
