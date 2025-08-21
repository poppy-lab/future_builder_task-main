// 1. Man tippt ne PLZ ins Feld, der Controller hält sich das Ding fest
//
// 2. Auf "Suche" hauen -> setState feuert und das Future wird gestartet
//
// 3. FutureBuilder checkt was abgeht:
// - solange es lädt -> dreht sich der Loader
// - wenn’s kracht -> roter Fehlertext
// - wenn was kommt -> Stadt wird angezeigt
// - wenn nix -> "Kein Ergebnis gefunden"
//
// 4. Am Ende beim dispose wird der Controller sauber entsorgt, damit nix im Speicher gammelt

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  // Stateful, weil sich das Ergebnis nach der Suche ändern kann (braucht also State)

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final TextEditingController _controller = TextEditingController();
  // hält den Text aus dem Eingabefeld fest (Postleitzahl)

  Future<String>? _cityFuture;
  // hier wird das Future reingepackt, sobald man sucht
  // wird vom FutureBuilder unten ausgewertet

  bool get _isValidZip {
    final v = _controller.text.trim();
    return RegExp(r'^\d{5}$').hasMatch(v);
    // kleine Abkürzung: checkt ob wirklich 5 Ziffern drinstehen
  }

  void _startSearch() {
    final zip = _controller.text.trim();
    // aktuelle Eingabe aus dem Feld holen
    if (!_isValidZip) {
      // wenn Quatsch drinsteht -> Hinweis anzeigen
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bitte eine gültige 5-stellige PLZ eingeben.'),
        ),
      );
      return;
    }
    FocusScope.of(context).unfocus();
    // Tastatur einklappen
    setState(() {
      _cityFuture = getCityFromZip(zip);
      // hier wird das Future gestartet -> FutureBuilder springt an
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        // sorgt dafür, dass nix unter die Notch rutscht
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            // Layout bleibt auf großen Screens schön schmal
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
              // bisschen Luft um alles herum
              child: Column(
                mainAxisSize: MainAxisSize.min,
                // Column wird nicht unnötig groß
                children: [
                  TextFormField(
                    controller: _controller,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(5),
                      // nur Ziffern erlaubt, maximal 5 Stellen -> passt zu PLZ
                    ],
                    onFieldSubmitted: (_) => _startSearch(),
                    // Enter drücken = direkt Suche starten
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      labelText: 'Postleitzahl',
                      hintText: 'z. B. 10115',
                    ),
                    onChanged: (_) => setState(() {}),
                    // sorgt dafür, dass der Button direkt reagiert (enabled/disabled)
                  ),
                  const SizedBox(height: 20),
                  OutlinedButton(
                    onPressed: _isValidZip ? _startSearch : null,
                    // Button nur klickbar, wenn die Eingabe stimmt
                    child: const Text('Suche'),
                  ),
                  const SizedBox(height: 32),
                  _cityFuture == null
                      // wenn noch nix gesucht wurde -> Platzhalter
                      ? Text(
                          'Ergebnis: Noch keine PLZ gesucht',
                          style: Theme.of(context).textTheme.labelLarge,
                          textAlign: TextAlign.center,
                        )
                      : SizedBox(
                          height: 48,
                          // feste Höhe, damit nix springt wenn Loader oder Text kommt
                          child: Center(
                            child: FutureBuilder<String>(
                              future: _cityFuture,
                              // hängt am Future aus der Suche
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  // Future läuft -> Ladesymbol
                                  return const SizedBox(
                                    width: 28,
                                    height: 28,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 3,
                                    ),
                                  );
                                } else if (snapshot.hasError) {
                                  // wenn was schiefgeht -> Fehlermeldung
                                  return Text(
                                    'Fehler: ${snapshot.error}',
                                    style: const TextStyle(color: Colors.red),
                                    textAlign: TextAlign.center,
                                  );
                                } else if (snapshot.hasData) {
                                  // wenn Daten da sind -> Stadt anzeigen
                                  return Text(
                                    'Ergebnis: ${snapshot.data}',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                    textAlign: TextAlign.center,
                                  );
                                } else {
                                  // theoretischer Fall: kein Ergebnis
                                  return const Text('Kein Ergebnis gefunden');
                                }
                              },
                            ),
                          ),
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    // Controller aufräumen, sonst bleibt er im Speicher hängen
    super.dispose();
  }

  Future<String> getCityFromZip(String zip) async {
    await Future.delayed(const Duration(seconds: 3));
    // künstliche Pause -> tut so, als würde er in einer Datenbank nachgucken

    switch (zip) {
      case "15517":
        return 'Fürstenwalde';
      case "10115":
        return 'Berlin';
      case "20095":
        return 'Hamburg';
      case "80331":
        return 'München';
      case "50667":
        return 'Köln';
      case "60311":
      case "60313":
        return 'Frankfurt am Main';
      default:
        return 'Unbekannte Stadt';
      // fallback, wenn die PLZ nicht bekannt ist
    }
  }
}
