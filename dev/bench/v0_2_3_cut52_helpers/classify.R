# Rscript --vanilla classify.R <base.csv> <current.csv> <changed.csv> [historical.csv]
args <- commandArgs(TRUE)
old <- read.csv(args[1])
new <- read.csv(args[2])
stopifnot(nrow(old)==588L,identical(old[1:4],new[1:4]),all(new$tier %in% paste0("tier_",1:3)))
i <- old$tier!="tier_3" & new$tier=="tier_3"
delta <- new[i,1:4]
delta$before <- old$tier[i]
delta$symbol <- sub(" .*","",new$reason[i])
hazards <- c("seen","saved","calls","called","frames","excluded","setdiff","captured_threshold")
delta$class <- ifelse(delta$symbol %in% hazards,"hazard",NA_character_)
strings <- grepl("dynamic lookup in sapply",new$reason[i],fixed=TRUE)
delta$symbol[strings] <- "sapply"
delta$class[strings] <- "documented limit"
if (length(args)==4L) {
  historical <- read.csv(args[4])
  ambient <- grepl("Direct workspace or option access: getOption",new$reason[i],fixed=TRUE)
  delta$symbol[ambient] <- "getOption"
  delta$class[ambient] <- "hazard"
  key <- function(x) paste(x$file,x$line,x$column)
  prior <- match(key(historical),key(delta))
  stopifnot(nrow(historical)==41L,!anyNA(prior),sum(ambient)==8L,sum(ambient[prior])==1L,
            all(historical$class==delta$class[prior]), all(ambient[-prior]),
            all(historical$symbol==delta$symbol[prior] | ambient[prior]))
} else stopifnot(sum(i)==41L)
stopifnot(!anyNA(delta$class), !any(old$tier=="tier_3" & new$tier!="tier_3"))
print(table(delta$class,delta$symbol))
write.csv(delta,args[3],row.names=FALSE)
