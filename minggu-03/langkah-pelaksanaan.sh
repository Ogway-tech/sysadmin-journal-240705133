#!/usr/bin/env bash
set -Eeuo pipefail
export LC_ALL=C.UTF-8 SYSTEMD_COLORS=0
BASE=/home/ubuntu/.local/state/praktikum34
REPO=/home/ubuntu/sysadmin-journal-240705133
run() { printf '\n$ '; printf '%q ' "$@"; printf '\n'; "$@"; }

case "${1:?nama tahap diperlukan}" in
  awal)
    run date -Is
    run hostnamectl
    run lsblk -e 7 -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINTS
    run pvs
    run vgs
    run lvs
    printf '\nPV, VG, lv_storage 2 GiB sudah dibuat oleh pengguna sebelum sesi ini.\n'
    printf 'LV var telah diperbesar pengguna menjadi 5 GiB; belum memiliki filesystem.\n'
    ;;
  pv-vg)
    run pvs -o pv_name,vg_name,pv_size,pv_free
    run vgs -o vg_name,pv_count,lv_count,vg_size,vg_free
    run lvs -o lv_name,vg_name,lv_size,devices
    printf '\nVerifikasi konfigurasi yang sudah ada; pvcreate/vgcreate tidak diulang.\n'
    ;;
  storage)
    run findmnt /mnt/data
    run df -hT /mnt/data
    if [[ ! -e /mnt/data/uji.txt ]]; then
      run sh -c 'printf "uji LVM %s\n" "$(date -Is)" > /mnt/data/uji.txt'
    fi
    run cat /mnt/data/uji.txt
    run blkid /dev/vg_data/lv_storage
    ;;
  detail)
    run lsblk -e 7
    run pvdisplay /dev/sdb
    run vgdisplay vg_data
    run lvdisplay /dev/vg_data/lv_storage
    ;;
  audit-var)
    run findmnt -T /var
    run df -hT / /var
    run du -shx /var
    run vgs
    run lvs -o lv_name,vg_name,lv_size,lv_path
    run wipefs -n /dev/vg_data/var
    run command -v rsync
    [[ $(findmnt -n -o TARGET -T /var) == / ]]
    [[ ! -e /old_var && ! -e /new_var ]]
    [[ $(blockdev --getsize64 /dev/vg_data/var) -eq 5368709120 ]]
    signatures=$(wipefs -n --noheadings --output TYPE /dev/vg_data/var)
    [[ -z "$signatures" ]]
    printf '\nLULUS: LV var 5 GiB kosong, /var masih pada /dev/sda2.\n'
    ;;
  format-var)
    [[ ! -e /new_var && ! -e /old_var ]]
    signatures=$(wipefs -n --noheadings --output TYPE /dev/vg_data/var)
    [[ -z "$signatures" ]]
    [[ -z $(findmnt -rn -S /dev/vg_data/var) ]]
    run mkfs.ext4 /dev/vg_data/var
    run mkdir /new_var
    run mount /dev/vg_data/var /new_var
    run rsync -aHAXx --numeric-ids --stats /var/ /new_var/
    run ls -la /new_var
    ;;
  konsisten)
    mapfile -t active_timers < <(systemctl list-units --type=timer --state=active --no-legend | awk '{print $1}')
    printf '%s\n' "${active_timers[@]}" > "$BASE/timers-avant-migration.txt"
    run systemctl stop "${active_timers[@]}"
    run systemctl stop apt-daily.service apt-daily-upgrade.service
    run systemctl stop cron rsyslog snapd.socket snapd.service fwupd.service chrony.service unattended-upgrades.service
    run journalctl --sync
    run journalctl --relinquish-var
    run rsync -aHAXx --numeric-ids --delete --exclude=/lost+found --stats /var/ /new_var/
    run rsync -aHAXxnic --numeric-ids --delete --exclude=/lost+found /var/ /new_var/
    printf '\nSalinan akhir diverifikasi dengan checksum. Layanan penulis data dihentikan sementara.\n'
    ;;
  alih-var)
    [[ $(findmnt -n -o TARGET -T /var) == / ]]
    [[ ! -e /old_var ]]
    run mv /var /old_var
    run mkdir /var
    run mount --bind /new_var /var
    run findmnt /var
    run df -hT /var
    ;;
  fstab-var)
    [[ ! -e /etc/fstab.praktikum3.bak ]]
    run cp -a /etc/fstab /etc/fstab.praktikum3.bak
    ! awk '$1 !~ /^#/ && $2=="/var" {found=1} END {exit !found}' /etc/fstab
    printf '/dev/mapper/vg_data-var /var ext4 defaults 0 2\n' >> /etc/fstab
    run cat /etc/fstab
    run systemctl daemon-reload
    run findmnt --verify --verbose
    run mount -a
    printf '\nfstab OK; sumber /var sesuai LV vg_data/var.\n'
    ;;
  verifikasi-var)
    [[ $(findmnt -n -o SOURCE /var) == /dev/mapper/vg_data-var ]]
    run uptime
    run findmnt /var
    run df -hT / /var
    run journalctl -b -n 8 --no-pager
    run systemctl --failed --no-pager
    run systemctl is-active ssh systemd-journald rsyslog cron snapd
    run test -s /var/lib/dpkg/status
    run dpkg --audit
    ;;
  bersih-var)
    [[ $(findmnt -n -o SOURCE /var) == /dev/mapper/vg_data-var ]]
    [[ -d /old_var && -d /new_var ]]
    ! mountpoint -q /old_var
    ! mountpoint -q /new_var
    [[ -z $(findmnt -rn -o TARGET | grep -E '^/(old_var|new_var)(/|$)' || true) ]]
    run du -shx /old_var
    run rm -r --one-file-system -- /old_var
    run rmdir /new_var
    run df -hT / /var
    ;;
  fstab-data)
    if ! awk '$1 !~ /^#/ && $2=="/mnt/data" {found=1} END {exit !found}' /etc/fstab; then
      printf '/dev/mapper/vg_data-lv_storage /mnt/data ext4 defaults 0 2\n' >> /etc/fstab
    fi
    run systemctl daemon-reload
    run findmnt --verify --verbose
    run mount -a
    run findmnt /mnt/data
    run df -hT /mnt/data
    run cat /mnt/data/uji.txt
    ;;
  project-awal)
    ! lvs vg_data/lv_project >/dev/null 2>&1
    run lvcreate -L 1G -n lv_project vg_data
    run mkfs.ext4 /dev/vg_data/lv_project
    run mkdir -p /mnt/project
    run mount /dev/vg_data/lv_project /mnt/project
    run sh -c 'printf "Bukti data tetap utuh saat online resize\n" > /mnt/project/bukti-resize.txt'
    run sha256sum /mnt/project/bukti-resize.txt
    sha256sum /mnt/project/bukti-resize.txt > "$BASE/project-checksum.txt"
    run df -hT /mnt/project
    ;;
  project-resize)
    [[ $(blockdev --getsize64 /dev/vg_data/lv_project) -eq 1073741824 ]]
    run findmnt /mnt/project
    run lvresize -r -L 1.5G /dev/vg_data/lv_project
    run lvs
    run df -hT /mnt/project
    run sha256sum -c "$BASE/project-checksum.txt"
    if ! awk '$1 !~ /^#/ && $2=="/mnt/project" {found=1} END {exit !found}' /etc/fstab; then
      printf '/dev/mapper/vg_data-lv_project /mnt/project ext4 defaults 0 2\n' >> /etc/fstab
    fi
    run systemctl daemon-reload
    run findmnt --verify
    ;;
  *) printf 'Tahap tidak dikenali\n' >&2; exit 2 ;;
esac
