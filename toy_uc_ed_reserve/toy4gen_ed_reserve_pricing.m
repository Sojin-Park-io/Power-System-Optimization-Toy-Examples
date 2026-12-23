% Author: Sojin Park, PhD Student in Electrical and Computer Engineering, UT Austin
%% Nuclear / Regulation Up / one-time ED

yalmip('clear')
clc; 
clear;

%% Data

MC = [10; 70; 50; 0];
Pmin = [20; 10; 5; 0];
Pmax = [20; 40; 40; 40];
Rup = [0; 10; 5; 20];
Dem = 90;
Rreq = 10;
NumGen = length(MC)

%% Variables

P = sdpvar(NumGen,1);
R = sdpvar(NumGen,1);
U = binvar(NumGen,1);

%% Constraints

STPB = [-sum(P) == -Dem];
STRB = [-sum(R) == -Rreq];
STGEN = [U.*Pmin <= P+R <= U.*Pmax];
%STGEN = [Pmin <= P+R <= Pmax];
STU = [U.*Pmin<=P];
STRESERVE = [R <= U.*Rup];
solution = [R;P]
STZERO = [solution>=0];

%% Objective
Objective = sum(MC.*P + MC.*R);
%Constraints = [STPB,STRB, STGEN, STRESERVE, STZERO];
Constraints = [STPB,STRB, STU, STGEN, STRESERVE, STZERO];

%% Optimization
options = sdpsettings('solver','gurobi','verbose',1,'debug',1);

sol = optimize(Constraints,min(Objective),options);

% Analyze error flags
if sol.problem == 0
 % Extract and display value
 solution = value(solution);
else
 display('Hmm, something went wrong!');
 sol.info
 yalmiperror(sol.problem)
end

%% Results

value(Objective)
ramda_e = dual(Constraints(1));
ramda_r = dual(Constraints(2));
Power = [value(P)];
Reserve = [value(R)];
LSE = sum(ramda_e*Power+ramda_r*Reserve);
