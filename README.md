# Rule of 12

En chippingkalkylator byggd på Paul Runyans metod *Rule of 12*, på svenska och engelska.

Regeln: 12 minus klubbans nummer ger hur många delar bollen rullar för varje del den flyger. Med järn-8 blir det 12 − 8 = 4, alltså 1 del flyg och 4 delar rull.

## Funktioner

- Enheter: egna steg (med inställbar steglängd i cm), meter eller fot
- Avstånd boll → greenkant, greenkant → flagga och önskad landningspunkt på greenen
- Stimp (6–14) och lutning (−3 % till +3 %), samt vilken stimp regeln kalibreras för
- Egen bag: välj vilka klubbor du har (Järn-3 till Järn-9, PW, 50°, 52°, 54°, 56°, 60°). Saknas rätt klubba rekommenderas närmaste och landningspunkten flyttas
- Justerbara klubbnummer (standard: järn = sitt nummer, PW = 10, 56° = 11, 0,1 per grad däremellan)
- Slaget ritat i profil, tabell över alla klubbor i bagen och uträkningen steg för steg
- Inställningarna sparas i webbläsaren (localStorage)

## Stimp och lutning

Runyans regel tar inte upp greenhastighet eller lutning. Appen skalar rullen med inbromsningen på greenen:

a = v₀² / (2 · stimp) + g · lutning, med v₀ ≈ 1,83 m/s (bollens fart från stimpmätarens ramp)

Rullfaktorn är a(referensstimp, plant) / a(aktuell green). Det är en uppskattning; kalibrera på övningsgreenen.

## Installera på hemskärmen

Appen är en PWA (progressiv webbapp): den får en egen ikon, öppnas i helskärm och fungerar utan uppkoppling.

- **iPhone (Safari):** öppna https://fredrikakerlind-swe.github.io/rule-of-12/, tryck på Dela → *Lägg till på hemskärmen*.
- **Android (Chrome):** öppna adressen, tryck på ⋮ → *Installera app* (eller *Lägg till på startskärmen*).

Uppdateringar hämtas i bakgrunden och syns nästa gång appen startas.

## iPhone och Apple Watch

Det finns även en riktig app för iPhone och Apple Watch i mappen [`apple/`](apple/), skriven i SwiftUI med samma uträkning. Klockappen fungerar utan telefonen, och inställningarna synkas mellan dem. Se [apple/README.md](apple/README.md) för hur den byggs och installeras med Xcode.

## Köra

Allt ligger i `index.html` utan byggsteg. Öppna filen i en webbläsare, eller publicera mappen med valfri statisk hosting (t.ex. GitHub Pages).
