#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../core/utils.sh"
[[ -z "${DISTRO_FAMILY:-}" ]] && source "$SCRIPT_DIR/../core/detect_distro.sh"

log_step "Configuration du pare-feu (UFW)"

if ! cmd_exists ufw; then
    log_info "Installation de UFW..."
    IFS=' ' read -ra _install_cmd <<< "$PKG_INSTALL"
    "${_install_cmd[@]}" ufw
    log_success "UFW installé"
fi

sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow ssh
sudo ufw --force enable
log_success "UFW activé (SSH autorisé, reste bloqué)"

log_step "Configuration DNS Quad9"

if systemctl is-active --quiet systemd-resolved 2>/dev/null; then
    log_info "systemd-resolved détecté — configuration via drop-in"
    RESOLVED_CONF_DIR="/etc/systemd/resolved.conf.d"
    sudo mkdir -p "$RESOLVED_CONF_DIR"
    sudo tee "$RESOLVED_CONF_DIR/quad9.conf" > /dev/null <<'EOF'
[Resolve]
DNS=9.9.9.9 149.112.112.112
FallbackDNS=1.1.1.1 1.0.0.1
Domains=~.
DNSSEC=yes
DNSOverTLS=opportunistic
EOF
    sudo systemctl restart systemd-resolved
    log_success "DNS Quad9 configuré via systemd-resolved"
else
    log_info "systemd-resolved inactif — écriture directe dans /etc/resolv.conf"
    NEW_RESOLV_CONTENT=$'nameserver 9.9.9.9\nnameserver 149.112.112.112\nnameserver 1.1.1.1\n'
    if [[ -f /etc/resolv.conf ]] && ! diff -q <(printf '%s' "$NEW_RESOLV_CONTENT") /etc/resolv.conf &>/dev/null; then
        sudo cp /etc/resolv.conf "/etc/resolv.conf.backup.$(date '+%Y%m%d_%H%M%S')"
        log_info "Backup de /etc/resolv.conf créé (contenu modifié)"
        ls -1t /etc/resolv.conf.backup.* 2>/dev/null | tail -n +4 | xargs -r sudo rm -f
    elif [[ -f /etc/resolv.conf ]]; then
        log_info "/etc/resolv.conf déjà à jour — pas de backup nécessaire"
    fi
    printf '%s' "$NEW_RESOLV_CONTENT" | sudo tee /etc/resolv.conf > /dev/null
    log_success "DNS Quad9 configuré dans /etc/resolv.conf"
fi

log_step "Désactivation des services de crash-report"
sudo systemctl disable --now apport.service  2>/dev/null || true
sudo systemctl disable --now whoopsie.service 2>/dev/null || true
log_success "Services de crash-report désactivés (s'ils étaient présents)"

log_success "Sécurité configurée"
