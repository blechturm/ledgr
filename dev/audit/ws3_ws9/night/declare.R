# Usage: declare.R dependency-lib registry git-dir base candidate output power-plan affinity label out
a <- commandArgs(TRUE); command <- Sys.getenv('LEDGR_DECLARE_COMMAND')
stopifnot(length(a) == 10L, all(nzchar(a)), nzchar(command), !file.exists(a[[6L]]))
if (!file.exists(a[[2L]])) stop('Missing registry: ', a[[2L]], call. = FALSE)
registry <- utils::read.csv(a[[2L]], colClasses = 'character')
stopifnot('path' %in% names(registry), nrow(registry) > 0L, all(nzchar(registry$path)), !anyNA(registry$path))
stores <- unique(registry$path); info <- file.info(stores)
bad <- is.na(info$size) | info$isdir
if (any(bad)) stop('Missing store file: ', paste(stores[bad], collapse = ', '), call. = FALSE)
allowed <- stats::setNames(normalizePath(c(a[[1L]], .Library), winslash = '/', mustWork = TRUE), c('supplied', 'R_library'))
.libPaths(unname(allowed), include.site = FALSE)
run <- function(cmd, args) {
  out <- system2(cmd, args, stdout = TRUE, stderr = TRUE)
  stopifnot(is.null(attr(out, 'status')))
  out }
git <- function(...) run('git', c(shQuote(paste0('--git-dir=', a[[3L]])), ...))
config <- vapply(c('CC', 'CFLAGS', 'CXX', 'CXXFLAGS'), function(key)
  paste(run(file.path(R.home('bin'), 'R'), c('CMD', 'config', key)), collapse = '\n'), '')
compiler <- system(paste(config[['CC']], '--version'), intern = TRUE, ignore.stderr = TRUE)
stopifnot(is.null(attr(compiler, 'status')), length(compiler) > 0L)
x <- c(R_version = R.version.string, compiler_version = paste(compiler, collapse = '\n'),
  stats::setNames(config, paste0('R_config.', names(config))))
pkgs <- utils::installed.packages(lib.loc = allowed[['supplied']], noCache = TRUE)
x <- c(x, stats::setNames(pkgs[, 'Version'], paste0('package.', pkgs[, 'Package'])))
tc <- textConnection(git('show', shQuote(paste0(a[[4L]], ':DESCRIPTION'))))
imports <- read.dcf(tc)[1L, 'Imports']; close(tc)
imports <- trimws(sub('\\s*\\(.*', '', strsplit(imports, ',')[[1L]]))
required <- unique(c(imports, 'ps'))
origin <- vapply(required, function(p) {
  if (!length(find.package(p, lib.loc = allowed, quiet = TRUE))) stop('Missing import in supplied or R library: ', p, call. = FALSE)
  ns <- loadNamespace(p, lib.loc = unname(allowed))
  path <- normalizePath(dirname(getNamespaceInfo(ns, 'path')), winslash = '/', mustWork = TRUE)
  source <- names(allowed)[match(tolower(path), tolower(allowed))]
  if (is.na(source)) stop('Import loaded from another library: ', p, call. = FALSE)
  source }, '')
con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ':memory:')
x <- c(x, duckdb_threads = as.character(DBI::dbGetQuery(con, "SELECT current_setting('threads') AS threads")$threads))
invisible(DBI::dbDisconnect(con, shutdown = TRUE))
ns <- sort(setdiff(loadedNamespaces(), 'base'))
x <- c(x, loaded.base = as.character(getRversion()), loaded_path.base = file.path(.Library, 'base'),
  stats::setNames(origin, paste0('import_library.', names(origin))),
  stats::setNames(vapply(ns, function(p) as.character(getNamespaceVersion(p)), ''), paste0('loaded.', ns)),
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
for (i in seq_along(stores)) {
  values <- c(path = stores[[i]], size = as.character(info$size[[i]]),
    mtime_utc = format(info$mtime[[i]], '%Y-%m-%dT%H:%M:%OS6Z', tz = 'UTC'))
  x <- c(x, stats::setNames(values, paste0('store.', i, '.', names(values)))) }
for (i in 1:2) {
  arm <- c('base', 'candidate')[[i]]
  commit <- git('rev-parse', '--verify', shQuote(paste0(a[[i + 3L]], '^{commit}')))
  x <- c(x, stats::setNames(commit, paste0(arm, '.commit')))
  for (path in c('R', 'src', 'inst', 'DESCRIPTION', 'NAMESPACE', '.Rbuildignore'))
    x <- c(x, stats::setNames(git('rev-parse', shQuote(paste0(commit, ':', path))), paste0(arm, '.', path)))
  attrs <- grep('[\t/]\\.gitattributes$', git('-c', 'core.quotePath=false', 'ls-tree', '-r', commit), value = TRUE)
  if (!length(attrs)) attrs <- 'absent'
  x <- c(x, stats::setNames(attrs, paste0(arm, '.gitattributes.', seq_along(attrs))))
}
attr <- git('rev-parse', '--git-path', 'info/attributes')
x <- c(x, info_attributes_path = attr, info_attributes_exists = as.character(file.exists(attr)),
  info_attributes_sha256 = if (file.exists(attr)) sha(attr) else 'absent')
git_value <- function(...) suppressWarnings(system2('git',
  c(shQuote(paste0('--git-dir=', a[[3L]])), ...), stdout = TRUE, stderr = FALSE))
global <- git_value('config', '--path', '--get', 'core.attributesFile')
if (!length(global)) global <- file.path(Sys.getenv('XDG_CONFIG_HOME', unset = path.expand('~/.config')), 'git', 'attributes')
system <- git_value('var', 'GIT_ATTR_SYSTEM')
if (!length(system)) system <- file.path(run('git', '--exec-path'), '..', '..', 'etc', 'gitattributes')
for (kind in c('global', 'system')) {
  path <- get(kind)
  values <- c(path = path, exists = file.exists(path), sha256 = if (file.exists(path)) sha(path) else 'absent')
  x <- c(x, stats::setNames(values, paste0(kind, '_attributes_', names(values))))
}
previous <- list.files(a[[10L]], pattern = '^attempt-[0-9]+$')
number <- max(c(0L, as.integer(sub('^attempt-', '', previous)))) + 1L
x <- c(x, host = unname(Sys.info()[['nodename']]), power_plan = a[[7L]], affinity = a[[8L]], command = command,
  label = a[[9L]], out = a[[10L]], attempt = normalizePath(file.path(a[[10L]], paste0('attempt-', number)), winslash = '/', mustWork = FALSE))
utils::write.csv(data.frame(name = names(x), value = unname(x)), a[[6L]], row.names = FALSE, fileEncoding = 'UTF-8'); cat(a[[6L]], '\n', sep = '')
