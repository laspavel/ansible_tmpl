#!/usr/bin/bash

# resize_lvm.sh — расширение заданного LVM LV до 100% FREE с автопочинкой GPT
# Использование: sudo ./resize_lvm.sh /dev/mapper/VG_0-LV_root

set -Eeuo pipefail

: "${FORCE_COLOR:=1}"   # 1 — принудительно включить цвета
: "${NO_COLOR:=}"       # любая непустая — принудительно выключить

if [[ -t 1 && -z "$NO_COLOR" && "$FORCE_COLOR" != 0 ]]; then
  GREEN=$'\033[1;32m'; YELLOW=$'\033[1;33m'; RED=$'\033[1;31m'; RESET=$'\033[0m'
else
  GREEN=""; YELLOW=""; RED=""; RESET=""
fi

log()  { printf "%s[INFO]%s %s\n" "$GREEN"  "$RESET" "$*"; }
warn() { printf "%s[WARN]%s %s\n" "$YELLOW" "$RESET" "$*"; }
err()  { printf "%s[ERR ]%s %s\n" "$RED"    "$RESET" "$*" >&2; }
have() { command -v "$1" >/dev/null 2>&1; }

sanitize_one() {
  printf "%s" "$1" | tr -d '\r' | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' | head -n1
}

size64_block() {
  local dev="$1"
  if have blockdev; then
    blockdev --getsize64 "$dev"
    return
  fi
  local kname; kname=$(sanitize_one "$(lsblk -no KNAME "$dev" 2>/dev/null || true)")
  [[ -n "$kname" && -r "/sys/class/block/$kname/size" ]] || { echo 0; return; }
  awk '{print $1*512}' "/sys/class/block/$kname/size"
}

fix_gpt_if_needed() {
  local disk="$1"
  # Проверим, ругается ли parted на "Not all of the space..."
  local out
  if ! out=$(parted -s "$disk" print 2>&1); then
    :
  fi
  if grep -q "Not all of the space available to" <<<"$out"; then
    log "Обнаружен незанятый хвост GPT на $disk — исправляю"
    if have sgdisk; then
      sgdisk -e "$disk" >/dev/null
    else
      warn "sgdisk не найден (рекомендуется: dnf install -y gdisk). Пробую через parted."
      # Автоматический ответ "Fix"
      printf "Fix\n" | parted ---pretend-input-tty "$disk" print >/dev/null || true
    fi
    partprobe "$disk" || true
    udevadm settle || true
  fi
}

trap 'rc=$?; err "Ошибка (код=$rc) в: $BASH_COMMAND"; exit $rc' ERR

[[ $EUID -eq 0 ]] || { err "Нужны права root"; exit 1; }
[[ $# -eq 1 ]] || { err "Укажите путь к LV, например: /dev/mapper/VG_0-LV_root"; exit 1; }
LV=$(sanitize_one "$1")

lvs --noheadings -o lv_path "$LV" >/dev/null 2>&1 || { err "$LV не является LVM LV"; exit 1; }
VG_NAME=$(sanitize_one "$(lvs --noheadings -o vg_name "$LV")")
log "Целевой LV: $LV (VG: $VG_NAME)"

RAW_DEVICES="$(lvs --noheadings -o devices "$LV" | tr -d ' ' || true)"
[[ -n "$RAW_DEVICES" ]] || { err "Не удалось определить устройства под $LV"; exit 1; }

IFS=',' read -r -a DEV_ARR <<< "$RAW_DEVICES"
declare -A PV_SET=()
for d in "${DEV_ARR[@]}"; do
  pv="${d%%(*}"; pv=$(sanitize_one "$pv")
  PV_SET["$pv"]=1
done
PV_LIST=("${!PV_SET[@]}")
if [[ ${#PV_LIST[@]} -ne 1 ]]; then
  err "Ожидался один PV под $LV, найдено: ${#PV_LIST[@]} (${PV_LIST[*]}). Прекращаю."
fi
PV_DEV="${PV_LIST[0]}"
log "PV под LV: $PV_DEV"

KNAME=$(sanitize_one "$(lsblk -no KNAME "$PV_DEV")")
[[ -n "$KNAME" ]] || { err "Не удалось получить KNAME для $PV_DEV"; exit 1; }
PART_FILE="/sys/class/block/${KNAME}/partition"
IS_PART=0; [[ -r "$PART_FILE" && -s "$PART_FILE" ]] && IS_PART=1

if (( IS_PART )); then
  BASE_KNAME=$(basename "$(readlink -f "/sys/class/block/${KNAME}/..")")
else
  BASE_KNAME="$KNAME"
fi
DISK="/dev/${BASE_KNAME}"
[[ -b "$DISK" ]] || { err "Блочное устройство $DISK не найдено. Проверьте lsblk."; exit 1; }

PARTNUM=""
if (( IS_PART )); then
  PARTNUM="$(sanitize_one "$(cat "$PART_FILE")")"
  if [[ -z "$PARTNUM" ]]; then
    if [[ "$PV_DEV" =~ ^/dev/nvme[0-9]+n[0-9]+p([0-9]+)$ ]]; then
      PARTNUM="${BASH_REMATCH[1]}"
    elif [[ "$PV_DEV" =~ ^/dev/[a-z]+([0-9]+)$ ]]; then
      PARTNUM="${BASH_REMATCH[1]}"
    fi
  fi
  [[ -n "$PARTNUM" ]] || { err "Не удалось определить номер раздела для $PV_DEV"; exit 1; }
fi

if (( IS_PART )); then
  log "Диск: $DISK, раздел: $PARTNUM"
else
  log "PV — целый диск: $DISK (без разделов)"
fi

DISK_SIZE=$(size64_block "$DISK")
PV_SIZE=$(size64_block "$PV_DEV")

if (( DISK_SIZE <= PV_SIZE )); then
  warn "Размер диска ($DISK_SIZE) не больше размера PV ($PV_SIZE). Пропускаю увеличение раздела."
else
  if (( IS_PART )); then
    # 1) Починить GPT, если нужно
    fix_gpt_if_needed "$DISK"

    # 2) resizepart до 100%
    log "Расширяю раздел до конца диска"
    if have growpart; then
      growpart "$DISK" "$PARTNUM" || true
    else
      have parted || { err "parted отсутствует. Установите cloud-utils-growpart или parted."; }
      # --script + resizepart 100%
      parted -s "$DISK" "resizepart" "$PARTNUM" "100%" >/dev/null
    fi

    log "Обновляю таблицу разделов"
    partprobe "$DISK" || true
    udevadm settle || true
  else
    log "Партиций нет — шаг growpart пропущен (расширяем только PV/LV)"
  fi
fi

log "pvresize $PV_DEV"
pvresize "$PV_DEV" >/dev/null

FREE_PE=$(sanitize_one "$(vgs --noheadings -o vg_free_count "$VG_NAME")")
if [[ -z "$FREE_PE" || "$FREE_PE" == "0" ]]; then
  warn "Свободных экстентов в VG $VG_NAME нет. Нечего расширять."
else
  log "Увеличиваю LV до 100%%FREE и онлайн-расширяю ФС: $LV"
  lvextend -r -l +100%FREE "$LV"
fi

log "Готово. Итог:"
lsblk -o NAME,SIZE,TYPE,MOUNTPOINT | sed 's/^/  /'
lvs -o vg_name,lv_name,lv_size,lv_path | sed 's/^/  /'
MP=$(findmnt -no TARGET "$LV" 2>/dev/null || true)
[[ -n "$MP" ]] && df -hT "$MP" | sed 's/^/  /' || true
