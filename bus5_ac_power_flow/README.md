# 🔌 5-Bus AC Power Flow: Newton-Raphson, Decoupled and Fast Decoupled

[← Back to repository overview](../README.md)

AC power flow written from scratch in MATLAB (no MATPOWER), solved with three methods on the same 5-bus system so that iteration counts and results can be compared.

## 📜 Scripts

| Script | Method | Update step |
|---|---|---|
| `bus5_pf_newton_raphson.m` | Full Newton-Raphson | Solves with the full Jacobian `[J1 J2; J3 J4]` |
| `bus5_pf_decoupled.m` | Decoupled Newton-Raphson | Angles from `J1` (dP/dθ) and voltages from `J4` (dQ/dV); `J2`, `J3` neglected |
| `bus5_pf_fast_decoupled.m` | Fast decoupled | Constant susceptance sub-matrices of `B` replace the Jacobian |

Each script prints the number of iterations, solution time, total losses, bus voltages and angles, net injections, and line flows in both directions.

## 🔧 Functions

| Function | Purpose |
|---|---|
| `f_Ymatrix.m` | Bus admittance matrix from the line data |
| `f_PowerCalculation.m` | Net P and Q injection at every bus for a given state |
| `f_Jacobian.m` | Jacobian blocks `J1`–`J4` |
| `f_PowerFlowCalculation.m` | Line flows and losses, including line charging |

## ▶️ How to run

Run from this folder so that the functions are found.

```matlab
bus5_pf_newton_raphson
bus5_pf_decoupled
bus5_pf_fast_decoupled
```

The three scripts are independent. Convergence tolerance is `1e-6` on the largest power mismatch, with at most 100 iterations.

## 🗂️ Data format

The system data is written at the top of each script as two matrices, all values in per unit.

| Matrix | Columns |
|---|---|
| `Bus` | bus number, voltage magnitude, angle, `Pg`, `Qg`, `PL`, `QL`, type (1 = slack, 2 = PV, 3 = PQ) |
| `Line` | from bus, to bus, `R`, `X`, total line charging `B`, tap (read but not used) |

Buses must be numbered consecutively from 1, with exactly one slack bus. To solve another system, replace the two matrices.

## 🛠️ Requirements

MATLAB (base).
