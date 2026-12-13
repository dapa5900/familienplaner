# Weihnachtsplaner

Familien-Reise-/Urlaubsplaner (Berlin -> Braunschweig -> Jülich -> Eisenach -> Dresden, 22.12.2026–02.01.2027). Ziel: daraus ein wiederverwendbares Familien-Planungs-Tool entwickeln.

## Live

- Seite: https://dapa5900.github.io/weihnachtsplaner/
- Repo: https://github.com/dapa5900/weihnachtsplaner (public, GitHub Pages von Hauptzweig-Wurzel)

## Kommandos

```bash
git push origin main        # veröffentlicht Änderungen (~1 Min. bis live)
```

Verifizieren nach Push: `curl -s -o /dev/null -w "%{http_code}" https://dapa5900.github.io/weihnachtsplaner/` -> 200, und geänderter Inhalt per grep im curl-Ausgabe-HTML prüfen.

## Struktur

- `index.html` — die komplette Seite (HTML + CSS in einer Datei, kein Build-Schritt)
- `data/todo.md` — Sammel-Notizen aus dem Hermes-Chat (Inhaltsquelle; treibt den Seiteninhalt)

## Konventionen (wichtig)

- Sprache: Deutsch. Einzelne statische HTML-Datei, System-Fonts, Tageskarten (ein Tag = eine Karte), Wer-Chips (D/T/Kind/Groß), fixe Buchungen als Info-Boxen.
- **Abhaken ist agentengesteuert**: Der erledigt-Status steht fest im HTML (`li` mit Klasse `done`, Kästchen-Optik über `.cb`). Nicht anklickbar machen, kein localStorage — gemeinsame Sichtbarkeit läuft aktuell über den Hermes-Assistenten (Chat -> Status ändern -> push). Ein Supabase-gestütztes Self-Service-Abhaken ist geplant, aber noch nicht beauftragt.
- **Kein Cron/Auto-Deploy**: pushen nur, wenn Inhalte bewusst geändert wurden.
- Wochentage vor jeder Datums-Aussage verifizieren (Silvester 2026 = Donnerstag).
- Repo ist öffentlich — keine Geheimnisse (API-Keys, Passwörter) in den Code. Ein späterer Supabase-`anon`/publishable-Key ist dafür erlaubt; ein `service_role`-Key darf NIEMALS hierhin.

## Arbeitsteilung

- Inhalt (To-dos, Termine, Status): läuft über Hermes-Chat; dort wird `data/todo.md` gepflegt und die Seite neu generiert.
- App-Funktionalität / Ausbau zum Familien-Tool: über OpenCode in diesem Ordner.
