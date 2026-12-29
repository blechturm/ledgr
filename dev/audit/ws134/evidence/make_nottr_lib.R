# Builds E:/ledgr-tmp/ws134/lib-nottr: a library of directory junctions to
# every package in the user library except TTR (and ledgr, which comes from
# the WS134 install library). A library path list made of the WS134 install
# library, this one and R's base library cannot see TTR.

user <- Sys.getenv("R_LIBS_USER")
dest <- "E:/ledgr-tmp/ws134/lib-nottr"
if (file.exists(dest)) stop("Already exists: ", dest)
dir.create(dest, recursive = TRUE)
pkgs <- list.dirs(user, recursive = FALSE, full.names = FALSE)
pkgs <- pkgs[!pkgs %in% c("TTR", "ledgr") & !startsWith(pkgs, "00LOCK")]
ok <- Sys.junction(file.path(user, pkgs), file.path(dest, pkgs))
stopifnot(all(ok))
cat(length(pkgs), "junctions; TTR present:", dir.exists(file.path(dest, "TTR")), "\n")
