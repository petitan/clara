use crate::ast::*;
use crate::verifier::{Violation, Severity};
use anyhow::Result;
use petgraph::graph::DiGraph;
use petgraph::algo::tarjan_scc;
use std::collections::HashMap;

pub struct RecursionDetector;

impl RecursionDetector {
    pub fn new() -> Self {
        Self
    }

    /// R4: Detect recursion (direct or indirect) in the call graph
    pub fn detect_recursion(&self, module: &TypedModule) -> Result<Vec<Violation>> {
        let mut violations = Vec::new();

        // Build call graph
        let (graph, node_map) = self.build_call_graph(module);

        // Use Tarjan's SCC algorithm to find cycles
        let sccs = tarjan_scc(&graph);

        // Any SCC with more than 1 node is a cycle
        // Any SCC with 1 node that has a self-edge is also a cycle
        for scc in sccs {
            if scc.len() > 1 {
                // Multi-node cycle (indirect recursion)
                let func_names: Vec<String> = scc
                    .iter()
                    .filter_map(|&idx| {
                        node_map.iter()
                            .find(|(_, &node_idx)| node_idx == idx)
                            .map(|(name, _)| name.clone())
                    })
                    .collect();

                for func_name in &func_names {
                    violations.push(Violation {
                        rule_id: "R4".to_string(),
                        function: func_name.clone(),
                        reason: format!(
                            "Function is part of a recursive cycle: {}",
                            func_names.join(" -> ")
                        ),
                        severity: Severity::Error,
                    });
                }
            } else if scc.len() == 1 {
                // Check for self-edge (direct recursion)
                let node_idx = scc[0];
                if graph.find_edge(node_idx, node_idx).is_some() {
                    if let Some((func_name, _)) = node_map.iter().find(|(_, &idx)| idx == node_idx) {
                        violations.push(Violation {
                            rule_id: "R4".to_string(),
                            function: func_name.clone(),
                            reason: format!(
                                "Function is directly recursive (calls itself)"
                            ),
                            severity: Severity::Error,
                        });
                    }
                }
            }
        }

        Ok(violations)
    }

    /// Build a directed call graph from the module
    fn build_call_graph(&self, module: &TypedModule) -> (DiGraph<String, ()>, HashMap<String, petgraph::graph::NodeIndex>) {
        let mut graph = DiGraph::new();
        let mut node_map = HashMap::new();

        // Add all functions as nodes
        for func in &module.functions {
            let idx = graph.add_node(func.name.clone());
            node_map.insert(func.name.clone(), idx);
        }

        // Add edges for function calls
        for func in &module.functions {
            let caller_idx = node_map[&func.name];
            let callees = self.extract_function_calls(&func.body);

            for callee in callees {
                // Only add edge if callee is defined in this module
                if let Some(&callee_idx) = node_map.get(&callee) {
                    graph.add_edge(caller_idx, callee_idx, ());
                }
            }
        }

        (graph, node_map)
    }

    /// Extract all function call names from a list of statements (recursively)
    fn extract_function_calls(&self, statements: &[TypedStatement]) -> Vec<String> {
        let mut calls = Vec::new();

        for stmt in statements {
            calls.extend(self.extract_calls_from_statement(stmt));
        }

        calls
    }

    /// Extract function calls from a single statement (recursively for nested blocks)
    fn extract_calls_from_statement(&self, stmt: &TypedStatement) -> Vec<String> {
        let mut calls = Vec::new();

        match stmt {
            TypedStatement::Call { function, .. } => {
                calls.push(function.clone());
            }

            TypedStatement::If { then, else_block, .. } => {
                calls.extend(self.extract_function_calls(then));
                calls.extend(self.extract_function_calls(else_block));
            }

            TypedStatement::While { body, .. } => {
                calls.extend(self.extract_function_calls(body));
            }

            TypedStatement::For { body, .. } => {
                calls.extend(self.extract_function_calls(body));
            }

            TypedStatement::Match { arms, .. } => {
                for arm in arms {
                    calls.extend(self.extract_function_calls(&arm.body));
                }
            }

            // Other statements don't contain function calls
            TypedStatement::Declare { .. } |
            TypedStatement::DeclareMulti { .. } |
            TypedStatement::Assign { .. } |
            TypedStatement::ArraySet { .. } |
            TypedStatement::Print { .. } |
            TypedStatement::Return { .. } |
            TypedStatement::Break |
            TypedStatement::Continue => {}
        }

        calls
    }
}
