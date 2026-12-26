#!/usr/bin/env python3
import re, subprocess, time

def get_clip():
    try:
        return subprocess.check_output(["wl-paste", "--no-newline"]).decode("utf-8")
    except Exception:
        return ""

def set_clip(text):
    subprocess.run(["wl-copy"], input=text.encode("utf-8"))

# Kratka pauza da pustiš Alt+Ctrl prečicu kako se tasteri ne bi pomešali
time.sleep(0.25)

# Simulacija Ctrl + C (29 = LeftCtrl, 46 = C)
subprocess.run(["ydotool", "key", "29:1", "46:1", "46:0", "29:0"])
time.sleep(0.1)

text = get_clip()
if not text:
    exit()

cir = "АБВГДЂЕЖЗИЈКЛЉМНЊОПРСТЋУФХЦЧЏШабвгдђежзијклљмнњопрстћуфхцчџш"

izuzeci = [
    (r'\b(injek\w*)', lambda m: m.group(0).replace('nj', 'нј').replace('Nj', 'Нј').replace('NJ', 'НЈ')),
    (r'\b(konjug\w*)', lambda m: m.group(0).replace('nj', 'нј').replace('Nj', 'Нј').replace('NJ', 'НЈ')),
    (r'\b(konjunk\w*)', lambda m: m.group(0).replace('nj', 'нј').replace('Nj', 'Нј').replace('NJ', 'НЈ')),
    (r'\b(tanjug\w*)', lambda m: m.group(0).replace('nj', 'нј').replace('Nj', 'Нј').replace('NJ', 'НЈ')),
    (r'\b(nadž\w*)', lambda m: m.group(0).replace('dž', 'дж').replace('Dž', 'Дж').replace('DŽ', 'ДЖ')),
    (r'\b(podž\w*)', lambda m: m.group(0).replace('dž', 'дж').replace('Dž', 'Дж').replace('DŽ', 'ДЖ')),
    (r'\b(odžive\w*)', lambda m: m.group(0).replace('dž', 'дж').replace('Dž', 'Дж').replace('DŽ', 'ДЖ')),
    (r'\b(predž\w*)', lambda m: m.group(0).replace('dž', 'дж').replace('Dž', 'Дж').replace('DŽ', 'ДЖ')),
]

lat_to_cir = [
    ("DŽ", "Џ"), ("Dž", "Џ"), ("dž", "џ"),
    ("LJ", "Љ"), ("Lj", "Љ"), ("lj", "љ"),
    ("NJ", "Њ"), ("Nj", "Њ"), ("nj", "њ"),
    ("A", "А"), ("B", "Б"), ("V", "В"), ("G", "Г"), ("D", "Д"), ("Đ", "Ђ"),
    ("E", "Е"), ("Ž", "Ж"), ("Z", "З"), ("I", "И"), ("J", "Ј"), ("K", "К"),
    ("L", "Л"), ("M", "М"), ("N", "Н"), ("O", "О"), ("P", "П"), ("R", "Р"),
    ("S", "С"), ("T", "Т"), ("Ć", "Ћ"), ("U", "У"), ("F", "Ф"), ("H", "Х"),
    ("C", "Ц"), ("Č", "Ч"), ("Š", "Ш"),
    ("a", "а"), ("b", "б"), ("v", "в"), ("g", "г"), ("d", "д"), ("đ", "ђ"),
    ("e", "е"), ("ž", "ж"), ("z", "з"), ("i", "и"), ("j", "ј"), ("k", "к"),
    ("l", "л"), ("m", "м"), ("n", "н"), ("o", "о"), ("p", "п"), ("r", "р"),
    ("s", "с"), ("t", "т"), ("ć", "ћ"), ("u", "у"), ("f", "ф"), ("h", "х"),
    ("c", "ц"), ("č", "ч"), ("š", "ш")
]

cir_count = sum(1 for c in text if c in cir)

if cir_count > 0:
    for l, c in lat_to_cir:
        text = text.replace(c, l)
else:
    for pattern, repl in izuzeci:
        text = re.sub(pattern, repl, text, flags=re.IGNORECASE)
    for l, c in lat_to_cir:
        text = text.replace(l, c)

set_clip(text)
time.sleep(0.1)

# Simulacija Ctrl + V (29 = LeftCtrl, 47 = V)
subprocess.run(["ydotool", "key", "29:1", "47:1", "47:0", "29:0"])
