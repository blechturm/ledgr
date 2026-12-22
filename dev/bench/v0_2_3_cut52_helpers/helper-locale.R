# WS89. Run in two fresh sessions, native UTF-8 and C (LC_ALL).
library(ledgr)
x <- eval(parse(text = 'function(x) "caf\\u00e9"', keep.source = FALSE))
root <- function(ctx, params) label_fn(1)
stopifnot(ledgr_strategy_preflight(root, list(label_fn = function(x) "cafe"))$allowed)
result <- tryCatch(ledgr_strategy_preflight(root, list(label_fn = x)), error = identity)
utf8 <- l10n_info()[["UTF-8"]]
if (utf8) stopifnot(result$allowed) else stopifnot(inherits(result,"ledgr_strategy_encoding_unsupported"))
signature <- ledgr:::ledgr_static_function_signature(x)
cat(utf8, paste(as.integer(charToRaw(enc2utf8(signature$body))),collapse = ","), "\n")
cat(ledgr:::ledgr_function_fingerprint(x,include_captures=FALSE,label="locale"),"\n")
