# 🧰 Bash Aliasi i Sistemski Alati (Debian / Linux) - DOS

Ovaj projekat predstavlja modularnu kolekciju Bash i Zsh skripti i sistemskih alata za **Debian 13 (Trixie)** i KDE Plasma okruženja, ali primenljivih na većini savremenih Linux distribucija.

Ključni moduli (~/.bash_tools/)
* 01-sistem.sh: Dijagnostika hardvera, senzori, TLP, restart KDE/SDDM-a, bekap...
* 02-paketi.sh: Ažuriranje sistema, čišćenje i S.M.A.R.T. dijagnostika...
* 03-mreza-tv.sh: Skeniranje mreže, torenti, SSH i kontrola LG webOS TV-a...
* 04-build.sh do 06-media-foto.sh: Automatsko kompajliranje paketa, obrada fotografija...
* skripte: automatsko preslovljavanje cir/lat, (KGet Manifest V3), automatsko titlovanje za MPV na SR/HR...

---

## 📂 Struktura projekta

Svi alati su tematski podeljeni u zasebne module unutar foldera `~/.bash_tools/`:

| Fajl | Kategorija | Ključne mogućnosti |
| :--- | :--- | :--- |
| **`01-sistem.sh`** | **Sistem, Dijagnostika i Hardver** | Dijagnostika hardvera (`provera` - RAM, CPU temperatura, disk, IP), praćenje senzora (`temp`), TLP napajanje (`tlpstat`), restart KDE panela (`resplasma`) i SDDM-a (`reskde`), bekap konfiguracija (`sacuvaj-podesavanja`), promena jezika sesije (`cirilica`, `latinica`, `engleski`), kontrola štampača (`stampac`) i GPS-a (`gps`). |
| **`02-paketi.sh`** | **Održavanje, Paketi i Diskovi** | Ažuriranje sistema (`sysupdate`), čišćenje (`genclean`, `fontovi`), pregled i S.M.A.R.T. dijagnostika diskova (`disk-info`, `disk-proveri`, `disk-sektor`), raspakivanje (`extract`), popravka FAT32 USB-a (`popravi`), ACPI dijagnostika i KGet integracija. |
| **`03-mreza-tv.sh`** | **Mreža, Bezbednost i LG TV** | Skeniranje uređaja na mreži (`kojenamrezi` / `kn`), skeniranje otvorenih portova (`netsken` / `ns`), pretraga torenta (`torrentsken` / `ts`), skeniranje veb servera (`websken` / `ws`), mrežni status računara (`net-info` / `ni`), brzi SSH ulaz (`ssh-in`), daljinska kontrola LG webOS TV-a (`tv-check`, `tv-ssh`, `tv-cmd`). |
| **`04-build.sh`** | **Kompajliranje i Pakovanje (.deb)** | Smart-build automatizacija koja kompajlira projekat i automatski ga pakuje u `.deb` paket: `cmake-smart-build` (CMake), `make-smart-build` (Autotools/Make), `meson-smart-build` (Meson/Ninja), `pnpm-smart-build` (Nx/Electron), `pnpm-vite-build` (Vite frontend). |
| **`05-pomoc-start.sh`** | **Pomoć i Korisnički Alati** | Dinamički samogenerišući meni (`pomoc`), startni status sistem dijagnostike pri otvaranju terminala, brzi tabelarni pregled svih aliasa (`aliasi`) i istorija instalacija (`istorija`). |
| **`06-media-foto.sh`** | **Fotografije i Multimedija** | Vraćanje Google Takeout metapodataka (`foto-json`), hronološko preimenovanje i razvrstavanje po godinama/mesecima (`foto-sredi`), paralelno izdvajanje računa i skrinšotova pomoću OCR-a (`foto-papiri`), čitanje GPS lokacije i mapa (`foto-lokacija`), bekap fotografija (`foto-bekap`). |
| **`~/.bash_tools/scripts/`** | **Pomoćne skripte i ekstenzije** | `preslovi.py` za dvosmerno preslovljavanje ćirilice i latinice (`preslovi`), `kget-mv3/` Chrome/Chromium Manifest V3 ekstenzija za KGet, `mpv-subliminal.lua` MPV skripta za pretragu i preuzimanje SR/HR titlova sa OpenSubtitles i Podnapisi (`mpv-titlovi`). |

---

## 🚀 Kako funkcioniše komanda `pomoc`

Komanda **`pomoc`** koristi ugrađeni dinamički parser napisan u `awk`-u. Za razliku od uobičajenih statičkih pomoći, ovaj meni se **generiše potpuno automatski** čitanjem samih skripti u realnom vremenu:

1. **Automatsko prepoznavanje kategorija:** Zaglavlja u fajlovima (npr. `#[1. SISTEM, DIJAGNOSTIKA I HARDVER]`) postaju naslovi sekcija u meniju.
2. **Čitanje opisa:**
   - Ako alias ima inline komentar:
     ```bash
     alias tlpstat='sudo tlp-stat -s' # Statistika baterije i TLP napajanja
     ```
   - Ili ako funkcija ima komentar iznad sebe:
     ```bash
     # [on|off] - Uključuje ili potpuno blokira/maskira CUPS štampač
     stampac() { ... }
     ```
   Parser sam prepoznaje naziv komande, argumente u zagradama `[...]` i opis, te ih formatira u pregledne kolone sa bojama.
3. **Nula održavanja:** Kada dodaš novu funkciju ili alias sa komentarom, komanda `pomoc` ga odmah prikazuje bez ikakve potrebe da ručno dopisuješ spiskove!

---

## 🛠️ Instalacija

### ⚡ Brza automatska instalacija (preporučeno)

Skripta automatski klonira repozitorijum, kreira `local.env`, povezuje module sa **Bash-om** i **Zsh-om**, nudi instalaciju potrebnih paketa i povezuje MPV skriptu za titlove:

```bash
bash <(curl -fsSL https://githubusercontent.com)
```

*(Alternativno, ako je već kloniran repozitorijum u `~/.bash_tools`, samo pokreni `~/.bash_tools/install.sh`.)*

---

### Alternativna instalacija
1. Kloniranje repozitorijuma > Klonirajte ovaj repozitorijum direktno u vaš korisnički folder kao `~/.bash_tools`:
```bash
git clone https://github.com/gogos-star/bash-aliasi.git ~/.bash_tools
```
2. Povezivanje sa `~/.bashrc` i `~/.zshrc` > Dodajte sledeće u vaš `~/.bashrc` ili u ~/.zshrc:
```bash
for modul in ~/.bash_tools/*.sh; do
    [ -r "$modul" ] && source "$modul"
done
```
3. Privatna lokalna podešavanja (`local.env`) > Kako privatne IP i MAC adrese vaših kućnih uređaja ne bi dospele na javni Git, možete kreirati fajl `~/.bash_tools/local.env` (koji je automatski u `.gitignore`):
```bash
# ~/.bash_tools/local.env
declare -gA UREDJAJI=(
    ["aa:bb:cc:11:22:33"]="Moj Ruter"
    ["dd:ee:ff:44:55:66"]="Kamera"
)

export LG_TV_IP="192.168.1.50"
export LG_TV_KEY="$HOME/.ssh/moj_kljuc"
```
* Ako koristite Zsh, declare -gA UREDJAJI=(...) radi u oba shell-a, ali je sigurnije da stoji typeset -gA UREDJAJI=(...) (radi identično i u Bash-u i u Zsh-u).

4. Sve potrebne pakete mozete instalirati jednom komandom: 
```bash
`sudo apt update && sudo apt install -y fastfetch lm-sensors tlp curl git jq smartmontools dosfstools p7zip-full unzip nmap xclip wl-clipboard libimage-exiftool-perl tesseract-ocr tesseract-ocr-srp tesseract-ocr-srp-latn build-essential cmake meson ninja-build dpkg-dev pipx`

```

---
### 📸 Fotografije
`foto-papiri` zahteva tesseract-ocr
```bash
`sudo apt update && sudo apt install tesseract-ocr tesseract-ocr-srp tesseract-ocr-srp-latn`
```
---
### 🔤 Preslovljavanje tekstova
Skripta `~/.bash_tools/scripts/preslovi.py` zahteva `xclip` (za X11) ili `wl-clipboard` (za Wayland) ili instalirajte 
```bash
`sudo apt install xclip wl-clipboard nmap`
```
* Selektovan tekst menjate klikom na (npr CTRL-P ili koju dodelite) iz cir/lat i obrnuto.
---
### 🌐 KGet integracija u pregledač (`kget-chrome`)

Ekstenzija omogućava da se sva preuzimanja iz **Google Chrome, Chromium, Brave, Vivaldi ili Edge** pregledača (ili pojedinačni linkovi preko desnog klika) automatski prosleđuju u **KGet**, uz **ON/OFF** prekidač direktno na ikonici ekstenzije:

1. Otvori `chrome://extensions/` (ili `brave://extensions/`) i uključi **Developer mode**.
2. Klikni na **Load unpacked** i izaberi folder `~/.bash_tools/scripts/kget-mv3`.
3. Kopiraj dodeljeni **ID ekstenzije** i pokreni u terminalu (skripta automatski prepoznaje sve instalirane pregledače):

```bash
kget-chrome TVOJ_ID_EKSTENZIJE
```
---
## 🎬 MPV titlovi (`mpv-subliminal.lua`) za pretragu i preuzimanje SR/HR 

Zahteva instaliran `subliminal` paket (preporučeno preko `pipx`):
```bash
pipx install subliminal
mkdir -p ~/.config/mpv/scripts
ln -sf ~/.bash_tools/scripts/mpv-subliminal.lua ~/.config/mpv/scripts/
```
* **Prečice u MPV plejeru:** `b` (automatska pretraga po nazivu), `Shift+B` (ručni unos naziva), `v` (prikaži/sakrij titl).

---
## 💡 Korišćenje

Nakon što otvorite novi terminal (ili pokrenete `source ~/.bashrc`), dostupne su sve komande:
- **`pomoc`** — Prikazuje interaktivni pregled svih dostupnih alata i njihov opis.
- **`osvezi`** — Proverava sintaksu svih modula pomoću `bash -n` ili `zsh -n` (u zavisnosti od aktivnog shell-a) i osvežava terminal sa source ~/.bashrc (ili source ~/.zshrc)
- **`provera`** — Brzi status RAM memorije, temperature procesora, slobodnog diska i ključnih servisa.
- **`sysupdate`** — Jednom komandom ažurira APT, Flatpak i Snap pakete.
- itd.
sada koristi bash -n ili zsh -n (u zavisnosti od aktivnog shell-a) i da se terminal osvežava sa source ~/.bashrc (ili source ~/.zshrc).

---
## 🎓 Šta početnici mogu da nauče iz ovog repozitorijuma

Ovaj projekat je zamišljen i kao praktičan vodič za sve koji tek ulaze u svet **Debian / Linux** terminala i žele da vide kako se od običnih komandi gradi uredno, bezbedno i automatizovano radno okruženje:

* **Modularna organizacija skripti:** Umesto jednog pretrpanog `.bashrc` ili `.zshrc` fajla od hiljadu linija, konfiguracija je podeljena u manje, pregledne celine po temama.
* **Praktična upotreba Linux alata:** Kroz stvarne primere možeš videti kako rade i kako se kombinuju `awk`, `sed`, `grep`, `systemd`, `ip`, `ss` i `nmap`.
* **Bezbedno čuvanje osetljivih podataka:** Odvajanje privatnih IP/MAC adresa i putanja do SSH ključeva u `local.env` (uz `.gitignore`) sprečava slučajno objavljivanje lokalnih podataka na GitHub.
* **Provera sintakse pre učitavanja:** Funkcija `osvezi` pokazuje kako se skripte prvo testiraju (`bash -n` ili `zsh -n`) pre nego što se primene u aktivnoj sesiji, čime se izbegavaju greške pri pokretanju terminala.
* **Dvosmerno preslovljavanje:** Funkcija `preslovi` putem clipboard-a pretvara ćirilicu u latinicu i obrnuto  preko skripte scripts/preslovi.py (uz podršku za X11 `xclip` i Wayland `wl-clipboard`). Selektovan tekst menjate klikom na (npr CTRL-P ili koju dodelite) iz cir/lat i obrnuto
* **Kontrola eksternih uređaja (IoT / TV):** Kroz modul za LG webOS prikazano je kako se preko SSH-a i JSON poruka (`luna-send`) upravlja pametnim uređajima na lokalnoj mreži direktno iz komandne linije.
* **Chrome Native Messaging (Browser -> Linux):** Kroz `scripts/kget-mv3` i funkciju `kget-chrome` prikazano je kako Manifest V3 ekstenzija bezbedno komunicira sa lokalnom Python skriptom putem `stdin`/`stdout` JSON poruka i pokreće sistemski program (`kget`).

---
## 📄 Licenca
Ovaj projekat je otvorenog koda pod [MIT licencom](LICENSE).
