# Rule of 12 för iPhone och Apple Watch

En iPhone-app och en Apple Watch-app i samma Xcode-projekt, skrivna i SwiftUI med samma uträkning som webbappen.

- **Klockappen fungerar på egen hand.** Telefonen kan ligga i bagen; avstånd, lutning och stimp ställs in med Digital Crown.
- **Inställningarna synkas.** Bag, klubbnummer, stimp, steglängd, språk och enhet följer med mellan telefon och klocka när de är nära varandra. Den senaste ändringen vinner.

## Filerna

| Mapp | Innehåll | Mål i Xcode |
|---|---|---|
| `RuleOf12.xcodeproj` | Xcode-projektet | |
| `Shared/` | `Rule12.swift` (regeln, inställningar, texter), `Store.swift` (sparar och synkar), `Sync.swift` (Watch Connectivity), `ProfileBar.swift` (remsan som visar slaget) | båda |
| `iPhone/` | `PhoneApp.swift`, `PhoneView.swift`, ikon i `Assets.xcassets` | RuleOf12 |
| `Watch/` | `WatchApp.swift`, `ContentView.swift`, ikon i `Assets.xcassets` | RuleOf12 Watch App |

Mapparna är synkade i Xcode: en fil som läggs i en mapp kommer automatiskt med i rätt mål.

## Använda appen

**Klockan** har fyra sidor; svep upp/ned eller vrid kronan för att byta sida.

1. **Slaget:** klubba, landning och rull. Tryck på *Till kant* eller *Till flagga* (rutan får grön kant) och vrid kronan. Tryck igen för att släppa rutan.
2. **Läget:** landa in på greenen, stimp och lutning.
3. **Klubbor:** alla klubbor i bagen; tryck på en för att visa den.
4. **Inställningar:** språk, enhet, steglängd, regelns stimp, bag och klubbnummer.

**Telefonen** visar allt på en skärm: resultatet överst, sedan avstånd (skriv in eller använd +/−), läget, klubborna och inställningarna.

## Bygga och installera

Du behöver Xcode 16 eller senare (projektet fungerar även med betaversioner), ett Apple-utvecklarkonto, en iPhone och en Apple Watch som är ihopparade.

### 1. Hämta koden och öppna projektet

I Terminal:

```
cd ~/Developer/rule-of-12
git pull
open apple/RuleOf12.xcodeproj
```

Har du inte klonat repot än: `git clone https://github.com/fredrikakerlind-swe/rule-of-12.git ~/Developer/rule-of-12` först.

### 2. Välj ditt utvecklarkonto

1. Klicka på **RuleOf12** överst i vänsterspalten.
2. Välj målet **RuleOf12**, fliken **Signing & Capabilities**, och välj ditt konto under **Team**.
3. Gör samma sak för målet **RuleOf12 Watch App**.

Om Xcode säger att bundle-id:t redan är upptaget: byt `com.fredrikakerlind` mot något eget under **Bundle Identifier** i båda målen. Klockans id måste börja med telefonens, följt av `.watchkitapp`.

### 3. Prova i simulatorn

Överst i Xcode väljer du schema och enhet:

- Schema **RuleOf12 Watch App** + en Apple Watch-simulator → **⌘R**. Vrid kronan med scrollhjulet.
- Schema **RuleOf12** + en iPhone-simulator → **⌘R**.

Röda fel: öppna felistan med **⌘5** och kopiera texten.

### 4. Installera på telefon och klocka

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
