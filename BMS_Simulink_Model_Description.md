# BMS Simulink Model Description

## MODEL NAME: `BMS_EV_Simulink.slx`

### SUBSYSTEM 1 — Battery Equivalent Circuit Model
**Blocks needed:**
- Controlled Current Source (input: current profile `I(t)`)
- Voltage Source: Em (OCV, from 1D Lookup Table block)
  - Lookup table input: SOC, output: OCV value (use the 11-point table)
- Resistor block R0 = 0.05 Ohm (series)
- RC Branch 1: R1=0.02 Ohm in series with C1=1500F parallel combo
- RC Branch 2: R2=0.01 Ohm in series with C2=5000F parallel combo
- Voltage Measurement block → output `V_terminal`
- Current Measurement block → output `I_measured`
**Name this subsystem:** "Li-ion Battery ECM"

### SUBSYSTEM 2 — SOC Estimator (Coulomb Counting)
**Blocks:**
- Inport: `I_measured`
- Gain block: `-1/(C_nom*3600) = -1/360000`
- Integrator block (initial condition: `SOC_init = 0.85`)
- Saturation block: lower=0, upper=1
- Outport: `SOC_CC`
**Name:** "Coulomb Counting SOC"

### SUBSYSTEM 3 — SOC Estimator (EKF)
Use MATLAB Function block with this code inside:
```matlab
function [SOC_est, V_RC1_est, V_RC2_est] = EKF_step(I_k, V_meas_k, SOC_prev, V_RC1_prev, V_RC2_prev, P_prev)
  % Parameters
  dt=1; C_nom=360000; R0=0.05; R1=0.02; C1=1500; R2=0.01; C2=5000;
  SOC_bkpts=[0,0.1,0.2,0.3,0.4,0.5,0.6,0.7,0.8,0.9,1.0];
  OCV_bkpts=[3.0,3.3,3.5,3.6,3.65,3.7,3.75,3.8,3.9,4.1,4.2]*4;
  Q_noise=diag([1e-6,1e-8,1e-8]);
  R_noise=1e-4;
  
  % State prediction
  SOC_p = SOC_prev - (dt/C_nom)*I_k;
  alpha1 = exp(-dt/(R1*C1)); alpha2 = exp(-dt/(R2*C2));
  VRC1_p = V_RC1_prev*alpha1 + I_k*R1*(1-alpha1);
  VRC2_p = V_RC2_prev*alpha2 + I_k*R2*(1-alpha2);
  F=[1,0,0; 0,alpha1,0; 0,0,alpha2];
  P_p = F*P_prev*F' + Q_noise;
  
  % Observation
  OCV_p = interp1(SOC_bkpts, OCV_bkpts, max(0,min(1,SOC_p)),'linear','extrap');
  V_pred = OCV_p - I_k*R0 - VRC1_p - VRC2_p;
  dOCV = interp1(SOC_bkpts, OCV_bkpts, min(1,SOC_p+0.001),'linear','extrap') - ...
         interp1(SOC_bkpts, OCV_bkpts, max(0,SOC_p-0.001),'linear','extrap');
  dOCV_dSOC = dOCV / 0.002;
  H = [dOCV_dSOC, -1, -1];
  S = H*P_p*H' + R_noise;
  K = P_p*H'/S;
  
  innov = V_meas_k - V_pred;
  x_upd = [SOC_p;VRC1_p;VRC2_p] + K*innov;
  
  SOC_est = max(0,min(1,x_upd(1)));
  V_RC1_est = x_upd(2);
  V_RC2_est = x_upd(3);
end
```
**Wire:** `I_measured` → EKF block input 1, `V_terminal` → EKF block input 2. Use Unit Delay blocks for `SOC_prev`, `VRC1_prev`, `VRC2_prev`, `P_prev`.
**Outport:** `SOC_EKF`

### SUBSYSTEM 4 — Thermal Model
**Blocks:**
- Math Function block: I² (use Product block: I×I)
- Gain: R0 (gives `Q_gen = I²R0`)
- Subtract block: `Q_gen - Q_diss`
- Gain: `1/(m*Cp) = 1/4500`
- Integrator (initial condition: 28°C)
- Outport: `T_battery`
- Feedback path: T → Subtract block to compute `Q_diss = h*A*(T - T_amb)`
  - Use Constant block (T_amb=30), Subtract, Gain (h*A = 15*0.5 = 7.5)
**Name:** "Thermal Model"

### SUBSYSTEM 5 — Protection Logic
**Blocks:**
- Relay block for each fault (6 total):
  - Over-voltage: ON if V > 420, OFF if V < 418
  - Under-voltage: ON if V < 360, OFF if V > 362
  - Over-current: ON if |I| > 80, OFF if |I| < 78
  - Over-temp: ON if T > 45, OFF if T < 43
  - Short-circuit: ON if |I| > 160, OFF if |I| < 155
- Logical OR block combining all faults → `fault_any`
- Switch block: if `fault_any=1`, output `I=0` (disconnect)
  - if `fault_any=0`, output `I=I_normal`
**Name:** "Protection & Fault Detection"

### SUBSYSTEM 6 — Cell Balancing Logic
For each of 8 cells:
- Integrator (initial SOC from init values)
- Compute cell voltage: `V_cell = OCV(SOC_cell)` via Lookup Table
- Compare with mean voltage (use Mean block or manual sum/8)
- Switch: if `V_cell > V_mean + 0.02` → enable balancing discharge
- Balancing current source: `I_bal = 0.089A`
**Name:** "Cell Balancing"

### SUBSYSTEM 7 — CC-CV Charging Controller
Use Stateflow Chart with 3 states:
- **State IDLE:** default, waiting
- **State CC_CHARGE:** 
  - Entry: `I = -50A` (constant)
  - Transition to CV_CHARGE: when `V_terminal >= 420V`
- **State CV_CHARGE:**
  - Entry: `V = 420V`, compute `I = (420 - OCV)/R0`
  - Transition to IDLE: when `abs(I) < 5A`
**Name:** "CC-CV Charge Controller"

### TOP-LEVEL SIMULINK WIRING
- `I_profile` → Protection Switch → Battery ECM subsystem → `V_terminal`, `I_measured`
- `V_terminal` → SOC_CC subsystem → `SOC_CC`
- `V_terminal` + `I_measured` → EKF subsystem → `SOC_EKF`
- `I_measured` → Thermal Model → `T_battery`
- `T_battery` → Protection Logic (over-temp input)
- `V_terminal` → Protection Logic (over-voltage input)
- `V_terminal` + `I_measured` → Cell Balancing subsystem

**Scopes:**
- `Scope_SOC`: SOC_CC, SOC_EKF
- `Scope_Voltage`: V_terminal
- `Scope_Current`: I_measured
- `Scope_Temp`: T_battery
- `Scope_Cells`: all 8 cell voltages
- `Scope_Faults`: all 5 fault signals

**Simulation settings:**
- Solver: `ode23t` (stiff, good for RC circuits)
- Stop time: `3600`
- Max step size: `1`
- Save to workspace: all signals as timeseries
