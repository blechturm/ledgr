# Compare logical work and detect wrong observations without treating clocks as gates.
here <- dirname(normalizePath(sub("^--file=","",grep("^--file=",commandArgs(),value=TRUE))))
expected <- read.csv(file.path(here,"evidence","links.csv"))
x <- read.csv(commandArgs(TRUE)[1])
stopifnot(identical(names(x),names(expected)),identical(x[1:4],expected[1:4]),
          identical(is.na(x),is.na(expected)),all(x$bytes>0L),all(as.matrix(x[-(1:4)])>=0,na.rm=TRUE))
print(data.frame(x[1:4],byte_delta=x$bytes-expected$bytes))
