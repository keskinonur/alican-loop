# Alican Loop

> **"Hocam, çalışıyorum!"** - Autonomous AI coding loop for Claude Code

Turkish fork of [Ralph](https://ghuntley.com/ralph/) - an autonomous AI coding system that iteratively completes tasks using [Claude Code](https://claude.ai/claude-code).

**[Türkçe README](README.tr.md)**

---

## What is Alican Loop?

Alican Loop is an autonomous coding system inspired by the classic Turkish comedy sketch "Söyle bakalım Alican" (Tell me, Alican). In the sketch, a teacher (Hoca) constantly asks questions to a lazy student (Alican), who always responds with "Hocam, çalışıyorum!" (Teacher, I'm working on it!).

This metaphor perfectly captures the essence of autonomous AI coding:

| Character                | Role                                      | Catchphrase           |
| ------------------------ | ----------------------------------------- | --------------------- |
| **Alican** (`alican.sh`) | The worker who does tasks iteratively     | "Hocam, çalışıyorum!" |
| **Hoca** (`hoca.sh`)     | The planner who analyzes and creates PRDs | "Söyle bakalım..."    |

## Features

- **Auto-detects** your project's tech stack (runtime, frameworks, database, etc.)
- **Iterative execution** - completes one task per iteration, commits, repeats
- **Multiple modes** - feature development, bugfix, refactoring, testing
- **Progress tracking** - maintains a log across sessions
- **AI-powered planning** - Hoca uses Claude to analyze and create task plans
- **Turkish personality** - fun, culturally-rich output messages

## Project-agnostic usage

- Keep the scripts anywhere; target projects with `--root`.
- If you run a script from the project root, `--root` is optional.
- Plans and progress are stored in `.alican/` under the project root.
- If you don't want plans/logs in version control, add `.alican/` to your project's `.gitignore`.

## Prerequisites

- [Claude Code CLI](https://claude.ai/claude-code) installed and authenticated
- `jq` for JSON parsing (`brew install jq` on macOS)
- `zsh` shell (default on macOS, available on Linux)

## Installation

```bash
# Clone the repository
git clone https://github.com/keskinonur/alican-loop.git

# Optional: add the repo to your PATH or use absolute paths
```

## Quick Start

```bash
# 1. Navigate to your project root
cd /path/to/your/project

# 2. Let Hoca analyze and create a plan
/path/to/alican-loop/hoca.sh

# 3. Or specify what you want
/path/to/alican-loop/hoca.sh "add dark mode toggle"

# 4. Or run from anywhere with --root
/path/to/alican-loop/hoca.sh --root /path/to/your/project
```

## Usage

### Alican (Worker)

```bash
/path/to/alican-loop/alican.sh [options] <iterations>

Options:
  -m, --mod <mode>     Work mode: ozellik|hata|duzenleme|test
  -p, --plan <file>    Specific plan file to work on
  -r, --root <dir>     Project root (default: current directory)
  -d, --kuru-calistir  Dry run (show what would happen)
  -v, --ayrintili      Verbose output
  -c, --devam          Continue from last session
  --tespit             Show detected tech stack
  -h, --yardim         Show help

Commands:
  tespit, surahi       Show detected tech stack

Examples:
  /path/to/alican-loop/alican.sh 5
  /path/to/alican-loop/alican.sh --root /path/to/your/project 3
  /path/to/alican-loop/alican.sh -p .alican/plans/auth.json 2
  /path/to/alican-loop/alican.sh tespit --root /path/to/your/project
```

### Hoca (Planner)

```bash
/path/to/alican-loop/hoca.sh [options] [prompt]

Options:
  -o, --cikti <file>   Output filename
  -r, --root <dir>     Project root (default: current directory)
  --prompt <text>      Force a prompt (even if it starts with "tespit")
  --tespit             Show detected tech stack
  -h, --yardim         Show help

Commands:
  tespit, surahi       Show detected tech stack

Examples:
  /path/to/alican-loop/hoca.sh
  /path/to/alican-loop/hoca.sh "add user authentication"
  /path/to/alican-loop/hoca.sh --root /path/to/your/project
  /path/to/alican-loop/hoca.sh --prompt "tespit report"
  /path/to/alican-loop/hoca.sh tespit --root /path/to/your/project
```

## Modes

| Mode       | Turkish     | Purpose              | Completion Signal |
| ---------- | ----------- | -------------------- | ----------------- |
| `feature`  | `ozellik`   | New functionality    | `ALL_TASKS_DONE`  |
| `bugfix`   | `hata`      | Find and fix bugs    | `NO_BUGS_FOUND`   |
| `refactor` | `duzenleme` | Improve code quality | `CODE_CLEAN`      |
| `test`     | `test`      | Add test coverage    | `TESTS_COMPLETE`  |

## Supported Tech Stacks

Auto-detection supports:

- **Runtimes**: Bun, Node.js, Python, Rust, Go, Ruby, PHP
- **Frontend**: React, Vue, Svelte, Angular, Next.js, Nuxt
- **Backend**: Hono, Express, Fastify, FastAPI, Django, Flask, Rails
- **Databases**: SQLite, PostgreSQL, MySQL, MongoDB
- **ORMs**: Drizzle, Prisma, TypeORM, SQLAlchemy
- **Package Managers**: bun, npm, yarn, pnpm, uv, pip, cargo

## Configuration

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

## Credits

- Original [Ralph](https://ghuntley.com/ralph/) concept by Geoffrey Huntley
- [Anthropic's guide on effective harnesses for long-running agents](https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents)
- Turkish cultural inspiration from "Söyle bakalım Alican" comedy sketch

## License

MIT License - See [LICENSE](LICENSE) file for details.
