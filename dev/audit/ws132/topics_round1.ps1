# Final serial topic matrix, including retained failing witnesses.
& "$PSScriptRoot/run_round1.ps1" "$PSScriptRoot/topic_round1.R" '1'
& "$PSScriptRoot/run_round1.ps1" "$PSScriptRoot/topic_round1.R" '0'
& "$PSScriptRoot/run_round1.ps1" "$PSScriptRoot/topic_round1.R" '1' '../ws3-ws9-env/lib-duckdb-2.0.0'
