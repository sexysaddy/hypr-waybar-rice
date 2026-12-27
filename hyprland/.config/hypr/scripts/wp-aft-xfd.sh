#!/usr/bin/env bash
# Keep xfdesktop as an icon-only desktop surface and Waypaper/awww as wallpaper.
# Requires xfce_stub.so with the gtk_layer_set_layer() BACKGROUND -> BOTTOM hook.

set -Eeuo pipefail

readonly CHANNEL="xfce4-desktop"
readonly STATE_HOME="${XDG_STATE_HOME:-${HOME:?HOME is not set}/.local/state}"
readonly STATE_DIR="$STATE_HOME/xfce-waypaper"
readonly BACKUP_FILE="$STATE_DIR/xfconf-backdrop.before"
readonly LOCK_FILE="${XDG_RUNTIME_DIR:-/tmp}/wp-aft-xfd-${UID}.lock"
readonly WAIT_STEPS=80
readonly WAIT_INTERVAL=0.25

log() {
    printf '[wp-aft-xfd] %s %s\n' "$(date '+%F %T')" "$*" >&2
}

fail() {
    log "ERROR: $*"
    exit 1
}

require_command() {
    command -v "$1" >/dev/null 2>&1 || fail "Не найдена команда: $1"
}

layer_json() {
    hyprctl -j layers 2>/dev/null
}

has_desktop_on_bottom() {
    jq -e '[.[] | .levels["1"][]? | select(.namespace == "desktop")] | length > 0' \
        >/dev/null 2>&1 <<<"$1"
}

has_desktop_anywhere() {
    jq -e '[.. | objects | select(.namespace? == "desktop")] | length > 0' \
        >/dev/null 2>&1 <<<"$1"
}

wait_for_xfdesktop() {
    local layers=""
    local i

    for ((i = 0; i < WAIT_STEPS; i++)); do
        layers="$(layer_json || true)"
        if [[ -n "$layers" ]] && has_desktop_on_bottom "$layers"; then
            log "xfdesktop обнаружен в слое BOTTOM — preload-hook работает."
            return 0
        fi
        sleep "$WAIT_INTERVAL"
    done

    if [[ -n "$layers" ]] && has_desktop_anywhere "$layers"; then
        fail "namespace 'desktop' найден, но не в BOTTOM. Скорее всего, xfdesktop запущен со старым xfce_stub.so или без LD_PRELOAD."
    fi

    fail "Не дождался namespace 'desktop' в hyprctl layers за $((WAIT_STEPS / 4)) секунд. Проверь запуск xfdesktop и LD_PRELOAD."
}

wait_for_awww() {
    local i
    for ((i = 0; i < WAIT_STEPS; i++)); do
        if awww query >/dev/null 2>&1; then
            return 0
        fi
        sleep "$WAIT_INTERVAL"
    done
    return 1
}

has_awww_on_background() {
    jq -e '[.[] | .levels["0"][]? | select((.namespace // "") | startswith("awww-daemon"))] | length > 0' \
        >/dev/null 2>&1 <<<"$1"
}

wait_for_awww_surface() {
    local layers=""
    local i
    for ((i = 0; i < WAIT_STEPS; i++)); do
        layers="$(layer_json || true)"
        if [[ -n "$layers" ]] && has_awww_on_background "$layers"; then
            return 0
        fi
        sleep "$WAIT_INTERVAL"
    done
    return 1
}

start_awww() {
    # Use the documented awww control command instead of killing every process
    # named awww-daemon. The desktop layer is moved to BOTTOM by the stub, so
    # awww must stay in BACKGROUND.
    if awww query >/dev/null 2>&1; then
        log "Останавливаю старый awww daemon."
        awww kill >/dev/null 2>&1 || fail "Не удалось остановить текущий awww daemon через 'awww kill'."

        local stopped=0
        local i
        for ((i = 0; i < 40; i++)); do
            if ! awww query >/dev/null 2>&1; then
                stopped=1
                break
            fi
            sleep 0.1
        done
        (( stopped == 1 )) || fail "Старый awww daemon не завершился после 'awww kill'."
    fi

    log "Запускаю awww daemon в слое BACKGROUND."
    setsid -f awww-daemon --layer background >/dev/null 2>&1 \
        || fail "Не удалось запустить awww-daemon."

    wait_for_awww || fail "awww daemon не ответил на 'awww query' за $((WAIT_STEPS / 4)) секунд."
}

collect_backdrop_prefixes() {
    local properties
    properties="$(xfconf-query -c "$CHANNEL" --list --verbose 2>/dev/null)" \
        || fail "Не удалось прочитать канал xfconf '$CHANNEL'. XFCE/xfconfd уже запущен?"

    mapfile -t BACKDROP_PREFIXES < <(
        awk '
            $1 ~ /^\/backdrop\// &&
            $1 ~ /\/(last-image|image-path|image-style|color-style)$/ {
                path = $1
                sub(/\/(last-image|image-path|image-style|color-style)$/, "", path)
                print path
            }
        ' <<<"$properties" | sort -u
    )

    ((${#BACKDROP_PREFIXES[@]} > 0)) \
        || fail "В xfconf не найдено ни одного backdrop-профиля. Запусти xfdesktop хотя бы один раз и проверь 'xfconf-query -c $CHANNEL -lv'."
}

make_backup() {
    [[ -e "$BACKUP_FILE" ]] && {
        log "Использую ранее сохранённый backup: $BACKUP_FILE"
        return 0
    }

    mkdir -p "$STATE_DIR"
    chmod 700 "$STATE_DIR"
    umask 077

    local tmp path current suffix prefix
    tmp="$(mktemp "$STATE_DIR/xfconf-backdrop.XXXXXX")"

    for prefix in "${BACKDROP_PREFIXES[@]}"; do
        for suffix in image-style color-style; do
            path="$prefix/$suffix"
            if current="$(xfconf-query -c "$CHANNEL" -p "$path" 2>/dev/null)"; then
                [[ "$current" =~ ^-?[0-9]+$ ]] \
                    || { rm -f "$tmp"; fail "Ожидалось числовое значение xfconf для $path, получено: $current"; }
                printf '%s\t%s\n' "$path" "$current" >>"$tmp"
            else
                printf '%s\t__MISSING__\n' "$path" >>"$tmp"
            fi
        done
    done

    mv "$tmp" "$BACKUP_FILE"
    log "Сохранил исходные настройки фона: $BACKUP_FILE"
}

set_int_property() {
    local path="$1" value="$2"
    if xfconf-query -c "$CHANNEL" -p "$path" >/dev/null 2>&1; then
        xfconf-query -c "$CHANNEL" -p "$path" --set "$value" \
            || fail "Не удалось изменить $path"
    else
        xfconf-query -c "$CHANNEL" -p "$path" --create --type int --set "$value" \
            || fail "Не удалось создать $path"
    fi
}

apply_transparency() {
    local prefix
    collect_backdrop_prefixes
    make_backup

    for prefix in "${BACKDROP_PREFIXES[@]}"; do
        # Xfce enum values: image NONE = 0; color TRANSPARENT = 3.
        set_int_property "$prefix/image-style" 0
        set_int_property "$prefix/color-style" 3
    done

    log "Установлены image-style=0 (без изображения) и color-style=3 (прозрачно) для ${#BACKDROP_PREFIXES[@]} backdrop-профилей."
    xfdesktop --reload || fail "Не удалось выполнить 'xfdesktop --reload'."
}

restore_xfconf() {
    [[ -f "$BACKUP_FILE" ]] || fail "Backup не найден: $BACKUP_FILE"

    local path old
    while IFS=$'\t' read -r path old; do
        [[ -n "$path" ]] || continue
        if [[ "$old" == "__MISSING__" ]]; then
            xfconf-query -c "$CHANNEL" -p "$path" --reset >/dev/null 2>&1 || true
        else
            xfconf-query -c "$CHANNEL" -p "$path" --set "$old" \
                || fail "Не удалось вернуть исходное значение $path"
        fi
    done <"$BACKUP_FILE"

    xfdesktop --reload || fail "Настройки возвращены, но 'xfdesktop --reload' завершился с ошибкой."
    rm -f "$BACKUP_FILE"
    log "Исходные настройки фона восстановлены."
}

main() {
    case "${1:-start}" in
        start)
            require_command hyprctl
            require_command jq
            require_command xfconf-query
            require_command xfdesktop
            require_command awww
            require_command awww-daemon
            require_command waypaper
            require_command setsid
            require_command flock
            ;;
        --restore-settings)
            require_command xfconf-query
            require_command xfdesktop
            require_command flock
            ;;
        -h|--help)
            ;;
        *)
            fail "Неизвестный аргумент: $1 (используй --help)"
            ;;
    esac

    mkdir -p "$(dirname "$LOCK_FILE")"
    exec 9>"$LOCK_FILE"
    flock -n 9 || {
        log "Экземпляр скрипта уже выполняется — выхожу."
        exit 0
    }

    case "${1:-start}" in
        start)
            wait_for_xfdesktop
            start_awww
            log "Восстанавливаю последний wallpaper через Waypaper."
            waypaper --restore || fail "'waypaper --restore' завершился с ошибкой. Проверь backend в Waypaper (ожидается awww)."
            wait_for_awww_surface || fail "Waypaper отработал, но слой awww-daemon не появился в BACKGROUND. Проверь backend Waypaper и вывод 'hyprctl layers'."
            apply_transparency
            log "Готово: Waypaper/awww = BACKGROUND, xfdesktop = прозрачный BOTTOM с иконками."
            ;;
        --restore-settings)
            restore_xfconf
            ;;
        -h|--help)
            cat <<'HELP'
Использование:
  wp-aft-xfd.sh                 Перезапустить awww, восстановить Waypaper и включить прозрачность xfdesktop.
  wp-aft-xfd.sh --restore-settings
                                Вернуть сохранённые image-style/color-style из backup.
HELP
            ;;
        *)
            fail "Неизвестный аргумент: $1 (используй --help)"
            ;;
    esac
}

main "$@"
