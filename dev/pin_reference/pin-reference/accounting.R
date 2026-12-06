# Exact recorded initial books, arguments and complete results at the simple
# FIFO boundary. Each book is input data, never made by the guarded kernel.
text <- function(x) paste(deparse(x, control = c("keepNA", "keepInteger", "showAttributes", "digits17")), collapse = "\n")
fifo <- pin_fifo()
selected <- c("close_exact_long", "close_exact_short", "close_through", "close_one_ulp_over", "two_live_lots")
write(do.call(rbind, lapply(selected, function(id) {
  r <- fifo$simple[[id]]
  data.frame(case = id, book = text(r$book), pos = text(r$pos), side = text(r$side), qty = text(r$qty),
    price = text(r$price), fee = text(r$fee), value = text(r$outcome))
})), "simple-boundaries.csv")
