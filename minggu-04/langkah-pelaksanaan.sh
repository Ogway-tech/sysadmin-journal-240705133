#!/usr/bin/env bash
set -Eeuo pipefail
export LC_ALL=C.UTF-8 SYSTEMD_COLORS=0
BASE=/home/ubuntu/.local/state/praktikum34
run() { printf '\n$ '; printf '%q ' "$@"; printf '\n'; "$@"; }

case "${1:?nama tahap diperlukan}" in
  antarmuka)
    run date -Is
    run ip -br link
    run ip -br a
    ;;
  rute-dns)
    run ip route
    run resolvectl status
    ;;
  koneksi)
    run ping -c 3 -W 2 10.0.2.2
    run ping -c 3 -W 2 8.8.8.8
    printf '\n$ timeout 12 tracepath -n 8.8.8.8\n'
    timeout 12 stdbuf -oL tracepath -n 8.8.8.8 || result=$?
    printf '\nTracepath dibatasi 12 detik; no reply dapat terjadi pada hop NAT.\n'
    ;;
  sockets)
    run ss -tulpn
    ;;
  net-tools)
    printf '\n$ ifconfig\n'
    ifconfig || true
    printf '\n$ netstat -tulpn\n'
    netstat -tulpn || true
    ;;
  ip-sementara)
    [[ -d /sys/class/net/enp0s8 ]]
    run ip addr add 192.168.56.20/24 dev enp0s8
    run ip link set enp0s8 up
    run ip -br a
    run ip route
    ;;
  setelah-reboot-imperatif)
    run uptime
    run ip -br a
    ! ip -4 -o addr show dev enp0s8 | grep -q 192.168.56.20
    printf '\nLULUS: IP sementara 192.168.56.20 hilang setelah reboot.\n'
    ;;
  netplan-awal)
    run ls -l /etc/netplan/
    for yaml in /etc/netplan/*.yaml; do run cat "$yaml"; done
    ;;
  netplan-buat)
    [[ ! -e /etc/netplan/60-hostonly.yaml ]]
    cp -a /etc/netplan "$BASE/netplan-sebelum"
    printf '%s\n' 'network:' '  version: 2' '  ethernets:' '    enp0s8:' '      dhcp4: false' '      addresses:' '        - 192.168.56.10/24' > /etc/netplan/60-hostonly.yaml
    run cat /etc/netplan/60-hostonly.yaml
    ;;
  netplan-izin)
    run chmod 600 /etc/netplan/60-hostonly.yaml
    run ls -l /etc/netplan/60-hostonly.yaml
    run netplan generate
    ;;
  netplan-verifikasi)
    run ip -br a
    run ip route
    [[ $(ip -4 route show default | wc -l) -eq 1 ]]
    ip -4 route show default | grep -q 'dev enp0s3'
    ip -4 -o addr show enp0s8 | grep -q 192.168.56.10/24
    run ping -c 2 -W 2 192.168.56.1 || printf 'Host Windows tidak membalas ICMP dari guest; uji host-ke-guest dilakukan terpisah.\n'
    run getent ahostsv4 github.com
    ;;
  http-mulai)
    ! ss -ltnH 'sport = :8080' | grep -q .
    cd /tmp
    printf '\n$ cd /tmp\n$ python3 -m http.server 8080 --bind 0.0.0.0\n'
    systemd-run --unit=praktikum4-http --property=User=ubuntu --property=WorkingDirectory=/tmp /usr/bin/python3 -m http.server 8080 --bind 0.0.0.0
    for attempt in {1..10}; do
      if curl -fsS --max-time 2 http://127.0.0.1:8080 > "$BASE/http-local.html"; then break; fi
      sleep 0.3
    done
    run head -n 5 "$BASE/http-local.html"
    run ss -ltnp 'sport = :8080'
    ;;
  nft-awal)
    run nft list ruleset
    nft list ruleset > "$BASE/nft-sebelum.rules"
    [[ ! -s "$BASE/nft-sebelum.rules" ]]
    run nft add table inet filter
    run nft 'add chain inet filter input { type filter hook input priority 0; policy accept; }'
    run nft add rule inet filter input tcp dport 22 counter accept
    run nft list ruleset
    ;;
  nft-drop)
    run nft add rule inet filter input tcp dport 8080 counter drop
    run nft -a list chain inet filter input
    ;;
  nft-handle)
    run nft -a list chain inet filter input
    ;;
  nft-pulih)
    handle=$(nft -a list chain inet filter input | awk '/tcp dport 8080 .*drop/ {print $NF}')
    [[ "$handle" =~ ^[0-9]+$ ]]
    run nft delete rule inet filter input handle "$handle"
    run nft -a list chain inet filter input
    ;;
  icmp-drop)
    run nft add rule inet filter input icmp type echo-request counter drop
    run nft -a list chain inet filter input
    ;;
  icmp-pulih)
    handle=$(nft -a list chain inet filter input | awk '/icmp type echo-request .*drop/ {print $NF}')
    [[ "$handle" =~ ^[0-9]+$ ]]
    run nft delete rule inet filter input handle "$handle"
    run nft -a list chain inet filter input
    ;;
  iptables-drop)
    run iptables --version
    run iptables -t filter -A INPUT -p tcp --dport 8080 -j DROP
    run iptables -L INPUT -n -v --line-numbers
    run nft list ruleset
    ;;
  iptables-pulih)
    run iptables -D INPUT -p tcp --dport 8080 -j DROP
    run iptables -L INPUT -n -v --line-numbers
    ;;
  bersih)
    [[ ! -s "$BASE/nft-sebelum.rules" ]]
    run nft flush ruleset
    run systemctl stop praktikum4-http.service
    run nft list ruleset
    if ss -ltnH 'sport = :8080' | grep -q .; then exit 1; fi
    printf '\nLULUS: ruleset kembali kosong, layanan HTTP praktikum sudah berhenti.\n'
    run ip -br a
    run ip route
    ;;
  *) exit 2 ;;
esac
