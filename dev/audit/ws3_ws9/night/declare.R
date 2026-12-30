# Usage: declare.R dependency-lib registry git-dir base candidate output command power-plan affinity label out
# Capture before the runner, in the same environment; the owner keeps the label directory exclusive.
a <- commandArgs(TRUE)
stopifnot(length(a) == 11L, all(nzchar(a)), !file.exists(a[[6L]]))
lib <- normalizePath(a[[1L]], winslash = '/', mustWork = TRUE)
.libPaths(c(lib, .libPaths()))
run <- function(cmd, args) {
  out <- system2(cmd, args, stdout = TRUE, stderr = TRUE)
  stopifnot(is.null(attr(out, 'status')))
  out
}
git <- function(...) run('git', c(shQuote(paste0('--git-dir=', a[[3L]])), ...))
config <- vapply(c('CC', 'CFLAGS', 'CXX', 'CXXFLAGS'), function(key)
  paste(run(file.path(R.home('bin'), 'R'), c('CMD', 'config', key)), collapse = '\n'), '')
compiler <- system(paste(config[['CC']], '--version'), intern = TRUE, ignore.stderr = TRUE)
stopifnot(is.null(attr(compiler, 'status')), length(compiler) > 0L)
x <- c(R_version = R.version.string, compiler_version = paste(compiler, collapse = '\n'),
  stats::setNames(config, paste0('R_config.', names(config))))
pkgs <- utils::installed.packages(lib.loc = lib, noCache = TRUE)
x <- c(x, stats::setNames(pkgs[, 'Version'], paste0('package.', pkgs[, 'Package'])))
tc <- textConnection(git('show', shQuote(paste0(a[[4L]], ':DESCRIPTION'))))
imports <- read.dcf(tc)[1L, 'Imports']; close(tc)
imports <- trimws(sub('\\s*\\(.*', '', strsplit(imports, ',')[[1L]]))
invisible(lapply(unique(c(imports, 'ps')), function(p) loadNamespace(p, lib.loc = .libPaths())))
con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ':memory:')
x <- c(x, duckdb_threads = as.character(DBI::dbGetQuery(con, "SELECT current_setting('threads') AS threads")$threads))
invisible(DBI::dbDisconnect(con, shutdown = TRUE))
ns <- sort(loadedNamespaces())
x <- c(x, stats::setNames(vapply(ns, function(p) as.character(getNamespaceVersion(p)), ''), paste0('loaded.', ns)),
  stats::setNames(vapply(ns, function(p) getNamespaceInfo(asNamespace(p), 'path'), ''), paste0('loaded_path.', ns)))
env <- c('OMP_NUM_THREADS', 'OPENBLAS_NUM_THREADS', 'MKL_NUM_THREADS', 'LEDGR_INTERNAL_DEBUG')
x <- c(x, stats::setNames(Sys.getenv(env, unset = '<unset>'), paste0('environment.', env)))
sha <- function(p) digest::digest(file = p, algo = 'sha256')
files <- unique(c(Sys.getenv('R_MAKEVARS_USER'), path.expand(paste0('~/.R/',
  c('Makevars', 'Makevars.win', 'Makevars.win64', paste0('Makevars-', R.version$platform))))))
files <- files[nzchar(files)]
for (i in seq_along(files)) x <- c(x, stats::setNames(c(files[[i]], as.character(file.exists(files[[i]])),
  if (file.exists(files[[i]])) sha(files[[i]]) else 'absent'), paste0('Makevars.', i, c('.path', '.exists', '.sha256'))))
x <- c(x, R_MAKEVARS_USER = Sys.getenv('R_MAKEVARS_USER', unset = '<unset>'), registry_sha256 = sha(a[[2L]]))
registry <- utils::read.csv(a[[2L]], colClasses = 'character', stringsAsFactors = FALSE)
stopifnot('path' %in% names(registry), nrow(registry) > 0L, !anyNA(registry$path))
stores <- unique(registry$path); info <- file.info(stores)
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
  attr <- git('ls-tree', commit, '--', '.gitattributes')
  x <- c(x, stats::setNames(if (length(attr)) strsplit(attr, '[ \t]+')[[1L]][[3L]] else 'absent', paste0(arm, '.gitattributes')))
}
attr <- git('rev-parse', '--git-path', 'info/attributes')
x <- c(x, info_attributes_path = attr, info_attributes_exists = as.character(file.exists(attr)),
  info_attributes_sha256 = if (file.exists(attr)) sha(attr) else 'absent')
previous <- list.files(a[[11L]], pattern = '^attempt-[0-9]+$')
number <- if (length(previous)) max(as.integer(sub('^attempt-', '', previous))) + 1L else 1L
x <- c(x, host = unname(Sys.info()[['nodename']]), power_plan = a[[8L]], affinity = a[[9L]], command = a[[7L]],
  label = a[[10L]], out = a[[11L]], attempt = normalizePath(file.path(a[[11L]], paste0('attempt-', number)), winslash = '/', mustWork = FALSE))
utils::write.csv(data.frame(name = names(x), value = unname(x)), a[[6L]], row.names = FALSE, fileEncoding = 'UTF-8')
cat(a[[6L]], '\n', sep = '')
