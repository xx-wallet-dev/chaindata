# XX Network Integration - Testing Guide

**Bounty:** xxB-2025-004 ($25,000)  
**Repository:** https://github.com/xx-wallet-dev/chaindata  
**Branch:** `enhance-xx-network-integration`  
**Status:** Ready for Testing

---

## 🎯 Was wurde geändert?

### Dateien geändert:
- ✅ `data/networks-polkadot.yaml` - XX Network Eintrag erweitert
- ✅ `assets/chains/xx-network.svg` - Logo hinzugefügt
- ✅ `pub/v9/chaindata.json` - Build-Output (automatisch generiert)

### Änderungen im Detail:
1. **Logo-Referenz** hinzugefügt
2. **Block Explorer URLs** hinzugefügt (explorer.xx.network, xx.subscan.io)
3. **RPC URLs** normalisiert (trailing slashes entfernt)
4. **Localhost RPC** für Development hinzugefügt

**Vollständige Details:** Siehe `XX_NETWORK_INTEGRATION_CHANGES.md`

---

## 🧪 Test-Varianten

### Variante 1: initChaindata.json (Schnelltest - Lokal)

**Ziel:** Extension mit lokaler chaindata testen, ohne GitHub Fork

**Vorteile:**
- ✅ Schnell (nur 1 Datei kopieren)
- ✅ Funktioniert offline
- ✅ Kein GitHub Push nötig

**Nachteile:**
- ⚠️ Testet Fallback-Logik, nicht echte GitHub-URL
- ⚠️ initChaindata.json wird bei Build überschrieben

**Anleitung:** Siehe [TEST_EXTENSION_MIT_LOKALER_CHAINDATA.md](../TEST_EXTENSION_MIT_LOKALER_CHAINDATA.md) - Methode 1

---

### Variante 2: GitHub Fork (Empfohlen - Realistisch)

**Ziel:** Extension mit GitHub Fork testen, wie es in Production wäre

**Vorteile:**
- ✅ Testet echte GitHub-URL
- ✅ Simuliert Production-Verhalten
- ✅ Kann mit anderen geteilt werden
- ✅ Beweis für Talisman Maintainers

**Nachteile:**
- ⚠️ Braucht GitHub Fork (bereits vorhanden!)
- ⚠️ Muss gepusht werden

**Anleitung:** Siehe unten "Variante 2: GitHub Fork Setup"

---

### Variante 3: Lokaler Server (Development)

**Ziel:** Extension mit lokalem HTTP-Server testen

**Vorteile:**
- ✅ Änderungen sofort sichtbar
- ✅ Kein GitHub Push nötig
- ✅ Gut für Development

**Nachteile:**
- ⚠️ Braucht laufenden Server
- ⚠️ Nicht realistisch für Production

**Anleitung:** Siehe [TEST_EXTENSION_MIT_LOKALER_CHAINDATA.md](../TEST_EXTENSION_MIT_LOKALER_CHAINDATA.md) - Methode 3

---

## 📋 Variante 2: GitHub Fork Setup (Empfohlen)

### Schritt 1: Änderungen committen

```bash
cd chaindata

# Wichtige Dateien hinzufügen
git add data/networks-polkadot.yaml
git add assets/chains/xx-network.svg
git add pub/v9/chaindata.json
git add pub/v9/chaindata.min.json
git add XX_NETWORK_INTEGRATION_CHANGES.md
git add INTEGRATION_ADAPTATIONS.md
git add BUILD_SUCCESS_SUMMARY.md
git add TEST_README.md

# Commit
git commit -m "feat: Enhance XX Network integration

- Add logo reference (./assets/chains/xx-network.svg)
- Add block explorer URLs (explorer.xx.network, xx.subscan.io)
- Normalize RPC URLs (remove trailing slashes)
- Add localhost RPC for development (ws://localhost:63007)

Build verified: pub/v9/chaindata.json includes XX Network
Tested: Build successful, schema validation passed

Related: xxB-2025-004"
```

### Schritt 2: Zu GitHub Fork pushen

```bash
# Push zu unserem Fork
git push myfork enhance-xx-network-integration

# Oder falls Branch noch nicht existiert:
git push -u myfork enhance-xx-network-integration
```

**Fork URL:** https://github.com/xx-wallet-dev/chaindata  
**Branch:** `enhance-xx-network-integration`

### Schritt 3: Extension konfigurieren

```typescript
// talisman/packages/chaindata-provider/src/constants.ts

/** @dev temporarily change branch here when testing changes in chaindata */
const CHAINDATA_BRANCH = "enhance-xx-network-integration"  // ← ÄNDERN

export const githubChaindataOrg = "xx-wallet-dev"  // ← ÄNDERN (von "TalismanSociety")
export const githubChaindataRepo = "chaindata"
```

### Schritt 4: Extension bauen

```bash
cd ../talisman
pnpm install
pnpm dev:extension
```

### Schritt 5: Extension in Chrome laden

1. Öffne `chrome://extensions`
2. Aktiviere "Developer mode"
3. Klicke "Load unpacked"
4. Wähle: `talisman/apps/extension/dist/chrome-mv3-dev`

### Schritt 6: Testen

- ✅ Öffne Talisman Extension
- ✅ Gehe zu "Add Network" oder "Chain List"
- ✅ **XX Network sollte erscheinen!** 🎉

---

## 📸 Screenshots machen

### Wichtige Screenshots für PR:

1. **Chain-Liste mit XX Network**
   - Screenshot: Talisman Extension → Networks
   - XX Network sollte sichtbar sein
   - Logo sollte angezeigt werden

2. **XX Network Details**
   - Screenshot: XX Network ausgewählt
   - Zeigt: Name, Logo, RPC URLs, Explorer URLs

3. **Account erstellen**
   - Screenshot: "Create Account" für XX Network
   - Zeigt: Address beginnt mit "6" (SS58 Format 55)

4. **Balance Display** (falls Account Coins hat)
   - Screenshot: Balance wird angezeigt
   - Zeigt: XX Token mit korrektem Symbol

5. **Explorer Link** (optional)
   - Screenshot: Explorer-Link funktioniert
   - Zeigt: Führt zu explorer.xx.network

### Screenshot-Tool:

**Windows:**
- `Win + Shift + S` (Snipping Tool)
- Oder: Browser DevTools → Screenshot

**Mac:**
- `Cmd + Shift + 4` (Area Screenshot)
- Oder: Browser DevTools → Screenshot

**Speichern als:**
- `screenshots/01-chain-list-with-xx-network.png`
- `screenshots/02-xx-network-details.png`
- `screenshots/03-create-account.png`
- `screenshots/04-balance-display.png`
- `screenshots/05-explorer-link.png`

---

## ✅ Test-Checkliste

### Basis-Tests

- [ ] **Chain-Liste**
  - [ ] XX Network erscheint in der Liste
  - [ ] Logo wird korrekt angezeigt
  - [ ] Name ist "XX Network"

- [ ] **Network Details**
  - [ ] RPC URLs sind korrekt
  - [ ] Explorer URLs sind korrekt
  - [ ] Logo wird angezeigt

- [ ] **Account erstellen**
  - [ ] Kann XX Network Account erstellen
  - [ ] Address beginnt mit "6" (SS58 Format 55)
  - [ ] Address ist gültig

- [ ] **RPC Verbindung**
  - [ ] Extension verbindet sich zu RPC
  - [ ] Verbindung ist stabil
  - [ ] Keine Fehler in Console

### Erweiterte Tests (Optional)

- [ ] **Balance Display**
  - [ ] Balance wird angezeigt (falls Account Coins hat)
  - [ ] Format ist korrekt (XX Token)
  - [ ] Decimals sind korrekt (9)

- [ ] **Explorer Links**
  - [ ] Explorer-Links funktionieren
  - [ ] Führen zu explorer.xx.network
  - [ ] Account-Seite wird korrekt angezeigt

- [ ] **Multi-RPC Fallback**
  - [ ] Wenn primary RPC down, nutzt backup
  - [ ] Verbindung bleibt stabil

- [ ] **Token Transfer** (Optional, braucht Coins)
  - [ ] Kann XX Token senden
  - [ ] Transaction wird finalisiert
  - [ ] Balance wird aktualisiert

---

## 🐛 Troubleshooting

### Problem: XX Network erscheint nicht

**Lösung 1:** Prüfe Extension Logs
- Öffne DevTools in Extension
- Schaue nach Fehlern in Console
- Prüfe ob chaindata geladen wurde

**Lösung 2:** Prüfe GitHub URL
- Öffne: https://github.com/xx-wallet-dev/chaindata/blob/enhance-xx-network-integration/pub/v9/chaindata.json
- Suche nach "xxnetwork"
- Sollte vorhanden sein

**Lösung 3:** Extension neu laden
- `chrome://extensions` → Reload Extension
- Oder: Extension komplett entfernen und neu laden

**Lösung 4:** Prüfe Branch in constants.ts
- Stelle sicher, dass `CHAINDATA_BRANCH = "enhance-xx-network-integration"`
- Stelle sicher, dass `githubChaindataOrg = "xx-wallet-dev"`

### Problem: GitHub fetch funktioniert nicht

**Lösung:** Prüfe GitHub Token (falls nötig)
- Extension sollte ohne Token funktionieren (öffentliches Repo)
- Falls Probleme: Prüfe ob Branch existiert

### Problem: Schema Validation Fehler

**Lösung:** Prüfe chaindata.json
```bash
cd chaindata
pnpm build  # Sollte keine Fehler geben
```

### Problem: Logo wird nicht angezeigt

**Lösung:** Prüfe Logo-Datei
- Stelle sicher, dass `assets/chains/xx-network.svg` existiert
- Prüfe ob Logo im Build enthalten ist

---

## 📝 Test-Ergebnisse dokumentieren

### Template für Test-Ergebnisse:

```markdown
## Test-Ergebnisse - [Datum]

**Variante:** [1/2/3]
**Extension Version:** [Version]
**Browser:** Chrome [Version]

### ✅ Erfolgreiche Tests:
- XX Network erscheint in Chain-Liste
- Logo wird korrekt angezeigt
- Account kann erstellt werden
- RPC-Verbindung funktioniert

### ⚠️ Bekannte Probleme:
- [Keine / Liste der Probleme]

### 📸 Screenshots:
- [Links zu Screenshots]

### 🔗 Links:
- GitHub Fork: https://github.com/xx-wallet-dev/chaindata/tree/enhance-xx-network-integration
- Chaindata JSON: https://github.com/xx-wallet-dev/chaindata/blob/enhance-xx-network-integration/pub/v9/chaindata.json
```

---

## 🚀 Nächste Schritte

1. ✅ **Testen** (diese Anleitung)
2. ✅ **Screenshots machen**
3. ✅ **Test-Ergebnisse dokumentieren**
4. ✅ **PR erstellen** (siehe `BUILD_SUCCESS_SUMMARY.md`)
5. ✅ **Bounty claimen** ($25,000)

---

## 📞 Support

**Fragen?**
- Siehe: `XX_NETWORK_INTEGRATION_CHANGES.md` für technische Details
- Siehe: `INTEGRATION_ADAPTATIONS.md` für Anpassungen
- Siehe: `BUILD_SUCCESS_SUMMARY.md` für PR-Anleitung

**GitHub:**
- Fork: https://github.com/xx-wallet-dev/chaindata
- Branch: `enhance-xx-network-integration`

---

**Status:** ✅ **BEREIT FÜR TESTING!**
