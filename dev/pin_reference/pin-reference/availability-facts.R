# The pin's recorded refusals (dev/test_cut/pin_refusals/availability-facts.R, recorded by
# dev/test_cut/pin_refusals/capture.R): class chain and message per case.
write(pin_refusals("availability-facts"), "refusals.csv")
