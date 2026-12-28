# Rscript dev/audit/ws11b/challenge/check.R
script <- sub('^--file=', '', grep('^--file=', commandArgs(FALSE), value = TRUE))
evidence <- dirname(normalizePath(script, winslash = '/'))
control <- dirname(evidence)
repo <- normalizePath(file.path(evidence, '../../../..'), winslash = '/')
scratch <- 'E:/ledgr-tmp/ws11b/challenge2'
audit_lib <- 'E:/ledgr-tmp/ws11b/lib'
dir.create(scratch, recursive = TRUE, showWarnings = FALSE)
work <- tempfile('check-', tmpdir = scratch)
tmp <- file.path(work, 'tmp')
promotion <- file.path(work, 'promotion')
dir.create(tmp, recursive = TRUE)
dir.create(promotion)
Sys.setenv(TMPDIR = tmp, TMP = tmp, TEMP = tmp, LC_ALL = 'English_United States.utf8',
           LEDGR_INTERNAL_DEBUG = '1')
rscript <- file.path(R.home('bin'), if (.Platform$OS.type == 'windows') 'Rscript.exe' else 'Rscript')

invoke <- function(file, ...) {
  status <- system2(rscript, shQuote(c(file, ...)))
  if (status != 0L) stop('Probe failed: ', basename(file))
}
invoke(file.path(control, 'promotion_context/probe.R'), audit_lib, promotion, file.path(work, 'promotion-baseline.csv'))
invoke(file.path(evidence, 'promotion-scope.R'), file.path(promotion, 'store.duckdb'),
       file.path(work, 'scoped.duckdb'), file.path(work, 'promotion-scope.csv'))
invoke(file.path(evidence, 'folds.R'), work, file.path(work, 'folds.csv'))
invoke(file.path(evidence, 'presentation.R'), work, work)
invoke(file.path(evidence, 'surfaces.R'), work, file.path(work, 'surfaces.csv'))
invoke(file.path(control, 'boundary/indicator.R'), work, file.path(work, 'ttr.csv'), .libPaths()[[1L]])
invoke(file.path(control, 'navigation/recipes.R'), work, work)
recipe <- grep('^CHECK', readLines(file.path(work, 'recipes_output.txt'), encoding = 'UTF-8'), value = TRUE)
stopifnot(length(recipe) == 10L, all(endsWith(recipe, 'PASS')))

artifacts <- c('promotion-baseline.csv', 'promotion-scope.csv', 'folds.csv', 'display.csv',
               'display-example.txt', 'history.csv', 'surfaces.csv', 'ttr.csv')
for (artifact in artifacts) {
  status <- system2('git', c('diff', '--no-index', '--no-color', '--ignore-space-at-eol', '--',
                             shQuote(file.path(c(evidence, work), artifact))))
  if (status != 0L) stop('Evidence differs: ', artifact)
}

gitfile <- file.path(repo, '.git')
gitdir <- if (dir.exists(gitfile)) gitfile else sub('^gitdir: ', '', readLines(gitfile, n = 1L, warn = FALSE))
status <- system2('git', c('-c', shQuote(paste0('safe.directory=', repo)), '--no-optional-locks',
                           shQuote(paste0('--git-dir=', gitdir)), shQuote(paste0('--work-tree=', repo)),
                           'diff', '--exit-code', 'HEAD', '--',
                           'R', 'src', 'tests', 'NAMESPACE', 'DESCRIPTION', 'man', 'NEWS.md', 'vignettes', 'inst/design'))
if (status != 0L) stop('Package or design files differ from worktree HEAD.')
cat('Recorded evidence matches the rerun. Package and design files match worktree HEAD.\n')
