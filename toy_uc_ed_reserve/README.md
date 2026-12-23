# 🌤️ Toy UC and ED with Reserve

[← Back to repository overview](../README.md)

Small unit commitment (UC) and economic dispatch (ED) models with reserve, written in YALMIP.

The UC scripts cover 24 hours with a coal unit, a combined-cycle unit, a must-run unit and renewable generation. They share the same illustrative demand and renewable profiles, so the results can be compared.

## 📜 Scripts

| Script | Case |
|---|---|
| `toy3gen_uc_no_reserve.m` | UC without reserve. Renewable output can be curtailed. |
| `toy3gen_uc_reserve_fixed_requirement.m` | UC with up/down reserve from the conventional units and a constant requirement. |
| `toy3gen_uc_reserve_with_re.m` | UC with a requirement of 1% of demand. Renewables can hold back output to provide upward reserve and offer their output as downward reserve. |
| `toy4gen_ed_reserve_pricing.m` | Single-period ED with four units, one of them inflexible, that co-optimizes energy and upward reserve. |

The UC models include minimum up and down times and start-up costs. The two reserve scripts also include ramp limits.

## 🛠️ Requirements

MATLAB, [YALMIP](https://yalmip.github.io), Gurobi.
