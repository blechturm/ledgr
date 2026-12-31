# Usage: declare.R dependency-lib registry checkout base candidate output power-plan affinity label out precheck|window [precheck.csv]
a <- commandArgs(TRUE); command <- Sys.getenv('LEDGR_DECLARE_COMMAND')
stopifnot(length(a) %in% 11:12, all(nzchar(a)), nzchar(command), !file.exists(a[[6L]]))
mode <- match.arg(a[[11L]], c('precheck', 'window'))
stopifnot(a[[11L]] == mode, length(a) == if (mode == 'window') 12L else 11L)
if (!file.exists(a[[2L]])) stop('Missing registry: ', a[[2L]], call. = FALSE)
registry <- utils::read.csv(a[[2L]], colClasses = 'character')
stopifnot('path' %in% names(registry), nrow(registry) > 0L, all(nzchar(registry$path)), !anyNA(registry$path))
stores <- unique(registry$path); info <- file.info(stores); bad <- is.na(info$size) | info$isdir
if (any(bad)) stop('Missing store file: ', paste(stores[bad], collapse = ', '), call. = FALSE)
allowed <- stats::setNames(normalizePath(c(a[[1L]], .Library), winslash = '/', mustWork = TRUE), c('supplied', 'R_library'))
.libPaths(unname(allowed), include.site = FALSE)
run <- function(cmd, args, ok = 0L) {
  result <- suppressWarnings(system2(cmd, args, stdout = TRUE, stderr = FALSE))
  stopifnot(is.null(attr(result, 'status')) || attr(result, 'status') %in% ok)
  result }
repo <- normalizePath(a[[3L]], winslash = '/', mustWork = TRUE)
git_exe <- normalizePath(Sys.which('git'), winslash = '/', mustWork = TRUE)
git <- function(..., ok = 0L) run(git_exe, c('-C', shQuote(repo), ...), ok)
config <- vapply(c('CC', 'CFLAGS', 'CXX', 'CXXFLAGS'), function(key)
  paste(run(file.path(R.home('bin'), 'R'), c('CMD', 'config', key)), collapse = '\n'), '')
compiler <- system(paste(config[['CC']], '--version'), intern = TRUE, ignore.stderr = TRUE)
stopifnot(is.null(attr(compiler, 'status')), length(compiler) > 0L)
x <- c(R_version = R.version.string, compiler_version = paste(compiler, collapse = '\n'),
  stats::setNames(config, paste0('R_config.', names(config))))
pkgs <- utils::installed.packages(lib.loc = allowed[['supplied']], noCache = TRUE)
x <- c(x, stats::setNames(pkgs[, 'Version'], paste0('package.', pkgs[, 'Package'])))
imports <- read.dcf(textConnection(git('show', shQuote(paste0(a[[4L]], ':DESCRIPTION')))))[1L, 'Imports']
imports <- trimws(sub('\\s*\\(.*', '', strsplit(imports, ',')[[1L]]))
required <- unique(c(imports, 'ps'))
origin <- vapply(required, function(p) {
  copies <- file.path(allowed, p, 'DESCRIPTION')
  versions <- vapply(copies[file.exists(copies)], function(f) read.dcf(f, fields = 'Version')[1L, 1L], '')
  if (!length(versions)) stop('Missing import in supplied or R library: ', p, call. = FALSE)
  if (length(unique(versions)) > 1L) stop('Conflicting import versions: ', p, ' (', paste(versions, collapse = ' versus '), ')', call. = FALSE)
  ns <- loadNamespace(p, lib.loc = unname(allowed))
  path <- normalizePath(dirname(getNamespaceInfo(ns, 'path')), winslash = '/', mustWork = TRUE)
  source <- names(allowed)[match(tolower(path), tolower(allowed))]
  if (is.na(source)) stop('Import loaded from another library: ', p, call. = FALSE)
  source }, '')
con <- DBI::dbConnect(duckdb::duckdb(), dbdir = ':memory:')
threads <- DBI::dbGetQuery(con, "SELECT current_setting('threads') AS threads")$threads; invisible(DBI::dbDisconnect(con, shutdown = TRUE))
ns <- sort(setdiff(loadedNamespaces(), 'base'))
x <- c(x, duckdb_threads = threads, loaded.base = as.character(getRversion()), loaded_path.base = file.path(.Library, 'base'),
  stats::setNames(origin, paste0('import_library.', names(origin))),
  stats::setNames(vapply(ns, function(p) as.character(getNamespaceVersion(p)), ''), paste0('loaded.', ns)),
  stats::setNames(vapply(ns, function(p) getNamespaceInfo(asNamespace(p), 'path'), ''), paste0('loaded_path.', ns)))
env <- c('OMP_NUM_THREADS', 'OPENBLAS_NUM_THREADS', 'MKL_NUM_THREADS', 'LEDGR_INTERNAL_DEBUG')
x <- c(x, stats::setNames(Sys.getenv(env, unset = '<unset>'), paste0('environment.', env)))
sha <- function(p) digest::digest(file = p, algo = 'sha256')
files <- unique(c(Sys.getenv('R_MAKEVARS_USER'), path.expand(paste0('~/.R/',
  c('Makevars', 'Makevars.win', 'Makevars.win64', paste0('Makevars-', R.version$platform))))))
for (i in which(nzchar(files))) x <- c(x, stats::setNames(c(files[[i]], as.character(file.exists(files[[i]])),
  if (file.exists(files[[i]])) sha(files[[i]]) else 'absent'), paste0('Makevars.', i, c('.path', '.exists', '.sha256'))))
x <- c(x, R_MAKEVARS_USER = Sys.getenv('R_MAKEVARS_USER', unset = '<unset>'), registry_sha256 = sha(a[[2L]]))
x <- c(x, stats::setNames(c(stores, as.character(info$size), format(info$mtime, '%Y-%m-%dT%H:%M:%OS6Z', tz = 'UTC')),
  paste0('store.', rep(seq_along(stores), 3L), rep(c('.path', '.size', '.mtime_utc'), each = length(stores)))))
git_start <- length(x) + 1L
x <- c(x, git_checkout = repo, git_executable = git_exe, git_version = run(git_exe, '--version'))
for (i in 1:2) {
  arm <- c('base', 'candidate')[[i]]
  commit <- git('rev-parse', '--verify', shQuote(paste0(a[[i + 3L]], '^{commit}')))
  x <- c(x, stats::setNames(commit, paste0(arm, '.commit')))
  for (path in c('R', 'src', 'inst', 'DESCRIPTION', 'NAMESPACE', '.Rbuildignore'))
    x <- c(x, stats::setNames(git('rev-parse', shQuote(paste0(commit, ':', path))), paste0(arm, '.', path)))
  if (mode == 'precheck') {
    zip <- tempfile(fileext = '.zip'); invisible(git('archive', '--format=zip', '-o', shQuote(zip), commit))
    members <- utils::unzip(zip, list = TRUE)$Name; unlink(zip)
    members <- members[!endsWith(members, '/')]
    tree <- git('-c', 'core.quotePath=false', 'ls-tree', '-r', '--name-only', commit)
    dropped <- setdiff(tree, members); added <- setdiff(members, tree)
    if (length(c(dropped, added))) stop(arm, ' archive paths differ. Missing: ', paste(dropped, collapse = ', '),
      '. Extra: ', paste(added, collapse = ', '), call. = FALSE)
    markers <- git('grep', '-a', '-F', '-l', '-e', shQuote('$Format:'), commit, '--', ok = 1L)
    rules <- git('grep', '-a', '-F', '-n', '-e', 'export-subst', commit, '--', shQuote(':(glob)**/.gitattributes'), ok = 1L)
    x <- c(x, stats::setNames(c(length(tree), length(members), length(markers) > 0L, if (length(rules)) paste(rules, collapse = '\n') else 'none'),
      paste0(arm, c('.tree_files', '.archive_files', '.export_subst_marker', '.export_subst_rules'))))
  }
  attrs <- grep('[\t/]\\.gitattributes$', git('-c', 'core.quotePath=false', 'ls-tree', '-r', commit), value = TRUE)
  if (!length(attrs)) attrs <- 'absent'
  x <- c(x, stats::setNames(attrs, paste0(arm, '.gitattributes.', seq_along(attrs))))
}
global <- git('config', '--path', '--get', 'core.attributesFile', ok = 1L)
if (!length(global)) global <- file.path(Sys.getenv('XDG_CONFIG_HOME', unset = path.expand('~/.config')), 'git', 'attributes')
system <- git('var', 'GIT_ATTR_SYSTEM', ok = 129L)
paths <- c(info = git('rev-parse', '--path-format=absolute', '--git-path', 'info/attributes'), global = global,
  system = if (length(system)) system else 'unreported_by_git')
for (kind in names(paths)) {
  path <- paths[[kind]]; present <- file.exists(path)
  rules <- if (present) grep('export-subst', readLines(path, warn = FALSE), fixed = TRUE, value = TRUE)
  values <- c(path = path, exists = present, sha256 = if (present) sha(path) else 'absent',
    export_subst = if (length(rules)) paste(rules, collapse = '\n') else 'none')
  x <- c(x, stats::setNames(values, paste0(kind, '_attributes_', names(values))))
}
if (mode == 'window') {
  prior <- utils::read.csv(a[[12L]], colClasses = 'character', na.strings = character(), fileEncoding = 'UTF-8')
  stopifnot(!anyDuplicated(prior$name))
  proof <- stats::setNames(prior$value, prior$name)
  stopifnot(identical(proof[['mode']], 'precheck'))
  inputs <- x[git_start:length(x)]
  if (!identical(proof[names(inputs)], inputs) ||
      !setequal(grep('[.]gitattributes[.]', names(proof), value = TRUE),
                grep('[.]gitattributes[.]', names(inputs), value = TRUE)))
    stop('Git inputs changed since export precheck.', call. = FALSE)
  for (arm in c('base', 'candidate')) {
    counts <- proof[paste0(arm, c('.tree_files', '.archive_files'))]
    stopifnot(!anyNA(counts), counts[[1L]] == counts[[2L]])
  }
  x <- c(x, export_precheck_sha256 = sha(a[[12L]]))
}
previous <- list.files(a[[10L]], pattern = '^attempt-[0-9]+$'); number <- max(c(0L, as.integer(sub('^attempt-', '', previous)))) + 1L
x <- c(x, mode = mode, host = unname(Sys.info()[['nodename']]), power_plan = a[[7L]], affinity = a[[8L]], command = command,
  cli_label = a[[9L]], out = a[[10L]], out_basename = basename(a[[10L]]), attempt = normalizePath(file.path(a[[10L]], paste0('attempt-', number)), winslash = '/', mustWork = FALSE))
utils::write.csv(data.frame(name = names(x), value = unname(x)), a[[6L]], row.names = FALSE, fileEncoding = 'UTF-8'); cat(a[[6L]], '\n', sep = '')
