% Author: Sojin Park, PhD Student in Electrical and Computer Engineering, UT Austin
%
% AC power flow of a 5-bus system with the decoupled Newton-Raphson method.
% The off-diagonal Jacobian blocks are neglected: angles are updated from the
% active-power mismatch (J1) and voltage magnitudes from the reactive-power
% mismatch (J4).

clear all
clc

%% Bus and line data (per unit)
% Bus: number, V, angle, Pg, Qg, PL, QL, type (1 = slack, 2 = PV, 3 = PQ)
Bus = [1  1.06  0  0    0  0     0     1
       2  1.00  0  0.4  0  0.20  0.10  2
       3  1.00  0  0    0  0.45  0.15  3
       4  1.00  0  0    0  0.40  0.05  3
       5  1.00  0  0    0  0.60  0.10  3];
% Line: from, to, R, X, total line charging B, tap
Line = [1  2  0.02  0.06  0.0150  1
        1  3  0.08  0.24  0.0125  1
        2  3  0.06  0.18  0.0100  1
        2  4  0.06  0.18  0.0100  1
        2  5  0.04  0.12  0.0075  1
        3  4  0.01  0.03  0.0050  1
        4  5  0.08  0.24  0.0125  1];
nbuses = size(Bus,1);
nlines = size(Line,1);

%% Initial state, specified injections and bus types
V = Bus(:,2);
Theta = Bus(:,3);
p_inf = Bus(:,4)-Bus(:,6);
q_inf = Bus(:,5)-Bus(:,7);

idxSlk = find(Bus(:,8) == 1); % indexing slack bus
idxPV  = find(Bus(:,8) == 2);% indexing PV bus
idxPQ  = find(Bus(:,8) == 3); % indexing PQ bus
idxPVPQ = find((Bus(:,8) == 2)|(Bus(:,8) == 3));
PVPQ = numel(idxPVPQ);

%% Bus admittance matrix
[Y] = f_Ymatrix(Bus,Line); % Construct Y-matrix
G = real(Y);
B = imag(Y);

%% Decoupled Newton-Raphson iteration
epsilon = 10^-6;
k = 0;
x = [Theta(idxPVPQ) ; V(idxPQ)];
error = 10;
x_store = [];
e_store = [];

start_time = clock; % start the iteration time clock
while error > epsilon

  %% Calculate mismatch
  [p, q] = f_PowerCalculation(V,Theta, G,B);
  p_mis = p_inf(idxPVPQ) - p(idxPVPQ);
  q_mis = q_inf(idxPQ) - q(idxPQ);
  error = max([abs(p_mis) ; abs(q_mis)]);
  e_store = [e_store, error];

  %% Construct Jacobian
  [J1,J2,J3,J4] = f_Jacobian(idxPVPQ,idxPQ,idxPV,V,Theta,G,B);

  %% Improve a solution
  delTheta = inv(J1)*p_mis;
  delV = inv(J4)*q_mis;
  delx = [delTheta ; delV];
  x = x - delx;
  x_store = [x_store, x];
  Theta(idxPVPQ) = Theta(idxPVPQ) - delTheta;
  V(idxPQ) = V(idxPQ) - delV;

  k = k+1;
  if k > 100
    disp('The algorithm does not converge.')
    break;
  end

end
end_time = clock; % stop the iteration time clock
iter = k;

%% Line flows, bus injections and losses
[Pflow, Qflow] = f_PowerFlowCalculation(V,Theta,nbuses, Y, Line); % Calculate line flows

PflowVec = zeros(2*nlines,1);
QflowVec = zeros(2*nlines,1);
for k = 1:nlines
  t = Line(k,1:2);
  PflowVec(k) = Pflow(t(1), t(2));
  PflowVec(k+nlines) =  Pflow(t(2), t(1));

  QflowVec(k) = Qflow(t(1), t(2));
  QflowVec(k+nlines) = Qflow(t(2), t(1));

end

[Pgen, Qgen] = f_PowerCalculation(V,Theta, G,B);% Calculate bus net injection power

P_loss = sum(sum(Pflow));
Q_loss = sum(sum(Qflow));

%% Report
disp('                      Newton Raphson Power Flow Study')
disp('                  Report of Decoupled Power Flow Calculation Results      ')
disp(' ')
disp(date)
fprintf('Number of iterations       : %g \n', iter)
fprintf('Solution time              : %g sec.\n',etime(end_time,start_time))
fprintf('Total real power losses    : %g.\n',P_loss)
fprintf('Total reactive power losses: %g.\n\n',Q_loss)
disp('                                                                       ')
disp('     Bus      Volt     Angle      Real    Reactive ')
BusResult = [  Bus(:,1)    abs(V)  (180/pi)*Theta  Pgen  Qgen ];
disp(BusResult)
disp('                                                                       ')
disp('                      Line Flows                     ')
disp('   From Bus   To Bus     Real       Reactive   ')

LineResult = [ [Line(:,1) ; Line(:,2)], [Line(:,2) ; Line(:,1)], PflowVec, QflowVec];
disp(LineResult)
