# 🛡️ 4-Bus ED, DC-OPF and SCOPF

[← Back to repository overview](../README.md)

The same 4-bus system is dispatched three times, adding one layer of constraints each time:

| Problem | Constraints |
|---|---|
| ED | power balance and generator limits only |
| DC-OPF | plus the line limits of the intact network |
| SCOPF | plus the line limits after the outage of any single line (preventive: one dispatch for all states) |

The script prints the operating cost, the dispatch and the price at each bus for the three problems.

## 📜 Script

`bus4_ed_dcopf_scopf.m`

The system data (`line`, `gen`, `Pd`) is defined at the top of the script. Each problem is a linear program in the generator outputs and the bus angles of every network state.

## 🛠️ Requirements

MATLAB Optimization Toolbox (`optimproblem`, `solve`).
