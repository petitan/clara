# AI Code Generation Kit for CLARA

Ez a csomag tartalmaz minden információt, amit egy másik AI-nak át kell adni, hogy CLARA kódot tudjon generálni.

## Fájlok

### 1. `CLARA_JSON_SCHEMA.md`
Teljes dokumentáció:
- JSON séma részletesen
- Összes elérhető típus
- Összes művelet (operations)
- Összes utasítás (statements)
- Contract szabályok (R1-R7)
- Teljes factorial példa

### 2. `factorial_template.json`
Működő factorial implementáció JSON-ban.
- Másolható template
- Tesztelt és működik
- Erős contracts (strong contracts)

### 3. `AI_INSTRUCTIONS.txt`
Rövid, tömör instrukciók az AI-nak:
- Mit kell generálni
- Milyen formátumban
- Mire kell figyelni
- Hogyan validálni

## Használat

### 1. Másik AI-nak átadni:

```
Kérlek generálj egy factorial függvényt CLARA formátumban.

[Itt másold be a CLARA_JSON_SCHEMA.md tartalmát]

[Itt másold be az AI_INSTRUCTIONS.txt tartalmát]

Példa működő kódra:
[Itt másold be a factorial_template.json tartalmát]
```

### 2. Visszakapott JSON tesztelése:

```bash
# Mentsd el a JSON-t egy fájlba
cat > my_code.clara << 'EOF'
{...visszakapott JSON...}
EOF

# Fordítsd le
./target/release/clara my_code.clara -o output --audit --contracts all

# Ha sikeres:
# ✅ Compilation SUCCESSFUL

# Ha hiba van, az üzenet megmondja mi a probléma
```

### 3. WebUI-ban tesztelés:

1. Nyisd meg: http://localhost:8080/compiler_demo.html
2. Másold be a JSON-t a bal oldali szövegdobozba
3. Kattints: "🚀 Compile to WASM"
4. Nézd meg az eredményt jobbra

## Gyakori Hibák és Megoldások

### ❌ "Function returns float64 but declared int32"
**Probléma:** Raw literal (pl. `42`) a return-ben
**Megoldás:** Deklarálj változót:
```json
{"statement": "declare", "name": "x", "type": "int32", "value": 42},
{"statement": "return", "value": "x"}
```

### ❌ "All postconditions are weak"
**Probléma:** ensures csak result-ot használ
**Megoldás:** Hivatkozz input paraméterre is:
```json
// ❌ Weak:
{"condition": {"operation": "greater", "operands": ["result", 0]}}

// ✅ Strong:
{"condition": {"operation": "greater_equal", "operands": ["result", "n"]}}
```

### ❌ "Function must have at least one contract"
**Probléma:** Nincs requires vagy ensures
**Megoldás:** Adj hozzá legalább egyet

## Template Egyéb Függvényekhez

### Fibonacci
```json
{
  "module": "Math",
  "imports": [],
  "structs": [],
  "functions": [{
    "visibility": "public",
    "name": "fibonacci",
    "params": [{"name": "n", "type": "int32"}],
    "returns": "int32",
    "requires": [
      {"condition": {"operation": "greater_equal", "operands": ["n", 0]}},
      {"condition": {"operation": "less_equal", "operands": ["n", 40]}}
    ],
    "ensures": [
      {"condition": {"operation": "greater_equal", "operands": ["result", 0]}},
      {"condition": {"operation": "greater_equal", "operands": ["result", "n"]}}
    ],
    "body": [
      {
        "statement": "if",
        "condition": {"operation": "less_equal", "operands": ["n", 1]},
        "then": [{"statement": "return", "value": "n"}],
        "else": []
      },
      {"statement": "declare", "name": "a", "type": "int32", "value": 0},
      {"statement": "declare", "name": "b", "type": "int32", "value": 1},
      {"statement": "declare", "name": "i", "type": "int32", "value": 2},
      {
        "statement": "while",
        "condition": {"operation": "less_equal", "operands": ["i", "n"]},
        "body": [
          {"statement": "declare", "name": "temp", "type": "int32", "value": {"operation": "add", "operands": ["a", "b"]}},
          {"statement": "assign", "name": "a", "value": "b"},
          {"statement": "assign", "name": "b", "value": "temp"},
          {"statement": "assign", "name": "i", "value": {"operation": "add", "operands": ["i", 1]}}
        ]
      },
      {"statement": "return", "value": "b"}
    ]
  }]
}
```

### Add (egyszerű példa)
```json
{
  "module": "Math",
  "imports": [],
  "structs": [],
  "functions": [{
    "visibility": "public",
    "name": "add",
    "params": [
      {"name": "a", "type": "int32"},
      {"name": "b", "type": "int32"}
    ],
    "returns": "int32",
    "requires": [
      {"condition": {"operation": "greater_equal", "operands": ["a", 0]}}
    ],
    "ensures": [
      {"condition": {"operation": "equal", "operands": ["result", {"operation": "add", "operands": ["a", "b"]}]}}
    ],
    "body": [{
      "statement": "return",
      "value": {"operation": "add", "operands": ["a", "b"]}
    }]
  }]
}
```

## Tipp

Ha a másik AI markdown code block-ot ad vissza (```json...```),
távolítsd el a backtick-eket, csak a tiszta JSON kell!
