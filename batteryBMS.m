
% clc; clear all; close all; % Commented out to allow UI execution

fprintf('Starting BMS Simulation...\n');
tic;

%% --- BATTERY PARAMETERS ---
% These values define the physical properties of our battery pack.
C_nom = 100;          % Nominal capacity in Ah (How much energy the battery can hold)
V_nom = 400;          % Nominal pack voltage in V (The 'standard' operating voltage)
V_max = 420;          % Maximum charge voltage (Stop charging here to prevent damage)
V_min = 360;          % Minimum discharge voltage (Stop discharging here to prevent over-drain)
I_max = 80;           % Maximum current in A (Safety limit for current flow)
T_max = 45;           % Maximum temperature in Celsius (Overheating threshold)
T_min = 15;           % Minimum temperature in Celsius (Cold start threshold)

% Ohmic and RC parameters for the Electrical Circuit Model (ECM)
R0    = 0.05;         % Internal resistance (Causes immediate voltage drop when current flows)
R1    = 0.02;         % RC pair resistance 1 (Models fast chemical reactions)
C1    = 1500;         % RC pair capacitance 1 (Models energy storage in chemical layers)
R2    = 0.01;         % RC pair resistance 2
C2    = 5000;         % RC pair capacitance 2
SOC_init = 0.85;      % Initial SOC = 85%
if exist('SOC_init_ui', 'var'), SOC_init = SOC_init_ui; end

SOH_init = 0.94;      % Initial SOH = 94%
NumCells_series = 4;  % 4S configuration
NumCells_parallel = 2;% 2P configuration
dt = 1;               % Time step in seconds

t_end = 3600;         % Simulate 1 hour = 3600 seconds
if exist('t_end_ui', 'var'), t_end = t_end_ui; end

% OCV-SOC LOOKUP TABLE
SOC_points = [0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0];
OCV_points = [3.0, 3.3, 3.5, 3.6, 3.65, 3.7, 3.75, 3.8, 3.9, 4.1, 4.2] * NumCells_series;

% EKF Parameters
Q_ekf = diag([1e-6, 1e-8, 1e-8]); 
R_noise = 1e-4;                
P_ekf = diag([0.01, 0.01, 0.01]); 

% Thermal Model Parameters
m_batt = 5;        % Battery mass in kg
Cp_batt = 900;     % Specific heat capacity J/(kg·K)
h_conv = 15;       % Convective heat transfer coefficient W/(m²·K)
A_surf = 0.5;      % Surface area m²
T_amb = 30;        % Ambient temperature in Celsius
if exist('T_amb_ui', 'var'), T_amb = T_amb_ui; end

% Cell Balancing Parameters
V_cells_init = [4.10, 4.05, 4.18, 3.98, 4.12, 4.07, 4.15, 4.02];
R_bal = 47;     
I_bal_nom = 4.2/47; 

%% --- PRE-ALLOCATION ---
time_array      = 1:dt:t_end;
I_array         = zeros(1, t_end);
SOC_coulomb     = zeros(1, t_end);
SOC_true        = zeros(1, t_end); 
SOC_EKF         = zeros(1, t_end);
V_terminal      = zeros(1, t_end);
V_measured      = zeros(1, t_end);
T_array         = zeros(1, t_end);
cooling_active  = zeros(1, t_end);
V_cells         = zeros(t_end, 8);
delta_V         = zeros(1, t_end);
SOH_array       = zeros(1, t_end);
R0_aged         = zeros(1, t_end);
charge_phase    = zeros(1, t_end);

% Internal states
soc_curr = SOC_init;
soc_true_curr = SOC_init;
v_rc1 = 0;
v_rc2 = 0;
T_curr = T_amb + 2; 
x_hat = [SOC_init; 0; 0];
soh_curr = SOH_init;
ah_throughput = 0;

% Initialize cell states (rough SOC to voltages)
soc_cells = (V_cells_init - 3.0) / (4.2 - 3.0);
balancing_switch = zeros(1, 8);
fault_log = {};

% Track charging durations
t_CC_end = 0;
t_CV_end = 0;

mode = 'discharge'; 
charge_submode = 0; % 1 = CC, 2 = CV

%% --- MAIN SIMULATION LOOP ---
for k = 1:t_end
    
    t = time_array(k);
    
    % --- Determine Current Profile and Mode ---
    if strcmp(mode, 'discharge')
        % Base discharge current
        I_req = 40 + 20*sin(2*pi*t/300) + 10*sin(2*pi*t/60) + randn*2;
        I_req = max(-I_max, min(I_max, I_req)); % Clamp
        
        if soc_curr < 0.2
            mode = 'charge';
            charge_submode = 1; % Start with CC
        end
    end
    
    if strcmp(mode, 'charge')
        if charge_submode == 1 % CC Phase
            I_req = -50;
            charge_phase(k) = 1;
            
            % Check transition to CV
            ocv_temp = interp1(SOC_points, OCV_points, soc_curr, 'linear', 'extrap');
            v_term_est = ocv_temp - I_req*R0 - v_rc1 - v_rc2;
            if v_term_est >= V_max
                charge_submode = 2;
                t_CC_end = max(t_CC_end, t); % crude tracker
            end
        end
        
        if charge_submode == 2 % CV Phase
            charge_phase(k) = 2;
            ocv_temp = interp1(SOC_points, OCV_points, soc_curr, 'linear', 'extrap');
            I_req = (V_max - ocv_temp) / R0;
            
            if I_req > -5 % C/20 cutoff 
                I_req = 0;
                mode = 'discharge'; 
                t_CV_end = max(t_CV_end, t);
            end
        end
        
        if soc_curr > 0.95 && charge_submode ~= 2
            mode = 'discharge';
        end
    end
    
    I_array(k) = I_req;
    
    % --- APPLY PROTECTION LOGIC ---
    % Before calculating anything else, check if our battery is in a dangerous state.
    ocv_k = interp1(SOC_points, OCV_points, max(0, min(1, soc_curr)), 'linear', 'extrap');
    v_term_k = ocv_k - I_array(k)*R0 - v_rc1 - v_rc2;
    
    % Logical checks for faults
    fault_overV   = v_term_k > V_max;    % Voltage too high
    fault_underV  = v_term_k < V_min;    % Voltage too low
    fault_overI   = abs(I_array(k)) > I_max; % Current too high
    fault_overT   = T_curr > T_max;      % Temperature too high
    fault_shortC  = abs(I_array(k)) > 2*I_max; % Extreme current (Short Circuit)
    
    % If any fault is detected, disconnect the battery (set current to 0)
    if fault_overV || fault_underV || fault_overI || fault_overT || fault_shortC
        I_array(k) = 0; % Force current to zero for safety
        fault_name = '';
        if fault_overV, fault_name = 'Over-Voltage'; end
        if fault_underV, fault_name = 'Under-Voltage'; end
        if fault_overI, fault_name = 'Over-Current'; end
        if fault_overT, fault_name = 'Over-Temperature'; end
        if fault_shortC, fault_name = 'Short-Circuit'; end
        fault_log{end+1} = struct('time', t, 'type', fault_name);
    end
    I_k = I_array(k);
    
    % --- SECTION 1: COULOMB COUNTING ---
    soc_curr = soc_curr - (dt / (C_nom * 3600)) * I_k;
    soc_true_curr = soc_true_curr - (dt / (C_nom * 3600)) * I_k; 
    SOC_coulomb(k) = soc_curr;
    SOC_true(k)    = soc_true_curr;
    
    % --- SECTION 2: RC DYNAMICS & TERMINAL VOLTAGE ---
    v_rc1 = v_rc1*exp(-dt/(R1*C1)) + I_k*R1*(1-exp(-dt/(R1*C1)));
    v_rc2 = v_rc2*exp(-dt/(R2*C2)) + I_k*R2*(1-exp(-dt/(R2*C2)));
    v_term_k = ocv_k - I_k*R0 - v_rc1 - v_rc2;
    V_terminal(k) = v_term_k;
    
    v_meas_k = v_term_k + randn*0.01;
    V_measured(k) = v_meas_k;
    
    % --- SECTION 3: EXTENDED KALMAN FILTER ---
    F = [1,  0,  0;
         0,  exp(-dt/(R1*C1)),  0;
         0,  0,  exp(-dt/(R2*C2))];
         
    soc_pred = x_hat(1) - (dt/(C_nom*3600)) * I_k;
    v_rc1_pred = x_hat(2)*exp(-dt/(R1*C1)) + I_k*R1*(1-exp(-dt/(R1*C1)));
    v_rc2_pred = x_hat(3)*exp(-dt/(R2*C2)) + I_k*R2*(1-exp(-dt/(R2*C2)));
    x_pred = [soc_pred; v_rc1_pred; v_rc2_pred];
    P_pred = F * P_ekf * F' + Q_ekf;
    
    ocv_pred = interp1(SOC_points, OCV_points, max(0, min(1, soc_pred)), 'linear', 'extrap');
    v_pred = ocv_pred - I_k*R0 - v_rc1_pred - v_rc2_pred;
    
    dOCV = interp1(SOC_points, OCV_points, min(1, soc_pred+0.001), 'linear', 'extrap') - ...
           interp1(SOC_points, OCV_points, max(0, soc_pred-0.001), 'linear', 'extrap');
    dOCV_dSOC = dOCV / 0.002;
    H = [dOCV_dSOC, -1, -1];
    
    y_innov = v_meas_k - v_pred;
    S_cov = H * P_pred * H' + R_noise;
    K_gain = P_pred * H' / S_cov;
    
    x_hat = x_pred + K_gain * y_innov;
    P_ekf = (eye(3) - K_gain * H) * P_pred;
    
    SOC_EKF(k) = x_hat(1);
    
    % --- SECTION 4: THERMAL MODEL ---
    % Calculate how much heat is being generated and dissipated.
    
    % Joule Heating: Heat = Current squared * Resistance (I^2 * R)
    Q_gen = I_k^2 * R0;
    
    % Convective Dissipation: Heat lost to the air (Cooling)
    Q_diss = h_conv * A_surf * (T_curr - T_amb);
    
    % Check if active cooling (fan) should turn on
    if T_curr > 42
        cooling_active(k) = 1;
        Q_diss = Q_diss + 200; % Add extra 200W of cooling power
    elseif T_curr < 38
        % If temperature drops below 38, turn fan off
        cooling_active(k) = 0;
    else
        % Keep current cooling state (Hysteresis to prevent flickering)
        if k>1
            cooling_active(k) = cooling_active(k-1);
        end
        if cooling_active(k) == 1
            Q_diss = Q_diss + 200;
        end
    end
    
    % Update the temperature for the next second
    T_curr = T_curr + (dt/(m_batt*Cp_batt)) * (Q_gen - Q_diss);
    T_array(k) = T_curr;
    
    % --- SECTION 5: CELL BALANCING ---
    if mod(k, 10) == 0
        v_mean = mean(V_cells_init);
        for c = 1:8
            if V_cells_init(c) > v_mean + 0.02
                V_cells_init(c) = V_cells_init(c) - I_bal_nom * R0 * 10; 
            end
        end
    end
    V_cells(k, :) = V_cells_init + (ocv_k/NumCells_series - 4.1); 
    delta_V(k) = max(V_cells(k,:)) - min(V_cells(k,:));
    
    % --- SECTION 6: SOH ESTIMATION ---
    ah_throughput = ah_throughput + abs(I_k) * dt / 3600;
    soh_curr = SOH_init - (ah_throughput / (C_nom * 1000)) * 0.2;
    SOH_array(k) = soh_curr;
    R0_aged(k) = R0 * (1 + 0.5 * (1 - soh_curr));
    
end

error_coulomb = (SOC_coulomb - SOC_true) * 100;
error_EKF     = (SOC_EKF - SOC_true) * 100;
rmse_CC       = sqrt(mean(error_coulomb.^2));
rmse_EKF      = sqrt(mean(error_EKF.^2));

toc;
fprintf('Simulation Complete.\n');

% Run the plots script
% plotResults; % Commented out - UI handles plotting dynamically now.
