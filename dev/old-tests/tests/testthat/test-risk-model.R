# Risk objects, their identity and their compiled plan
# (contracts.md#contract-execution-target-risk): the public constructors, the
# chain, the canonical risk_plan_json and risk_chain_hash, the no-op
# normalization and the compiled plan's parameter resolution.
#
# Reference: literal fields and the contract's stated normalization.
# Invariant: identity is deterministic, content-sensitive and survives a
# JSON round trip.
# Negative: invalid weights, callbacks and lookalikes refuse with
# ledgr_invalid_risk_model; an absent parameter with
# ledgr_risk_plan_parameter_missing.
#
# Not tested here: the fold's application of the plan, its refusals and the
# public run and sweep paths (test-fold-risk.R); risk identity in run configs
# (test-execution-identity.R).

testthat::test_that("risk constructors store their canonical fields, print their steps and refuse invalid weights", {
  ledgr_test_claim("LCL-1300", block = "LTB-1300", rule = "contract-execution-target-risk", kind = "reference")
  none <- ledgr_risk_none()
  max_weight <- ledgr_risk_max_weight(0.25)
  testthat::expect_s3_class(none, "ledgr_risk_model")
  testthat::expect_identical(none$type_id, "none")
  testthat::expect_identical(ledgr_risk_long_only()$type_id, "long_only")
  testthat::expect_identical(max_weight$type_id, "max_weight")
  testthat::expect_equal(max_weight$args$max_weight, 0.25)
  testthat::expect_s3_class(ledgr_risk_max_weight(ledgr_param("max_weight"))$args$max_weight, "ledgr_param_ref")
  for (bad in list(0, 1.01, NA_real_, c(0.1, 0.2), "0.2")) {
    testthat::expect_error(ledgr_risk_max_weight(bad), class = "ledgr_invalid_risk_model",
                           info = "max_weight must be one finite number in (0, 1]")
  }
  risk <- ledgr_risk_chain(ledgr_risk_long_only(), ledgr_risk_max_weight(0.20))
  out <- utils::capture.output(print(risk))
  for (text in c("ledgr risk chain", "long_only", "max_weight")) {
    testthat::expect_true(any(grepl(text, out, fixed = TRUE)), info = text)
  }
  testthat::expect_true(any(grepl("ledgr_risk_chain", utils::capture.output(str(risk)), fixed = TRUE)))
})

testthat::test_that("risk chains flatten nested and no-op steps and accept only ledgr risk objects", {
  ledgr_test_claim("LCL-1301", block = "LTB-1301", rule = "contract-execution-target-risk", kind = "negative")
  risk <- ledgr_risk_chain(ledgr_risk_long_only(), ledgr_risk_max_weight(0.20))
  testthat::expect_s3_class(risk, "ledgr_risk_model")
  testthat::expect_identical(risk$type_id, "chain")
  testthat::expect_length(ledgr:::ledgr_risk_flat_steps(risk), 2)
  nested <- ledgr_risk_chain(ledgr_risk_none(), ledgr_risk_chain(ledgr_risk_long_only()), ledgr_risk_max_weight(0.20))
  testthat::expect_length(ledgr:::ledgr_risk_flat_steps(nested), 2)
  testthat::expect_s3_class(ledgr_risk_chain(), "ledgr_risk_model")
  testthat::expect_identical(ledgr_risk_chain()$type_id, "none")
  # Arbitrary callbacks are not part of the public contract.
  testthat::expect_error(ledgr_risk_chain(function(targets) targets), class = "ledgr_invalid_risk_model")
  testthat::expect_error(ledgr_risk_chain(list(type_id = "long_only")), class = "ledgr_invalid_risk_model")
})

testthat::test_that("risk identity is a deterministic content hash, and every no-op form has the same plan", {
  ledgr_test_claim("LCL-1302", block = "LTB-1302", rule = "contract-execution-target-risk", kind = "invariant")
  hash <- function(risk) ledgr:::ledgr_risk_chain_hash(risk)
  a <- ledgr_risk_chain(ledgr_risk_long_only(), ledgr_risk_max_weight(0.20))
  testthat::expect_match(hash(a), "^[0-9a-f]{64}$")
  testthat::expect_identical(hash(a), hash(ledgr_risk_chain(ledgr_risk_long_only(), ledgr_risk_max_weight(0.20))))
  testthat::expect_false(identical(hash(a), hash(ledgr_risk_chain(ledgr_risk_long_only(), ledgr_risk_max_weight(0.25)))),
                         info = "the weight enters identity")
  testthat::expect_false(identical(hash(a), hash(ledgr_risk_chain(ledgr_risk_max_weight(0.20), ledgr_risk_long_only()))),
                         info = "the step order enters identity")
  testthat::expect_identical(names(ledgr:::ledgr_risk_plan_payload(a)$steps[[1]]), c("type_id", "schema_version", "args"))
  plan <- ledgr:::ledgr_risk_plan_json(a)
  testthat::expect_type(plan, "character")
  for (text in c('"risk_schema_version":1', '"type_id":"chain"', '"type_id":"long_only"', '"type_id":"max_weight"')) {
    testthat::expect_match(plan, text, fixed = TRUE)
  }
  # Omitted, NULL, explicit none and the empty chain normalize to one no-op plan.
  omitted <- ledgr:::ledgr_risk_plan_json()
  for (form in list(NULL, ledgr_risk_none(), ledgr_risk_chain())) {
    testthat::expect_identical(ledgr:::ledgr_risk_plan_json(form), omitted)
  }
  testthat::expect_identical(hash(NULL), hash(ledgr_risk_none()))
})

testthat::test_that("a risk plan's JSON rebuilds the same public risk object and is a plain serializable value", {
  ledgr_test_claim("LCL-1303", block = "LTB-1303", rule = "contract-execution-target-risk", kind = "invariant")
  risk <- ledgr_risk_chain(ledgr_risk_long_only(), ledgr_risk_max_weight(ledgr_param("max_weight")))
  json <- ledgr:::ledgr_risk_plan_json(risk)
  reconstructed <- ledgr:::ledgr_risk_plan_reconstruct(json)
  testthat::expect_s3_class(reconstructed, "ledgr_risk_model")
  testthat::expect_identical(ledgr:::ledgr_risk_plan_json(reconstructed), json)
  testthat::expect_identical(ledgr:::ledgr_risk_chain_hash(reconstructed), ledgr:::ledgr_risk_chain_hash(risk))
  max_weight_arg <- ledgr:::ledgr_json_read_nested(json)$steps[[2]]$args$max_weight
  testthat::expect_identical(max_weight_arg$kind, "param_ref")
  testthat::expect_identical(max_weight_arg$name, "max_weight")
  payload <- ledgr:::ledgr_risk_plan_payload(ledgr_risk_chain(ledgr_risk_long_only(), ledgr_risk_max_weight(0.20)))
  testthat::expect_type(payload, "list")
  testthat::expect_null(attr(payload, "class"))
  testthat::expect_false(any(vapply(payload, is.function, logical(1))))
  testthat::expect_true(length(serialize(payload, NULL)) > 0)
})

testthat::test_that("a compiled risk plan binds its parameter once and refuses an absent one", {
  ledgr_test_claim("LCL-1304", block = "LTB-1304", rule = "contract-execution-target-risk", kind = "reference")
  risk_plan <- ledgr:::ledgr_risk_plan_compile(ledgr_risk_max_weight(ledgr_param("cap")), params = list(cap = 0.4))
  testthat::expect_s3_class(risk_plan, "ledgr_compiled_risk_plan")
  testthat::expect_identical(length(risk_plan$steps), 1L)
  testthat::expect_identical(risk_plan$steps[[1L]]$args$max_weight, 0.4)
  testthat::expect_error(
    ledgr:::ledgr_risk_plan_compile(ledgr_risk_max_weight(ledgr_param("missing_cap")), params = list()),
    class = "ledgr_risk_plan_parameter_missing"
  )
})
