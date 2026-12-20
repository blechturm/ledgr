# Example for a UTC, single-instrument study. Edit or reuse these statements.
series <- study_series(trial$experiment, trial$instrument, trial$from, trial$to,
                       feature = "trend")
decisions <- study_decisions(trial$run, trial$instrument)
