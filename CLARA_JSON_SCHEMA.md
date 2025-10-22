# CLARA JSON Format - Schema and Examples

## JSON Schema for CLARA Language

```json
{
  "module": "ModuleName",
  "imports": [],
  "structs": [],
  "functions": [
    {
      "visibility": "public",
      "name": "function_name",
      "params": [
        {"name": "param_name", "type": "int32"}
      ],
      "returns": "int32",
      "requires": [
        {"condition": {"operation": "comparison_op", "operands": ["param", value]}}
      ],
      "ensures": [
        {"condition": {"operation": "comparison_op", "operands": ["result", value]}}
      ],
      "body": [
        {"statement": "declare", "name": "var", "type": "int32", "value": 0},
        {"statement": "return", "value": "var"}
      ]
    }
  ]
}
```

## Available Types
- `int32` - 32-bit signed integer
- `int64` - 64-bit signed integer
- `float32` - 32-bit floating point
- `float64` - 64-bit floating point
- `bool` - boolean

## Available Operations

### Arithmetic
- `add` - addition
- `subtract` - subtraction
- `multiply` - multiplication
- `divide` - division
- `modulo` - modulo

### Comparison
- `equal` - ==
- `not_equal` - !=
- `less` - <
- `less_equal` - <=
- `greater` - >
- `greater_equal` - >=

### Logical
- `and` - logical AND
- `or` - logical OR
- `not` - logical NOT

## Available Statements

### Declare Variable
```json
{"statement": "declare", "name": "x", "type": "int32", "value": 0}
```

### Assign Variable
```json
{"statement": "assign", "name": "x", "value": 5}
```

### Return
```json
{"statement": "return", "value": "x"}
```

### If-Else
```json
{
  "statement": "if",
  "condition": {"operation": "greater", "operands": ["x", 0]},
  "then": [
    {"statement": "return", "value": "x"}
  ],
  "else": [
    {"statement": "return", "value": 0}
  ]
}
```

### While Loop
```json
{
  "statement": "while",
  "condition": {"operation": "less_equal", "operands": ["i", "n"]},
  "body": [
    {"statement": "assign", "name": "i", "value": {"operation": "add", "operands": ["i", 1]}}
  ]
}
```

### For Loop
```json
{
  "statement": "for",
  "init": {"name": "i", "type": "int32", "value": 0},
  "condition": {"operation": "less", "operands": ["i", "n"]},
  "update": {"name": "i", "value": {"operation": "add", "operands": ["i", 1]}},
  "body": [
    // statements
  ]
}
```

## Contract Rules (IMPORTANT!)

### R1: Non-trivial Contracts
- Preconditions (`requires`) must reference input parameters
- Postconditions (`ensures`) must reference both `result` AND input parameters
- ❌ WEAK: `{"condition": {"operation": "greater_equal", "operands": ["result", 0]}}`
- ✅ STRONG: `{"condition": {"operation": "greater_equal", "operands": ["result", "n"]}}`

### R3: Contract Coverage
- Every public function MUST have at least one precondition OR postcondition
- Both is preferred

## Complete Example: Factorial Function

```json
{
  "module": "Math",
  "imports": [],
  "structs": [],
  "functions": [{
    "visibility": "public",
    "name": "factorial",
    "params": [
      {"name": "n", "type": "int32"}
    ],
    "returns": "int32",
    "requires": [
      {"condition": {"operation": "greater_equal", "operands": ["n", 0]}},
      {"condition": {"operation": "less_equal", "operands": ["n", 12]}}
    ],
    "ensures": [
      {"condition": {"operation": "greater", "operands": ["result", 0]}},
      {"condition": {"operation": "greater_equal", "operands": ["result", "n"]}}
    ],
    "body": [
      {"statement": "declare", "name": "result", "type": "int32", "value": 1},
      {"statement": "declare", "name": "i", "type": "int32", "value": 1},
      {
        "statement": "while",
        "condition": {"operation": "less_equal", "operands": ["i", "n"]},
        "body": [
          {
            "statement": "assign",
            "name": "result",
            "value": {"operation": "multiply", "operands": ["result", "i"]}
          },
          {
            "statement": "assign",
            "name": "i",
            "value": {"operation": "add", "operands": ["i", 1]}
          }
        ]
      },
      {"statement": "return", "value": "result"}
    ]
  }]
}
```

## Template for AI Code Generation

**Task:** Write a CLARA function named `{function_name}` that {description}.

**Requirements:**
1. Use STRICT JSON format above
2. Include STRONG contracts (reference input params in ensures)
3. All preconditions must validate inputs
4. All postconditions must relate result to inputs
5. Use proper types (int32 for integers)
6. Declare all variables before use
7. Use operations from the list above

**Example Request:**
"Write a factorial function that computes n! for n between 0 and 12"

**Response Format:**
Return ONLY valid JSON, no markdown, no explanation.
