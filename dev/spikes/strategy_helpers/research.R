# A researcher's script. The same file is used in the disposable R package.
limit_step <- function(gap) min(2, max(-2, gap))
move_book <- function(ctx, goal) {
  q <- ctx$hold()
  q[1] <- q[1] + limit_step(goal - q[1])
  q
}

# A small Schur-complement exercise, not a reference portfolio implementation.
# Fixed two-block partition, damped conditional variances, long-only allocation.
conditional <- function(s, a, b, gamma) {
  cross <- s[a, b]
  s[a, a] - gamma * cross %*% solve(s[b, b], t(cross))
}
fit_blocks <- function(x, gamma) {
  s <- stats::cov(x)
  s <- s + diag(mean(diag(s)) / 10, 4)
  left <- conditional(s, 1:2, 3:4, gamma)
  right <- conditional(s, 3:4, 1:2, gamma)
  score <- 1 / c(diag(left), diag(right))
  score / sum(score)
}
