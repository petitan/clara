// Unit tests for verifier components

#[cfg(test)]
mod contract_validator_tests {
    use super::super::contract_validator::ContractValidator;
    use crate::ast::*;
    use crate::verifier::Severity;

    fn create_test_module(functions: Vec<TypedFunction>) -> TypedModule {
        TypedModule {
            name: "test_module".to_string(),
            imports: vec![],
            structs: vec![],
            enums: vec![],
            functions,
        }
    }

    fn create_public_function(
        name: &str,
        params: Vec<Parameter>,
        requires: Vec<TypedContract>,
        ensures: Vec<TypedContract>,
    ) -> TypedFunction {
        TypedFunction {
            name: name.to_string(),
            visibility: Visibility::Public,
            params,
            returns: Type::Float64,
            requires,
            ensures,
            locals: vec![],
            body: vec![],
        }
    }

    // R1 TESTS - Non-trivial Contracts

    #[test]
    fn test_r1_pass_non_trivial_precondition() {
        let validator = ContractValidator::new();

        // Contract: a > 0 (references parameter 'a')
        let contract = TypedContract {
            condition: TypedExpression::BinaryOp {
                operation: BinaryOperation::Greater,
                left: Box::new(TypedExpression::Variable("a".to_string())),
                right: Box::new(TypedExpression::Number(0.0)),
            },
            message: Some("a must be positive".to_string()),
        };

        let func = create_public_function(
            "test_func",
            vec![Parameter {
                name: "a".to_string(),
                param_type: Type::Float64,
            }],
            vec![contract],
            vec![],
        );

        let module = create_test_module(vec![func]);
        let violations = validator.check_non_trivial_contracts(&module).unwrap();

        assert_eq!(violations.len(), 0, "Should have no violations for non-trivial contract");
    }

    #[test]
    fn test_r1_fail_trivial_true_precondition() {
        let validator = ContractValidator::new();

        // Contract: true (trivial)
        let contract = TypedContract {
            condition: TypedExpression::Bool(true),
            message: Some("always true".to_string()),
        };

        let func = create_public_function(
            "test_func",
            vec![Parameter {
                name: "a".to_string(),
                param_type: Type::Float64,
            }],
            vec![contract],
            vec![],
        );

        let module = create_test_module(vec![func]);
        let violations = validator.check_non_trivial_contracts(&module).unwrap();

        assert_eq!(violations.len(), 1, "Should have 1 violation for trivial 'true' contract");
        assert_eq!(violations[0].rule_id, "R1");
        assert_eq!(violations[0].severity, Severity::Error);
    }

    #[test]
    fn test_r1_fail_trivial_constant_precondition() {
        let validator = ContractValidator::new();

        // Contract: 5 > 3 (constant, no parameter reference)
        let contract = TypedContract {
            condition: TypedExpression::BinaryOp {
                operation: BinaryOperation::Greater,
                left: Box::new(TypedExpression::Number(5.0)),
                right: Box::new(TypedExpression::Number(3.0)),
            },
            message: Some("5 > 3".to_string()),
        };

        let func = create_public_function(
            "test_func",
            vec![Parameter {
                name: "a".to_string(),
                param_type: Type::Float64,
            }],
            vec![contract],
            vec![],
        );

        let module = create_test_module(vec![func]);
        let violations = validator.check_non_trivial_contracts(&module).unwrap();

        assert_eq!(violations.len(), 1, "Should have 1 violation for constant-only contract");
        assert_eq!(violations[0].rule_id, "R1");
    }

    #[test]
    fn test_r1_pass_postcondition_with_result() {
        let validator = ContractValidator::new();

        // Contract: result > a (references 'result' and input parameter 'a')
        // This is a STRONG postcondition (not weak), so should pass R1 and R1.5
        let contract = TypedContract {
            condition: TypedExpression::BinaryOp {
                operation: BinaryOperation::Greater,
                left: Box::new(TypedExpression::Variable("result".to_string())),
                right: Box::new(TypedExpression::Variable("a".to_string())),
            },
            message: Some("result must be greater than input".to_string()),
        };

        let func = create_public_function(
            "test_func",
            vec![Parameter {
                name: "a".to_string(),
                param_type: Type::Float64,
            }],
            vec![],
            vec![contract],
        );

        let module = create_test_module(vec![func]);
        let violations = validator.check_non_trivial_contracts(&module).unwrap();

        assert_eq!(violations.len(), 0, "Should have no violations for strong postcondition with 'result' and parameter");
    }

    #[test]
    fn test_r1_pass_complex_nested_condition() {
        let validator = ContractValidator::new();

        // Contract: (a > 0) and (b != 0)
        let contract = TypedContract {
            condition: TypedExpression::BinaryOp {
                operation: BinaryOperation::And,
                left: Box::new(TypedExpression::BinaryOp {
                    operation: BinaryOperation::Greater,
                    left: Box::new(TypedExpression::Variable("a".to_string())),
                    right: Box::new(TypedExpression::Number(0.0)),
                }),
                right: Box::new(TypedExpression::BinaryOp {
                    operation: BinaryOperation::NotEqual,
                    left: Box::new(TypedExpression::Variable("b".to_string())),
                    right: Box::new(TypedExpression::Number(0.0)),
                }),
            },
            message: None,
        };

        let func = create_public_function(
            "test_func",
            vec![
                Parameter {
                    name: "a".to_string(),
                    param_type: Type::Float64,
                },
                Parameter {
                    name: "b".to_string(),
                    param_type: Type::Float64,
                },
            ],
            vec![contract],
            vec![],
        );

        let module = create_test_module(vec![func]);
        let violations = validator.check_non_trivial_contracts(&module).unwrap();

        assert_eq!(violations.len(), 0, "Should have no violations for complex nested condition");
    }

    // R3 TESTS - Contract Coverage

    #[test]
    fn test_r3_pass_has_requires() {
        let validator = ContractValidator::new();

        let contract = TypedContract {
            condition: TypedExpression::BinaryOp {
                operation: BinaryOperation::Greater,
                left: Box::new(TypedExpression::Variable("a".to_string())),
                right: Box::new(TypedExpression::Number(0.0)),
            },
            message: None,
        };

        let func = create_public_function(
            "test_func",
            vec![Parameter {
                name: "a".to_string(),
                param_type: Type::Float64,
            }],
            vec![contract],
            vec![],
        );

        let module = create_test_module(vec![func]);
        let violations = validator.check_contract_coverage(&module).unwrap();

        assert_eq!(violations.len(), 0, "Should have no violations when requires exists");
    }

    #[test]
    fn test_r3_pass_has_ensures() {
        let validator = ContractValidator::new();

        let contract = TypedContract {
            condition: TypedExpression::BinaryOp {
                operation: BinaryOperation::Greater,
                left: Box::new(TypedExpression::Variable("result".to_string())),
                right: Box::new(TypedExpression::Number(0.0)),
            },
            message: None,
        };

        let func = create_public_function(
            "test_func",
            vec![Parameter {
                name: "a".to_string(),
                param_type: Type::Float64,
            }],
            vec![],
            vec![contract],
        );

        let module = create_test_module(vec![func]);
        let violations = validator.check_contract_coverage(&module).unwrap();

        assert_eq!(violations.len(), 0, "Should have no violations when ensures exists");
    }

    #[test]
    fn test_r3_fail_no_contracts() {
        let validator = ContractValidator::new();

        let func = create_public_function(
            "test_func",
            vec![Parameter {
                name: "a".to_string(),
                param_type: Type::Float64,
            }],
            vec![],
            vec![],
        );

        let module = create_test_module(vec![func]);
        let violations = validator.check_contract_coverage(&module).unwrap();

        assert_eq!(violations.len(), 1, "Should have 1 violation when no contracts exist");
        assert_eq!(violations[0].rule_id, "R3");
        assert_eq!(violations[0].function, "test_func");
        assert_eq!(violations[0].severity, Severity::Error);
    }

    #[test]
    fn test_r3_ignore_private_functions() {
        let validator = ContractValidator::new();

        let func = TypedFunction {
            name: "private_func".to_string(),
            visibility: Visibility::Private,
            params: vec![],
            returns: Type::Float64,
            requires: vec![],
            ensures: vec![],
            locals: vec![],
            body: vec![],
        };

        let module = create_test_module(vec![func]);
        let violations = validator.check_contract_coverage(&module).unwrap();

        assert_eq!(violations.len(), 0, "Should ignore private functions (R3 only for public)");
    }

    #[test]
    fn test_r3_multiple_public_functions_mixed() {
        let validator = ContractValidator::new();

        let contract = TypedContract {
            condition: TypedExpression::Bool(true),
            message: None,
        };

        let func1 = create_public_function("func_with_contract", vec![], vec![contract.clone()], vec![]);
        let func2 = create_public_function("func_without_contract", vec![], vec![], vec![]);

        let module = create_test_module(vec![func1, func2]);
        let violations = validator.check_contract_coverage(&module).unwrap();

        assert_eq!(violations.len(), 1, "Should have 1 violation for the function without contracts");
        assert_eq!(violations[0].function, "func_without_contract");
    }
}

#[cfg(test)]
mod tautology_checker_tests {
    use super::super::tautology_checker::TautologyChecker;
    use crate::ast::*;
    use crate::verifier::Severity;

    fn create_test_module_with_contract(contract: TypedContract) -> TypedModule {
        let func = TypedFunction {
            name: "test_func".to_string(),
            visibility: Visibility::Public,
            params: vec![Parameter {
                name: "a".to_string(),
                param_type: Type::Float64,
            }],
            returns: Type::Float64,
            requires: vec![contract],
            ensures: vec![],
            locals: vec![],
            body: vec![],
        };

        TypedModule {
            name: "test_module".to_string(),
            imports: vec![],
            structs: vec![],
            enums: vec![],
            functions: vec![func],
        }
    }

    #[test]
    fn test_r6_fail_tautology_true() {
        let checker = TautologyChecker::new();

        let contract = TypedContract {
            condition: TypedExpression::Bool(true),
            message: Some("always true".to_string()),
        };

        let module = create_test_module_with_contract(contract);
        let violations = checker.detect_tautologies(&module).unwrap();

        assert_eq!(violations.len(), 1, "Should detect 'true' as tautology");
        assert_eq!(violations[0].rule_id, "R6");
        assert_eq!(violations[0].severity, Severity::Error);
        assert!(violations[0].reason.contains("tautolog"));
    }

    #[test]
    fn test_r6_fail_tautology_false() {
        let checker = TautologyChecker::new();

        let contract = TypedContract {
            condition: TypedExpression::Bool(false),
            message: Some("always false".to_string()),
        };

        let module = create_test_module_with_contract(contract);
        let violations = checker.detect_tautologies(&module).unwrap();

        assert_eq!(violations.len(), 1, "Should detect 'false' as tautology");
        assert_eq!(violations[0].rule_id, "R6");
    }

    #[test]
    fn test_r6_fail_tautology_x_equals_x() {
        let checker = TautologyChecker::new();

        // a == a (always true)
        let contract = TypedContract {
            condition: TypedExpression::BinaryOp {
                operation: BinaryOperation::Equal,
                left: Box::new(TypedExpression::Variable("a".to_string())),
                right: Box::new(TypedExpression::Variable("a".to_string())),
            },
            message: None,
        };

        let module = create_test_module_with_contract(contract);
        let violations = checker.detect_tautologies(&module).unwrap();

        assert_eq!(violations.len(), 1, "Should detect 'a == a' as tautology");
        assert_eq!(violations[0].rule_id, "R6");
    }

    #[test]
    fn test_r6_fail_tautology_constant_comparison() {
        let checker = TautologyChecker::new();

        // 5 > 3 (always true constant)
        let contract = TypedContract {
            condition: TypedExpression::BinaryOp {
                operation: BinaryOperation::Greater,
                left: Box::new(TypedExpression::Number(5.0)),
                right: Box::new(TypedExpression::Number(3.0)),
            },
            message: None,
        };

        let module = create_test_module_with_contract(contract);
        let violations = checker.detect_tautologies(&module).unwrap();

        assert_eq!(violations.len(), 1, "Should detect '5 > 3' as tautology (constant-only)");
        assert_eq!(violations[0].rule_id, "R6");
    }

    #[test]
    fn test_r6_pass_non_tautology() {
        let checker = TautologyChecker::new();

        // a > 0 (not a tautology, depends on variable)
        let contract = TypedContract {
            condition: TypedExpression::BinaryOp {
                operation: BinaryOperation::Greater,
                left: Box::new(TypedExpression::Variable("a".to_string())),
                right: Box::new(TypedExpression::Number(0.0)),
            },
            message: None,
        };

        let module = create_test_module_with_contract(contract);
        let violations = checker.detect_tautologies(&module).unwrap();

        assert_eq!(violations.len(), 0, "Should NOT detect 'a > 0' as tautology");
    }

    #[test]
    fn test_r6_pass_different_variables() {
        let checker = TautologyChecker::new();

        // a == b (not a tautology, different variables)
        let contract = TypedContract {
            condition: TypedExpression::BinaryOp {
                operation: BinaryOperation::Equal,
                left: Box::new(TypedExpression::Variable("a".to_string())),
                right: Box::new(TypedExpression::Variable("b".to_string())),
            },
            message: None,
        };

        let module = create_test_module_with_contract(contract);
        let violations = checker.detect_tautologies(&module).unwrap();

        assert_eq!(violations.len(), 0, "Should NOT detect 'a == b' as tautology");
    }

    #[test]
    fn test_r6_fail_constant_arithmetic() {
        let checker = TautologyChecker::new();

        // 2 + 2 == 4 (constant arithmetic, tautology)
        let contract = TypedContract {
            condition: TypedExpression::BinaryOp {
                operation: BinaryOperation::Equal,
                left: Box::new(TypedExpression::BinaryOp {
                    operation: BinaryOperation::Add,
                    left: Box::new(TypedExpression::Number(2.0)),
                    right: Box::new(TypedExpression::Number(2.0)),
                }),
                right: Box::new(TypedExpression::Number(4.0)),
            },
            message: None,
        };

        let module = create_test_module_with_contract(contract);
        let violations = checker.detect_tautologies(&module).unwrap();

        assert_eq!(violations.len(), 1, "Should detect constant arithmetic as tautology");
        assert_eq!(violations[0].rule_id, "R6");
    }
}

#[cfg(test)]
mod recursion_detector_tests {
    use super::super::recursion_detector::RecursionDetector;
    use crate::ast::*;
    use crate::verifier::Severity;

    fn create_func_with_body(name: &str, body: Vec<TypedStatement>) -> TypedFunction {
        TypedFunction {
            name: name.to_string(),
            visibility: Visibility::Public,
            params: vec![],
            returns: Type::Float64,
            requires: vec![],
            ensures: vec![],
            locals: vec![],
            body,
        }
    }

    #[test]
    fn test_r4_fail_direct_recursion() {
        let detector = RecursionDetector::new();

        // Function that calls itself: factorial(n) calls factorial(n-1)
        let body = vec![TypedStatement::Call {
            function: "factorial".to_string(),
            args: vec![TypedExpression::Number(1.0)],
            store_in: Some("result".to_string()),
        }];

        let func = create_func_with_body("factorial", body);
        let module = TypedModule {
            name: "test".to_string(),
            imports: vec![],
            structs: vec![],
            enums: vec![],
            functions: vec![func],
        };

        let violations = detector.detect_recursion(&module).unwrap();

        assert_eq!(violations.len(), 1, "Should detect direct recursion");
        assert_eq!(violations[0].rule_id, "R4");
        assert_eq!(violations[0].severity, Severity::Error);
        assert!(violations[0].reason.contains("recursion") || violations[0].reason.contains("recursive"));
    }

    #[test]
    fn test_r4_fail_indirect_recursion() {
        let detector = RecursionDetector::new();

        // A calls B, B calls A
        let body_a = vec![TypedStatement::Call {
            function: "func_b".to_string(),
            args: vec![],
            store_in: None,
        }];

        let body_b = vec![TypedStatement::Call {
            function: "func_a".to_string(),
            args: vec![],
            store_in: None,
        }];

        let func_a = create_func_with_body("func_a", body_a);
        let func_b = create_func_with_body("func_b", body_b);

        let module = TypedModule {
            name: "test".to_string(),
            imports: vec![],
            structs: vec![],
            enums: vec![],
            functions: vec![func_a, func_b],
        };

        let violations = detector.detect_recursion(&module).unwrap();

        assert!(violations.len() >= 1, "Should detect indirect recursion (A->B->A)");
        assert_eq!(violations[0].rule_id, "R4");
        assert!(violations[0].reason.contains("cycle") || violations[0].reason.contains("recursive"));
    }

    #[test]
    fn test_r4_fail_complex_cycle() {
        let detector = RecursionDetector::new();

        // A -> B -> C -> A (3-node cycle)
        let body_a = vec![TypedStatement::Call {
            function: "func_b".to_string(),
            args: vec![],
            store_in: None,
        }];

        let body_b = vec![TypedStatement::Call {
            function: "func_c".to_string(),
            args: vec![],
            store_in: None,
        }];

        let body_c = vec![TypedStatement::Call {
            function: "func_a".to_string(),
            args: vec![],
            store_in: None,
        }];

        let module = TypedModule {
            name: "test".to_string(),
            imports: vec![],
            structs: vec![],
            enums: vec![],
            functions: vec![
                create_func_with_body("func_a", body_a),
                create_func_with_body("func_b", body_b),
                create_func_with_body("func_c", body_c),
            ],
        };

        let violations = detector.detect_recursion(&module).unwrap();

        assert!(violations.len() >= 1, "Should detect 3-node cycle");
        assert_eq!(violations[0].rule_id, "R4");
    }

    #[test]
    fn test_r4_pass_no_recursion_single_function() {
        let detector = RecursionDetector::new();

        // Function with no calls
        let body = vec![TypedStatement::Return {
            value: Some(TypedExpression::Number(42.0)),
        }];

        let func = create_func_with_body("simple", body);
        let module = TypedModule {
            name: "test".to_string(),
            imports: vec![],
            structs: vec![],
            enums: vec![],
            functions: vec![func],
        };

        let violations = detector.detect_recursion(&module).unwrap();

        assert_eq!(violations.len(), 0, "Should NOT detect recursion in function with no calls");
    }

    #[test]
    fn test_r4_pass_acyclic_call_chain() {
        let detector = RecursionDetector::new();

        // A -> B -> C (no cycle)
        let body_a = vec![TypedStatement::Call {
            function: "func_b".to_string(),
            args: vec![],
            store_in: None,
        }];

        let body_b = vec![TypedStatement::Call {
            function: "func_c".to_string(),
            args: vec![],
            store_in: None,
        }];

        let body_c = vec![TypedStatement::Return {
            value: Some(TypedExpression::Number(1.0)),
        }];

        let module = TypedModule {
            name: "test".to_string(),
            imports: vec![],
            structs: vec![],
            enums: vec![],
            functions: vec![
                create_func_with_body("func_a", body_a),
                create_func_with_body("func_b", body_b),
                create_func_with_body("func_c", body_c),
            ],
        };

        let violations = detector.detect_recursion(&module).unwrap();

        assert_eq!(violations.len(), 0, "Should NOT detect recursion in acyclic call graph");
    }

    #[test]
    fn test_r4_pass_multiple_independent_functions() {
        let detector = RecursionDetector::new();

        // Three independent functions, no calls between them
        let module = TypedModule {
            name: "test".to_string(),
            imports: vec![],
            structs: vec![],
            enums: vec![],
            functions: vec![
                create_func_with_body("func_a", vec![]),
                create_func_with_body("func_b", vec![]),
                create_func_with_body("func_c", vec![]),
            ],
        };

        let violations = detector.detect_recursion(&module).unwrap();

        assert_eq!(violations.len(), 0, "Should NOT detect recursion in independent functions");
    }

    #[test]
    fn test_r4_calls_in_nested_statements() {
        let detector = RecursionDetector::new();

        // Function calls itself inside an if statement
        let body = vec![TypedStatement::If {
            condition: TypedExpression::Bool(true),
            then: vec![TypedStatement::Call {
                function: "recursive_func".to_string(),
                args: vec![],
                store_in: None,
            }],
            else_block: vec![],
        }];

        let func = create_func_with_body("recursive_func", body);
        let module = TypedModule {
            name: "test".to_string(),
            imports: vec![],
            structs: vec![],
            enums: vec![],
            functions: vec![func],
        };

        let violations = detector.detect_recursion(&module).unwrap();

        assert_eq!(violations.len(), 1, "Should detect recursion in nested statements (inside if)");
        assert_eq!(violations[0].rule_id, "R4");
    }
}
