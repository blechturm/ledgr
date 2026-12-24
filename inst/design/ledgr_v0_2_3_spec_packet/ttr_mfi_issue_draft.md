# MFI() can return 300 when both 14-period money flows are zero

I found a case related to [#81](https://github.com/joshuaulrich/TTR/issues/81).
The last 15 prices are identical, so all 14 price changes are zero.
I expected the existing zero-flow convention to give 50. I get 300
with the full series and 50 with just the last 15 observations.

```r
price <- c(101.72, 90.18, 95.87, 95.55, 106.27, 95.21, 104.49, 108.12,
           rep(100, 15))
volume <- c(1085, 950, 955, 1057, 961, 1001, 1029, 1051, rep(1000, 15))

tail(TTR::MFI(price, volume, n = 14), 1)
# 300
tail(TTR::MFI(tail(price, 15), tail(volume, 15), n = 14), 1)
# 50
```

The two rolling sums appear to retain small residuals from earlier
observations. I get the following values using the same split by price
direction as in `MFI()`.

```r
change <- c(NA, diff(price))
flow <- price * volume
tail(TTR::runSum(ifelse(change > 0, flow, 0), n = 14), 1)
# 4.365575e-11
tail(TTR::runSum(ifelse(change < 0, flow, 0), n = 14), 1)
# -2.910383e-11
```

Neither sum equals zero in floating point, so the zero-flow case is
missed and the ratio puts MFI outside [0, 100]. Could the existing
both-flows-zero rule also cover this case?

Reproduced with TTR 0.24.4, R 4.6.1 and Windows 11 x64. The inputs
are synthetic. I also got 300 with a three-column HLC matrix and with
`xts` input.
