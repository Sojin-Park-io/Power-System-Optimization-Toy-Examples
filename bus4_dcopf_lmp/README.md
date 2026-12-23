# 💲 4-Bus DC-OPF and LMP

[← Back to repository overview](../README.md)

A DC optimal power flow on a 4-bus network with four generators and one 800 MW load. The script solves the DC-OPF and uses the dual variables of the power-balance and line-limit constraints to compute the locational marginal price (LMP) at each bus and the congestion rent.

## 📜 Script

`bus4_dcopf_lmp.m`

The system data (`cost`, `pmin`, `pmax`, `linelim`, `D` and the shift-factor matrix `SF`) is defined at the top of the script.

## 🛠️ Requirements

MATLAB Optimization Toolbox (`optimproblem`, `solve`).
