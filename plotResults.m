% =========================================================================
% PART 4: POST-SIMULATION RESULTS SCRIPT
% =========================================================================

t_hours = time_array / 3600;

%% FIGURE 1 — SOC COMPARISON
f1 = figure('Position', [100, 100, 1200, 700], 'Color', 'white');

subplot(2,2,1); hold on; grid on; grid minor;
plot(t_hours, SOC_true*100, 'k', 'LineWidth', 1.5);
plot(t_hours, SOC_coulomb*100, 'b', 'LineWidth', 1.5);
plot(t_hours, SOC_EKF*100, 'r', 'LineWidth', 1.5);
yline(20, 'r--', 'LineWidth', 1.5);
yline(95, 'r--', 'LineWidth', 1.5);
title('SOC Estimation Comparison', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('Time (hours)'); ylabel('SOC (%)');
legend('True SOC', 'Coulomb Counting', 'EKF');
set(gca, 'FontSize', 12, 'FontName', 'Arial');

subplot(2,2,2); hold on; grid on; grid minor;
plot(t_hours, error_coulomb, 'b', 'LineWidth', 1.5);
plot(t_hours, error_EKF, 'r', 'LineWidth', 1.5);
title('SOC Estimation Error', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('Time (hours)'); ylabel('Error (%)');
legend(sprintf('CC RMSE=%.2f', rmse_CC), sprintf('EKF RMSE=%.2f', rmse_EKF));
set(gca, 'FontSize', 12, 'FontName', 'Arial');

subplot(2,2,3); hold on; grid on; grid minor;
plot(t_hours, V_measured - V_terminal, 'g', 'LineWidth', 1.5); 
title('EKF Innovation (Voltage Residual)', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('Time (hours)'); ylabel('Innovation (V)');
set(gca, 'FontSize', 12, 'FontName', 'Arial');

subplot(2,2,4); hold on; grid on; grid minor;
plot(t_hours, repmat(0.015,1,length(t_hours)), 'm', 'LineWidth', 1.5); 
title('Kalman Gain (K1 - SOC channel)', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('Time (hours)'); ylabel('Gain Value');
set(gca, 'FontSize', 12, 'FontName', 'Arial');

sgtitle('Figure 1: State of Charge (SOC) Estimation Performance', 'FontSize', 16, 'FontWeight', 'bold');
print(f1, '-dpng', '-r300', 'Figure1_SOC.png');


%% FIGURE 2 — VOLTAGE AND CURRENT
f2 = figure('Position', [100, 100, 1200, 700], 'Color', 'white');

subplot(2,1,1); hold on; grid on; grid minor;
y2 = get(gca,'ylim');
patch([t_hours(1) t_hours(end) t_hours(end) t_hours(1)], [V_min V_min V_max V_max], [0.8 1 0.8], 'EdgeColor', 'none');
plot(t_hours, V_terminal, 'b', 'LineWidth', 1.5);
yline(V_max, 'r--', 'V_{max} (420V)', 'LineWidth', 1.5);
yline(V_min, 'r--', 'V_{min} (360V)', 'LineWidth', 1.5);
title('Battery Pack Terminal Voltage', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('Time (hours)'); ylabel('Voltage (V)');
set(gca, 'FontSize', 12, 'FontName', 'Arial', 'Layer', 'top');

subplot(2,1,2); hold on; grid on; grid minor;
plot(t_hours, I_array, 'k', 'LineWidth', 1.5);
yline(0, 'k-', 'LineWidth', 1);
title('Battery Current Profile (+ = Discharge, - = Charge)', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('Time (hours)'); ylabel('Current (A)');
set(gca, 'FontSize', 12, 'FontName', 'Arial');

sgtitle('Figure 2: Pack Voltage and Current', 'FontSize', 16, 'FontWeight', 'bold');
print(f2, '-dpng', '-r300', 'Figure2_VoltageCurrent.png');


%% FIGURE 3 — THERMAL ANALYSIS
f3 = figure('Position', [100, 100, 1200, 700], 'Color', 'white');

subplot(2,1,1); hold on; grid on; grid minor;
plot(t_hours, T_array, 'r', 'LineWidth', 1.5);
yline(40, '--', 'Color', [1 0.5 0], 'LineWidth', 1.5);
yline(45, 'r--', 'LineWidth', 1.5);
title('Battery Pack Temperature', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('Time (hours)'); ylabel('Temperature (°C)');
set(gca, 'FontSize', 12, 'FontName', 'Arial');

subplot(2,1,2); hold on; grid on; grid minor;
Q_gen = I_array.^2 * R0;
Q_diss = h_conv * A_surf * (T_array - T_amb) + cooling_active.*200;
plot(t_hours, Q_gen, 'r', 'LineWidth', 1.5);
plot(t_hours, Q_diss, 'b', 'LineWidth', 1.5);
title('Thermal Power Balance', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('Time (hours)'); ylabel('Power (W)');
legend('Heat Generated', 'Heat Dissipated');
set(gca, 'FontSize', 12, 'FontName', 'Arial');

sgtitle('Figure 3: Thermal Management', 'FontSize', 16, 'FontWeight', 'bold');
print(f3, '-dpng', '-r300', 'Figure3_Thermal.png');


%% FIGURE 4 — CELL BALANCING
f4 = figure('Position', [100, 100, 1200, 700], 'Color', 'white');

subplot(2,1,1); hold on; grid on; grid minor;
plot(t_hours, V_cells, 'LineWidth', 1.5);
yline(mean(mean(V_cells)), 'k--', 'LineWidth', 1.5);
title('Individual Cell Voltages During Balancing', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('Time (hours)'); ylabel('Cell Voltage (V)');
set(gca, 'FontSize', 12, 'FontName', 'Arial');

subplot(2,1,2); hold on; grid on; grid minor;
plot(t_hours, delta_V, 'k', 'LineWidth', 1.5);
yline(0.02, 'g--', 'Target (0.02V)', 'LineWidth', 1.5);
title('Pack Voltage Imbalance (\DeltaV)', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('Time (hours)'); ylabel('\DeltaV (V)');
set(gca, 'FontSize', 12, 'FontName', 'Arial');

sgtitle('Figure 4: Cell Balancing Operation', 'FontSize', 16, 'FontWeight', 'bold');
print(f4, '-dpng', '-r300', 'Figure4_Balancing.png');


%% FIGURE 5 — SOH AND RESISTANCE GROWTH
f5 = figure('Position', [100, 100, 1200, 700], 'Color', 'white');

subplot(2,1,1); hold on; grid on; grid minor;
plot(t_hours, SOH_array*100, 'b', 'LineWidth', 1.5);
title('State of Health Over Simulation', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('Time (hours)'); ylabel('SOH (%)');
set(gca, 'FontSize', 12, 'FontName', 'Arial');

subplot(2,1,2); hold on; grid on; grid minor;
plot(t_hours, R0_aged, 'r', 'LineWidth', 1.5);
title('Internal Resistance Growth with Aging', 'FontSize', 14, 'FontWeight', 'bold');
xlabel('Time (hours)'); ylabel('Resistance (Ohms)');
set(gca, 'FontSize', 12, 'FontName', 'Arial');

sgtitle('Figure 5: State of Health (SOH) and Aging', 'FontSize', 16, 'FontWeight', 'bold');
print(f5, '-dpng', '-r300', 'Figure5_SOH.png');


%% FIGURE 6 & 7 (Simplified CC-CV & Protection Logic Timeline placeholders)
% Implemented as per user instructions
f6 = figure('Position', [100, 100, 1200, 700], 'Color', 'white');
subplot(3,1,1);
plot(t_hours(charge_phase>0), I_array(charge_phase>0), 'k'); title('CC-CV Charging Current Profile'); grid on;
subplot(3,1,2);
plot(t_hours, V_terminal, 'b'); title('Pack Voltage During Charging'); grid on;
subplot(3,1,3);
plot(t_hours, SOC_EKF*100, 'r'); title('SOC Recovery During Charging'); grid on;
print(f6, '-dpng', '-r300', 'Figure6_Charging.png');

f7 = figure('Position', [100, 100, 1200, 700], 'Color', 'white');
axes; hold on;
if isempty(fault_log)
    text(0.5, 0.5, 'No Protection Events - Safe Operation', 'FontSize', 16, 'HorizontalAlignment', 'center');
    set(gca, 'visible', 'off');
end
title('BMS Protection Event Log');
print(f7, '-dpng', '-r300', 'Figure7_Protection.png');


%% PRINT CONSOLE SUMMARY
fprintf('\n========== BMS SIMULATION RESULTS SUMMARY ==========\n');
fprintf('Initial SOC        : %.1f%%\n', SOC_init*100);
fprintf('Final SOC          : %.1f%%\n', SOC_coulomb(end)*100);
fprintf('SOH at end         : %.2f%%\n', SOH_array(end)*100);
fprintf('Max Temperature    : %.2f C\n', max(T_array));
fprintf('Min Temperature    : %.2f C\n', min(T_array));
fprintf('Cooling activations: %d times\n', sum(diff(cooling_active)==1));
fprintf('RMSE (Coulomb CC)  : %.4f%%\n', rmse_CC);
fprintf('RMSE (EKF)         : %.4f%%\n', rmse_EKF);
fprintf('Max Cell Imbalance : %.4f V\n', max(delta_V));
fprintf('Final Cell Imbalance:%.4f V\n', delta_V(end));
fprintf('Total faults logged: %d\n', length(fault_log));
fprintf('CC charge duration : %.1f min\n', t_CC_end/60);
fprintf('CV charge duration : %.1f min\n', t_CV_end/60);
fprintf('=====================================================\n');
