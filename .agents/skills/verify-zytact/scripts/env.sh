is_windows() {
  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*) return 0 ;;
    *) return 1 ;;
  esac
}

verify_mode() {
  if is_windows; then
    echo "windows"
  elif [ -n "${WSL_DISTRO_NAME:-}" ]; then
    echo "wsl"
  else
    echo "unsupported"
  fi
}

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if is_windows; then
  SKILL_DIR="$(cygpath -m "$SKILL_DIR")"
fi
ROOT="$(git -C "$SKILL_DIR" rev-parse --show-toplevel)"
STATE="$ROOT/.verify"
EVIDENCE="$STATE/evidence"
APP_PORT="${ZYTACT_APP_PORT:-3199}"
CDP_PORT="${ZYTACT_CDP_PORT:-9349}"
APP_URL="http://localhost:$APP_PORT/"
