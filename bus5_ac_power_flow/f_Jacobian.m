% Author: Sojin Park, PhD Student in Electrical and Computer Engineering, UT Austin
%
% Jacobian blocks of the power-flow equations:
%   J1 = dP/dTheta, J2 = dP/dV, J3 = dQ/dTheta, J4 = dQ/dV
% (signs follow the update x = x - J\mismatch used in the main scripts).
function [J1,J2,J3,J4] = f_Jacobian(idxPVPQ,idxPQ,idxPV,V,Theta,G,B)

nPV = length(idxPV);
nPQ = length(idxPQ);
nbuses = 1 + nPV + nPQ;

%% J_PTheta
J1 = zeros(nPV+nPQ);
for i1 = 1:nPV+nPQ
  k = idxPVPQ(i1);
  for i2 = 1:nPV+nPQ
    n = idxPVPQ(i2);
    if n == k 
      for m = 1:nbuses
        J1(i1,i2) = J1(i1,i2) + V(k)*V(m)*(G(k,m)*sin(Theta(k)-Theta(m))-B(k,m)*cos(Theta(k)-Theta(m))); 
      end
      J1(i1,i2) = J1(i1,i2) + V(k)^2*B(k,k); 
    else
      J1(i1,i2) = -V(k)*V(n)*(G(k,n)*sin(Theta(k)-Theta(n))-B(k,n)*cos(Theta(k)-Theta(n))); 
    end
 
  end 
end

%% J_PV
J2 = zeros(nPV+nPQ, nPQ);
for i1 = 1:nPV+nPQ
  k = idxPVPQ(i1);
  for i2 = 1:nPQ
    n = idxPQ(i2);
    if n == k 
      for m = 1:nbuses
        J2(i1,i2) = J2(i1,i2) - V(m)*(G(k,m)*cos(Theta(k)-Theta(m))+B(k,m)*sin(Theta(k)-Theta(m))); 
      end
      J2(i1,i2) = J2(i1,i2) - V(k)*G(k,k); % Check later
    else
      J2(i1,i2) = -V(k)*(G(k,n)*cos(Theta(k)-Theta(n))+B(k,n)*sin(Theta(k)-Theta(n))); 
    end
 
  end 
end
%% J_QTheta
J3 = zeros(nPQ,nPV+nPQ);
for i1 = 1:nPQ
  k = idxPQ(i1);
  for i2 = 1:nPV+nPQ
    n = idxPVPQ(i2);
    if n == k 
      for m = 1:nbuses 
        J3(i1,i2) = J3(i1,i2) - V(k)*V(m)*(B(k,m)*sin(Theta(k)-Theta(m))+G(k,m)*cos(Theta(k)-Theta(m))); 
      end
      J3(i1,i2) = J3(i1,i2) + V(k)^2*G(k,k); 
    else
      J3(i1,i2) = V(k)*V(n)*(B(k,n)*sin(Theta(k)-Theta(n))+G(k,n)*cos(Theta(k)-Theta(n))); 
    end
 
  end 
end
%% J_QV
J4  = zeros(nPQ, nPQ);
for i1 = 1:nPQ
  k = idxPQ(i1);
  for i2 = 1:nPQ
    n = idxPQ(i2);
    if n == k 
      for m = 1:nbuses
        J4(i1,i2) = J4(i1,i2) - V(m)*(G(k,m)*sin(Theta(k)-Theta(m))-B(k,m)*cos(Theta(k)-Theta(m))); 
      end
      J4(i1,i2) = J4(i1,i2) + V(k)*B(k,k); % Check later
    else
      J4(i1,i2) = -V(k)*(G(k,n)*sin(Theta(k)-Theta(n))-B(k,n)*cos(Theta(k)-Theta(n))); 
    end
 
  end 
end
