# Power System Optimization: Toy Examples

A collection of power-system optimization problems, each built as a toy example and implemented in MATLAB. It covers power flow, optimal power flow (including security-constrained OPF), economic dispatch and unit commitment. Each example uses a very small system (3 to 5 generators or buses), and the scripts can be run independently in any order.

> 📝 **Study code.** This repository is practice code written to study power-system optimization. The examples are small exercises, not validated research implementations or production software.

**Author:** Sojin Park

## 📂 Repository Contents

| Folder | Problem | What it shows |
|---|---|---|
| [`bus5_ac_power_flow/`](bus5_ac_power_flow) | Power flow | AC power flow on a 5-bus system with three methods: Newton-Raphson, decoupled and fast decoupled |
| [`bus4_dcopf_lmp/`](bus4_dcopf_lmp) | Optimal power flow | DC-OPF on a 4-bus network; LMP and congestion rent from the dual variables |
| [`bus4_ed_dcopf_scopf/`](bus4_ed_dcopf_scopf) | Security-constrained optimal power flow | ED, DC-OPF and N-1 SCOPF on the same 4-bus system, compared by cost, dispatch and prices |
| [`toy_uc_ed_reserve/`](toy_uc_ed_reserve) | Unit commitment, economic dispatch | 24-hour commitment with up/down reserve, with and without reserve from renewables; a single-period dispatch with reserve |

## 🏷️ File Naming

`<system>_<problem>_<case>.m`

| Abbreviation | Meaning |
|---|---|
| `pf` | power flow |
| `dcopf` | DC optimal power flow |
| `scopf` | security-constrained optimal power flow |
| `ed` | economic dispatch |
| `uc` | unit commitment |
| `lmp` | locational marginal price |
| `re` | renewable energy |

## 🛠️ Requirements

| Folder | Software |
|---|---|
| `bus5_ac_power_flow` | MATLAB (base) |
| `bus4_dcopf_lmp`, `bus4_ed_dcopf_scopf` | MATLAB Optimization Toolbox |
| `toy_uc_ed_reserve` | MATLAB, [YALMIP](https://yalmip.github.io), Gurobi |

## 🚀 Quick Start

```matlab
cd bus5_ac_power_flow
bus5_pf_newton_raphson

cd ../bus4_dcopf_lmp
bus4_dcopf_lmp
```
