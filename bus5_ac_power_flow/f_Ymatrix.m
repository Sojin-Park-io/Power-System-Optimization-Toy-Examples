% Author: Sojin Park, PhD Student in Electrical and Computer Engineering, UT Austin
%
% Build the bus admittance matrix from the line data
% (columns of Line: from, to, R, X, total line charging B, tap).
function [Y] = f_Ymatrix(Bus,Line)
nbuses = size(Bus,1);
nlines = size(Line,1);
Y = zeros(nbuses,nbuses);

for k = 1:nlines

    BusF = Line(k,1);
    BusT = Line(k,2);

    yline =1/(Line(k,3)+j*Line(k,4)); % series admittance 1/(R+jX)
    bshunt = 1j*Line(k,5)/2;

    Y(BusF,BusT) = -yline;  % off-diagonal
    Y(BusT,BusF) = -yline; % off-diagonal
    Y(BusF,BusF) = Y(BusF, BusF) + yline + bshunt;
    Y(BusT,BusT) = Y(BusT, BusT) + yline + bshunt;
end
end
