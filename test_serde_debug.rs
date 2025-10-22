use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct StructFieldInit {
    pub name: String,
    pub value: Expression,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
#[serde(untagged)]
pub enum Expression {
    Number(f64),
    Bool(bool),
    String(String),
    #[serde(rename = "struct_literal")]
    StructLiteral {
        struct_name: String,
        fields: Vec<StructFieldInit>,
    },
}

fn main() {
    let json = r#"{
  "struct_literal": {
    "struct_name": "Point",
    "fields": [
      {"name": "x", "value": 3.0},
      {"name": "y", "value": 4.0}
    ]
  }
}"#;

    match serde_json::from_str::<Expression>(json) {
        Ok(expr) => println!("✅ Success: {:?}", expr),
        Err(e) => println!("❌ Error: {}", e),
    }
}
