# CMF() changes sign with earlier volume when the last 20 volumes are all zero

With zero volume throughout the current window, I get a positive or
negative finite CMF depending on the volume of the first observation,
which is outside that window. Calculating on the same 20 rows alone
gives `NaN`.

```r
hlc <- cbind(High = rep(102, 23), Low = 98,
             Close = c(101, 99, 101, rep(100, 20)))
a <- c(0.3, 0.1, 0.2, rep(0, 20))
b <- a
b[1] <- 0.2

tail(TTR::CMF(hlc, a, n = 20), 1)
# 0.1666667
tail(TTR::CMF(hlc, b, n = 20), 1)
# -0.5
tail(TTR::CMF(tail(hlc, 20), tail(a, 20), n = 20), 1)
# NaN
```

The high-low range is positive on every row. The fractional volumes
make it easy to see the effect of rounding in the rolling denominator.

```r
tail(TTR::runSum(a, n = 20), 1)
# 8.326673e-17
tail(TTR::runSum(b, n = 20), 1)
# -2.775558e-17
```

Both the volume sum and the sum of volume times close location value
are mathematically zero over these 20 rows. A rule such as `CMF > 0`
therefore gets different signals from identical current inputs. Could
an all-zero-volume window consistently yield an undefined result, as
it does when calculated in isolation?

Reproduced with synthetic data on TTR 0.24.4, R 4.6.1 and Windows 11 x64.
