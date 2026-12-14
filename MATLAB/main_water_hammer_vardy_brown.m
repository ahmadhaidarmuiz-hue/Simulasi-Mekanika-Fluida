
%% ============================================================
% WATER HAMMER - MATLAB MOC WITH VARDY-BROWN FRICTION
% Two series-connected pipes of different diameters
% ============================================================

clear;
clc;
close all;

fprintf('\n');
fprintf('===============================================\n');
fprintf(' WATER HAMMER MATLAB MOC - VARDY-BROWN\n');
fprintf('===============================================\n');

%% 1. PHYSICAL PARAMETERS

g = 9.81;
rho = 998.97;
mu = 0.938e-3;
nu = mu/rho;

H0 = 119;
Q0 = 530.1e-3/3600;

roughness = 2e-6;

%% 2. PIPE PARAMETERS

L1 = 49.3;
D1 = 0.020;
N1 = 206;

L2 = 58.9;
D2 = 0.016;
N2 = 240;

A1 = pi*D1^2/4;
A2 = pi*D2^2/4;

%% 3. NUMERICAL PARAMETERS

dt = 1.957e-4;
tmax = 15;

nt = floor(tmax/dt)+1;
time = (0:nt-1)'*dt;

dx1 = L1/N1;
dx2 = L2/N2;

a1 = dx1/dt;
a2 = dx2/dt;

%% 4. INITIAL CONDITIONS

V10 = Q0/A1;
V20 = Q0/A2;

Re1 = abs(V10)*D1/nu;
Re2 = abs(V20)*D2/nu;

fprintf('\nINITIAL CONDITIONS\n');
fprintf('Flow rate : %.6f L/h\n',Q0*3600000);
fprintf('Velocity 1: %.6f m/s\n',V10);
fprintf('Velocity 2: %.6f m/s\n',V20);
fprintf('Reynolds 1: %.2f\n',Re1);
fprintf('Reynolds 2: %.2f\n',Re2);

%% 5. INITIAL STEADY FRICTION

f1 = friction_factor(Re1,roughness,D1);
f2 = friction_factor(Re2,roughness,D2);

J1 = f1*V10*abs(V10)/(2*g*D1);
J2 = f2*V20*abs(V20)/(2*g*D2);

%% 6. INITIAL HEAD DISTRIBUTION

x1 = (0:N1)'*dx1;
x2 = (0:N2)'*dx2;

H1 = H0-J1*x1;

Hjunction0 = H0-J1*L1;
H2 = Hjunction0-J2*x2;

V1 = V10*ones(N1+1,1);
V2 = V20*ones(N2+1,1);

Hvalve0 = H0-J1*L1-J2*L2;

%% 7. VALVE CLOSURE

% Instantaneous closure
closing_time = 0;

% Optional gradual closure:
% closing_time = 0.05;
% closing_time = 0.10;
% closing_time = 0.20;

%% 8. INITIALIZE VARDY-BROWN STATES

[~,state1] = friction_vardy_brown( ...
    V1,[],dt,D1,rho,mu,roughness,g,'initialize');

[~,state2] = friction_vardy_brown( ...
    V2,[],dt,D2,rho,mu,roughness,g,'initialize');

fprintf('\nVARDY-BROWN PARAMETERS\n');
fprintf('A* pipe 1: %.12f\n',state1.Astar);
fprintf('A* pipe 2: %.12f\n',state2.Astar);
fprintf('B* pipe 1: %.6f\n',state1.Bstar);
fprintf('B* pipe 2: %.6f\n',state2.Bstar);

%% 9. RESULT STORAGE

pressure_valve = zeros(nt,1);
valve_velocity = zeros(nt,1);

pressure_valve(1) = 0;
valve_velocity(1) = V20;

%% 10. MOC SIMULATION

fprintf('\nRUNNING VARDY-BROWN MOC SIMULATION...\n');

for n = 2:nt

    oldV1 = V1;
    oldH1 = H1;

    oldV2 = V2;
    oldH2 = H2;

    % Calculate friction using previous memory state
    [j1,~] = friction_vardy_brown( ...
        oldV1,state1,dt,D1,rho,mu,roughness,g,'calculate');

    [j2,~] = friction_vardy_brown( ...
        oldV2,state2,dt,D2,rho,mu,roughness,g,'calculate');

    newV1 = oldV1;
    newH1 = oldH1;

    newV2 = oldV2;
    newH2 = oldH2;

    %% 10A. PIPE 1 INTERIOR

    for i = 2:N1

        Cp = oldV1(i-1) ...
            + (g/a1)*oldH1(i-1) ...
            - g*j1(i-1)*dt;

        Cm = oldV1(i+1) ...
            - (g/a1)*oldH1(i+1) ...
            - g*j1(i+1)*dt;

        newV1(i) = (Cp+Cm)/2;
        newH1(i) = (a1/(2*g))*(Cp-Cm);

    end

    %% 10B. PIPE 2 INTERIOR

    for i = 2:N2

        Cp = oldV2(i-1) ...
            + (g/a2)*oldH2(i-1) ...
            - g*j2(i-1)*dt;

        Cm = oldV2(i+1) ...
            - (g/a2)*oldH2(i+1) ...
            - g*j2(i+1)*dt;

        newV2(i) = (Cp+Cm)/2;
        newH2(i) = (a2/(2*g))*(Cp-Cm);

    end

    %% 10C. UPSTREAM RESERVOIR

    Cm_reservoir = oldV1(2) ...
        - (g/a1)*oldH1(2) ...
        - g*j1(2)*dt;

    newH1(1) = H0;
    newV1(1) = Cm_reservoir+(g/a1)*H0;

    %% 10D. PIPE JUNCTION

    Cp_junction = oldV1(N1) ...
        + (g/a1)*oldH1(N1) ...
        - g*j1(N1)*dt;

    Cm_junction = oldV2(2) ...
        - (g/a2)*oldH2(2) ...
        - g*j2(2)*dt;

    Hjunction = ...
        (A1*Cp_junction-A2*Cm_junction) / ...
        (g*(A1/a1+A2/a2));

    newH1(N1+1) = Hjunction;
    newH2(1) = Hjunction;

    newV1(N1+1) = ...
        Cp_junction-(g/a1)*Hjunction;

    newV2(1) = ...
        Cm_junction+(g/a2)*Hjunction;

    %% 10E. DOWNSTREAM VALVE

    Cp_valve = oldV2(N2) ...
        + (g/a2)*oldH2(N2) ...
        - g*j2(N2)*dt;

    current_time = time(n);

    if closing_time <= 0
        Vvalve = 0;
    else
        Vvalve = V20*max(0,1-current_time/closing_time);
    end

    newV2(N2+1) = Vvalve;

    newH2(N2+1) = ...
        (a2/g)*(Cp_valve-Vvalve);

    %% 10F. UPDATE VARDY-BROWN MEMORY

    [~,state1] = friction_vardy_brown( ...
        newV1,state1,dt,D1,rho,mu,roughness,g,'update');

    [~,state2] = friction_vardy_brown( ...
        newV2,state2,dt,D2,rho,mu,roughness,g,'update');

    %% 10G. UPDATE MAIN SOLUTION

    V1 = newV1;
    H1 = newH1;

    V2 = newV2;
    H2 = newH2;

    %% 10H. RECORD RESULTS

    pressure_valve(n) = ...
        rho*g*(H2(N2+1)-Hvalve0)/1e5;

    valve_velocity(n) = V2(N2+1);

end

fprintf('SIMULATION COMPLETED\n');

%% 11. SIMULATION RESULTS

Pmax = max(pressure_valve);
Pmin = min(pressure_valve);

[~,idxMax] = max(pressure_valve);
[~,idxMin] = min(pressure_valve);

fprintf('\nSIMULATION RESULTS\n');
fprintf('Maximum pressure : %.6f bar\n',Pmax);
fprintf('Minimum pressure : %.6f bar\n',Pmin);
fprintf('Time max pressure: %.6f s\n',time(idxMax));
fprintf('Time min pressure: %.6f s\n',time(idxMin));
fprintf('Peak-to-peak     : %.6f bar\n',Pmax-Pmin);

%% 12. PRESSURE GRAPH - 15 SECONDS

figure('Color','w','Name','Vardy-Brown Pressure 15 s');

plot(time,pressure_valve,'b','LineWidth',1.1);

grid on;
box on;

xlabel('Time, t (s)');
ylabel('Pressure change, \Delta p (bar)');
title('Water Hammer Pressure - Vardy-Brown');

xlim([0 time(end)]);

%% 13. PRESSURE GRAPH - FIRST 2 SECONDS

idx2 = time <= 2;

figure('Color','w','Name','Vardy-Brown Pressure 2 s');

plot(time(idx2),pressure_valve(idx2), ...
    'b','LineWidth',1.1);

grid on;
box on;

xlabel('Time, t (s)');
ylabel('Pressure change, \Delta p (bar)');
title('Initial Water Hammer Response - Vardy-Brown');

%% 14. VALVE VELOCITY GRAPH

figure('Color','w','Name','Vardy-Brown Valve Velocity');

stairs(time,valve_velocity,'r','LineWidth',1.1);

grid on;
box on;

xlabel('Time, t (s)');
ylabel('Valve velocity (m/s)');
title('Valve Velocity Response - Vardy-Brown');

%% 15. SAVE RESULTS

resultsFolder = fullfile(pwd,'results');

if ~exist(resultsFolder,'dir')
    mkdir(resultsFolder);
end

outputFolder = fullfile(resultsFolder,'vardy_brown');

if ~exist(outputFolder,'dir')
    mkdir(outputFolder);
end

resultsTable = table( ...
    time, ...
    pressure_valve, ...
    valve_velocity, ...
    'VariableNames',{ ...
    'time_s', ...
    'pressure_change_bar', ...
    'valve_velocity_m_s'});

writetable(resultsTable, ...
    fullfile(outputFolder,'matlab_vardy_brown_results.csv'));

save(fullfile(outputFolder,'matlab_vardy_brown_results.mat'), ...
    'time','pressure_valve','valve_velocity', ...
    'Pmax','Pmin','state1','state2');

fprintf('\nRESULTS SAVED\n');
fprintf('Folder: %s\n',outputFolder);

fprintf('\nVARDY-BROWN MOC FINISHED\n');


%% 16. DARCY FRICTION FACTOR

function f = friction_factor(Re,roughness,D)

    if Re < 1e-12
        f = 0;
    elseif Re <= 2320
        f = 64/Re;
    else
        f = 0.02;

        for k = 1:100

            fold = f;

            f = 1/(-2*log10( ...
                roughness/(3.7*D) ...
                + 2.51/(Re*sqrt(f))))^2;

            if abs(f-fold) < 1e-10
                break;
            end
        end
    end
end
