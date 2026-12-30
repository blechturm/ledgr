# Usage: declare.R dependency-lib registry git-dir base candidate output command power-plan affinity
# Capture before the runner, using the same R, toolchain and dependency library.
a <- commandArgs(TRUE)
stopifnot(length(a) == 9L, all(nzchar(a)), !file.exists(a[[6L]]))
lib <- normalizePath(a[[1L]], winslash = '/', mustWork = TRUE)
.libPaths(c(lib, .libPaths()))
run <- function(cmd, args) {
  out <- system2(cmd, args, stdout = TRUE, stderr = TRUE)
  stopifnot(is.null(attr(out, 'status')))
  out
}
config <- vapply(c('CC', 'CFLAGS', 'CXX', 'CXXFLAGS'), function(key)
  paste(run(file.path(R.home('bin'), 'R'), c('CMD', 'config', key)), collapse = '\n'), '')
compiler <- system(paste(config[['CC']], '--version'), intern = TRUE, ignore.stderr = TRUE)
stopifnot(is.null(attr(compiler, 'status')), length(compiler) > 0L)
git <- function(...) run('git', c(shQuote(paste0('--git-dir=', a[[3L]])), ...))
x <- c(R_version = R.version.string, compiler_version = compiler[[1L]],
  stats::setNames(config, paste0('R_config.', names(config))))
pkgs <- utils::installed.packages(lib.loc = lib, noCache = TRUE)
x <- c(x, stats::setNames(pkgs[, 'Version'], paste0('package.', pkgs[, 'Package'])))
x <- c(x, registry_sha256 = digest::digest(file = a[[2L]], algo = 'sha256'))
registry <- utils::read.csv(a[[2L]], colClasses = 'character', stringsAsFactors = FALSE)
stopifnot('path' %in% names(registry), nrow(registry) > 0L, !anyNA(registry$path))
stores <- unique(registry$path)
info <- file.info(stores)
stopifnot(all(!is.na(info$size)), all(!info$isdir))
for (i in seq_along(stores)) {
  values <- c(path = stores[[i]], size = as.character(info$size[[i]]),
    mtime_utc = format(info$mtime[[i]], '%Y-%m-%dT%H:%M:%OS6Z', tz = 'UTC'))
  x <- c(x, stats::setNames(values, paste0('store.', i, '.', names(values))))
}
for (i in 1:2) {
  arm <- c('base', 'candidate')[[i]]
  commit <- git('rev-parse', '--verify', shQuote(paste0(a[[i + 3L]], '^{commit}')))
  x <- c(x, stats::setNames(commit, paste0(arm, '.commit')))
  for (path in c('R', 'src', 'inst', 'DESCRIPTION', 'NAMESPACE', '.Rbuildignore'))
    x <- c(x, stats::setNames(git('rev-parse', shQuote(paste0(commit, ':', path))), paste0(arm, '.', path)))
}
x <- c(x, host = unname(Sys.info()[['nodename']]), power_plan = a[[8L]],
  affinity = a[[9L]], command = a[[7L]])
utils::write.csv(data.frame(name = names(x), value = unname(x)), a[[6L]],
  row.names = FALSE, fileEncoding = 'UTF-8')
cat(a[[6L]], '\n', sep = '')
