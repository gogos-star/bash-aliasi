#!/usr/bin/env bash
# ==============================================================================
# Univerzalna instalaciona skripta za gogos-star/bash-aliasi
# Podržava: Bash i Zsh (Debian / Ubuntu / Linux)
# Autor: gogos-star
# ==============================================================================

set -euo pipefail

# Boje za pregledniji ispis
ZELENA='\033[0;32m'
ZUTA='\033[1;33m'
CRVENA='\033[0;31m'
PLAVA='\033[0;34m'
BEZ_BOJE='\033[0m'

ALATI_DIR="$HOME/.bash_tools"
REPO_URL="https://github.com"

# Lista svih preporučenih Debian paketa za sve module (01 - 06)
PAKETI=(
    # Osnovni alati i dijagnostika (01-sistem, 05-pomoc)
    fastfetch
    lm-sensors
    tlp
    curl
    git
    jq

    # Diskovi, arhive i fleške (02-paketi)
    smartmontools
    dosfstools
    p7zip-full
    unzip

    # Mreža i clipboard (03-mreza-tv, preslovi)
    nmap
    xclip
    wl-clipboard

    # Fotografije i OCR (06-media-foto)
    libimage-exiftool-perl
    tesseract-ocr
    tesseract-ocr-srp
    tesseract-ocr-srp-latn

    # Kompajliranje i .deb pakovanje (04-build)
    build-essential
    cmake
    meson
    ninja-build
    dpkg-dev

    # MPV titlovi
    pipx
)

ispisi_info()   { echo -e "${PLAVA}[INFO]${BEZ_BOJE} $1"; }
ispisi_ok()     { echo -e "${ZELENA}[OK]${BEZ_BOJE}   $1"; }
ispisi_upoz()   { echo -e "${ZUTA}[UPOZ]${BEZ_BOJE} $1"; }
ispisi_gresku() { echo -e "${CRVENA}[GREŠKA]${BEZ_BOJE} $1"; }

echo -e "${PLAVA}======================================================${BEZ_BOJE}"
echo -e "${PLAVA}   Instalacija: Bash Aliasi i Sistemski Alati (DOS)   ${BEZ_BOJE}"
echo -e "${PLAVA}======================================================${BEZ_BOJE}"

# 1. Kloniranje ili ažuriranje repozitorijuma u ~/.bash_tools
TRENUTNI_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ "$TRENUTNI_DIR" != "$ALATI_DIR" ]]; then
    if [[ -d "$ALATI_DIR/.git" ]]; then
        ispisi_info "Folder $ALATI_DIR već postoji. Ažuriram preko git pull..."
        git -C "$ALATI_DIR" pull --ff-only
    elif [[ -d "$ALATI_DIR" ]]; then
        ispisi_upoz "Folder $ALATI_DIR postoji, ali nije git repozitorijum. Kopiram fajlove..."
        cp -rn "$TRENUTNI_DIR"/* "$ALATI_DIR"/
    else
        ispisi_info "Kloniram repozitorijum u $ALATI_DIR..."
        git clone "$REPO_URL" "$ALATI_DIR"
    fi
else
    ispisi_ok "Repozitorijum je već na pravoj lokaciji ($ALATI_DIR)."
fi

# 2. Dodela izvršnih dozvola (chmod +x)
ispisi_info "Postavljam izvršne dozvole za skripte..."
chmod +x "$ALATI_DIR"/*.sh 2>/dev/null || true
if [[ -d "$ALATI_DIR/scripts" ]]; then
    find "$ALATI_DIR/scripts" -type f \( -name "*.sh" -o -name "*.py" \) -exec chmod +x {} +
fi
ispisi_ok "Dozvole su podešene."

# 3. Kreiranje local.env iz local.env.example (samo ako već ne postoji)
if [[ ! -f "$ALATI_DIR/local.env" ]]; then
    if [[ -f "$ALATI_DIR/local.env.example" ]]; then
        cp "$ALATI_DIR/local.env.example" "$ALATI_DIR/local.env"
        ispisi_ok "Kreiran je novi $ALATI_DIR/local.env na osnovu primera."
        ispisi_upoz "Ne zaboravi da uneseš svoje IP/MAC adrese u ~/.bash_tools/local.env!"
    fi
else
    ispisi_ok "Postojeći $ALATI_DIR/local.env je sačuvan (nije pregažen)."
fi

# 4. Povezivanje sa ~/.bashrc i ~/.zshrc (nativna sintaksa za oba shell-a)
povezi_shell() {
    local rc_fajl="$1"
    local marker="# >>> bash-aliasi (gogos-star) >>>"

    [[ ! -f "$rc_fajl" ]] && return

    if grep -Fq "$marker" "$rc_fajl"; then
        ispisi_ok "Već povezano u $rc_fajl."
        return
    fi

    ispisi_info "Dodajem učitavanje modula u $rc_fajl..."

    if [[ "$rc_fajl" == *".zshrc" ]]; then
        cat << 'EOF' >> "$rc_fajl"

# >>> bash-aliasi (gogos-star) >>>
if [ -d ~/.bash_tools ]; then
    [ -r ~/.bash_tools/local.env ] && source ~/.bash_tools/local.env
    for modul in ~/.bash_tools/[0-9]*.sh(N); do
        [ -r "$modul" ] && source "$modul"
    done
fi
# <<< bash-aliasi (gogos-star) <<<
EOF
    else
        cat << 'EOF' >> "$rc_fajl"

# >>> bash-aliasi (gogos-star) >>>
if [ -d "$HOME/.bash_tools" ]; then
    [ -r "$HOME/.bash_tools/local.env" ] && source "$HOME/.bash_tools/local.env"
    for modul in "$HOME/.bash_tools"/[0-9]*.sh; do
        [ -r "$modul" ] && source "$modul"
    done
fi
# <<< bash-aliasi (gogos-star) <<<
EOF
    fi

    ispisi_ok "Uspešno dodato u $rc_fajl."
}

povezi_shell "$HOME/.bashrc"
povezi_shell "$HOME/.zshrc"

# 5. Provera i opciona instalacija nedostajućih APT paketa
if command -v apt-get >/dev/null 2>&1; then
    NEDOSTAJU=()
    for pkg in "${PAKETI[@]}"; do
        if ! dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null | grep -q "install ok installed"; then
            NEDOSTAJU+=("$pkg")
        fi
    done

    if [[ ${#NEDOSTAJU[@]} -gt 0 ]]; then
        echo ""
        ispisi_upoz "Nedostaju sledeći preporučeni paketi: ${NEDOSTAJU[*]}"
        read -rp "Želiš li da ih instaliram sada putem sudo apt install? [d/N]: " odgovor
        if [[ "$odgovor" =~ ^[dDyY]$ ]]; then
            sudo apt-get update && sudo apt-get install -y "${NEDOSTAJU[@]}"
            ispisi_ok "Svi paketi su uspešno instalirani."
        else
            ispisi_info "Preskočena instalacija paketa. Možeš ih instalirati kasnije."
        fi
    else
        ispisi_ok "Svi potrebni sistemski paketi su već instalirani."
    fi
else
    ispisi_upoz "APT nije detektovan — preskačem automatsku instalaciju paketa."
fi

# 6. Automatsko povezivanje MPV skripte i subliminal alata (ako je MPV instaliran)
if [[ -f "$ALATI_DIR/scripts/mpv-subliminal.lua" ]] && command -v mpv >/dev/null 2>&1; then
    mkdir -p "$HOME/.config/mpv/scripts"
    ln -sf "$ALATI_DIR/scripts/mpv-subliminal.lua" "$HOME/.config/mpv/scripts/mpv-subliminal.lua"
    ispisi_ok "Povezana MPV skripta za titlove (mpv-subliminal.lua)."

    if command -v pipx >/dev/null 2>&1 && ! command -v subliminal >/dev/null 2>&1; then
        ispisi_info "Instaliram 'subliminal' putem pipx-a za pretragu titlova..."
        pipx install subliminal >/dev/null 2>&1 && ispisi_ok "Instaliran subliminal." || ispisi_upoz "Nije uspela instalacija subliminal-a."
    fi
fi

echo ""
echo -e "${ZELENA}======================================================${BEZ_BOJE}"
echo -e "${ZELENA}   Instalacija završena!                              ${BEZ_BOJE}"
echo -e "${ZELENA}   Otvori novi terminal (ili ukucaj 'osvezi')         ${BEZ_BOJE}"
echo -e "${ZELENA}   Zatim ukucaj 'pomoc' za pregled svih komandi.      ${BEZ_BOJE}"
echo -e "${ZELENA}======================================================${BEZ_BOJE}"
