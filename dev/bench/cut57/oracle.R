# Hand fixtures, no ledgr, database, schema, production codec or live expectations.
args <- commandArgs(TRUE)
stopifnot(length(args)>0L)
hex <- function(x) paste0(sprintf("%02x",as.integer(x)),collapse="")
H <- function(x) digest::digest(x,algo="sha256",serialize=FALSE)
txt <- function(...) charToRaw(enc2utf8(paste0(...)))
one <- as.raw(1)
end <- as.raw(0)
biased <- function(x,n) {
  b <- rev(floor(as.numeric(x)/256^(0:(n-1)))%%256)
  b[1] <- bitwXor(as.integer(b[1]),128L)
  as.raw(b)
}
field <- function(x) {
  if(is.na(x))return(as.raw(2))
  p <- if(is.character(x)) c(as.raw(as.integer(txt(x))+1L),end) else
    if(is.logical(x))as.raw(x) else if(inherits(x,c("Date","POSIXct")))biased(x,8) else
    if(is.integer(x))biased(x,4) else {
      stopifnot(is.double(x),is.finite(x))
      b <- as.integer(writeBin(if(x==0)0 else x,raw(),endian="big"))
      if(x<0)b <- 255L-b else b[1] <- b[1]+128L
      as.raw(b)
    }
  c(one,p)
}
typed <- function(types,...) {
  a <- list(...)
  sig <- strsplit(types,"",fixed=TRUE)[[1]]
  stopifnot(length(a)==length(sig))
  nums <- numeric()
  for(i in seq_along(a)) {
    x <- a[[i]]
    stopifnot(length(x)==1L)
    if(!is.na(x))stopifnot(switch(sig[i],S=is.character(x),B=is.logical(x),I=is.integer(x),
      D=inherits(x,"Date"),T=inherits(x,"POSIXct"),N=is.double(x)&&!is.object(x)))
    if(sig[i]=="N")nums <- c(nums,if(is.na(x))NA_real_ else x)
  }
  mask <- if(length(nums)) {
    bits <- !is.na(nums)&nums==0&1/nums<0
    c(one,biased(sum(bits*2^(seq_along(bits)-1)),1))
  } else raw()
  c(one,do.call(c,lapply(a,field)),mask)
}
sections <- paste0("snapshot_",c("bars","equity_corporate_actions","fact_families","instruments",
  "lifetime","membership","membership_sets","observation_quarantine","session_overrides","sessions",
  "source_metadata","trading_status"))
section <- function(table,rows=list(),version=if(table=="snapshot_bars")5 else 6) {
  n <- length(rows)
  idx <- seq_len(ceiling(n/10000))-1L
  blocks <- vapply(idx,function(i){
    z <- rows[seq.int(i*10000+1,min(n,(i+1)*10000))]
    H(c(txt("LEDGR-R",version,"-BLOCK:",table,":",i,":",length(z),":"),one,do.call(c,z),end))
  },"")
  list(blocks=blocks,digest=H(txt("LEDGR-R",version,"-SECTION:",table,":",n,":",length(idx),":",
    paste0(blocks,collapse=""))))
}
manifest <- function(map,keys=sections) {
  pairs <- vapply(keys,function(t)paste0(t,":",section(t,map[[t]])$digest),"")
  txt(paste(pairs,collapse=":"))
}
root <- function(map) H(c(txt("LEDGR-SNAPSHOT"),writeBin(6L,raw(),endian="little"),manifest(map)))
before <- as.POSIXct(-1,origin="1970-01-01",tz="UTC")
bar <- typed("STNNNNN","A",before,1,2,.5,1,-0)
old <- section("snapshot_bars",list(bar))
stopifnot(hex(c(one,bar,end))==paste0("0101014200017fffffffffffffff01bff000000000000001c000000000000000",
  "01bfe000000000000001bff0000000000000018000000000000000019000"),
  old$digest=="faad9c503e9fcf6cc0751778373d0d7f36bec005146abae29e24b8bba6cd06d8",
  section("snapshot_fact_families",list(typed("SSIS","caf\u00e9","",1L,"{}")),5)$digest==
    "8c77e121b412deab1244fd94703193353a7842e2f0b00244b0ca50526c2a3caa")
nil <- NA_character_
instant <- as.POSIXct(0,origin="1970-01-01",tz="UTC")
civil <- rep(list(nil),8L)
# Empty sets are real headers. Clocks and source are distinct grouping inputs.
header <- function(id,when,src,key) do.call(typed,c(list("SSTTBDSSSDSSSSSSSS","U",id,when,when,TRUE),civil,
  list(src,"evidenced",nil,"",key)))
owner <- function(key,build) do.call(typed,c(list("SSSSSSSSSSSI","membership","U",key,build),rep(list(nil),8L)))
fsig <- "SSISSSSBBSSDDSSSSISSSSSSSBI"
family <- do.call(typed,c(list(fsig,"membership","U",2L,"evidenced",nil,"snapshots"),rep(list(nil),21L)))
case <- function(keys=c("x","y"),src="a")list(snapshot_bars=list(bar),
  snapshot_instruments=list(typed("SSSSNNSSSSS","A","A","USD","stock",1,.01,nil,nil,nil,nil,nil)),
  snapshot_fact_families=list(family),snapshot_source_metadata=list(owner("x","build1"),owner("y","build2")),
  snapshot_membership_sets=list(header("one",before,src,keys[1]),header("two",instant,"b",keys[2])))
map <- case()
hdr <- section("snapshot_membership_sets",map$snapshot_membership_sets)
fam <- H(c(txt("LEDGR-R6-FAMILY:"),typed("ISS",2L,"membership","U"),
  manifest(map,c("snapshot_fact_families","snapshot_membership","snapshot_membership_sets","snapshot_source_metadata"))))
boundary <- section("snapshot_bars",lapply(0:10000,function(i)typed("STNNNNN","A",instant+i,1,2,.5,1,-0)))
pred <- c(null=hex(field(nil)),empty=hex(field("")),utf8=hex(field("\u00e9")),minus_one=hex(field(before)),
  signed=hex(typed("NN",-1/Inf,1/Inf)),bar=hex(bar),bar_block=old$blocks,bar_section=old$digest,
  set=hex(map$snapshot_membership_sets[[1]]),set_block=hdr$blocks,set_section=hdr$digest,
  generated_set=H(c(txt("LEDGR-R6-SET:"),typed("TTS",before,before,"a"))),
  supplied=H(c(txt("LEDGR-R6-SUPPLIED:"),typed("SSS","lifetime","s","a"))),
  cell=H(c(txt("LEDGR-R6-CELL:"),typed("SSSINBSS","double","nan",nil,NA_integer_,NA_real_,NA,nil,nil))),
  family=fam,bundle=H(c(txt("LEDGR-R6-BUNDLE:"),one,typed("ISSS",2L,"membership","U",fam),end)),
  block2=boundary$blocks[2],boundary=boundary$digest,empty_root=root(list()),
  root=root(map),changed=root(case(src="c")),swap=root(case(c("y","x"))))
stopifnot(length(unique(pred[c("root","changed","swap")]))==3L)
# Alternative scope V and venue X. Restrict each manifest to its own rows.
family_hash <- function(f,s,m,keys)H(c(txt("LEDGR-R6-FAMILY:"),typed("ISS",2L,f,s),
  manifest(m,paste0("snapshot_",keys))))
u <- function(m) family_hash("membership","U",m,c("fact_families","membership","membership_sets","source_metadata"))
v <- function(note) {
  m <- list(snapshot_fact_families=list(do.call(typed,c(list(fsig,"membership","V",2L,"evidenced",nil,"snapshots"),
    rep(list(nil),21L)))),snapshot_membership_sets=list(do.call(typed,c(list("SSTTBDSSSDSSSSSSSS",
    "V","one",before,before,TRUE),civil,list("a","evidenced",nil,note,nil)))))
  family_hash("membership","V",m,c("fact_families","membership","membership_sets","source_metadata"))
}
date <- as.Date("1970-01-01")
venue <- list(snapshot_fact_families=list(do.call(typed,c(list(fsig,"sessions","X",2L,"evidenced",
  nil,nil,nil,nil,nil,"X","UTC",date,date),rep(list(nil),14L)))),
  snapshot_sessions=list(typed("SDTTTSTTSSSSS","X",date,instant,instant+86400,before,"open",
    instant+3600,instant+7200,"s","evidenced",nil,nil,nil)))
vh <- family_hash("sessions","X",venue,c("fact_families","session_overrides","sessions","source_metadata"))
multi <- function(note) H(c(txt("LEDGR-R6-BUNDLE:"),one,typed("ISSS",2L,"membership","U",u(map)),
  typed("ISSS",2L,"membership","V",v(note)),typed("ISSS",2L,"sessions","X",vh),end))
stopifnot(u(map)==fam,multi("a")!=multi("b"))
# Lifetime, original Date followed by the resolved session open. No mask.
life <- function(time,cal) list("A",time,nil,before,"known_active",nil,date,cal,
  if(is.na(cal))nil else "UTC",cal,nil,nil,nil,nil,nil,nil,nil,nil,"s","evidenced",nil,"n",nil)
lsig <- "STTTSSDSSSDSSSDSSSSSSSS"
identity <- H(c(txt("LEDGR-R6-ASSERTION:"),typed("SS","lifetime","instrument"),
  do.call(typed,c(list(lsig),life(instant,nil)))))
fact <- do.call(typed,c(list(paste0("S",lsig),paste0("fact_",substr(identity,1,32))),life(instant+3600,"X")))
# Encoder edge only. A negative zero recipient term cannot pass action admission.
action <- function(gross,qty)do.call(typed,c(list(paste0("SSSTTTTBSSSSNBSBNB",strrep("DSSS",4),"SSSSS"),
  "f","ordinary_cash_dividend","A",instant,instant,before,nil,TRUE,nil,"snapshot_bound",
  nil,nil,gross,!is.na(gross),nil,FALSE,qty,!is.na(qty)),rep(list(nil),16L),list("s","evidenced",nil,nil,nil)))
cell <- function(k,text=nil,n=NA_real_)H(c(txt("LEDGR-R6-CELL:"),
  typed("SSSINBSS",k,"value",text,nil,n,nil,nil,if(k=="POSIXct")"double" else nil)))
values <- c(instrument_id=cell("character","A"),ts_utc=cell("POSIXct",n=0),
  open=cell("double",n=10),high=cell("double",n=9),low=cell("double",n=10),close=cell("double",n=10))
q <- list("A",instant,"ohlc_invalid","ledgr_snapshot_from_df","excluded")
reject <- function(v)H(c(txt("LEDGR-R6-REJECT:"),do.call(typed,c(list("STSSS"),q)),
  do.call(c,lapply(sort(names(v),method="radix"),function(k)typed("SS",k,v[[k]])))))
project <- function(v)do.call(typed,c(list("STSSSSSSSSSS"),q,unname(as.list(v[names(values)])),list(nil)))
more <- c(values,extra=cell("character","vendor"))
stopifnot(reject(values)!=reject(more),identical(project(values),project(more)))
limit <- section("snapshot_source_metadata",lapply(sprintf("k%05d",1:10001),owner,build="b"))
pred <- c(pred,other_scope=v("a"),other_changed=v("b"),venue=vh,multi=multi("a"),multi_changed=multi("b"),
  assertion=identity,life=hex(fact),life_section=section("snapshot_lifetime",list(fact))$digest,
  action=hex(action(-1/Inf,nil)),action_mask2=hex(action(nil,-1/Inf)),
  reject=reject(values),reject_extra=reject(more),quarantine=section("snapshot_observation_quarantine",list(project(values)))$digest,
  r6_block2=limit$blocks[2],r6_boundary=limit$digest)
# Standalone row examples. The empty-set root fixtures above stay unchanged.
# A member declared by Date is identified at staging, then resolved at open.
member <- function(time,calendar) list("A","U","one",time,nil,before,TRUE,
  date,calendar,if(is.na(calendar))nil else "UTC",calendar,
  nil,nil,nil,nil,nil,nil,nil,nil,"s","evidenced",nil,"m","x")
msig <- paste0("SSSTTTB",strrep("DSSS",3),"SSSSS")
mid <- H(c(txt("LEDGR-R6-ASSERTION:"),typed("SS","membership","U"),
  do.call(typed,c(list(msig),member(instant,nil)))))
membership <- do.call(typed,c(list(paste0("S",msig),paste0("fact_",substr(mid,1,32))),
  member(instant+3600,"X")))
# Wire row only. Admission also needs the superseded fact a in the collection.
# Source occurs once. Both supplied IDs use the same source before relinking.
status_id <- function(id) paste0("fact_",substr(H(c(txt("LEDGR-R6-SUPPLIED:"),
  typed("SSS","trading_status","feed",id))),1,32))
status <- do.call(typed,c(list(paste0("SSTTTSSISS",strrep("DSSS",3),"SSSS"),
  status_id("b"),"A",instant,nil,instant+1,"active","feed",2L,"r2",status_id("a")),
  rep(list(nil),12L),list("evidenced",nil,"revision","y")))
override <- typed("SDSSSTSSS","X",date,"open","09:30:00","13:00:00",before,"s","early","z")
pred <- c(pred,membership=hex(membership),trading_status=hex(status),session_overrides=hex(override))
lines <- paste(names(pred),pred)
if("--draft"%in%args) {
  stopifnot(!file.exists(args[1]))
  writeLines(lines,args[1])
} else {
  pins <- readLines(args[1])
  if("--gut"%in%args)pins[1] <- "null 01"
  if(!identical(pins,lines)) stop("pin mismatch: ",paste(names(pred)[pins!=lines],collapse=","))
  message(length(pred)," predictions agree")
}
