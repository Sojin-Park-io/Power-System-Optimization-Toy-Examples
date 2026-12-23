# 🌤️ Toy UC and ED with Reserve

[← Back to repository overview](../README.md)

Small unit commitment (UC) and economic dispatch (ED) models with reserve, written in YALMIP.

## 📜 UC scripts

The three UC scripts cover 24 hours with a coal unit, a combined-cycle unit, a must-run unit and curtailable renewable generation. They use the same data and the same commitment constraints (minimum up and down times, start-up costs, ramp limits). Only the reserve differs, so the results can be compared directly.

| Script | Reserve requirement | Reserve provided by |
|---|---|---|
| `toy3gen_uc_no_reserve.m` | none | — |
| `toy3gen_uc_reserve_fixed_requirement.m` | 30 MW up, 15 MW down | coal and combined-cycle units |
| `toy3gen_uc_reserve_with_re.m` | 30 MW up, 15 MW down | coal and combined-cycle units, and renewables |

In the third script, renewable output that is held back counts as upward reserve and the scheduled renewable output counts as downward reserve.

Each script prints the total cost and an hourly table of dispatch, reserve and unit status.

## 📊 Results with the data in the scripts

| Script | Total cost [$] | What changes |
|---|---|---|
| no reserve | 566,650.0 | The combined-cycle unit is off in hours 1–4. |
| fixed requirement | 596,194.6 | The combined-cycle unit stays on all day to cover the upward requirement. |
| with renewables | 595,067.2 | Renewables cover the downward reserve in daytime; the commitment does not change. |

Most of the cost of the reserve requirement comes from the changed commitment and dispatch, not from the reserve payments themselves. Reserve from renewables helps only a little here, because the binding requirement is upward reserve at night, when the solar-shaped renewable output is zero.

## 📜 ED script

`toy4gen_ed_reserve_pricing.m` is a separate single-period problem with its own data: four units, one of them with fixed output and one with zero cost, with energy and upward reserve co-optimized.

It is solved in two steps. The first step decides which units are on. The second step fixes those decisions and solves the dispatch again as an LP, so that the energy and reserve prices can be read from the dual variables.

With the data in the script the total cost is $2,200 and both prices are $50. The zero-cost unit provides all the reserve; the reserve price is the cost of the energy it gives up, which a $50 unit has to produce instead.

## 🛠️ Requirements

MATLAB, [YALMIP](https://yalmip.github.io), Gurobi.
