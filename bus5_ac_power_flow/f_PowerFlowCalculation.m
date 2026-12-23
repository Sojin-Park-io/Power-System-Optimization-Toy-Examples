% Author: Sojin Park, PhD Student in Electrical and Computer Engineering, UT Austin
%
% Complex power flow on every line, in both directions, including half of
% the line charging at each end. Pflow(k,n) is the flow leaving bus k toward bus n.
function [Pflow,Qflow] = f_PowerFlowCalculation(V,Theta,nbuses, Y, Line)
shunt = Line(:,5)/2;

S = zeros(nbuses,nbuses);
for k = 1:nbuses
    for n =1:nbuses
        if k ~= n
            idxsht = find((Line(:,1) == k)&(Line(:,2) == n));
            if isempty(idxsht) == 0
                    S(k,n) = V(k)^2*conj(-Y(k,n))-V(k)*V(n)*(cos(Theta(k)-Theta(n))+1*i*sin(Theta(k)-Theta(n)))*conj(-Y(k,n))-1*i*V(k)^2*shunt(idxsht);
                    S(n,k) = V(n)^2*conj(-Y(k,n))-V(k)*V(n)*(cos(Theta(n)-Theta(k))+1*i*sin(Theta(n)-Theta(k)))*conj(-Y(k,n))-1*i*V(n)^2*shunt(idxsht);
                
            end
        end
    end
end
Pflow = real(S);
Qflow = imag(S);
end
