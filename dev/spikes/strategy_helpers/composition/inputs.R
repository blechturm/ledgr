# Control written from the standalone trade rule, before generating any source.
inline_clash <- function(ctx, params) {
  target <- min(4, params$goal)
  held <- ctx$hold()
  held[1] <- held[1] + min(2, max(-2, target - held[1]))
  held
}
clash <- function(ctx, params) {
  limit_step <- function(x) min(4, x)
  move_book(ctx, limit_step(params$goal))
}
inline_plain <- function(ctx, params) {
  held <- ctx$hold()
  held[1] <- held[1] + min(2, max(-2, params$goal - held[1]))
  held
}
plain <- function(ctx, params) {
  move_book(ctx, params$goal)
}

# Separate, handwritten edits. The script copy below is changed independently.
edited_clash <- function(ctx, params) {
  target <- min(4, params$goal)
  held <- ctx$hold()
  held[1] <- held[1] + min(1, max(-2, target - held[1]))
  held
}
edited_plain <- function(ctx, params) {
  held <- ctx$hold()
  held[1] <- held[1] + min(1, max(-2, params$goal - held[1]))
  held
}

# Explicitly select only the transition pair in the existing research script.
definitions <- function(path) {
  e <- new.env(parent = baseenv())
  sys.source(path, envir = e, keep.source = FALSE)
  nm <- c("limit_step", "move_book")
  stopifnot(!any(rlang::env_binding_are_active(e, nm)), !any(rlang::env_binding_are_lazy(e, nm)))
  mget(nm, e, inherits = FALSE)
}

# Fixture-specific. No inference about arbitrary R.
qualify <- function(pair) {
  for (f in pair) {
    e <- environment(f)
    stopifnot(identical(parent.env(e), baseenv()))
    free <- codetools::findGlobals(f, merge = FALSE)
    stopifnot(!length(free$variables), !length(attributes(f)))
    for (nm in free$functions) {
      if (nm %in% names(pair)) {
        stopifnot(!rlang::env_binding_are_active(e, nm), !rlang::env_binding_are_lazy(e, nm),
                  identical(e[[nm]], pair[[nm]]))
      } else {
        stopifnot(!exists(nm, e, inherits = FALSE), is.function(getExportedValue("base", nm)))
      }
    }
    text <- ledgr:::ledgr_deparse_one(f)
    expr <- parse(text = text, keep.source = FALSE)[[1]]
    stopifnot(identical(expr[[2]], formals(f)), identical(expr[[3]], body(f)))
  }
  invisible(pair)
}

make_forms <- function(script, gut) {
  first <- qualify(definitions(script))
  lines <- readLines(script)
  lines[1:2] <- sub("min(2,", "min(1,", lines[1:2], fixed = TRUE)
  writeLines(lines, script)
  second <- qualify(definitions(script))
  stopifnot(!identical(body(first$limit_step), body(second$limit_step)),
            identical(body(first$move_book), body(second$move_book)))
  pairs <- list(base = first, edit = second)
  hand <- list(base = list(clash = inline_clash, plain = inline_plain),
               edit = list(clash = edited_clash, plain = edited_plain))
  callers <- list(clash = clash, plain = plain)
  forms <- list()
  for (v in names(pairs)) for (who in names(callers)) {
    id <- paste(v, who, sep = "-")
    forms[[paste0(id, "-hand")]] <- hand[[v]][[who]]
    damaged <- gut && id == "base-clash"
    f <- compose(callers[[who]], pairs[[v]], damaged)
    stopifnot(identical(ledgr:::ledgr_deparse_one(f),
                        ledgr:::ledgr_deparse_one(compose(callers[[who]], pairs[[v]], damaged))))
    forms[[paste0(id, "-composed")]] <- f
  }
  forms
}
