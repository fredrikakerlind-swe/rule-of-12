# Rule of 12 för iPhone och Apple Watch

En iPhone-app och en Apple Watch-app i samma Xcode-projekt, skrivna i SwiftUI med samma uträkning som webbappen.

- **Klockappen fungerar på egen hand.** Telefonen kan ligga i bagen; avstånd, lutning och stimp ställs in med Digital Crown.
- **Inställningarna synkas.** Bag, klubbnummer, stimp, steglängd, språk och enhet följer med mellan telefon och klocka när de är nära varandra. Den senaste ändringen vinner.

## Filerna

| Mapp | Innehåll | Mål i Xcode |
|---|---|---|
| `Shared/` | `Rule12.swift` (regeln, inställningar, texter), `Store.swift` (sparar och synkar), `Sync.swift` (Watch Connectivity), `ProfileBar.swift` (remsan som visar slaget) | båda |
| `iPhone/` | `PhoneApp.swift`, `PhoneView.swift` | RuleOf12 |
| `Watch/` | `WatchApp.swift`, `ContentView.swift` | RuleOf12 Watch App |
| | `AppIcon-iPhone-1024.png`, `AppIcon-Watch-1024.png` | ikonerna |

## Använda appen

**Klockan** har fyra sidor; svep upp/ned eller vrid kronan för att byta sida.

1. **Slaget:** klubba, landning och rull. Tryck på *Till kant* eller *Till flagga* (rutan får grön kant) och vrid kronan. Tryck igen för att släppa rutan.
2. **Läget:** landa in på greenen, stimp och lutning.
3. **Klubbor:** alla klubbor i bagen; tryck på en för att visa den.
4. **Inställningar:** språk, enhet, steglängd, regelns stimp, bag och klubbnummer.

**Telefonen** visar allt på en skärm: resultatet överst, sedan avstånd (skriv in eller använd +/−), läget, klubborna och inställningarna.

## Bygga och installera

Du behöver en Mac med Xcode 15 eller senare, ett Apple-utvecklarkonto, en iPhone och en Apple Watch som är ihopparade.

### 1. Hämta koden

I Terminal:

```
git clone https://github.com/fredrikakerlind-swe/rule-of-12.git ~/Developer/rule-of-12
open ~/Developer/rule-of-12/apple
```

### 2. Skapa projektet

1. Xcode → **File → New → Project…**
2. Fliken **watchOS** → **App** → **Next**.
3. Fyll i:
   - **Product Name:** `RuleOf12`
   - **Team:** ditt utvecklarkonto
   - **Organization Identifier:** till exempel `se.fredrik`
   - Välj **Watch App with New Companion iOS App**
   - Bocka ur **Include Tests**
4. **Next** och spara i `~/Developer`.

Projektet får två mappar i vänsterspalten: **RuleOf12** (iPhone) och **RuleOf12 Watch App** (klockan).

### 3. Ta bort mallens filer

I båda mapparna: markera `ContentView.swift` och `RuleOf12App.swift`, högerklicka och välj **Delete → Move to Trash**. Totalt fyra filer.

### 4. Lägg in de nya filerna

Dra filerna från Finder in i Xcodes vänsterspalt. I rutan som dyker upp: bocka i **Copy items if needed** och välj mål enligt nedan.

1. **De fyra filerna i `Shared/`:** dra dem till projektets översta rad (den blå ikonen **RuleOf12**). Bocka i **båda** målen: *RuleOf12* och *RuleOf12 Watch App*.
2. **De två filerna i `iPhone/`:** dra dem till mappen **RuleOf12**. Bara målet *RuleOf12*.
3. **De två filerna i `Watch/`:** dra dem till mappen **RuleOf12 Watch App**. Bara målet *RuleOf12 Watch App*.

Kontrollera en delad fil: markera `Rule12.swift`, öppna högerspalten (**⌥⌘0**) och se att båda målen är ibockade under **Target Membership**.

### 5. Ikoner och namn

1. Mappen **RuleOf12** → **Assets** → **AppIcon**: dra in `AppIcon-iPhone-1024.png`.
2. Mappen **RuleOf12 Watch App** → **Assets** → **AppIcon**: dra in `AppIcon-Watch-1024.png`.
3. Klicka på projektet överst och gör för båda målen, fliken **General**: **Display Name:** `Rule of 12`.
4. För målet **RuleOf12 Watch App**: se att **Supports Running Without iOS App Installation** är ibockat. Det gör att klockappen fungerar utan telefonen.
5. Minimum: iOS 17.0 och watchOS 10.0 eller senare.

### 6. Prova i simulatorn

Överst i Xcode väljer du schema och enhet:

- Schema **RuleOf12 Watch App** + en Apple Watch-simulator → **⌘R**. Vrid kronan med scrollhjulet.
- Schema **RuleOf12** + en iPhone-simulator → **⌘R**.

Röda fel: öppna felistan med **⌘5** och kopiera texten.

### 7. Installera på telefon och klocka

1. Koppla iPhonen till Macen med kabel och lås upp den.
2. Slå på utvecklarläge:
   - **iPhone:** Inställningar → Integritet och säkerhet → Utvecklarläge. Telefonen startar om.
   - **Apple Watch:** Inställningar → Integritet och säkerhet → Utvecklarläge. Klockan startar om.
3. **Window → Devices and Simulators**: vänta tills telefonen och klockan är klara. Första gången kan det ta flera minuter.
4. Schema **RuleOf12** + din iPhone → **⌘R**. iPhone-appen installeras.
5. Schema **RuleOf12 Watch App** + din Apple Watch → **⌘R**. Klockappen installeras.

Med ett betalt utvecklarkonto gäller installationen i ett år. Via **Product → Archive** kan appen laddas upp till TestFlight.

## Om något inte bygger

Koden är skriven utan att ha kunnat kompileras, så det kan finnas mindre fel. Kopiera felmeddelandet från Xcode (⌘5) så rättar vi det.
