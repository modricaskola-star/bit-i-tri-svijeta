// BIT I TRI SVIJETA - edukativna igrica iz informatike (Flutter)
// Svijet 1: algoritmi i petlje | Svijet 2: binarni brojevi | Svijet 3: logička kola
import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized().ensureSemantics();
  save.load();
  runApp(const BitApp());
}

// ---------- ČUVANJE NAPRETKA I PISMO ----------
class Save extends ChangeNotifier {
  Map<int, int> stars = {}; // redni broj nivoa -> broj zvjezdica
  bool cyr = false;

  Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      cyr = p.getBool('cyr') ?? false;
      for (var i = 0; i < levels.length; i++) {
        final s = p.getInt('nivo$i');
        if (s != null) stars[i] = s;
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> setStars(int i, int s) async {
    if (s <= (stars[i] ?? 0)) return;
    stars[i] = s;
    notifyListeners();
    try {
      (await SharedPreferences.getInstance()).setInt('nivo$i', s);
    } catch (_) {}
  }

  void toggleAll() {
    all = !all;
    notifyListeners();
  }

  Future<void> toggleScript() async {
    cyr = !cyr;
    notifyListeners();
    try {
      (await SharedPreferences.getInstance()).setBool('cyr', cyr);
    } catch (_) {}
  }

  int get total => stars.values.fold(0, (a, b) => a + b);
  bool all = false; // nastavnički način: svi nivoi otključani
  bool open(int i) => all || i % 5 == 0 || stars.containsKey(i - 1);
}

final save = Save();

const _pairs = {
  'Dž': 'Џ', 'dž': 'џ', 'Lj': 'Љ', 'lj': 'љ', 'Nj': 'Њ', 'nj': 'њ', //
  'LJ': 'Љ', 'NJ': 'Њ', 'DŽ': 'Џ',
};
const _lat = 'ABVGDĐEŽZIJKLMNOPRSTĆUFHCČŠabvgdđežzijklmnoprstćufhcčš';
const _cyr = 'АБВГДЂЕЖЗИЈКЛМНОПРСТЋУФХЦЧШабвгдђежзијклмнопрстћуфхцчш';

/// Prevodi latinicu u ćirilicu; tekst između ` ` ostaje na latinici.
String tr(String s) {
  final parts = s.split('`');
  if (save.cyr) {
    for (var i = 0; i < parts.length; i += 2) {
      var x = parts[i];
      _pairs.forEach((a, b) => x = x.replaceAll(a, b));
      parts[i] = x.split('').map((ch) {
        final k = _lat.indexOf(ch);
        return k < 0 ? ch : _cyr[k];
      }).join();
    }
  }
  return parts.join();
}

Widget tx(String s, double size,
        {Color color = ink, FontWeight w = FontWeight.w500, TextAlign? align}) =>
    Text(tr(s),
        textAlign: align,
        style: GoogleFonts.rubik(fontSize: size, color: color, fontWeight: w, height: 1.25));

const ink = Color(0xFF231942);
const sun = Color(0xFFFFC93C);
const coral = Color(0xFFFF6B4A);
const bold = FontWeight.w700;

// ---------- PODACI O NIVOIMA ----------
class GridL {
  final List<String> map; // S start, C baterija, F cilj, . polje
  final int dir, maxCmd, maxRep; // smjer: 0 gore, 1 desno, 2 dolje, 3 lijevo
  const GridL(this.map, this.dir, this.maxCmd, this.maxRep);
}

class BitL {
  final int bits;
  final List<int> tasks;
  final String mode; // set, read, hex
  final bool showSum;
  const BitL(this.bits, this.tasks, this.mode, this.showSum);
}

class LogicL {
  final List<(Ex, bool)> tasks; // izraz i traženi izlaz
  const LogicL(this.tasks);
}

class Level {
  final String title, lesson, after;
  final Object data;
  const Level(this.title, this.lesson, this.after, this.data);
}

const worldNames = ['Ostrvo algoritama', 'Kristalna pećina', 'Grad logike'];
const worldSubs = [
  'Napiši program i vodi Bita do zastavice',
  'Upali kristale i nauči binarne brojeve',
  'Podesi prekidače i osvijetli grad',
];
const worldTop = [Color(0xFF38B6DB), Color(0xFF24135F), Color(0xFFE8505B)];
const worldBot = [Color(0xFFD9F7E4), Color(0xFF6B2FA0), Color(0xFFFFC078)];

const a = Va('A'), b = Va('B'), c3 = Va('C');

const levels = <Level>[
  Level('Prvi koraci', 'Algoritam je niz jasnih koraka koji rješava zadatak. Slaži naredbe redom, pa pritisni Pokreni. Pokupi bateriju i stigni do zastavice.',
      'Računar izvršava naredbe tačno onim redom kojim su napisane.', GridL(['S.CF'], 1, 4, 1)),
  Level('Skretanje', 'Naredbe lijevo i desno okreću Bita u mjestu. Tek naredba naprijed ga pomjera za jedno polje.',
      'Redoslijed je važan: okret prije koraka i okret poslije koraka daju različit put.', GridL(['S.C', '  .', '  F'], 1, 6, 1)),
  Level('Petlja', 'Put je dug, a imaš mjesta za samo dvije naredbe. Povećaj broj ponavljanja: cijeli program se tada izvršava više puta.',
      'Petlja `for` ponavlja iste naredbe, pa ne moraš da ih prepisuješ.', GridL(['S..C..CF'], 1, 2, 8)),
  Level('Stepenice', 'Pronađi obrazac koji se ponavlja. Šta Bit radi na svakom stepeniku?',
      'Prepoznati obrazac je pola posla. Ostalo uradi petlja.', GridL(['SC   ', ' .C  ', '  .C ', '   .F'], 1, 4, 5)),
  Level('Kružna staza', 'Obiđi jezero sa samo tri naredbe u petlji. Razmisli šta je isto na svakoj strani kvadrata.',
      'Ista petlja crta i kvadrat: strana, okret, pa ponovo.', GridL(['S.C', 'F .', 'C.C'], 1, 3, 5)),
  Level('Težine bitova', 'Svaki kristal je jedan bit. Upaljen vrijedi onoliko koliko piše ispod njega, a ugašen vrijedi 0. Saberi upaljene.',
      'Težine su stepeni broja 2: 1, 2, 4, 8...', BitL(4, [5, 9, 12], 'set', true)),
  Level('Čitanje koda', 'Sada obrnuto: kristali su već upaljeni. Koji decimalni broj prikazuju?',
      'Binarni broj čitaš tako što sabereš težine svih jedinica.', BitL(4, [6, 11, 14], 'read', false)),
  Level('Šest bitova', 'Dodali smo težine 16 i 32. Kreni od najveće težine koja staje u broj, pa radi sa ostatkom.',
      'Sa 6 bitova možeš zapisati brojeve od 0 do 63.', BitL(6, [21, 42, 37], 'set', true)),
  Level('Cijeli bajt', 'Osam bitova čini jedan bajt. Ovdje nema pomoći sa zbirom, računaj sam.',
      'Najveći broj u jednom bajtu je 255, kad su svi bitovi jedinice.', BitL(8, [100, 173, 255], 'set', false)),
  Level('Heksadecimalno', 'Jedna heksadecimalna cifra zamjenjuje četiri bita. `A` = 10, `B` = 11, `C` = 12, `D` = 13, `E` = 14, `F` = 15. Lijeva cifra su lijeva četiri kristala.',
      'Boje na veb-stranicama su zapisane upravo ovako, na primjer `#FFC93C`.', BitL(8, [0x2F, 0xA5, 0xFC], 'hex', false)),
  Level('Kapija `AND`', 'Kapija `AND` (I) propušta struju samo kad su oba ulaza uključena. Podesi prekidače, pa pusti struju.',
      '`AND` daje 1 samo ako su svi ulazi 1.', LogicL([(Gt('AND', a, b), true), (Gt('AND', Gt('AND', a, b), c3), true)])),
  Level('Kapija `OR`', 'Kapiji `OR` (ILI) dovoljan je jedan uključen ulaz. Pazi: nekad sijalica treba da bude ugašena!',
      '`OR` daje 0 samo ako su svi ulazi 0.', LogicL([(Gt('OR', a, b), false), (Gt('AND', Gt('OR', a, b), c3), true)])),
  Level('Kapija `NOT`', 'Kapija `NOT` (NE) obrće signal: od 1 pravi 0, a od 0 pravi 1.',
      '`NOT` ima samo jedan ulaz i uvijek daje suprotno.', LogicL([(Gt('AND', No(a), b), true), (No(Gt('OR', a, b)), true)])),
  Level('Kapija `XOR`', 'Kapija `XOR` (isključivo ILI) daje 1 samo kad su ulazi različiti.',
      '`XOR` se koristi pri sabiranju bitova i u šifrovanju.', LogicL([(Gt('XOR', a, b), true), (Gt('AND', Gt('XOR', a, b), No(a)), true)])),
  Level('Glavna centrala', 'Sve kapije zajedno. Kreni od sijalice unazad i pitaj se šta svaka kapija mora da dobije.',
      'Od ovakvih kapija napravljen je svaki procesor, samo ih ima na milijarde.',
      LogicL([
        (Gt('AND', Gt('AND', Gt('OR', a, b), No(Gt('AND', a, b))), c3), true),
        (Gt('AND', Gt('AND', Gt('XOR', a, b), Gt('XOR', b, c3)), No(a)), true),
      ])),
];

// ---------- LOGIČKI IZRAZI ----------
sealed class Ex {
  const Ex();
  bool ev(Map<String, bool> v);
  int get depth;
}

class Va extends Ex {
  final String n;
  const Va(this.n);
  @override
  bool ev(Map<String, bool> v) => v[n] ?? false;
  @override
  int get depth => 0;
}

class No extends Ex {
  final Ex e;
  const No(this.e);
  @override
  bool ev(Map<String, bool> v) => !e.ev(v);
  @override
  int get depth => e.depth + 1;
}

class Gt extends Ex {
  final String op;
  final Ex l, r;
  const Gt(this.op, this.l, this.r);
  @override
  bool ev(Map<String, bool> v) {
    final x = l.ev(v), y = r.ev(v);
    return op == 'AND' ? x && y : op == 'OR' ? x || y : x != y;
  }

  @override
  int get depth => max(l.depth, r.depth) + 1;
}

// ---------- APLIKACIJA ----------
class BitApp extends StatelessWidget {
  const BitApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Bit i tri svijeta',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: coral),
          textTheme: GoogleFonts.rubikTextTheme(),
        ),
        home: const MapPage(),
      );
}

// ---------- CRTANJE: POZADINE I ROBOT ----------
Paint fill(Color c, [double blur = 0]) {
  final p = Paint()..color = c;
  if (blur > 0) p.maskFilter = MaskFilter.blur(BlurStyle.normal, blur);
  return p;
}

Paint line(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

class Scenery extends CustomPainter {
  final int world;
  final Animation<double> t;
  final Color? next; // boja sljedećeg svijeta (samo na mapi)
  Scenery(this.world, this.t, {this.next}) : super(repaint: t);

  @override
  void paint(Canvas cv, Size s) {
    final r = Offset.zero & s;
    cv.save();
    cv.clipRect(r);
    cv.drawRect(
        r,
        Paint()
          ..shader = LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [worldTop[world], worldBot[world]]).createShader(r));
    [_sky, _cave, _city][world](cv, s, t.value * 2 * pi);
    if (next != null) {
      final p = Path()..moveTo(0, s.height);
      for (var x = 0.0; x <= s.width + 20; x += 20) {
        p.lineTo(x, s.height - 24 - 14 * sin(x / 90));
      }
      cv.drawPath(p..lineTo(s.width + 20, s.height), fill(next!));
    }
    cv.restore();
  }

  void _hill(Canvas cv, Size s, double base, double amp, double len, Color c) {
    final p = Path()..moveTo(0, s.height);
    for (var x = 0.0; x <= s.width + 12; x += 12) {
      p.lineTo(x, s.height * base - amp * sin(x / len) - amp * .5 * sin(x / len * 2.3 + 1));
    }
    cv.drawPath(p..lineTo(s.width + 12, s.height), fill(c));
  }

  void _sky(Canvas cv, Size s, double t) {
    final sc = Offset(s.width * .84, next == null ? 90 : 330);
    cv.drawCircle(sc, 78 + 4 * sin(t * 3), fill(const Color(0x66FFF3B0), 18));
    cv.drawCircle(sc, 42, fill(const Color(0xFFFFE37A)));
    for (var i = 0; i < 5; i++) {
      final span = s.width + 260;
      final x = (i * 277.0 + t / (2 * pi) * span) % span - 130;
      final y = (next == null ? 70.0 : 290.0) + (i * 97) % (next == null ? max(120, s.height * .45) : 130);
      final p = fill(Colors.white.withValues(alpha: .75));
      final k = .7 + (i % 3) * .25;
      for (final o in const [(-34.0, 6.0, 20.0), (-8.0, -6.0, 28.0), (24.0, 2.0, 22.0), (46.0, 9.0, 14.0)]) {
        cv.drawCircle(Offset(x + o.$1 * k, y + o.$2 * k), o.$3 * k, p);
      }
    }
    _hill(cv, s, .74, 26, 130, const Color(0xFF8FDCC0));
    _hill(cv, s, .84, 20, 90, const Color(0xFF4FC08D));
    for (var i = 0; i * 74 < s.width + 40; i++) {
      final x = i * 74.0 + (i % 3) * 14, y = s.height * (.87 + (i % 2) * .05), h = 34.0 + (i * 13) % 22;
      cv.drawRect(Rect.fromLTWH(x - 3, y - 8, 6, 18), fill(const Color(0xFF8A5A44)));
      for (var k = 0; k < 3; k++) {
        final w = 20.0 - k * 5, yy = y - 6 - k * h * .3;
        cv.drawPath(
            Path()
              ..moveTo(x - w, yy)
              ..lineTo(x + w + sin(t * 2 + i) * 1.5, yy)
              ..lineTo(x + sin(t * 2 + i) * 3, yy - h * .55)
              ..close(),
            fill(Color.lerp(const Color(0xFF1F8A62), const Color(0xFF3FB57F), k / 2)!));
      }
    }
    _hill(cv, s, .97, 8, 60, const Color(0xFF2E9E6B));
  }

  void _cave(Canvas cv, Size s, double t) {
    for (var i = 0; i < 40; i++) {
      final x = (i * 137.5) % s.width, y = (i * 89.3) % s.height;
      cv.drawCircle(Offset(x, y), 1.4, fill(Colors.white.withValues(alpha: .25 + .25 * sin(t * 4 + i))));
    }
    for (var i = 0; i * 58 < s.width + 58; i++) {
      final x = i * 58.0, h = 40.0 + (i * 47) % 80;
      cv.drawPath(
          Path()
            ..moveTo(x - 34, -2)
            ..lineTo(x + 34, -2)
            ..lineTo(x + 4, h)
            ..close(),
          fill(const Color(0xFF170A42)));
    }
    _hill(cv, s, .88, 16, 80, const Color(0xFF3B1A78));
    const cs = [Color(0xFF4DE3E3), Color(0xFFFF7AC6), Color(0xFFFFD166)];
    for (var i = 0; i * 92 < s.width + 60; i++) {
      final x = 24 + i * 92.0, y = s.height * .93, c = cs[i % 3];
      cv.drawCircle(Offset(x, y - 26), 34, fill(c.withValues(alpha: .28 + .12 * sin(t * 3 + i)), 16));
      for (final k in const [(-14.0, 30.0, -.35), (13.0, 36.0, .3), (0.0, 58.0, 0.0)]) {
        cv.save();
        cv.translate(x + k.$1, y + 8);
        cv.rotate(k.$3);
        crystal(cv, Rect.fromLTWH(-9, -k.$2, 18, k.$2), c);
        cv.restore();
      }
    }
    _hill(cv, s, .97, 8, 50, const Color(0xFF1D0D4A));
  }

  void _city(Canvas cv, Size s, double t) {
    cv.drawCircle(Offset(s.width * .2, s.height * .34), 54, fill(const Color(0xFFFFE3A3)));
    for (var layer = 0; layer < 2; layer++) {
      final c = [const Color(0xFFB33A62), const Color(0xFF4A1D4F)][layer];
      var x = -10.0, i = 0;
      while (x < s.width) {
        final w = 44.0 + (i * 31 + layer * 17) % 40;
        final h = s.height * (.44 - layer * .16) * (.55 + ((i * 53 + layer * 29) % 45) / 100);
        final top = s.height - h;
        cv.drawRect(Rect.fromLTWH(x, top, w, h), fill(c));
        if (i % 3 == 1) {
          cv.drawLine(Offset(x + w / 2, top), Offset(x + w / 2, top - 20), line(c, 3));
          cv.drawCircle(Offset(x + w / 2, top - 22), 3, fill(coral.withValues(alpha: .6 + .4 * sin(t * 6 + i))));
        }
        if (layer == 1) {
          for (var yy = top + 12; yy < s.height - 8; yy += 20) {
            for (var xx = x + 9; xx < x + w - 12; xx += 15) {
              final lit = ((xx * 7 + yy * 13).floor() + i) % 5 < 2;
              cv.drawRect(Rect.fromLTWH(xx, yy, 7, 10), fill(lit ? sun : const Color(0xFF6B2F68)));
            }
          }
        }
        x += w + 4;
        i++;
      }
    }
  }

  @override
  bool shouldRepaint(Scenery o) => o.world != world || o.next != next;
}

void crystal(Canvas cv, Rect r, Color c) {
  final m = r.center.dx, k = r.height * .26;
  final left = Path()
    ..moveTo(m, r.top)
    ..lineTo(r.left, r.top + k)
    ..lineTo(r.left + r.width * .12, r.bottom)
    ..lineTo(m, r.bottom)
    ..close();
  final right = Path()
    ..moveTo(m, r.top)
    ..lineTo(r.right, r.top + k)
    ..lineTo(r.right - r.width * .12, r.bottom)
    ..lineTo(m, r.bottom)
    ..close();
  cv.drawPath(left, fill(Color.lerp(c, Colors.white, .35)!));
  cv.drawPath(right, fill(Color.lerp(c, Colors.black, .12)!));
  cv.drawPath(
      Path()
        ..moveTo(m, r.top)
        ..lineTo(m - r.width * .2, r.top + k * 1.2)
        ..lineTo(m, r.top + k * 1.7)
        ..lineTo(m + r.width * .2, r.top + k * 1.2)
        ..close(),
      fill(Colors.white.withValues(alpha: .55)));
}

/// Robot Bit. [foot] je tačka na kojoj stoji, [h] visina.
void drawBit(Canvas cv, Offset foot, double h, int dir, double bob) {
  final u = h / 100;
  final front = dir == 1 || dir == 2, side = (dir == 0 || dir == 1) ? 1.0 : -1.0;
  cv.save();
  cv.translate(foot.dx, foot.dy);
  cv.scale(u);
  cv.drawOval(Rect.fromCenter(center: Offset.zero, width: 58, height: 20), fill(const Color(0x44000000)));
  RRect rr(double x, double y, double w, double hh, double r) =>
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, hh), Radius.circular(r));
  cv.drawRRect(rr(-17, -14, 13, 14, 5), fill(const Color(0xFF3B2F63)));
  cv.drawRRect(rr(4, -14, 13, 14, 5), fill(const Color(0xFF3B2F63)));
  cv.translate(0, -bob);
  cv.drawRRect(rr(-31, -42, 10, 24, 5), fill(const Color(0xFFD94E2F)));
  cv.drawRRect(rr(21, -42, 10, 24, 5), fill(const Color(0xFFD94E2F)));
  cv.drawRRect(rr(-22, -47, 44, 37, 12), fill(coral));
  cv.drawRRect(rr(-22, -47, 14, 37, 12), fill(const Color(0x33FFFFFF)));
  if (front) {
    cv.drawCircle(Offset(5 * side, -28), 7, fill(sun));
  } else {
    cv.drawRRect(rr(-11, -39, 22, 20, 5), fill(const Color(0xFFC9452A)));
  }
  cv.drawLine(const Offset(0, -86), const Offset(0, -97), line(const Color(0xFF3B2F63), 4));
  cv.drawCircle(const Offset(0, -100), 6, fill(sun));
  cv.drawRRect(rr(-32.5, -90.5, 65, 48, 19.5), fill(const Color(0xFF3B2F63)));
  cv.drawRRect(rr(-30, -88, 60, 43, 17), fill(const Color(0xFFFDF6EC)));
  if (front) {
    cv.drawRRect(rr(-22 + 4 * side, -80, 44, 27, 12), fill(const Color(0xFF2B2150)));
    for (final x in [-10.0, 10.0]) {
      cv.drawOval(Rect.fromCenter(center: Offset(x + 6 * side, -67), width: 9, height: 13), fill(const Color(0xFF5FF2E6)));
      cv.drawCircle(Offset(x + 6 * side + 2, -70), 2, fill(Colors.white));
    }
  } else {
    for (var i = 0; i < 3; i++) {
      cv.drawLine(Offset(-10 + 8 * side, -75.0 + i * 8), Offset(10 + 8 * side, -75.0 + i * 8), line(const Color(0xFFD8CBB8), 3));
    }
  }
  cv.restore();
}

class BitPainter extends CustomPainter {
  final Animation<double> t;
  BitPainter(this.t) : super(repaint: t);
  @override
  void paint(Canvas cv, Size s) =>
      drawBit(cv, Offset(s.width / 2, s.height * .94), s.height * .84, 1, 2 + 2 * sin(t.value * 2 * pi * 12));
  @override
  bool shouldRepaint(BitPainter o) => false;
}

// ---------- ZAJEDNIČKI DIJELOVI ----------
class Btn extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onTap, onLong;
  final Color color, fg;
  const Btn(this.label, {super.key, this.icon, this.onTap, this.onLong, this.color = Colors.white, this.fg = ink});
  @override
  Widget build(BuildContext context) => Opacity(
        opacity: onTap == null ? .45 : 1,
        child: Material(
          color: color,
          borderRadius: BorderRadius.circular(16),
          elevation: onTap == null ? 0 : 3,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            onLongPress: onLong,
            child: Container(
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                if (icon != null) Icon(icon, color: fg, size: 24),
                if (icon != null && label.isNotEmpty) const SizedBox(width: 6),
                if (label.isNotEmpty) tx(label, 16, color: fg, w: bold),
              ]),
            ),
          ),
        ),
      );
}

Widget starRow(int n, double size, {Color off = const Color(0x55FFFFFF)}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [for (var i = 0; i < 3; i++) Icon(Icons.star_rounded, size: size, color: i < n ? sun : off)],
    );

// ---------- MAPA ----------
class MapPage extends StatefulWidget {
  const MapPage({super.key});
  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> with SingleTickerProviderStateMixin {
  late final t = AnimationController(vsync: this, duration: const Duration(seconds: 60))..repeat();
  @override
  void dispose() {
    t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: worldTop[0],
        body: ListenableBuilder(
          listenable: save,
          builder: (context, _) => ListView(padding: EdgeInsets.zero, children: [for (var w = 0; w < 3; w++) _section(w)]),
        ),
      );

  Widget _section(int w) {
    final head = w == 0 ? 170.0 : 0.0;
    return LayoutBuilder(builder: (context, box) {
      final width = box.maxWidth, inner = min(width, 820.0), x0 = (width - inner) / 2;
      final pts = [
        for (var i = 0; i < 5; i++) Offset(x0 + inner * (.12 + .19 * i), head + 235 + (i.isEven ? 34 : -34)),
      ];
      return SizedBox(
        height: head + 470,
        child: Stack(children: [
          Positioned.fill(child: CustomPaint(painter: Scenery(w, t, next: w < 2 ? worldTop[w + 1] : null))),
          if (w == 0) Positioned(left: x0 + 16, right: x0 + 16, top: 20, child: _header()),
          Positioned(
            left: x0 + 20,
            right: x0 + 20,
            top: head + 30,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              tx(worldNames[w], 30, color: Colors.white, w: FontWeight.w800),
              const SizedBox(height: 4),
              tx(worldSubs[w], 17, color: Colors.white),
            ]),
          ),
          Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: PathPainter(pts)))),
          for (var i = 0; i < 5; i++)
            Positioned(left: pts[i].dx - 40, top: pts[i].dy - 32, width: 80, child: _node(w * 5 + i)),
        ]),
      );
    });
  }

  Widget _header() => Row(children: [
        SizedBox(width: 104, height: 130, child: CustomPaint(painter: BitPainter(t))),
        const SizedBox(width: 8),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            tx('Bit i tri svijeta', 32, color: Colors.white, w: FontWeight.w900),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: [
              Btn('${save.total} / ${levels.length * 3}', icon: Icons.star_rounded, color: ink, fg: sun, onTap: () {}, onLong: save.toggleAll),
              Btn(save.cyr ? '`Latinica`' : '`Ћирилица`', onTap: save.toggleScript),
            ]),
          ]),
        ),
      ]);

  Widget _node(int i) {
    final open = save.open(i), st = save.stars[i] ?? 0;
    return Column(children: [
      Material(
        color: !open ? const Color(0xFF8A84A3) : (st > 0 ? sun : Colors.white),
        shape: const CircleBorder(side: BorderSide(color: Colors.white, width: 4)),
        elevation: open ? 6 : 0,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: open ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => LevelPage(i))) : null,
          child: SizedBox(
            width: 60,
            height: 60,
            child: Center(child: open ? tx('${i % 5 + 1}', 26, w: FontWeight.w800) : const Icon(Icons.lock_rounded, color: Colors.white)),
          ),
        ),
      ),
      const SizedBox(height: 4),
      starRow(st, 20, off: const Color(0x66231942)),
    ]);
  }
}

class PathPainter extends CustomPainter {
  final List<Offset> p;
  PathPainter(this.p);
  @override
  void paint(Canvas cv, Size s) {
    for (var i = 0; i < p.length - 1; i++) {
      final d = p[i + 1] - p[i];
      final n = (d.distance / 14).floor();
      for (var k = 0; k <= n; k++) {
        cv.drawCircle(p[i] + d * (k / n), 3.5, fill(Colors.white.withValues(alpha: .85)));
      }
    }
  }

  @override
  bool shouldRepaint(PathPainter o) => true;
}

// ---------- EKRAN NIVOA ----------
class LevelPage extends StatefulWidget {
  final int i;
  const LevelPage(this.i, {super.key});
  @override
  State<LevelPage> createState() => _LevelPageState();
}

class _LevelPageState extends State<LevelPage> with TickerProviderStateMixin {
  late final t = AnimationController(vsync: this, duration: const Duration(seconds: 60))..repeat();
  late final party = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200));
  int fails = 0;
  bool intro = true, won = false;
  String msg = '';

  int get stars => fails == 0 ? 3 : (fails <= 2 ? 2 : 1);

  @override
  void dispose() {
    t.dispose();
    party.dispose();
    super.dispose();
  }

  void fail(String m) => setState(() {
        fails++;
        msg = m;
      });
  void say(String m) => setState(() => msg = m);
  void win() {
    save.setStars(widget.i, stars);
    setState(() => won = true);
    party.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final lv = levels[widget.i], world = widget.i ~/ 5;
    final d = lv.data;
    final Widget game = switch (d) {
      GridL() => GridGame(d, fail, say, win),
      BitL() => BinaryGame(d, fail, say, win),
      LogicL() => LogicGame(d, fail, say, win),
      _ => const SizedBox(),
    };
    return Scaffold(
      body: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: Scenery(world, t))),
        SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(children: [
                  Row(children: [
                    Btn('', icon: Icons.arrow_back_rounded, onTap: () => Navigator.pop(context)),
                    const SizedBox(width: 12),
                    Expanded(child: tx('${widget.i % 5 + 1}. ${lv.title}', 23, color: Colors.white, w: FontWeight.w800)),
                    starRow(stars, 26),
                    const SizedBox(width: 8),
                    Btn('', icon: Icons.lightbulb_rounded, color: sun, onTap: () => setState(() => intro = true)),
                  ]),
                  if (msg.isNotEmpty)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(top: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(14)),
                      child: tx(msg, 16, color: Colors.white),
                    ),
                  Expanded(child: game),
                ]),
              ),
            ),
          ),
        ),
        if (intro || won) Positioned.fill(child: ColoredBox(color: const Color(0x99150B33), child: Center(child: _card(lv)))),
        if (won) Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: Confetti(party)))),
      ]),
    );
  }

  Widget _card(Level lv) => SingleChildScrollView(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          decoration: BoxDecoration(color: const Color(0xFFFFFBF3), borderRadius: BorderRadius.circular(28)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            SizedBox(width: 100, height: 120, child: CustomPaint(painter: BitPainter(t))),
            if (won)
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 900),
                curve: Curves.elasticOut,
                builder: (_, v, ch) => Transform.scale(scale: v, child: ch),
                child: starRow(stars, 58, off: const Color(0xFFE3DCCB)),
              ),
            const SizedBox(height: 8),
            tx(won ? 'Nivo je pređen!' : lv.title, 26, w: FontWeight.w800, align: TextAlign.center),
            const SizedBox(height: 10),
            tx(won ? lv.after : lv.lesson, 17, align: TextAlign.center),
            const SizedBox(height: 20),
            if (!won)
              Btn('Kreni', icon: Icons.play_arrow_rounded, color: coral, onTap: () => setState(() => intro = false))
            else
              Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: [
                Btn('Mapa', icon: Icons.map_rounded, onTap: () => Navigator.pop(context)),
                if (widget.i < levels.length - 1)
                  Btn('Sljedeći nivo',
                      icon: Icons.arrow_forward_rounded,
                      color: coral,
                      onTap: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LevelPage(widget.i + 1)))),
              ]),
          ]),
        ),
      );
}

class Confetti extends CustomPainter {
  final Animation<double> t;
  Confetti(this.t) : super(repaint: t);
  @override
  void paint(Canvas cv, Size s) {
    final rnd = Random(7), v = t.value;
    if (v >= 1) return;
    const cs = [coral, sun, Color(0xFF4DE3E3), Color(0xFFFF7AC6), Colors.white];
    for (var i = 0; i < 110; i++) {
      final x = rnd.nextDouble() * s.width, d = rnd.nextDouble(), sp = .8 + rnd.nextDouble();
      cv.save();
      cv.translate(x + 30 * sin(v * 9 + i), -40 + (v * sp * 1.3 - d * .3) * s.height);
      cv.rotate(v * 12 * d + i);
      cv.drawRect(const Rect.fromLTWH(-5, -3, 10, 6), fill(cs[i % 5].withValues(alpha: 1 - v * v)));
      cv.restore();
    }
  }

  @override
  bool shouldRepaint(Confetti o) => false;
}

typedef Say = void Function(String);

// ---------- SVIJET 1: PROGRAMIRANJE ROBOTA ----------
class GridGame extends StatefulWidget {
  final GridL d;
  final Say fail, say;
  final VoidCallback win;
  const GridGame(this.d, this.fail, this.say, this.win, {super.key});
  @override
  State<GridGame> createState() => _GridGameState();
}

const _dx = [0, 1, 0, -1], _dy = [-1, 0, 1, 0];
const _icons = [Icons.arrow_upward_rounded, Icons.turn_left_rounded, Icons.turn_right_rounded];
const _names = ['naprijed', 'lijevo', 'desno'];

class _GridGameState extends State<GridGame> with SingleTickerProviderStateMixin {
  late final mv = AnimationController(vsync: this, duration: const Duration(milliseconds: 340));
  final prog = <int>[];
  final got = <(int, int)>{};
  int rep = 1, act = -1, iter = 0, c = 0, r = 0, fc = 0, fr = 0, dir = 1;
  bool running = false, falling = false;

  String at(int c, int r) => r < 0 || c < 0 || r >= widget.d.map.length || c >= widget.d.map[r].length ? ' ' : widget.d.map[r][c];
  int get cells => widget.d.map.join().split('C').length - 1;

  @override
  void initState() {
    super.initState();
    reset();
  }

  @override
  void dispose() {
    mv.dispose();
    super.dispose();
  }

  void reset() {
    for (var y = 0; y < widget.d.map.length; y++) {
      final x = widget.d.map[y].indexOf('S');
      if (x >= 0) {
        c = fc = x;
        r = fr = y;
      }
    }
    dir = widget.d.dir;
    got.clear();
    falling = false;
    act = -1;
    iter = 0;
  }

  Future<void> run() async {
    if (running || prog.isEmpty) return;
    widget.say('');
    setState(() {
      reset();
      running = true;
    });
    for (var k = 0; k < rep; k++) {
      for (var i = 0; i < prog.length; i++) {
        setState(() {
          act = i;
          iter = k + 1;
          fc = c;
          fr = r;
          if (prog[i] == 0) {
            c += _dx[dir];
            r += _dy[dir];
          } else {
            dir = (dir + (prog[i] == 1 ? 3 : 1)) % 4;
          }
        });
        await mv.forward(from: 0);
        if (!mounted) return;
        if (at(c, r) == ' ') {
          setState(() {
            falling = true;
            fc = c;
            fr = r;
          });
          await mv.forward(from: 0);
          return stop('Bit je pao sa staze. Pogledaj označenu naredbu i ispravi program.', keep: i);
        }
        if (at(c, r) == 'C') setState(() => got.add((c, r)));
        if (at(c, r) == 'F' && got.length == cells) {
          widget.win();
          return;
        }
        await Future.delayed(const Duration(milliseconds: 90));
        if (!mounted) return;
      }
    }
    stop(at(c, r) == 'F' ? 'Na cilju si, ali nedostaje baterija.' : 'Program je završen, a Bit nije stigao do cilja.');
  }

  void stop(String m, {int keep = -1}) {
    if (!mounted) return;
    setState(() {
      reset();
      running = false;
      act = keep;
    });
    widget.fail(m);
  }

  String get code {
    final body = prog.map((p) => '${_names[p]}();').join(' ');
    return rep > 1 ? 'for (int i = 0; i < $rep; i++) { $body }' : (body.isEmpty ? '// ovdje se pojavljuje C++ kod' : body);
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.d;
    void edit(VoidCallback f) => setState(() {
          act = -1;
          f();
        });
    return Column(children: [
      Expanded(child: SizedBox.expand(child: CustomPaint(painter: GridPainter(this, mv)))),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: const Color(0xFFFFFBF3), borderRadius: BorderRadius.circular(24)),
        child: Column(children: [
          Wrap(spacing: 6, runSpacing: 6, alignment: WrapAlignment.center, children: [
            for (var i = 0; i < d.maxCmd; i++)
              InkWell(
                onTap: running || i >= prog.length ? null : () => edit(() => prog.removeAt(i)),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: i >= prog.length ? const Color(0xFFEFE6D6) : (act == i ? coral : const Color(0xFF1F8A9E)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: i < prog.length ? Icon(_icons[prog[i]], color: Colors.white, size: 28) : null,
                ),
              ),
          ]),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: ink, borderRadius: BorderRadius.circular(12)),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Text(code, style: GoogleFonts.robotoMono(fontSize: 14, color: const Color(0xFF9CF5E8))),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
            for (var k = 0; k < 3; k++)
              Btn(_names[k],
                  icon: _icons[k],
                  color: const Color(0xFFBDEBE4),
                  onTap: running || prog.length >= d.maxCmd ? null : () => edit(() => prog.add(k))),
            if (d.maxRep > 1)
              Row(mainAxisSize: MainAxisSize.min, children: [
                Btn('', icon: Icons.remove_rounded, onTap: running || rep == 1 ? null : () => edit(() => rep--)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: tx(running ? 'krug $iter/$rep' : 'ponovi $rep×', 16, w: bold),
                ),
                Btn('', icon: Icons.add_rounded, onTap: running || rep == d.maxRep ? null : () => edit(() => rep++)),
              ]),
            Btn('Pokreni', icon: Icons.play_arrow_rounded, color: coral, onTap: running || prog.isEmpty ? null : run),
          ]),
        ]),
      ),
    ]);
  }
}

class GridPainter extends CustomPainter {
  final _GridGameState g;
  final Animation<double> t;
  GridPainter(this.g, this.t) : super(repaint: t);

  @override
  void paint(Canvas cv, Size s) {
    final m = g.widget.d.map, rows = m.length, cols = m[0].length;
    final hw = min(min(s.width / (cols + rows + .3), s.height / ((cols + rows) * .56 + 2.4)), 58.0);
    final hh = hw * .56, dep = hw * .5;
    final ox = s.width / 2 - (cols - rows) / 2 * hw;
    final oy = (s.height - (cols + rows) * hh - dep) / 2 + hh + hw * .7;
    Offset pos(num c, num r) => Offset(ox + (c - r) * hw, oy + (c + r) * hh);
    final v = Curves.easeInOut.transform(t.value);

    void robot() {
      final p = g.running ? Offset.lerp(pos(g.fc, g.fr), pos(g.c, g.r), v)! : pos(g.c, g.r);
      final moving = g.running && (g.fc != g.c || g.fr != g.r);
      final hop = moving ? sin(v * pi) * hw * .3 : 0.0;
      final drop = g.falling ? v * v * hw * 4 : 0.0;
      if (!g.falling && !moving) {
        final f = pos(g.c + _dx[g.dir] * .43, g.r + _dy[g.dir] * .43);
        cv.drawCircle(f, hw * .1, fill(coral));
      }
      drawBit(cv, p + Offset(0, drop - hop), hw * 1.55 * (g.falling ? 1 - v * .6 : 1), g.dir, 2);
    }

    // Polja se crtaju od pozadi ka naprijed, a robot poslije svog polja.
    for (var k = 0; k < rows + cols; k++) {
      for (var r = 0; r < rows; r++) {
        final c = k - r;
        final ch = g.at(c, r);
        if (ch == ' ') continue;
        final p = pos(c, r);
        final l = p.translate(-hw, 0), rt = p.translate(hw, 0), up = p.translate(0, -hh), dn = p.translate(0, hh);
        final dv = Offset(0, dep);
        cv.drawPath(Path()..addPolygon([l, dn, dn + dv, l + dv], true), fill(const Color(0xFFB9774A)));
        cv.drawPath(Path()..addPolygon([dn, rt, rt + dv, dn + dv], true), fill(const Color(0xFF8E5638)));
        final gr = Offset(0, dep * .32);
        cv.drawPath(Path()..addPolygon([l, dn, dn + gr, l + gr], true), fill(const Color(0xFF5DBB63)));
        cv.drawPath(Path()..addPolygon([dn, rt, rt + gr, dn + gr], true), fill(const Color(0xFF3F9A55)));
        cv.drawPath(Path()..addPolygon([l, up, rt, dn], true), fill((c + r).isEven ? const Color(0xFFB6EB7A) : const Color(0xFF9FDE6B)));
        cv.drawPath(Path()..addPolygon([l, up, rt, dn], true), line(const Color(0x55FFFFFF), 1.5));
        if (ch == 'C' && !g.got.contains((c, r))) {
          final q = p.translate(0, -hw * .42);
          cv.drawCircle(q, hw * .42, fill(sun.withValues(alpha: .55), 8));
          final b = Rect.fromCenter(center: q, width: hw * .36, height: hw * .56);
          cv.drawRect(Rect.fromCenter(center: b.topCenter, width: hw * .16, height: hw * .14), fill(ink));
          cv.drawRRect(RRect.fromRectAndRadius(b, Radius.circular(hw * .08)), fill(sun));
          cv.drawRect(Rect.fromLTWH(b.left, b.center.dy, b.width, hw * .14), fill(coral));
        }
        if (ch == 'F') {
          final top = p.translate(0, -hw * 1.25);
          cv.drawLine(p, top, line(const Color(0xFFFDF6EC), hw * .08));
          cv.drawPath(
              Path()
                ..moveTo(top.dx, top.dy)
                ..lineTo(top.dx + hw * .62, top.dy + hw * .22)
                ..lineTo(top.dx, top.dy + hw * .46)
                ..close(),
              fill(const Color(0xFFE63972)));
        }
      }
    }
    robot();
  }

  @override
  bool shouldRepaint(GridPainter o) => true;
}

// ---------- SVIJET 2: BINARNI BROJEVI ----------
class BinaryGame extends StatefulWidget {
  final BitL d;
  final Say fail, say;
  final VoidCallback win;
  const BinaryGame(this.d, this.fail, this.say, this.win, {super.key});
  @override
  State<BinaryGame> createState() => _BinaryGameState();
}

class _BinaryGameState extends State<BinaryGame> {
  int k = 0, value = 0;
  bool get read => widget.d.mode == 'read';
  int get target => widget.d.tasks[k];

  @override
  void initState() {
    super.initState();
    if (read) value = target;
  }

  void answer(int v) {
    if (v != target) {
      widget.fail(read
          ? 'Nije $v. Saberi težine upaljenih kristala.'
          : widget.d.mode == 'hex'
              ? 'Još nije tačno. Rastavi broj na dvije cifre i svaku zapiši sa četiri bita.'
              : v > target
                  ? 'Zbir je prevelik.'
                  : 'Zbir je premali.');
      return;
    }
    if (k == widget.d.tasks.length - 1) return widget.win();
    widget.say('Tačno! Idemo dalje.');
    setState(() {
      k++;
      value = read ? target : 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.d;
    final opts = [target, target ^ 1, target ^ 4, target ^ 8]..sort();
    return LayoutBuilder(builder: (context, box) {
      final w = min((box.maxWidth - 8) / d.bits, 96.0), h = min(w * 2.1, box.maxHeight * .36);
      return Center(
        child: SingleChildScrollView(
          child: Column(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
              decoration: BoxDecoration(color: const Color(0xFFFFFBF3), borderRadius: BorderRadius.circular(24)),
              child: Column(children: [
                tx('Zadatak ${k + 1} od ${d.tasks.length}', 15, color: const Color(0xFF6B2FA0), w: bold),
                tx(read ? 'Koji je ovo broj?' : 'Zapiši broj', 17),
                tx(read ? '?' : (d.mode == 'hex' ? '`0x${target.toRadixString(16).toUpperCase().padLeft(2, '0')}`' : '$target'), 50,
                    w: FontWeight.w900),
              ]),
            ),
            const SizedBox(height: 22),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = d.bits - 1; i >= 0; i--)
                GestureDetector(
                  onTap: read ? null : () => setState(() => value ^= 1 << i),
                  child: Padding(
                    // Razmak između dvije heksadecimalne cifre
                    padding: EdgeInsets.only(right: d.mode == 'hex' && i == 4 ? 8 : 0),
                    child: SizedBox(
                      width: w - (d.mode == 'hex' ? 1 : 0),
                      child: Column(children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween(end: (value >> i & 1).toDouble()),
                          duration: const Duration(milliseconds: 260),
                          builder: (_, v, __) => CustomPaint(size: Size(w, h), painter: CrystalPainter(v, i)),
                        ),
                        tx('${value >> i & 1}', 24, color: Colors.white, w: FontWeight.w800),
                        tx('${d.mode == 'hex' ? 1 << (i % 4) : 1 << i}', 15, color: const Color(0xFFD9C8FF), w: bold),
                      ]),
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 18),
            if (d.showSum) ...[tx('Zbir: $value', 22, color: Colors.white, w: bold), const SizedBox(height: 14)],
            if (read)
              Wrap(spacing: 10, runSpacing: 10, children: [for (final o in opts) Btn('$o', onTap: () => answer(o))])
            else
              Btn('Provjeri', icon: Icons.check_rounded, color: sun, onTap: () => answer(value)),
          ]),
        ),
      );
    });
  }
}

class CrystalPainter extends CustomPainter {
  final double v;
  final int i;
  CrystalPainter(this.v, this.i);
  @override
  void paint(Canvas cv, Size s) {
    const cs = [Color(0xFF4DE3E3), Color(0xFFFF7AC6), Color(0xFFFFD166), Color(0xFF9BE564)];
    final r = Rect.fromLTWH(s.width * .14, s.height * .06, s.width * .72, s.height * .88), c = cs[i % 4];
    if (v > 0) cv.drawOval(r.inflate(s.width * .1), fill(c.withValues(alpha: .65 * v), 16));
    crystal(cv, r, Color.lerp(const Color(0xFF55468A), c, v)!);
  }

  @override
  bool shouldRepaint(CrystalPainter o) => o.v != v;
}

// ---------- SVIJET 3: LOGIČKA KOLA ----------
class LogicGame extends StatefulWidget {
  final LogicL d;
  final Say fail, say;
  final VoidCallback win;
  const LogicGame(this.d, this.fail, this.say, this.win, {super.key});
  @override
  State<LogicGame> createState() => _LogicGameState();
}

class _LogicGameState extends State<LogicGame> with SingleTickerProviderStateMixin {
  late final flow = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  int k = 0;
  bool busy = false;
  Map<String, bool> v = {};

  @override
  void initState() {
    super.initState();
    start();
  }

  @override
  void dispose() {
    flow.dispose();
    super.dispose();
  }

  void start() {
    final (e, target) = widget.d.tasks[k];
    v = {'A': false, 'B': false, 'C': false};
    if (e.ev(v) == target) v = {'A': true, 'B': true, 'C': true}; // da zadatak ne bude već riješen
    flow.value = 0;
  }

  Future<void> check() async {
    final (e, target) = widget.d.tasks[k];
    setState(() => busy = true);
    await flow.forward(from: 0);
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() => busy = false);
    if (e.ev(v) != target) {
      widget.fail(target ? 'Sijalica ne svijetli. Prati žute žice i nađi gdje struja staje.' : 'Sijalica svijetli, a treba da bude ugašena.');
    } else if (k == widget.d.tasks.length - 1) {
      widget.win();
    } else {
      widget.say('Tačno! Idemo dalje.');
      setState(() {
        k++;
        start();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final (e, target) = widget.d.tasks[k];
    return Column(children: [
      const SizedBox(height: 12),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(color: const Color(0xFFFFFBF3), borderRadius: BorderRadius.circular(20)),
        child: tx('Zadatak ${k + 1} od ${widget.d.tasks.length}: sijalica treba da ${target ? 'svijetli' : 'bude ugašena'}', 17,
            w: bold, align: TextAlign.center),
      ),
      const SizedBox(height: 12),
      Expanded(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 460),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xF22A1238),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: const Color(0xFFFFC078), width: 3),
              ),
              child: LayoutBuilder(builder: (context, box) {
                final p = CircuitPainter(e, v, flow);
                final sz = Size(box.maxWidth, box.maxHeight);
                return Stack(children: [
                  Positioned.fill(child: CustomPaint(painter: p)),
                  for (final (name, o) in p.leaves(sz))
                    Positioned(
                      left: o.dx - 26,
                      top: o.dy - 24,
                      width: 52,
                      height: 48,
                      child: Material(
                        color: v[name]! ? sun : const Color(0xFF6D5A80),
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: busy
                              ? null
                              : () => setState(() {
                                    v = {...v, name: !v[name]!};
                                    flow.value = 0;
                                  }),
                          child: Center(child: tx('`$name=${v[name]! ? 1 : 0}`', 17, color: v[name]! ? ink : Colors.white, w: bold)),
                        ),
                      ),
                    ),
                ]);
              }),
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Btn('Pusti struju', icon: Icons.bolt_rounded, color: sun, onTap: busy ? null : check),
    ]);
  }
}

class CircuitPainter extends CustomPainter {
  final Ex e;
  final Map<String, bool> v;
  final Animation<double> t;
  CircuitPainter(this.e, this.v, this.t) : super(repaint: t);

  int count(Ex e) => switch (e) { Va() => 1, No() => count(e.e), Gt() => count(e.l) + count(e.r) };

  /// Položaji prekidača (listova izraza), od vrha ka dnu.
  List<(String, Offset)> leaves(Size s) {
    final out = <(String, Offset)>[], gap = s.height / count(e);
    void go(Ex x) {
      switch (x) {
        case Va():
          out.add((x.n, Offset(36, gap * (out.length + .5))));
        case No():
          go(x.e);
        case Gt():
          go(x.l);
          go(x.r);
      }
    }

    go(e);
    return out;
  }

  @override
  void paint(Canvas cv, Size s) {
    final gap = s.height / count(e), cw = (s.width - 140) / e.depth, gw = min(cw * .72, 74.0), gh = min(gw * .8, gap * .8);
    var leaf = 0;
    Color col(bool on, int d) {
      // struja teče od prekidača ka sijalici
      final f = ((t.value * (e.depth + 1)) - d).clamp(0.0, 1.0);
      return on ? Color.lerp(const Color(0xFF7D6A92), sun, f)! : Color.lerp(const Color(0xFF7D6A92), const Color(0xFF4F3F63), f)!;
    }

    void wire(Offset a, Offset b, Color c) {
      final m = b.dx - min(12, cw * .14);
      final p = Path()
        ..moveTo(a.dx, a.dy)
        ..lineTo(m, a.dy)
        ..lineTo(m, b.dy)
        ..lineTo(b.dx, b.dy);
      if (c.r > .8) cv.drawPath(p, line(sun.withValues(alpha: .35), 11));
      cv.drawPath(p, line(c, 4.5));
    }

    // Vraća izlaznu tačku elementa.
    Offset go(Ex x, int lvl) {
      if (x is Va) return Offset(62, gap * (leaf++ + .5));
      final gx = 74 + (lvl - 1) * cw + (cw - gw) / 2 + 6;
      final kids = x is Gt ? [x.l, x.r] : [(x as No).e];
      final outs = [for (final ch in kids) go(ch, lvl - 1)];
      final cy = outs.fold(0.0, (a, o) => a + o.dy) / outs.length;
      for (var i = 0; i < kids.length; i++) {
        final y = kids.length == 1 ? cy : cy + (i == 0 ? -1 : 1) * gh * .25;
        wire(outs[i], Offset(gx + 4, y), col(kids[i].ev(v), kids[i].depth));
      }
      _gate(cv, Rect.fromLTWH(gx, cy - gh / 2, gw, gh), x is Gt ? x.op : 'NOT');
      return Offset(gx + gw, cy);
    }

    final o = go(e, e.depth), on = e.ev(v);
    final f = ((t.value * (e.depth + 1)) - e.depth).clamp(0.0, 1.0);
    final bc = Offset(s.width - 34, o.dy);
    cv.drawLine(o, bc.translate(-20, 0), line(col(on, e.depth), 4.5));
    if (on && f > 0) cv.drawCircle(bc, 44, fill(sun.withValues(alpha: .7 * f), 18));
    cv.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(bc.dx - 9, bc.dy + 14, 18, 15), const Radius.circular(4)), fill(const Color(0xFFBFB3CC)));
    cv.drawCircle(bc, 21, fill(on ? Color.lerp(const Color(0xFF8D7BA3), const Color(0xFFFFF0A8), f)! : const Color(0xFF8D7BA3)));
    cv.drawCircle(bc.translate(-6, -7), 5, fill(const Color(0x88FFFFFF)));
  }

  void _gate(Canvas cv, Rect r, String op) {
    final p = Path();
    const cs = {'AND': Color(0xFF4DC9C0), 'OR': Color(0xFFFF9F5A), 'NOT': Color(0xFFFF7AA8), 'XOR': Color(0xFFB79CFF)};
    if (op == 'AND') {
      p.addRRect(RRect.fromRectAndCorners(r, topRight: Radius.circular(r.height / 2), bottomRight: Radius.circular(r.height / 2)));
    } else if (op == 'NOT') {
      p
        ..moveTo(r.left, r.top)
        ..lineTo(r.right - 9, r.center.dy)
        ..lineTo(r.left, r.bottom)
        ..close()
        ..addOval(Rect.fromCircle(center: Offset(r.right - 4, r.center.dy), radius: 5));
    } else {
      p
        ..moveTo(r.left, r.top)
        ..quadraticBezierTo(r.left + r.width * .7, r.top, r.right, r.center.dy)
        ..quadraticBezierTo(r.left + r.width * .7, r.bottom, r.left, r.bottom)
        ..quadraticBezierTo(r.left + r.width * .2, r.center.dy, r.left, r.top)
        ..close();
      if (op == 'XOR') {
        cv.drawPath(
            Path()
              ..moveTo(r.left - 7, r.top)
              ..quadraticBezierTo(r.left - 7 + r.width * .2, r.center.dy, r.left - 7, r.bottom),
            line(cs[op]!, 3.5));
      }
    }
    cv.drawPath(p, fill(cs[op]!));
    final tp = TextPainter(
        text: TextSpan(text: op, style: TextStyle(fontSize: min(15, r.width * .25), color: ink, fontWeight: FontWeight.w800)),
        textDirection: TextDirection.ltr)
      ..layout();
    tp.paint(cv, Offset(r.left + (op == 'NOT' ? r.width * .07 : (r.width - tp.width) / 2), r.center.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(CircuitPainter o) => true;
}
