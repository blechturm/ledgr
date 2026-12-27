# Collate scratch diagnostics from components.R, driver.R, baseline.R and local runs.
a <- commandArgs(TRUE)
out <- a[2]
read <- function(...) read.csv(file.path(a[1],...))
save <- function(name,x) write.csv(x,file.path(out,paste0(name,".csv")),row.names=FALSE)
load_many <- function(prefix,n) do.call(rbind,lapply(seq_len(n),function(i) read(paste0(prefix,i,".csv"))))
base <- load_many("base/base-",24)
drivers <- load_many("driver-",12)
current <- read("sample","components.csv")
stopifnot(nrow(base)==144L,all(base$threads==16L),nrow(drivers)==48L,
          nrow(current)==12L*3L*19L,all(current$threads==24L))
save("baseline",base)
save("drivers",drivers)
save("components",current)
for (s in c("answers","local")) save(s,read("first",paste0(s,".csv")))
for (s in c("driver_cases","counts","jitter")) save(s,read(paste0(s,".csv")))
print(aggregate(ms~name,base,function(v)quantile(v,c(.1,.5,.9))))
print(aggregate(ms~mode+first,transform(drivers,first=j==1),median))
print(aggregate(ms~item+mode,read("first/local.csv"),median))
