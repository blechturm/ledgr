#!/bin/sh
# Final correctness batch on the patched build (C1, b2949cae or later):
# 1. git archive of the given commit -> arch3; R CMD INSTALL into cut28-lib-final2
# 2. LTB-0570 red on cut28-lib-final (aeeb87d7), green on cut28-lib-final2
# 3. full suite, debug 0 and 1 in parallel, on cut28-lib-final2
# 4. R CMD build (vignettes built) and check --no-manual from arch3
#   sh final2_driver.sh <commit>
C=$1
cd C:/Users/maxth/ledgr-wt/cut28-scratch   # neutral working directory: never a ledgr source tree (workers would load_all it)
S=C:/Users/maxth/ledgr-wt/cut28-scratch
W=C:/Users/maxth/ledgr-wt/cut28-switch
L=C:/Users/maxth/ledgr-wt/cut28-lib-final2
RX="C:/Program Files/R/R-4.6.1/bin/x64/R.exe"
export QUARTO_PATH="C:/Program Files/RStudio/resources/app/bin/quarto/bin/quarto.exe"
mkdir -p $S/arch3 $L $S/check6
git -C $W archive $C | tar -x -C $S/arch3
echo "archive $C: $(ls $S/arch3 | wc -l) entries"
"$RX" CMD INSTALL --no-multiarch --library=$L $S/arch3 > $S/final2_install.log 2>&1
echo "install exit $?"
tail -2 $S/final2_install.log
Rscript -e "cat(as.character(packageDescription('ledgr', lib.loc = '$L')\$Version), '\n')"

# 2. LTB-0570 red/green
for lib in C:/Users/maxth/ledgr-wt/cut28-lib-final $L; do
  LEDGR_INTERNAL_DEBUG=0 Rscript $S/run_file.R $lib $S/ltb0570_$(basename $lib).csv $W/tests/testthat/test-hold-owner.R > $S/ltb0570_$(basename $lib).log 2>&1
  echo "LTB-0570 on $(basename $lib):"; grep -a "^mode\|FAIL" $S/ltb0570_$(basename $lib).log
done

# 3. suites in parallel (installed library, no load_all)
LEDGR_INTERNAL_DEBUG=0 Rscript $S/run_file.R $L $S/final2_d0.csv ALL > $S/final2_d0.log 2>&1 &
P0=$!
LEDGR_INTERNAL_DEBUG=1 Rscript $S/run_file.R $L $S/final2_d1.csv ALL > $S/final2_d1.log 2>&1 &
P1=$!
wait $P0; wait $P1
for d in 0 1; do grep -a "^mode\|  FAIL" $S/final2_d$d.log; done

# 4. build and check
cd $S/check6
"$RX" CMD build $S/arch3 > $S/check6_build.log 2>&1
echo "build exit $?"
tail -3 $S/check6_build.log
TB=$(ls $S/check6/ledgr_*.tar.gz | head -1)
R_LIBS=$L LEDGR_INTERNAL_DEBUG=0 "$RX" CMD check --no-manual --no-build-vignettes "$TB" > $S/check6_check.log 2>&1
grep -a "^Status\|WARNING\|ERROR\|NOTE" $S/check6_check.log | head -20
echo FINAL2_DONE
