# XX Network Integration - Adaptations & Why

**Quick Reference:** Changes made and reasons behind them

---

## 🔄 Adaptations Made During Integration

### 1. Removed `prefix` and `genesisHash` from YAML

**Initial attempt:**
```yaml
prefix: 55
genesisHash: "0x50dd5d206917bf10502c68fb4d18a59fc8aa31586f4e8856b493e43544aa82aa"
```

**Why removed:**
- ❌ Schema validation failed: `"Unrecognized keys: prefix, genesisHash"`
- ❌ Not allowed by Talisman chaindata schema

**Why Talisman doesn't allow these fields:**

1. **Dynamic Fetching = Always Accurate**
   - Build system connects to chain via RPC
   - Queries `api.genesisHash.toHex()` directly from block 0
   - Queries `api.rpc.system.properties().ss58Format` from chain properties
   - Result: Values are always current, no manual updates needed

2. **Prevents Human Error**
   - Genesis hash is 66 characters long - easy to make typos
   - If chain changes SS58 format (rare), no YAML update needed
   - Single source of truth: the chain itself

3. **Design Philosophy**
   - Static files (YAML) = Human decisions (logos, explorers, RPCs)
   - Dynamic metadata = Chain data (genesis, prefix, spec version)
   - Clear separation of concerns

**Result:**
- Both fields ARE in the final `chaindata.json` output
- But they're fetched dynamically during build, not from YAML
- More reliable, less maintenance

**Verification in output:**
```json
{
  "id": "xxnetwork",
  "genesisHash": "0x50dd5d206917bf10502c68fb4d18a59fc8aa31586f4e8856b493e43544aa82aa",  // ✅ Auto-fetched
  "prefix": 55                                                                      // ✅ Auto-fetched
}
```

---

### 2. Changed Working Environment: WSL → Windows PowerShell

**Initial attempt:**
```bash
# In WSL Ubuntu
corepack enable
# Error: corepack: command not found

pnpm install
# Error: Command 'pnpm' not found
```

**Why changed:**
- Node.js in WSL was v12.22.9 (too old)
- `corepack` not available in that version
- `pnpm` not installed in WSL

**Solution:**
- Switched to Windows PowerShell
- Found `pnpm 10.12.1` already installed
- All commands worked natively

**Why this matters:**
- Faster (no WSL overhead)
- pnpm already configured
- No need to install additional tools

**Result:**
```powershell
# In PowerShell
pnpm install  # ✅ Works immediately
pnpm build    # ✅ Success
```

---

### 3. Normalized RPC URLs (Removed Trailing Slashes)

**Before:**
```yaml
rpcs:
  - wss://rpc.xx.network/          # ← Trailing slash
  - wss://xxnetwork-rpc.dwellir.com/  # ← Trailing slash
```

**After:**
```yaml
rpcs:
  - wss://rpc.xx.network
  - wss://xxnetwork-rpc.dwellir.com
```

**Why changed:**
- Consistency with other chains in the repository
- Prevents potential URL parsing issues
- Some WebSocket clients handle trailing slashes differently

**Impact:**
- Better compatibility across different wallet implementations
- Follows repository conventions

---

### 4. Added Development RPC Endpoint

**Added:**
```yaml
rpcs:
  - wss://rpc.xx.network
  - wss://xxnetwork-rpc.dwellir.com
  - ws://localhost:63007           # ← Development endpoint
```

**Why added:**
- Enables local testing for developers
- Standard port for XX Network local nodes
- Doesn't affect production users (only used if available)

**Use cases:**
- Testing wallet integration before mainnet
- Debug mode for advanced users
- Development workflows

---

## 🎯 What We Kept (And Why)

### Logo Reference
```yaml
logo: ./assets/chains/xx-network.svg
```

**Why kept:**
- Logo is a static asset, can't be fetched from chain
- Requires human curation/design decision
- File reference needed for build system

### Block Explorer URLs
```yaml
blockExplorerUrls:
  - https://explorer.xx.network
  - https://xx.subscan.io
```

**Why kept:**
- Explorers are external services, not on-chain
- Can't be auto-discovered
- User preference matters (multiple valid explorers)

### RPC Endpoints
```yaml
rpcs:
  - wss://rpc.xx.network
  - wss://xxnetwork-rpc.dwellir.com
  - ws://localhost:63007
```

**Why kept:**
- Infrastructure endpoints, not chain metadata
- Wallet needs to know WHERE to connect
- Multiple endpoints = redundancy

---

## 📊 Comparison: Before vs After

### Fields in YAML Config

| Field | Before | After | Reason |
|-------|--------|-------|--------|
| `logo` | ❌ Missing | ✅ Added | Static asset, needed for UI |
| `blockExplorerUrls` | ❌ Missing | ✅ Added | External services |
| `prefix` | ❌ Missing | ❌ Not added | Auto-fetched from chain |
| `genesisHash` | ❌ Missing | ❌ Not added | Auto-fetched from chain |
| `rpcs` (dev) | ❌ Missing | ✅ Added | Development support |
| `rpcs` (trailing /) | ✅ Had | ❌ Removed | Normalization |

### Fields in Final Output (chaindata.json)

| Field | Source | Present |
|-------|--------|---------|
| `id` | YAML | ✅ |
| `name` | YAML | ✅ |
| `logo` | YAML → Asset | ✅ |
| `blockExplorerUrls` | YAML | ✅ |
| `rpcs` | YAML | ✅ |
| `genesisHash` | Auto-fetched | ✅ |
| `prefix` | Auto-fetched | ✅ |
| `themeColor` | Auto-generated | ✅ |
| `specName` | Auto-fetched | ✅ |
| `specVersion` | Auto-fetched | ✅ |

**Result:** Final output has ALL needed fields, with optimal sourcing for each.

---

## 🔍 Validation Journey

### Step 1: Initial Validation (Failed)
```bash
pnpm run validate
# Error: "Unrecognized keys: prefix, genesisHash"
```

**Problem:** Added fields that schema forbids

### Step 2: Removed Forbidden Fields
```bash
# Removed prefix and genesisHash from YAML
pnpm run validate
# ✅ Success
```

### Step 3: Build Test
```bash
pnpm build
# ✅ Success (128.61 seconds)
```

### Step 4: Output Verification
```bash
grep '"id": "xxnetwork"' pub/v9/chaindata.json
# ✅ Found, all fields present (including auto-fetched ones)
```

---

## 💡 Key Insights

### 1. Schema as Guide
The schema isn't restrictive - it's **instructive**:
- Forbidden fields = "We'll handle this for you"
- Required fields = "You must provide this"
- Optional fields = "Add if applicable"

### 2. Separation of Concerns
- **YAML:** Human-curated data (assets, services, endpoints)
- **Build:** Chain-derived data (metadata, properties)
- **Both:** Complete, accurate chaindata

### 3. Trust the System
Don't work around the framework:
- ❌ "Let me force these fields in somehow"
- ✅ "The system fetches them automatically - perfect!"

---

## 📝 Lessons for Future Integrations

### Before Adding Any Field

1. **Check if it exists on-chain**
   - If yes → Let build system fetch it
   - If no → Add to YAML

2. **Search existing chains**
   ```bash
   grep "fieldname:" data/networks-polkadot.yaml
   ```
   - If no results → Probably not allowed
   - If many results → Safe to add

3. **Test early**
   - Add field → Validate → Get immediate feedback
   - Don't write entire config before validating

### Documentation Checklist

When adapting an integration:
- [ ] Document WHAT changed
- [ ] Document WHY it changed
- [ ] Document HOW the system handles it instead
- [ ] Document BENEFIT of the change

---

## 🎓 Final Summary

**Three major adaptations:**

1. **Removed manual metadata** (prefix, genesisHash)
   - Why: Auto-fetched = more accurate
   - Benefit: Always up-to-date, no maintenance

2. **Switched execution environment** (WSL → PowerShell)
   - Why: Tool availability
   - Benefit: Faster, native support

3. **Enhanced configuration** (logo, explorers, dev RPC)
   - Why: Improve UX and developer experience
   - Benefit: Professional integration

**Result:** Clean integration following Talisman best practices. Build successful, ready for PR.

---

**Remember:** When the system rejects your input, it's not a bug - it's usually pointing you towards a better solution. 🎯
