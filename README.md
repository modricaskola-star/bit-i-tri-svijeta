# Bit i tri svijeta

Edukativna igrica iz informatike u Flutteru: 15 nivoa u tri svijeta.

1. Ostrvo algoritama: naredbe, redoslijed, petlja `for` (igra uz to ispisuje C++ kod)
2. Kristalna pećina: binarni brojevi, bajt, heksadecimalni zapis
3. Grad logike: kapije AND, OR, NOT, XOR

## Objava na besplatnoj adresi (GitHub Pages)

1. Na github.com napravi novi javni repozitorijum, na primjer `bit-i-tri-svijeta`.
2. Settings > Pages > Source: izaberi **GitHub Actions**.
3. Code > Add file > Upload files: prevuci sve iz ovog foldera, i folder `.github`, pa Commit changes.
4. Kartica Actions pokazuje objavu. Kad završi, igrica je na
   `https://KORISNICKO-IME.github.io/bit-i-tri-svijeta/`

## Pokretanje na računaru

    flutter create --project-name bit_i_tri_svijeta .
    flutter pub get
    flutter run -d chrome

Potreban je Flutter 3.50 ili noviji.

## Izmjena nivoa

Svi nivoi su u listi `levels` u fajlu `lib/main.dart`.
Dug pritisak na brojač zvjezdica na mapi otključava sve nivoe (za nastavnika).
