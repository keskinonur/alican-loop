#!/usr/bin/env zsh
#
# surahi.sh - Proje Teknoloji Yığını Tespiti (Auto-detect project tech stack)
#
# Sürahi Hanım karakterinden ilham alındı - "İnce İnce Yasemince"deki
# her şeyi bilen, tüm sırları çözen karakter gibi, bu script de
# projenizdeki tüm teknolojileri tespit eder!
#
# This script analyzes a project directory and outputs a JSON configuration
# describing the detected technologies, commands, and patterns.
#
# Usage: ./surahi.sh [project_root]
#
# Output: JSON object with detected configuration
#
# Can be sourced by other scripts:
#   source surahi.sh
#   config=$(detect_project_stack "/path/to/project")

set -euo pipefail

# Detect package manager
detect_package_manager() {
    local root="$1"

    if [[ -f "$root/bun.lockb" ]] || [[ -f "$root/bun.lock" ]]; then
        echo "bun"
    elif [[ -f "$root/pnpm-lock.yaml" ]]; then
        echo "pnpm"
    elif [[ -f "$root/yarn.lock" ]]; then
        echo "yarn"
    elif [[ -f "$root/package-lock.json" ]]; then
        echo "npm"
    elif [[ -f "$root/uv.lock" ]] || [[ -f "$root/pyproject.toml" ]]; then
        echo "uv"
    elif [[ -f "$root/Pipfile.lock" ]]; then
        echo "pipenv"
    elif [[ -f "$root/requirements.txt" ]]; then
        echo "pip"
    elif [[ -f "$root/Cargo.lock" ]]; then
        echo "cargo"
    elif [[ -f "$root/go.mod" ]]; then
        echo "go"
    elif [[ -f "$root/Package.swift" ]]; then
        echo "swift"
    elif [[ -f "$root/Gemfile.lock" ]]; then
        echo "bundler"
    elif [[ -f "$root/composer.lock" ]]; then
        echo "composer"
    else
        echo "unknown"
    fi
}

# Detect runtime/language
detect_runtime() {
    local root="$1"
    local pkg_manager="$2"

    case "$pkg_manager" in
        bun)
            echo "bun"
            ;;
        npm|yarn|pnpm)
            if [[ -f "$root/.nvmrc" ]] || [[ -f "$root/.node-version" ]]; then
                echo "node"
            else
                echo "node"
            fi
            ;;
        uv|pip|pipenv)
            echo "python"
            ;;
        cargo)
            echo "rust"
            ;;
        go)
            echo "go"
            ;;
        swift)
            echo "swift"
            ;;
        bundler)
            echo "ruby"
            ;;
        composer)
            echo "php"
            ;;
        *)
            echo "unknown"
            ;;
    esac
}

# Get all package.json contents (root + workspaces)
get_all_pkg_content() {
    local root="$1"
    local content=""
    setopt local_options null_glob

    # Root package.json
    [[ -f "$root/package.json" ]] && content+=$(cat "$root/package.json" 2>/dev/null)

    # Check common workspace locations
    for pkg in "$root"/apps/*/package.json "$root"/packages/*/package.json; do
        [[ -f "$pkg" ]] && content+=$(cat "$pkg" 2>/dev/null)
    done

    echo "$content"
}

# Detect frontend framework
detect_frontend() {
    local root="$1"
    local result="none"

    # Check all package.json files (root + workspaces)
    local pkg_content
    pkg_content=$(get_all_pkg_content "$root")

    if echo "$pkg_content" | grep -q '"next"'; then
        result="nextjs"
    elif echo "$pkg_content" | grep -q '"nuxt"'; then
        result="nuxt"
    elif echo "$pkg_content" | grep -q '"@angular/core"'; then
        result="angular"
    elif echo "$pkg_content" | grep -q '"svelte"'; then
        result="svelte"
    elif echo "$pkg_content" | grep -q '"vue"'; then
        result="vue"
    elif echo "$pkg_content" | grep -q '"react"'; then
        result="react"
    elif echo "$pkg_content" | grep -q '"solid-js"'; then
        result="solid"
    elif echo "$pkg_content" | grep -q '"preact"'; then
        result="preact"
    fi

    echo "$result"
}

# Detect backend framework
detect_backend() {
    local root="$1"
    local result="none"

    # Check package.json for JS/TS projects
    if [[ -f "$root/package.json" ]]; then
        local pkg_content
        pkg_content=$(cat "$root/package.json" 2>/dev/null || echo "{}")

        if echo "$pkg_content" | grep -q '"hono"'; then
            result="hono"
        elif echo "$pkg_content" | grep -q '"express"'; then
            result="express"
        elif echo "$pkg_content" | grep -q '"fastify"'; then
            result="fastify"
        elif echo "$pkg_content" | grep -q '"koa"'; then
            result="koa"
        elif echo "$pkg_content" | grep -q '"nestjs"'; then
            result="nestjs"
        elif echo "$pkg_content" | grep -q '"@remix-run"'; then
            result="remix"
        fi
    fi

    # Check for Python frameworks
    if [[ -f "$root/pyproject.toml" ]] || [[ -f "$root/requirements.txt" ]]; then
        local py_deps=""
        [[ -f "$root/pyproject.toml" ]] && py_deps=$(cat "$root/pyproject.toml" 2>/dev/null)
        [[ -f "$root/requirements.txt" ]] && py_deps="$py_deps $(cat "$root/requirements.txt" 2>/dev/null)"

        if echo "$py_deps" | grep -qi "fastapi"; then
            result="fastapi"
        elif echo "$py_deps" | grep -qi "django"; then
            result="django"
        elif echo "$py_deps" | grep -qi "flask"; then
            result="flask"
        fi
    fi

    # Check for Go frameworks
    if [[ -f "$root/go.mod" ]]; then
        local go_deps
        go_deps=$(cat "$root/go.mod" 2>/dev/null || echo "")

        if echo "$go_deps" | grep -q "gin-gonic"; then
            result="gin"
        elif echo "$go_deps" | grep -q "echo"; then
            result="echo"
        elif echo "$go_deps" | grep -q "fiber"; then
            result="fiber"
        fi
    fi

    # Check for Ruby frameworks
    if [[ -f "$root/Gemfile" ]]; then
        local gem_deps
        gem_deps=$(cat "$root/Gemfile" 2>/dev/null || echo "")

        if echo "$gem_deps" | grep -q "rails"; then
            result="rails"
        elif echo "$gem_deps" | grep -q "sinatra"; then
            result="sinatra"
        fi
    fi

    # Check for PHP frameworks
    if [[ -f "$root/composer.json" ]]; then
        local composer_deps
        composer_deps=$(cat "$root/composer.json" 2>/dev/null || echo "{}")

        if echo "$composer_deps" | grep -q "laravel"; then
            result="laravel"
        elif echo "$composer_deps" | grep -q "symfony"; then
            result="symfony"
        fi
    fi

    echo "$result"
}

# Detect database/ORM
detect_database() {
    local root="$1"
    local db="unknown"
    local orm="none"
    setopt local_options null_glob

    if [[ -f "$root/package.json" ]]; then
        local pkg_content
        pkg_content=$(cat "$root/package.json" 2>/dev/null || echo "{}")

        # ORM detection
        if echo "$pkg_content" | grep -q '"drizzle-orm"'; then
            orm="drizzle"
        elif echo "$pkg_content" | grep -q '"prisma"'; then
            orm="prisma"
        elif echo "$pkg_content" | grep -q '"typeorm"'; then
            orm="typeorm"
        elif echo "$pkg_content" | grep -q '"sequelize"'; then
            orm="sequelize"
        elif echo "$pkg_content" | grep -q '"mongoose"'; then
            orm="mongoose"
            db="mongodb"
        fi
    fi

    # Database type from config files
    if [[ -f "$root/drizzle.config.ts" ]] || [[ -f "$root/packages/db/drizzle.config.ts" ]]; then
        local drizzle_config=""
        [[ -f "$root/drizzle.config.ts" ]] && drizzle_config=$(cat "$root/drizzle.config.ts" 2>/dev/null)
        [[ -f "$root/packages/db/drizzle.config.ts" ]] && drizzle_config=$(cat "$root/packages/db/drizzle.config.ts" 2>/dev/null)

        if echo "$drizzle_config" | grep -q 'sqlite'; then
            db="sqlite"
        elif echo "$drizzle_config" | grep -q 'postgres'; then
            db="postgresql"
        elif echo "$drizzle_config" | grep -q 'mysql'; then
            db="mysql"
        fi
    fi

    # Check for database files
    local db_files=("$root"/data/*.db "$root"/*.db)
    (( ${#db_files[@]} > 0 )) && db="sqlite"

    echo "$db|$orm"
}

# Detect build tool
detect_build_tool() {
    local root="$1"

    if [[ -f "$root/vite.config.ts" ]] || [[ -f "$root/vite.config.js" ]] || \
       [[ -f "$root/apps/web/vite.config.ts" ]]; then
        echo "vite"
    elif [[ -f "$root/webpack.config.js" ]]; then
        echo "webpack"
    elif [[ -f "$root/rollup.config.js" ]]; then
        echo "rollup"
    elif [[ -f "$root/esbuild.config.js" ]]; then
        echo "esbuild"
    elif [[ -f "$root/turbo.json" ]]; then
        echo "turbo"
    elif [[ -f "$root/next.config.js" ]] || [[ -f "$root/next.config.mjs" ]]; then
        echo "next"
    else
        echo "none"
    fi
}

# Detect test framework
detect_test_framework() {
    local root="$1"

    if [[ -f "$root/package.json" ]]; then
        local pkg_content
        pkg_content=$(cat "$root/package.json" 2>/dev/null || echo "{}")

        if echo "$pkg_content" | grep -q '"vitest"'; then
            echo "vitest"
        elif echo "$pkg_content" | grep -q '"jest"'; then
            echo "jest"
        elif echo "$pkg_content" | grep -q '"mocha"'; then
            echo "mocha"
        elif echo "$pkg_content" | grep -q '"ava"'; then
            echo "ava"
        elif echo "$pkg_content" | grep -q '"playwright"'; then
            echo "playwright"
        elif echo "$pkg_content" | grep -q '"cypress"'; then
            echo "cypress"
        else
            echo "none"
        fi
    elif [[ -f "$root/pyproject.toml" ]] || [[ -f "$root/pytest.ini" ]]; then
        echo "pytest"
    elif [[ -f "$root/Cargo.toml" ]]; then
        echo "cargo-test"
    elif [[ -f "$root/go.mod" ]]; then
        echo "go-test"
    else
        echo "none"
    fi
}

# Detect CSS framework
detect_css_framework() {
    local root="$1"

    if [[ -f "$root/tailwind.config.js" ]] || [[ -f "$root/tailwind.config.ts" ]] || \
       [[ -f "$root/apps/web/tailwind.config.js" ]]; then
        echo "tailwind"
    elif [[ -f "$root/package.json" ]]; then
        local pkg_content
        pkg_content=$(cat "$root/package.json" 2>/dev/null || echo "{}")

        if echo "$pkg_content" | grep -q '"styled-components"'; then
            echo "styled-components"
        elif echo "$pkg_content" | grep -q '"@emotion"'; then
            echo "emotion"
        elif echo "$pkg_content" | grep -q '"sass"'; then
            echo "sass"
        else
            echo "css"
        fi
    else
        echo "css"
    fi
}

# Detect UI component library
detect_ui_library() {
    local root="$1"

    if [[ -f "$root/components.json" ]]; then
        echo "shadcn"
    elif [[ -f "$root/package.json" ]]; then
        local pkg_content
        pkg_content=$(cat "$root/package.json" 2>/dev/null || echo "{}")

        if echo "$pkg_content" | grep -q '"@radix-ui"'; then
            echo "radix"
        elif echo "$pkg_content" | grep -q '"@chakra-ui"'; then
            echo "chakra"
        elif echo "$pkg_content" | grep -q '"@mui/material"'; then
            echo "mui"
        elif echo "$pkg_content" | grep -q '"antd"'; then
            echo "antd"
        else
            echo "none"
        fi
    else
        echo "none"
    fi
}

# Detect monorepo structure
detect_monorepo() {
    local root="$1"

    if [[ -f "$root/pnpm-workspace.yaml" ]]; then
        echo "pnpm"
    elif [[ -f "$root/lerna.json" ]]; then
        echo "lerna"
    elif [[ -f "$root/nx.json" ]]; then
        echo "nx"
    elif [[ -f "$root/turbo.json" ]]; then
        echo "turbo"
    elif [[ -f "$root/package.json" ]]; then
        local pkg_content
        pkg_content=$(cat "$root/package.json" 2>/dev/null || echo "{}")
        if echo "$pkg_content" | grep -q '"workspaces"'; then
            echo "workspaces"
        else
            echo "none"
        fi
    else
        echo "none"
    fi
}

# Detect linting tools
detect_linting() {
    local root="$1"
    local linters=()

    [[ -f "$root/eslint.config.js" ]] || [[ -f "$root/.eslintrc.js" ]] || [[ -f "$root/.eslintrc.json" ]] && linters+=("eslint")
    [[ -f "$root/prettier.config.js" ]] || [[ -f "$root/.prettierrc" ]] && linters+=("prettier")
    [[ -f "$root/biome.json" ]] && linters+=("biome")
    [[ -f "$root/.ruff.toml" ]] || [[ -f "$root/ruff.toml" ]] && linters+=("ruff")
    [[ -f "$root/pyproject.toml" ]] && grep -q "black" "$root/pyproject.toml" 2>/dev/null && linters+=("black")
    [[ -f "$root/.golangci.yml" ]] && linters+=("golangci-lint")
    [[ -f "$root/rustfmt.toml" ]] && linters+=("rustfmt")

    if [[ ${#linters[@]} -eq 0 ]]; then
        echo "none"
    else
        IFS=','; echo "${linters[*]}"
    fi
}

# Detect TypeScript usage
detect_typescript() {
    local root="$1"

    if [[ -f "$root/tsconfig.json" ]] || [[ -f "$root/apps/web/tsconfig.json" ]] || \
       [[ -f "$root/apps/api/tsconfig.json" ]]; then
        echo "true"
    else
        echo "false"
    fi
}

# Detect i18n framework
detect_i18n() {
    local root="$1"

    local pkg_content
    pkg_content=$(get_all_pkg_content "$root")

    if echo "$pkg_content" | grep -q '"i18next"'; then
        echo "i18next"
    elif echo "$pkg_content" | grep -q '"react-intl"'; then
        echo "react-intl"
    elif echo "$pkg_content" | grep -q '"vue-i18n"'; then
        echo "vue-i18n"
    else
        echo "none"
    fi
}

# Get project name
detect_project_name() {
    local root="$1"

    if [[ -f "$root/package.json" ]]; then
        local name
        name=$(grep -o '"name"[[:space:]]*:[[:space:]]*"[^"]*"' "$root/package.json" | head -1 | sed 's/.*: *"//' | sed 's/".*//')
        if [[ -n "$name" ]]; then
            echo "$name"
            return
        fi
    fi

    if [[ -f "$root/pyproject.toml" ]]; then
        local name
        name=$(grep -o 'name[[:space:]]*=[[:space:]]*"[^"]*"' "$root/pyproject.toml" | head -1 | sed 's/.*= *"//' | sed 's/".*//')
        if [[ -n "$name" ]]; then
            echo "$name"
            return
        fi
    fi

    basename "$root"
}

# Check for CLAUDE.md
detect_claude_md() {
    local root="$1"

    if [[ -f "$root/CLAUDE.md" ]]; then
        echo "true"
    else
        echo "false"
    fi
}

# Build run commands based on detected stack
build_commands() {
    local pkg_manager="$1"
    local test_framework="$2"
    local build_tool="$3"
    local linters="$4"

    local run_prefix=""
    local install_cmd=""
    local dev_cmd=""
    local build_cmd=""
    local test_cmd=""
    local lint_cmd=""

    case "$pkg_manager" in
        bun)
            run_prefix="bun run"
            install_cmd="bun install"
            dev_cmd="bun run dev"
            build_cmd="bun run build"
            ;;
        npm)
            run_prefix="npm run"
            install_cmd="npm install"
            dev_cmd="npm run dev"
            build_cmd="npm run build"
            ;;
        yarn)
            run_prefix="yarn"
            install_cmd="yarn"
            dev_cmd="yarn dev"
            build_cmd="yarn build"
            ;;
        pnpm)
            run_prefix="pnpm"
            install_cmd="pnpm install"
            dev_cmd="pnpm dev"
            build_cmd="pnpm build"
            ;;
        uv)
            run_prefix="uv run"
            install_cmd="uv sync"
            dev_cmd="uv run python -m app"
            build_cmd="uv build"
            ;;
        pip)
            run_prefix="python -m"
            install_cmd="pip install -r requirements.txt"
            dev_cmd="python -m app"
            build_cmd="python -m build"
            ;;
        cargo)
            run_prefix="cargo"
            install_cmd="cargo build"
            dev_cmd="cargo run"
            build_cmd="cargo build --release"
            ;;
        go)
            run_prefix="go"
            install_cmd="go mod download"
            dev_cmd="go run ."
            build_cmd="go build"
            ;;
        *)
            run_prefix=""
            install_cmd=""
            dev_cmd=""
            build_cmd=""
            ;;
    esac

    # Test command
    case "$test_framework" in
        vitest) test_cmd="$run_prefix test" ;;
        jest) test_cmd="$run_prefix test" ;;
        pytest) test_cmd="uv run pytest" ;;
        cargo-test) test_cmd="cargo test" ;;
        go-test) test_cmd="go test ./..." ;;
        *) test_cmd="" ;;
    esac

    # Lint command
    if [[ "$linters" == *"eslint"* ]]; then
        lint_cmd="$run_prefix lint"
    elif [[ "$linters" == *"biome"* ]]; then
        lint_cmd="$run_prefix biome check"
    elif [[ "$linters" == *"ruff"* ]]; then
        lint_cmd="uv run ruff check"
    fi

    echo "$install_cmd|$dev_cmd|$build_cmd|$test_cmd|$lint_cmd"
}

# Main detection function - outputs JSON
detect_project_stack() {
    local root="${1:-.}"
    root=$(cd "$root" && pwd)

    # Run all detections
    local pkg_manager=$(detect_package_manager "$root")
    local runtime=$(detect_runtime "$root" "$pkg_manager")
    local frontend=$(detect_frontend "$root")
    local backend=$(detect_backend "$root")
    local db_info=$(detect_database "$root")
    local database=$(echo "$db_info" | cut -d'|' -f1)
    local orm=$(echo "$db_info" | cut -d'|' -f2)
    local build_tool=$(detect_build_tool "$root")
    local test_framework=$(detect_test_framework "$root")
    local css_framework=$(detect_css_framework "$root")
    local ui_library=$(detect_ui_library "$root")
    local monorepo=$(detect_monorepo "$root")
    local linters=$(detect_linting "$root")
    local typescript=$(detect_typescript "$root")
    local i18n=$(detect_i18n "$root")
    local project_name=$(detect_project_name "$root")
    local has_claude_md=$(detect_claude_md "$root")

    # Build commands
    local commands=$(build_commands "$pkg_manager" "$test_framework" "$build_tool" "$linters")
    local install_cmd=$(echo "$commands" | cut -d'|' -f1)
    local dev_cmd=$(echo "$commands" | cut -d'|' -f2)
    local build_cmd=$(echo "$commands" | cut -d'|' -f3)
    local test_cmd=$(echo "$commands" | cut -d'|' -f4)
    local lint_cmd=$(echo "$commands" | cut -d'|' -f5)

    # Output JSON
    cat << EOF
{
  "projectName": "$project_name",
  "projectRoot": "$root",
  "hasClaudeMd": $has_claude_md,
  "stack": {
    "runtime": "$runtime",
    "packageManager": "$pkg_manager",
    "typescript": $typescript,
    "frontend": "$frontend",
    "backend": "$backend",
    "database": "$database",
    "orm": "$orm",
    "buildTool": "$build_tool",
    "testFramework": "$test_framework",
    "cssFramework": "$css_framework",
    "uiLibrary": "$ui_library",
    "i18n": "$i18n",
    "monorepo": "$monorepo",
    "linters": "$linters"
  },
  "commands": {
    "install": "$install_cmd",
    "dev": "$dev_cmd",
    "build": "$build_cmd",
    "test": "$test_cmd",
    "lint": "$lint_cmd"
  }
}
EOF
}

# If run directly (not sourced), output the detection
# In zsh: ZSH_EVAL_CONTEXT contains 'file' when sourced
if [[ ! $ZSH_EVAL_CONTEXT =~ :file$ ]]; then
    detect_project_stack "${1:-.}"
fi
