% Author: Sojin Park, PhD Student in Electrical and Computer Engineering, UT Austin
%
% 4-bus DC-OPF with line limits: locational marginal prices, congestion
% rent and social welfare. One generator per bus; the 800 MW load is at bus 4.

clear
clc

%% System data
prob = optimproblem('ObjectiveSense','min');
cost = [20, 30, 40, 50]';
pmin = [0, 0, 0, 0]';
pmax = [300, 100, 400, 600]';
linelim = [100, 200, 200, 500]'; % 01 02 12 23
D = 800;
SF = [1/3, -1/3, 0, 0 ; 2/3, 1/3, 0, 0 ; 1/3, 2/3, 0, 0 ; 1, 1, 1, 0];  

%% DC-OPF: minimize generation cost s.t. power balance and line limits
x = optimvar('x',4,1,'LowerBound',pmin,'UpperBound',pmax);
prob.Objective = cost'*x;
const1 = ones(1,length(pmin))*x == D;
const2 = SF*x <= linelim;
prob.Constraints.cons1 = const1;
prob.Constraints.cons2 = const2;
show(prob)

[sol,fval,exitflag,output,lambda]  = solve(prob);
x = sol.x;

%% Prices from the dual variables
lam_eq = -lambda.Constraints.cons1;
lam_ineq = lambda.Constraints.cons2;
flow = SF*x;
flow_check = abs(flow)<=linelim;
LMP = lam_eq - SF'*lam_ineq;

%% Settlement, congestion rent and social welfare
gen_rev = LMP'*x;
gen_cost = fval;
gen_prof = gen_rev - gen_cost;
dem_pay = LMP(end)*D;
CR = dem_pay - gen_rev; %lam_ineq'*linelim
SW = gen_prof + CR + (10000*D - dem_pay); % willingness to pay is set to $10,000/Mwh
