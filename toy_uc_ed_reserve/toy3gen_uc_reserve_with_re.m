% Author: Sojin Park, PhD Student in Electrical and Computer Engineering, UT Austin
%% Unit commitment - bidirectional reserve assuming - with RE reserve & with requirement(func of D)
yalmip('clear')
clc; 
clear;

%% TimeFrame

T = 24;

%% Import Data

% Demand Data
% Demand [MW], illustrative 24-hour profile
Pdem = [900 880 880 890 920 980 1050 1120 1180 1210 1220 1210 1190 1200 1220 1250 1280 1300 1290 1260 1200 1120 1020 950]';
% Renewable Data
% Renewable output [MW], illustrative solar-shaped profile
Pre = [0 0 0 0 0 10 30 60 90 120 140 150 150 140 120 90 60 30 10 0 0 0 0 0]';
RE_up = 100;
RE_dw = 100;
NumRE = length(RE_up);

% Generator Data
GenCoal_min = 350;
GenCoal_max = 600;
GenCoal_ru = GenCoal_max*1.4;
GenCoal_rd = GenCoal_max*1.4;
GenCoal_up = GenCoal_max*0.023;
GenCoal_dw = GenCoal_max*0.023;
GenCoal_mst = 6; %16
GenCoal_mrt = 8;
GenCoal_a = 20;
GenCoal_b = 2000;
NumGenCoal = length(GenCoal_min);


GenCC_min = 200;
GenCC_max = 500;
GenCC_ru = GenCC_max*2.96;
GenCC_rd = GenCC_max*2.98;
GenCC_up = GenCC_max*0.049;
GenCC_dw = GenCC_max*0.05;
GenCC_mst = 3;
GenCC_mrt = 4;
GenCC_a = 45;
GenCC_b = 1000;
NumGenCC = length(GenCC_min);

GenMR_min = 300;
GenMR_max = 300;
GenMR_ru = 0;
GenMR_rd = 0;
GenMR_up = 0;
GenMR_dw = 0;
GenMR_mst = 0;
GenMR_mrt = 0;
GenMR_a = 0;
GenMR_b = 0;
NumGenMR = length(GenMR_min);

Gen_min = [GenCoal_min; GenCC_min; GenMR_min];
Gen_max = [GenCoal_max; GenCC_max; GenMR_max];
Gen_ru = [GenCoal_ru; GenCC_ru; GenMR_ru];
Gen_rd = [GenCoal_rd; GenCC_rd; GenMR_rd];
Gen_mst = [GenCoal_mst; GenCC_mst];
Gen_mrt = [GenCoal_mrt; GenCC_mrt];
Gen_up = [GenCoal_up; GenCC_up; GenMR_up];
Gen_dw = [GenCoal_dw; GenCC_dw; GenMR_dw];

%Reserve Data
Rrequp = Pdem*0.01;
Rreqdw = Pdem*0.01;

%Cost Data
Coal_st = 10000;
CC_st = 2000;
MR_st = 0;

Coal_rc = 5;
CC_rc = 3;
MR_rc = 0;
RE_rc = 2;

Gen_st = [Coal_st; CC_st; MR_st];
Gen_rc = [Coal_rc; CC_rc; MR_rc];
Gen_a = [GenCoal_a; GenCC_a; GenMR_a];
Gen_b = [GenCoal_b; GenCC_b; GenMR_b];

%% Decision Variable (Generator)

Pgen = sdpvar(T,NumGenCoal+NumGenCC+NumGenMR); 
Ugen = binvar(T,NumGenCoal+NumGenCC+NumGenMR);
Ugenv = binvar(T,NumGenCoal+NumGenCC+NumGenMR);   %state variation timing
Ugent = sdpvar(1,NumGenCoal+NumGenCC+NumGenMR);
Ugenst = sdpvar(1,NumGenCoal+NumGenCC+NumGenMR);
Rgenup = sdpvar(T,NumGenCoal+NumGenCC+NumGenMR);
Rgendw = sdpvar(T,NumGenCoal+NumGenCC+NumGenMR);
Rreup = sdpvar(T,NumRE);
Rredw = sdpvar(T,NumRE);
Pre_sc = sdpvar(T,NumRE);
beta = sdpvar(T,NumRE);

%% Constraint 0 -- Beta

STBE = [0 <= beta <= 1, Pre_sc == beta.*Pre];

%% Constraint 1 -- Power Balance (Gen == Dem) 

GenTotal = sum(Pgen,2); %Total generator output 
STPowerBalance = [GenTotal + Pre_sc  == Pdem]; %G=D

%% Constraint 2 -- Generator Min/Max 

%Min
GenMin = [];
for num = 1:NumGenCoal+NumGenCC+NumGenMR
GenMin = [GenMin, Ugen(:,num)*Gen_min(num,1) + Rgendw(:,num) - Pgen(:,num) <= 0];
end 

%Max
GenMax = [];
for num = 1:NumGenCoal+NumGenCC+NumGenMR
GenMax = [GenMax, Pgen(:,num) + Rgenup(:,num)- Ugen(:,num)*Gen_max(num,1) <= 0];
end

STMinMax = [GenMin,GenMax];

%% Constraint 3 -- Ramp Up/Down of Generator 

GenRU = [];
for num = 1:NumGenCoal+NumGenCC+NumGenMR
    for t = 1:T-1
%        GenRU = [GenRU, abs(Pgen(t+1,num) + Rgenup(t+1,num) - Pgen(t,num)) <= Gen_ru(num,1)]; 
        GenRU = [GenRU, abs(Pgen(t+1,num) - Pgen(t,num)) <= Gen_ru(num,1)]; 
    end
end


GenRD = [];
for num = 1:NumGenCoal+NumGenCC+NumGenMR
    for t = 1:T-1
%        GenRD = [GenRD, abs(Pgen(t,num)-Pgen(t+1,num) +Rgendw(t+1, num)) <= Gen_rd(num,1)];
        GenRD = [GenRD, abs(Pgen(t,num)-Pgen(t+1,num)) <= Gen_rd(num,1)];
    end 
end

STRURD = [GenRU, GenRD];

%% Constraint 5 -- Minimum Run Time & Minimum Start Time

T_ramp0 = ones(T,1);
T_ramp1 = -1*ones(T-1,1);
a_ramp = diag(T_ramp0);
b_ramp = diag(T_ramp1,-1);
c_ramp=a_ramp+b_ramp; 
t23 = ones(T-1,1);

MR = [];
MRGenBase = [];
i=1;
while i <= (NumGenCoal+NumGenCC)
    for k = 0:T-ceil(Gen_mrt(i))
        MRGenBase = [MRGenBase; zeros(1,k),ones(1,ceil(Gen_mrt(i))),zeros(1,T-ceil(Gen_mrt(i))-k)];
    end
    MRGen = [MRGenBase; zeros(ceil(Gen_mrt(i))-1,T)];
    MR = [MR; ceil(Gen_mrt(i))*(c_ramp.*[0;t23])*Ugen(:,i) <= MRGen.*[0;t23]*Ugen(:,i)];
    i=i+1;
    MRGenBase = [];
end


MS=[];
MSGenBase = [];
i = 1;
while i <= (NumGenCoal+NumGenCC)
    MST = ceil(Gen_mst(i));
    if MST >= T
        MS = [MS; sum(Ugen(:,i)) == T*Ugen(0,i) ];
    else
        for k = 0:T-MST
            MSGenBase = [MSGenBase; zeros(1,k),ones(1,MST),zeros(1,T-MST-k)];
        end
        MRGen = [MSGenBase; zeros(MST-1,T)];
        MS = [MS; MST*(-c_ramp.*[0;t23])*Ugen(:,i) <= MST - MRGen.*[0;t23]*Ugen(:,i)];
    end
    i=i+1;
    MSGenBase = [];
end


STMRMS = [MR, MS];


%% Constraint 6 -- the number of starts

GENMR = [Ugen(:,NumGenCoal+NumGenCC+1:end) == 1];   % must-run unit is always on 
GENSU = [sum(Ugen,1) == Ugent]; 

GENST = [];
i = 1;
while i <= (NumGenCoal+NumGenCC+NumGenMR)
    GENST = [GENST, Ugenv(:,i) >= (c_ramp.*[0;t23])*Ugen(:,i)];
    i = i+1;
end
GENST = [GENST, Ugenst == sum(Ugenv,1) + Ugen(1,:)];


STST = [GENMR, GENSU, GENST];


%% Constraint 7 -- Reserve

%Up Reserve
ReUP = [];
for num = 1:NumGenCoal+NumGenCC+NumGenMR
ReUP = [ReUP, Rgenup(:,num) - Ugen(:,num)*Gen_up(num,1) <= 0];
end 

ReREUP = [];
for num = 1:NumRE
ReREUP = [ReREUP, Rreup(:,num) - (1-beta).*Pre(:,num) <= 0;];
end 

%Down Reserve
ReDW = [];
for num = 1:NumGenCoal+NumGenCC+NumGenMR
ReDW = [ReDW, Rgendw(:,num) - Ugen(:,num)*Gen_dw(num,1) <= 0];
end 

ReREDW = [];
for num = 1:NumRE
ReREDW = [ReREDW, Rredw(:,num) - Pre_sc(:,num) <= 0];
end 

%Requirements
ReqUP = [sum(Rgenup,2) + sum(Rreup,2) >= Rrequp];
ReqDW = [sum(Rgendw,2) + sum(Rredw,2) >= Rreqdw];

STRE = [ReUP,ReREUP, ReDW, ReREDW, ReqUP, ReqDW];


%% Decision Variables Total 

Xref = [Pgen, Ugen,Ugenv, Rgenup, Rgendw, Rreup, Rredw, beta];
Xref_g = [Ugent, Ugenst];

%% Constraints Total 

STBound = [Xref >= 0, Xref_g >=0];
Constraints = [STBound, STBE, STPowerBalance, STMRMS, STST, STRE, STRURD, STMinMax]; 

%% Objective Function 

ObjGen = [sum(Pgen*Gen_a) + sum(Ugen*Gen_b) + sum(Ugenst*Gen_st) + sum(Rgenup*Gen_rc) + sum(Rgendw*Gen_rc)];
ObjFunc = [ObjGen];

%% Solve the Problem 

options = sdpsettings('solver','gurobi','verbose',1);
sol = optimize(Constraints,ObjFunc,options);

% Analyze error flags
if sol.problem == 0
% Extract and display value
solution = value(Xref);
else
display('Hmm, something went wrong!');
sol.info
yalmiperror(sol.problem)
end


value(GenTotal)
value(Pdem)
A = value(Pgen)
B = value(Rgenup)
C = value(Rgendw)
BB = value(Rreup)
CC = value(Rredw)

D = sum(value(Pgen), 2)
E = Pdem
%F = value(Pre_curt)
G = value(beta)
H = value(Pre_sc)
GH = value(beta.*Pre)
RR = [value(Ugen)]
RRR = [value(Ugent)]
UU = [value(Ugenst)]
UUU = [value(Ugenv)]
on_gen = [value(sum(Ugen, 2))]

Plist = [Pdem, value(Pgen(:,NumGenCoal+NumGenCC+1:NumGenCoal+NumGenCC+NumGenMR)),...
    value(Pgen(:,1:NumGenCoal)),value(Pgen(:,NumGenCoal++1:NumGenCoal+NumGenCC)),...
    value(Pre_sc)]
UPlist = [value(Rgenup(:,1:NumGenCoal)), value(Rgenup(:,NumGenCoal+1:NumGenCoal+NumGenCC)),...
    value(Rreup)]
DWlist = [value(Rgendw(:,1:NumGenCoal)), value(Rgendw(:,NumGenCoal+1:NumGenCoal+NumGenCC)),...
    value(Rredw)]