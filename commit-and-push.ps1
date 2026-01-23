# PowerShell Script: Commit und Push XX Network Integration

# GitHub Token (aus ../xx-wallet-dev-github-token)
$tokenFile = "..\xx-wallet-dev-github-token"
if (Test-Path $tokenFile) {
    $token = Get-Content $tokenFile -Raw | ForEach-Object { $_.Trim() }
    Write-Host "✅ Token geladen"
} else {
    Write-Host "❌ Token file nicht gefunden: $tokenFile"
    exit 1
}

# Git User Config
git config user.name "xx-wallet-dev"
git config user.email "xx-wallet-dev@users.noreply.github.com"

# Wichtige Dateien hinzufügen
Write-Host "`n📦 Dateien hinzufügen..."
git add data/networks-polkadot.yaml
git add assets/chains/xx-network.svg
git add pub/v9/chaindata.json
git add pub/v9/chaindata.min.json
git add XX_NETWORK_INTEGRATION_CHANGES.md
git add INTEGRATION_ADAPTATIONS.md
git add BUILD_SUCCESS_SUMMARY.md
git add TEST_README.md

# Status anzeigen
Write-Host "`n📊 Git Status:"
git status --short

# Commit
Write-Host "`n💾 Commit erstellen..."
$commitMessage = @"
feat: Enhance XX Network integration

- Add logo reference (./assets/chains/xx-network.svg)
- Add block explorer URLs (explorer.xx.network, xx.subscan.io)
- Normalize RPC URLs (remove trailing slashes)
- Add localhost RPC for development (ws://localhost:63007)

Build verified: pub/v9/chaindata.json includes XX Network
Tested: Build successful, schema validation passed

Related: xxB-2025-004
"@

git commit -m $commitMessage

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Commit erfolgreich!"
} else {
    Write-Host "❌ Commit fehlgeschlagen!"
    exit 1
}

# Remote URL mit Token setzen
$remoteUrl = "https://xx-wallet-dev:$token@github.com/xx-wallet-dev/chaindata.git"
git remote set-url myfork $remoteUrl

# Push
Write-Host "`n🚀 Push zu GitHub..."
git push myfork enhance-xx-network-integration

if ($LASTEXITCODE -eq 0) {
    Write-Host "`n✅ ERFOLG! Änderungen wurden zu GitHub gepusht!"
    Write-Host "`n🔗 Fork URL: https://github.com/xx-wallet-dev/chaindata"
    Write-Host "🔗 Branch: enhance-xx-network-integration"
    Write-Host "`n📝 Nächste Schritte:"
    Write-Host "1. Extension konfigurieren (siehe TEST_README.md)"
    Write-Host "2. Extension bauen und testen"
    Write-Host "3. Screenshots machen"
} else {
    Write-Host "`n❌ Push fehlgeschlagen!"
    exit 1
}
