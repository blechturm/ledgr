# This file is part of the standard setup for testthat.
# It is recommended that you do not modify it.
#
# Where should you do additional test configuration?
# Learn more about the roles of various files in:
# * https://r-pkgs.org/testing-design.html#sec-tests-files-overview
# * https://testthat.r-lib.org/articles/special-files.html

library(testthat)
# The suite runs with ledgr's internal debug checks on unless the caller set
# LEDGR_INTERNAL_DEBUG; it must be set before ledgr loads.
if (!nzchar(Sys.getenv("LEDGR_INTERNAL_DEBUG"))) Sys.setenv(LEDGR_INTERNAL_DEBUG = "1")
library(ledgr)

test_check("ledgr")
