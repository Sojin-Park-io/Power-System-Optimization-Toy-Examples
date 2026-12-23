% Author: Sojin Park, PhD Student in Electrical and Computer Engineering, UT Austin
%
% Net active and reactive power injection at every bus for a given state.
function [p,q] = f_PowerCalculation(V,Theta, G,B)
nbuses = size(B,1);
p = zeros(nbuses,1);
q = p;
for k = 1:nbuses
    for n =1:nbuses
        p(k) = p(k) + V(k)*V(n)*(G(k,n)*cos(Theta(k)-Theta(n))+ B(k,n)*sin(Theta(k)-Theta(n)));
        q(k) = q(k) + V(k)*V(n)*(G(k,n)*sin(Theta(k)-Theta(n))- B(k,n)*cos(Theta(k)-Theta(n)));
    end
end
