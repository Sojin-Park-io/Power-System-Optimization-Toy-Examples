% Author: Sojin Park, PhD Student in Electrical and Computer Engineering, UT Austin
%
% Single-period dispatch of four units with energy and upward reserve
% co-optimized. Unit 1 has a fixed output (nuclear-like) and unit 4 has zero
% cost. The energy and reserve prices are the dual variables of the two
% balance constraints.
%
% The on/off decisions make the problem a MILP, which has no dual variables.
% The script therefore solves it in two steps: first with the on/off
% variables, then again as an LP with those decisions fixed, to read prices.

yalmip('clear')
clc;
clear;

%% Data

MC   = [10; 70; 50; 0];     % marginal cost [$/MWh]
Pmin = [20; 10; 5; 0];      % minimum output [MW]
Pmax = [20; 40; 40; 40];    % maximum output [MW]
Rup  = [0; 10; 5; 20];      % upward reserve capability [MW]
Dem  = 90;                  % demand [MW]
Rreq = 10;                  % upward reserve requirement [MW]
NumGen = length(MC);

%% Variables

P = sdpvar(NumGen,1);       % energy
R = sdpvar(NumGen,1);       % upward reserve
U = binvar(NumGen,1);       % on/off

%% Objective

Objective = sum(MC.*P + MC.*R);

options = sdpsettings('solver','gurobi','verbose',0);

%% Step 1 -- on/off decisions and dispatch (MILP)

STPB = [-sum(P) == -Dem];
STRB = [-sum(R) == -Rreq];
STU = [U.*Pmin <= P];
STGEN = [U.*Pmin <= P+R <= U.*Pmax];
STRESERVE = [R <= U.*Rup];
STZERO = [[R;P] >= 0];

Constraints = [STPB, STRB, STU, STGEN, STRESERVE, STZERO];
sol = optimize(Constraints,Objective,options);

% Analyze error flags
if sol.problem ~= 0
    disp('Hmm, something went wrong!');
    sol.info
    yalmiperror(sol.problem)
    return
end

Ufix = round(value(U));

%% Step 2 -- prices with the on/off decisions fixed (LP)

STU = [Ufix.*Pmin <= P];
STGEN = [Ufix.*Pmin <= P+R <= Ufix.*Pmax];
STRESERVE = [R <= Ufix.*Rup];

Constraints = [STPB, STRB, STU, STGEN, STRESERVE, STZERO];
sol = optimize(Constraints,Objective,options);

if sol.problem ~= 0
    disp('Hmm, something went wrong!');
    sol.info
    yalmiperror(sol.problem)
    return
end

lambda_e = dual(STPB);      % energy price [$/MWh]
lambda_r = dual(STRB);      % reserve price [$/MW]
Power   = value(P);
Reserve = value(R);
LSE = lambda_e*Dem + lambda_r*Rreq;   % payment by the load

%% Report

fprintf('\nTotal cost [$]: %.1f\n', value(Objective));
fprintf('Energy price [$/MWh]: %.2f\n', lambda_e);
fprintf('Reserve price [$/MW]: %.2f\n', lambda_r);
fprintf('Load payment [$]: %.1f\n\n', LSE);
fprintf('%4s %8s %8s %8s %8s %8s %4s\n', 'Unit', 'Cost', 'Pmin', 'Pmax', 'Energy', 'Reserve', 'On');
for g = 1:NumGen
    fprintf('%4d %8.1f %8.1f %8.1f %8.1f %8.1f %4d\n', g, MC(g), Pmin(g), Pmax(g), Power(g), Reserve(g), Ufix(g));
end
