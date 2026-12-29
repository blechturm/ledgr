# T8: worker store-read scope

Second-task inspection at HEAD `5001bb0ec`. T8 explicitly says: "If no
public call reads the store from a worker process, do not build one: state
that with the code path that shows it."

That exception applies to the built-in public parallel execution paths.
No two-worker process run was added or started. The existing sensitivity
control and same-process consumer comparison remain in `insertion_order.R`;
its CSV records this scope explicitly. This is not a claim that candidate
results were compared across real worker processes.

| Step | Current code path |
| --- | --- |
| Public sweep | `R/sweep.R:122` calls `ledgr_sweep_impl()`. In that parent call, `:251-260` reads corporate actions and prepares history through `ledgr_history_substrate_for_experiment()`. |
| Persistent reads | `R/history-prepare.R:113-136` checks the snapshot, gets its connection, reads availability data and hydrates bars into a substrate. These calls run in the parent, before tasks are staged. |
| Worker payload | `R/sweep.R:1405-1425` builds the experiment payload without a snapshot handle or database path. `:1323-1353` extracts the shared task invariant, including the hydrated history substrate. `:374-381` stages that invariant to the workers. |
| Cross-process staging | `R/parallel-workers.R:402-429` sends the invariant as a value through `mirai::everywhere()` to `ledgr_history_worker_stage()`. `R/history-substrate.R:154-207` validates, retains and retrieves that value; it does not open or query a persistent store. |
| Candidate dispatch | `R/sweep.R:1578-1583` submits `ledgr_sweep_worker_eval_candidate_task()`. At `:1627-1636` it retrieves the staged invariant and calls `ledgr_sweep_eval_candidate_task()`. At `:1486-1513` the task supplies its prepared substrate to `ledgr_sweep_run_candidate()`. |
| Candidate execution and results | `R/sweep.R:1668` creates the memory output sink; `:1755` passes the substrate to the execution specification. `:1833` calls the common fold. `R/fold-loop.R:92` obtains the reader from that substrate; `R/sweep.R:1837-1859` derives results from memory events and prepared close planes. No store connection is opened in this path. |
| Public walk-forward | `R/walk-forward.R:171` prepares history in the parent. Its training fold calls `ledgr_sweep_window()` at `:703`, passing the substrate at `:710`; `R/sweep.R:151` routes this to the same sweep implementation. Committed test runs use `ledgr_run_window()` at `R/walk-forward.R:1299` in the parent. |

The parallel backend call sites in `R/` are confined to `sweep.R` and
`parallel-workers.R`; walk-forward uses the sweep path above. Worker startup
loads the package and dependencies, but does not read the experiment store.
A strategy's own arbitrary external I/O is not a built-in store consumer.
No new worker store reader or alternative execution path was constructed.

The sensitivity control still has to observe an unordered filtered scan of
`snapshot_bars` out of insertion order with the peer's
`preserve_insertion_order = false` and `threads = 2`, before the cold,
recovery and staged-consumer value comparison counts. A rerun's actual size
and timings are in `insertion_order.csv`; DuckDB is limited to 768 MB, with
additional R/driver memory estimated below 1 GB and no child process.
