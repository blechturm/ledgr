# Human recovery only. This file is never sourced by the night driver.
status <- system2("powercfg", c("/setactive", "381b4222-f694-41f0-9685-ff5bb260df2e"))
quit(save = "no", status = status)
