
%% ============================================================
% WATER HAMMER SIMULATION
% METHOD OF CHARACTERISTICS (MOC)
% TWO SERIES-CONNECTED PIPES WITH DIFFERENT DIAMETERS
%
% Software       : MATLAB R2026b
% Friction       : Quasi-steady Darcy-Weisbach
% Boundary       : Reservoir - Junction - Valve
%
% ============================================================

clear;
clc;
close all;

fprintf('\n');
fprintf('====================================================\n');
fprintf('       WATER HAMMER SIMULATION - MATLAB MOC\n');
fprintf('====================================================\n');

%% 1. PHYSICAL PARAMETERS

g = 9.81;
rho = 998.97;
mu = 0.938e-3;
nu = mu/rho;

H0 = 119;
Q0 = 530.1e-3/3600;

roughness = 2e-6;

%% 2. PIPE PARAMETERS

% PIPE 1
L1 = 49.3;
D1 = 0.020;
a1_reference = 1223;
N1 = 206;

% PIPE 2
L2 = 58.9;
D2 = 0.016;
a2_reference = 1254;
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

% Grid-adjusted wave speeds
% Courant number = 1

a1 = dx1/dt;
a2 = dx2/dt;

fprintf('\nPIPE PARAMETERS\n');

fprintf('Pipe 1 length       : %.3f m\n',L1);
fprintf('Pipe 1 diameter     : %.4f m\n',D1);
fprintf('Pipe 1 wave speed   : %.3f m/s\n',a1);

fprintf('Pipe 2 length       : %.3f m\n',L2);
fprintf('Pipe 2 diameter     : %.4f m\n',D2);
fprintf('Pipe 2 wave speed   : %.3f m/s\n',a2);

fprintf('Time step           : %.7f s\n',dt);
fprintf('Simulation duration : %.3f s\n',time(end));

%% 4. INITIAL FLOW CONDITIONS

V10 = Q0/A1;
V20 = Q0/A2;

Re1 = abs(V10)*D1/nu;
Re2 = abs(V20)*D2/nu;

fprintf('\nINITIAL CONDITIONS\n');

fprintf('Flow rate           : %.6f L/h\n',Q0*3600000);
fprintf('Velocity pipe 1     : %.6f m/s\n',V10);
fprintf('Velocity pipe 2     : %.6f m/s\n',V20);

fprintf('Reynolds pipe 1     : %.2f\n',Re1);
fprintf('Reynolds pipe 2     : %.2f\n',Re2);

%% 5. INITIAL FRICTION FACTORS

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

% Initial steady head at the downstream valve

Hvalve0 = H0-J1*L1-J2*L2;

fprintf('\nINITIAL HEAD CONDITIONS\n');

fprintf('Reservoir head      : %.6f m\n',H0);
fprintf('Junction head       : %.6f m\n',Hjunction0);
fprintf('Initial valve head  : %.6f m\n',Hvalve0);

%% 7. VALVE CLOSURE

% Instantaneous closure

closing_time = 0;

% For gradual closure, change this value:
% closing_time = 0.05;
% closing_time = 0.10;
% closing_time = 0.20;

%% 8. STORAGE

pressure_valve = zeros(nt,1);
valve_velocity = zeros(nt,1);

pressure_valve(1) = 0;
valve_velocity(1) = V20;

%% 9. MOC SIMULATION

fprintf('\nRUNNING MOC SIMULATION...\n');

for n = 2:nt

    %% Previous time-step values

    oldV1 = V1;
    oldH1 = H1;

    oldV2 = V2;
    oldH2 = H2;

    %% Calculate friction gradients

    J1_array = zeros(N1+1,1);
    J2_array = zeros(N2+1,1);

    for i = 1:N1+1

        Re = abs(oldV1(i))*D1/nu;

        f = friction_factor(Re,roughness,D1);

        J1_array(i) = ...
            f*oldV1(i)*abs(oldV1(i))/(2*g*D1);

    end

    for i = 1:N2+1

        Re = abs(oldV2(i))*D2/nu;

        f = friction_factor(Re,roughness,D2);

        J2_array(i) = ...
            f*oldV2(i)*abs(oldV2(i))/(2*g*D2);

    end

    %% New arrays

    newV1 = zeros(N1+1,1);
    newH1 = zeros(N1+1,1);

    newV2 = zeros(N2+1,1);
    newH2 = zeros(N2+1,1);

    %% 9A. PIPE 1 INTERIOR

    for i = 2:N1

        Cp = oldV1(i-1) ...
            + (g/a1)*oldH1(i-1) ...
            - g*J1_array(i-1)*dt;

        Cm = oldV1(i+1) ...
            - (g/a1)*oldH1(i+1) ...
            - g*J1_array(i+1)*dt;

        newV1(i) = (Cp+Cm)/2;

        newH1(i) = ...
            (a1/(2*g))*(Cp-Cm);

    end

    %% 9B. PIPE 2 INTERIOR

    for i = 2:N2

        Cp = oldV2(i-1) ...
            + (g/a2)*oldH2(i-1) ...
            - g*J2_array(i-1)*dt;

        Cm = oldV2(i+1) ...
            - (g/a2)*oldH2(i+1) ...
            - g*J2_array(i+1)*dt;

        newV2(i) = (Cp+Cm)/2;

        newH2(i) = ...
            (a2/(2*g))*(Cp-Cm);

    end

    %% 9C. UPSTREAM RESERVOIR BOUNDARY

    % Negative characteristic from the pipe interior

    Cm_reservoir = oldV1(2) ...
        - (g/a1)*oldH1(2) ...
        - g*J1_array(2)*dt;

    % Fixed reservoir head

    newH1(1) = H0;

    newV1(1) = ...
        Cm_reservoir+(g/a1)*H0;

    %% 9D. PIPE JUNCTION BOUNDARY

    % Characteristic from pipe 1

    Cp_junction = oldV1(N1) ...
        + (g/a1)*oldH1(N1) ...
        - g*J1_array(N1)*dt;

    % Characteristic from pipe 2

    Cm_junction = oldV2(2) ...
        - (g/a2)*oldH2(2) ...
        - g*J2_array(2)*dt;

    % Equal head and continuity of flow

    H_junction_new = ...
        (A1*Cp_junction-A2*Cm_junction) / ...
        (g*(A1/a1+A2/a2));

    newH1(N1+1) = H_junction_new;
    newH2(1) = H_junction_new;

    newV1(N1+1) = ...
        Cp_junction-(g/a1)*H_junction_new;

    newV2(1) = ...
        Cm_junction+(g/a2)*H_junction_new;

    %% 9E. DOWNSTREAM VALVE BOUNDARY

    % Positive characteristic from pipe interior

    Cp_valve = oldV2(N2) ...
        + (g/a2)*oldH2(N2) ...
        - g*J2_array(N2)*dt;

    current_time = time(n);

    % Prescribed valve velocity

    if closing_time <= 0

        Vvalve = 0;

    else

        Vvalve = V20*max( ...
            0,1-current_time/closing_time);

    end

    newV2(N2+1) = Vvalve;

    % Valve head

    newH2(N2+1) = ...
        (a2/g)*(Cp_valve-Vvalve);

    %% 9F. UPDATE SOLUTION

    V1 = newV1;
    H1 = newH1;

    V2 = newV2;
    H2 = newH2;

    %% 9G. RECORD PRESSURE CHANGE

    % Pressure relative to initial steady valve pressure

    pressure_valve(n) = ...
        rho*g*(H2(N2+1)-Hvalve0)/1e5;

    valve_velocity(n) = Vvalve;

end

fprintf('SIMULATION COMPLETED\n');

%% 10. RESULTS

Pmax = max(pressure_valve);
Pmin = min(pressure_valve);

[~,index_max] = max(pressure_valve);
[~,index_min] = min(pressure_valve);

fprintf('\n');
fprintf('====================================================\n');
fprintf('              SIMULATION RESULTS\n');
fprintf('====================================================\n');

fprintf('Maximum pressure change : %.6f bar\n',Pmax);
fprintf('Minimum pressure change : %.6f bar\n',Pmin);

fprintf('Time of maximum pressure: %.6f s\n',time(index_max));
fprintf('Time of minimum pressure: %.6f s\n',time(index_min));

fprintf('Peak-to-peak pressure   : %.6f bar\n',Pmax-Pmin);

fprintf('Number of time steps    : %d\n',nt);

%% 11. PRESSURE GRAPH - FULL DURATION

figure('Color','w','Name','Water Hammer Pressure - 15 s');

plot(time,pressure_valve,'b','LineWidth',1.1);

grid on;
box on;

xlabel('Time, t (s)');
ylabel('Pressure change, \Delta p (bar)');

title('Water Hammer Pressure Response - MATLAB MOC');

xlim([0 time(end)]);

set(gca,'Color','w','FontSize',11);

%% 12. PRESSURE GRAPH - FIRST 2 SECONDS

idx_2s = time <= 2;

figure('Color','w','Name','Water Hammer Pressure - 2 s');

plot(time(idx_2s),pressure_valve(idx_2s), ...
    'b','LineWidth',1.1);

grid on;
box on;

xlabel('Time, t (s)');
ylabel('Pressure change, \Delta p (bar)');

title('Water Hammer Initial Transient Response');

set(gca,'Color','w','FontSize',11);

%% 13. VALVE VELOCITY GRAPH

figure('Color','w','Name','Valve Velocity');

stairs(time,valve_velocity,'r','LineWidth',1.2);

grid on;
box on;

xlabel('Time, t (s)');
ylabel('Valve velocity (m/s)');

title('Valve Velocity Response');

xlim([0 time(end)]);

set(gca,'Color','w','FontSize',11);

%% 14. SAVE RESULTS

results_folder = fullfile(pwd,'results');

if ~exist(results_folder,'dir')
    mkdir(results_folder);
end

results_table = table( ...
    time, ...
    pressure_valve, ...
    valve_velocity, ...
    'VariableNames',{ ...
    'time_s', ...
    'pressure_change_bar', ...
    'valve_velocity_m_s'});

csv_file = fullfile( ...
    results_folder,'matlab_moc_results.csv');

writetable(results_table,csv_file);

mat_file = fullfile( ...
    results_folder,'matlab_moc_results.mat');

save(mat_file, ...
    'time', ...
    'pressure_valve', ...
    'valve_velocity', ...
    'Pmax', ...
    'Pmin', ...
    'Q0', ...
    'V10', ...
    'V20', ...
    'a1', ...
    'a2', ...
    'Hvalve0');

fprintf('\nRESULTS SAVED SUCCESSFULLY\n');

fprintf('CSV: %s\n',csv_file);
fprintf('MAT: %s\n',mat_file);

fprintf('\n====================================================\n');
fprintf('       WATER HAMMER MATLAB MOC FINISHED\n');
fprintf('====================================================\n');


%% 15. LOCAL FUNCTION: DARCY FRICTION FACTOR

function f = friction_factor(Re,roughness,D)

    if Re < 1e-12

        f = 0;
        return;

    end

    if Re <= 2320

        % Hagen-Poiseuille equation

        f = 64/Re;

    else

        % Colebrook-White equation

        f = 0.02;

        for k = 1:100

            f_old = f;

            f = 1/ ...
                (-2*log10( ...
                roughness/(3.7*D) ...
                + 2.51/(Re*sqrt(f))))^2;

            if abs(f-f_old) < 1e-10
                break;
            end

        end

    end

end
