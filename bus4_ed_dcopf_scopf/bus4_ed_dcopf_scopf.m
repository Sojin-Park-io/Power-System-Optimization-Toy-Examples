% Author: Sojin Park, PhD Student in Electrical and Computer Engineering, UT Austin
%
% Economic dispatch (ED), DC-OPF and preventive N-1 security-constrained
% OPF (SCOPF) on the same 4-bus system. The script shows how the dispatch,
% the operating cost and the nodal prices change as network limits and then
% single-line outages are added to the problem.

clear
clc

%% System data
SB   = 100;                       % system base [MVA]
%        from  to   x [p.u.]  limit [MW]
line = [ 1     2    0.1       120
         1     3    0.1       160
         2     3    0.1       150
         2     4    0.1       150
         3     4    0.1       150 ];
%        bus   cost [$/MWh]   Pmax [MW]
gen  = [ 1     10             300
         2     25             200
         4     40             200 ];
Pd   = [0; 0; 150; 150];          % load at each bus [MW]
ref  = 1;                         % reference bus

nb = length(Pd);
nl = size(line,1);
ng = size(gen,1);

%% Network states: base case and one state per line outage
base   = ones(nl,1);
outage = ones(nl) - eye(nl);      % column k = status vector with line k out

%% Solve the three problems
[cost_ed, Pg_ed, lmp_ed] = solve_dispatch(SB, line, gen, Pd, ref, zeros(nl,0));
[cost_dc, Pg_dc, lmp_dc] = solve_dispatch(SB, line, gen, Pd, ref, base);
[cost_sc, Pg_sc, lmp_sc] = solve_dispatch(SB, line, gen, Pd, ref, [base, outage]);

%% Report
fprintf('\n            %10s %10s %10s\n', 'ED', 'DC-OPF', 'SCOPF');
fprintf('Cost [$/h]  %10.1f %10.1f %10.1f\n', cost_ed, cost_dc, cost_sc);
for g = 1:ng
    fprintf('Pg%d [MW]    %10.1f %10.1f %10.1f\n', g, Pg_ed(g), Pg_dc(g), Pg_sc(g));
end
for b = 1:nb
    fprintf('LMP%d [$/MWh]%9.2f %10.2f %10.2f\n', b, lmp_ed(b), lmp_dc(b), lmp_sc(b));
end

%% Local function
function [cost, Pg, lmp] = solve_dispatch(SB, line, gen, Pd, ref, states)
% Minimum-cost dispatch as a linear program.
%   states : one column per network state (1 = line in service, 0 = out).
%            No column  -> ED without a network.
%            One column -> DC-OPF.
%            More       -> preventive SCOPF: one dispatch that respects the
%                          line limits in every state.
% Variables: [Pg ; theta of state 1 ; theta of state 2 ; ...]

nb = length(Pd);
nl = size(line,1);
ng = size(gen,1);
ns = size(states,2);
nv = ng + ns*nb;

f  = [gen(:,2); zeros(ns*nb,1)];
lb = [zeros(ng,1); -inf(ns*nb,1)];
ub = [gen(:,3);     inf(ns*nb,1)];

Cg = zeros(nb,ng);                          % bus-generator incidence
for g = 1:ng
    Cg(gen(g,1),g) = 1;
end
Ainc = zeros(nl,nb);                        % line-bus incidence
for k = 1:nl
    Ainc(k,line(k,1)) =  1;
    Ainc(k,line(k,2)) = -1;
end

if ns == 0
    % ED: total generation equals total load
    Aeq = ones(1,ng);
    beq = sum(Pd);
    A = [];
    b = [];
else
    Aeq = zeros(ns*(nb+1),nv);
    beq = zeros(ns*(nb+1),1);
    A   = zeros(ns*2*nl,nv);
    b   = zeros(ns*2*nl,1);
    for s = 1:ns
        Bline = SB*diag(states(:,s)./line(:,3))*Ainc;   % flows [MW] = Bline*theta
        Bbus  = Ainc'*Bline;
        col   = ng + (s-1)*nb + (1:nb);

        % nodal balance: generation - flow leaving the bus = load
        row = (s-1)*(nb+1) + (1:nb);
        Aeq(row,1:ng) = Cg;
        Aeq(row,col)  = -Bbus;
        beq(row)      = Pd;

        % reference angle
        Aeq(s*(nb+1),col(ref)) = 1;

        % line limits in both directions
        row = (s-1)*2*nl + (1:nl);
        A(row,col)    =  Bline;
        A(row+nl,col) = -Bline;
        b(row)        = line(:,4);
        b(row+nl)     = line(:,4);
    end
end

% Build and solve the LP
prob = optimproblem('ObjectiveSense','min');
x = optimvar('x',nv,1,'LowerBound',lb,'UpperBound',ub);
prob.Objective = f'*x;
prob.Constraints.balance = Aeq*x == beq;
if ~isempty(A)
    prob.Constraints.limits = A*x <= b;
end
[sol, cost, exitflag, ~, lambda] = solve(prob);
if double(exitflag) ~= 1
    cost = NaN;
    Pg   = NaN(ng,1);
    lmp  = NaN(nb,1);
    return
end

x  = sol.x;
mu = lambda.Constraints.balance;           % multipliers of the equality rows
Pg = x(1:ng);

% Nodal price = cost of serving one more MW at the bus. In the SCOPF the
% extra load appears in every state, so the multipliers are added up.
if ns == 0
    lmp = -mu*ones(nb,1);
else
    lmp = zeros(nb,1);
    for s = 1:ns
        lmp = lmp - mu((s-1)*(nb+1) + (1:nb));
    end
end
end
