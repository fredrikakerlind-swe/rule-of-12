# Rule of 12 för Apple Watch

En fristående watchOS-app (SwiftUI) med samma uträkning som webbappen. Den behöver ingen iPhone-app och fungerar utan uppkoppling.

## Så används appen

Appen har fyra sidor. Byt sida genom att svepa uppåt/nedåt eller vrida Digital Crown.

1. **Slaget:** rekommenderad klubba, var bollen ska landa och hur långt den rullar, med en liten remsa som visar fringe, green, landningspunkt och flagga. Längst ner finns *Till kant* och *Till flagga*: tryck på en ruta (den får grön kant) och vrid kronan för att ändra avståndet.
2. **Läget:** hur långt in på greenen du vill landa, stimp och lutning. Tryck på en rad och vrid kronan.
3. **Klubbor:** alla klubbor i bagen med landning och rull. Tryck på en klubba för att visa den på första sidan; tryck igen för att gå tillbaka till rekommendationen.
4. **Inställningar:** språk (svenska/engelska), enhet (steg, meter, fot), steglängd, regelns stimp, vilka klubbor som finns i bagen, klubbnummer och återställning.

När en ruta är markerad styr kronan värdet i stället för att byta sida. Svep för att byta sida.

Inställningarna sparas på klockan.

## Bygga och installera

Du behöver en Mac med Xcode 15 eller senare, ett Apple-utvecklarkonto och din Apple Watch ihopparad med din iPhone.

### 1. Hämta koden

Klona repot eller ladda ner det som zip från GitHub (Code → Download ZIP). Filerna som behövs finns i den här mappen:

- `RuleOf12/Rule12.swift`: regeln, inställningarna och texterna
- `RuleOf12/Store.swift`: sparar inställningarna
- `RuleOf12/ContentView.swift`: sidorna
- `RuleOf12/RuleOf12App.swift`: appens startpunkt
- `AppIcon-1024.png`: appikonen

### 2. Skapa projektet i Xcode

1. Öppna Xcode och välj **File → New → Project**.
2. Välj fliken **watchOS**, mallen **App** och klicka **Next**.
3. Fyll i:
   - **Product Name:** `RuleOf12`
   - **Team:** ditt utvecklarkonto
   - **Organization Identifier:** till exempel `se.dittnamn`
   - Välj **Watch-only App**
   - Bocka ur tester om de är förvalda
4. Spara projektet var du vill (inte nödvändigtvis i repot).

### 3. Byt ut mallens filer

1. I projektträdet till vänster, öppna mappen **RuleOf12 Watch App**.
2. Markera `ContentView.swift` och `RuleOf12App.swift`, högerklicka och välj **Delete → Move to Trash**.
3. Dra de fyra `.swift`-filerna från `watch/RuleOf12/` i Finder till mappen **RuleOf12 Watch App** i Xcode.
4. I dialogen: bocka i **Copy items if needed** och se till att målet **RuleOf12 Watch App** är ibockat.

### 4. Ikon och namn

1. Öppna **Assets** i projektträdet och välj **AppIcon**.
2. Dra `AppIcon-1024.png` till den tomma rutan.
3. Klicka på projektet överst i trädet, välj målet **RuleOf12 Watch App**, fliken **General**:
   - **Display Name:** `Rule of 12`
   - **Minimum Deployments:** watchOS 10.0 eller senare

### 5. Prova i simulatorn

Välj en Apple Watch-simulator i listan överst i Xcode och tryck **⌘R**. Vrid kronan i simulatorn med musens scrollhjul.

### 6. Installera på klockan

1. Slå på utvecklarläge:
   - **iPhone:** Inställningar → Integritet och säkerhet → Utvecklarläge (syns efter att telefonen har kopplats till Xcode med kabel en gång).
   - **Apple Watch:** Inställningar → Integritet och säkerhet → Utvecklarläge. Klockan startar om.
2. Koppla iPhonen till Macen med kabel och lås upp både telefon och klocka.
3. Öppna **Window → Devices and Simulators** och vänta tills klockan syns och är klar. Första gången kan det ta flera minuter.
4. Välj din Apple Watch i listan överst i Xcode och tryck **⌘R**.

Med ett betalt utvecklarkonto gäller installationen i ett år. Vill du dela appen med andra, eller slippa Xcode vid ominstallation, använd **Product → Archive** och ladda upp till TestFlight.

## Om något inte bygger

Koden är skriven utan att ha kunnat kompileras, så det kan finnas mindre fel. Kopiera felmeddelandet från Xcode (Issue Navigator, ⌘5) så rättar vi det.
