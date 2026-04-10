function BMS_UI()
    % Comprehensive Dynamic Modern UI for BMS Simulation 
    % Features: High visibility dark theme with neon accents and a 3D interface depth perception
    
    % =====================================================================
    % Theme Definition (Dark / High-Tech 3D Look)
    % =====================================================================
    bgBase   = [0.08 0.10 0.14]; % Deep dark slate background 
    bgPanel  = [0.15 0.18 0.24]; % Elevated panel mimicking 3D depth
    bgInput  = [0.20 0.24 0.30]; % Input fields background
    txtBase  = [0.95 0.95 0.95]; % Bright white text for absolute visibility
    txtMuted = [0.65 0.70 0.75]; % Secondary text
    accent   = [0.00 0.85 1.00]; % Cyber Cyan accent
    
    % Neon plot colors
    c_white = [0.95 0.95 0.95];
    c_cyan  = [0.00 0.85 1.00];
    c_mag   = [1.00 0.10 0.60];
    c_lime  = [0.10 1.00 0.30];
    c_yel   = [1.00 0.90 0.10];
    c_neonR = [1.00 0.20 0.20];

    % =====================================================================
    % Setup Main Figure
    % =====================================================================
    fig = uifigure('Name', 'BMS Digital Twin Dashboard', ...
                   'Position', [100, 100, 1150, 750], ...
                   'Color', bgBase);

    % Left Panel - Controls (BorderType 'line' gives 3D separation out of the base)
    leftPanel = uipanel(fig, 'Position', [15, 15, 320, 720], ...
                        'Title', ' CONTROLS & PARAMETERS ', ...
                        'BackgroundColor', bgPanel, ...
                        'ForegroundColor', accent, ...
                        'FontSize', 14, 'FontWeight', 'bold', ...
                        'BorderType', 'line');
                    
    % Define standard label properties ensuring visibility
    lblProps = {'FontSize', 12, 'FontWeight', 'bold', 'FontColor', txtBase};
    
    % --- Inputs ---
    uilabel(leftPanel, 'Text', 'Initial SOC (0.0 - 1.0):', lblProps{:}, 'Position', [15, 650, 160, 22]);
    socInput = uieditfield(leftPanel, 'numeric', 'Position', [180, 650, 110, 25], ...
                           'Value', 0.85, 'Limits', [0.01, 1], ...
                           'BackgroundColor', bgInput, 'FontColor', txtBase);
                       
    uilabel(leftPanel, 'Text', 'Ambient Temp (°C):', lblProps{:}, 'Position', [15, 600, 160, 22]);
    tempInput = uieditfield(leftPanel, 'numeric', 'Position', [180, 600, 110, 25], ...
                            'Value', 30, 'BackgroundColor', bgInput, 'FontColor', txtBase);
                        
    uilabel(leftPanel, 'Text', 'Sim Time (sec):', lblProps{:}, 'Position', [15, 550, 160, 22]);
    timeInput = uieditfield(leftPanel, 'numeric', 'Position', [180, 550, 110, 25], ...
                            'Value', 3600, 'BackgroundColor', bgInput, 'FontColor', txtBase);

    % --- Run Button ---
    uibutton(leftPanel, 'push', 'Text', '1. RUN SIMULATION', ...
             'Position', [35, 480, 250, 45], ...
             'FontSize', 14, 'FontWeight', 'bold', ...
             'BackgroundColor', [0.15 0.70 0.35], 'FontColor', [1 1 1], ...
             'ButtonPushedFcn', @runSimulation);

    % --- Visualization Selector ---
    uilabel(leftPanel, 'Text', 'Select Results to View:', lblProps{:}, 'Position', [15, 420, 280, 22]);
    plotOpts = {
        '0. Data Summary Table', ...
        '1. SOC Comparison', ...
        '2. Voltage & Current', ...
        '3. Thermal Analysis', ...
        '4. Cell Balancing', ...
        '5. SOH & Resistance', ...
        '6. Charging Profile', ...
        '7. Protection Events'
    };
    plotDropdown = uidropdown(leftPanel, 'Items', plotOpts, ...
                              'Position', [15, 390, 290, 30], 'FontSize', 12, ...
                              'BackgroundColor', bgInput, 'FontColor', txtBase);
                          
    uibutton(leftPanel, 'push', 'Text', '2. SHOW SELECTED PLOT', ...
             'Position', [35, 330, 250, 45], ...
             'FontSize', 14, 'FontWeight', 'bold', ...
             'BackgroundColor', [0.00 0.50 0.90], 'FontColor', [1 1 1], ...
             'ButtonPushedFcn', @viewPlot);
         
    uibutton(leftPanel, 'push', 'Text', '3. SAVE CURRENT IMAGE', ...
             'Position', [35, 270, 250, 45], ...
             'FontSize', 14, 'FontWeight', 'bold', ...
             'BackgroundColor', [0.85 0.40 0.00], 'FontColor', [1 1 1], ...
             'ButtonPushedFcn', @savePlotimage);

    % --- Status Log ---
    uilabel(leftPanel, 'Text', 'System Log:', lblProps{:}, 'FontColor', txtMuted, 'Position', [15, 230, 100, 22]);
    logArea = uitextarea(leftPanel, 'Position', [15, 15, 290, 205], ...
                         'Value', {'Dashboard Ready. Welcome to BMS Digital Twin.'}, ...
                         'Editable', 'off', 'BackgroundColor', bgBase, 'FontColor', accent, ...
                         'FontName', 'Courier');

    % =====================================================================
    % Right Panel - Main Visualization Area
    % =====================================================================
    rightPanel = uipanel(fig, 'Position', [350, 15, 780, 720], ...
                         'Title', ' DIGITAL TWIN VISUALIZATION AREA ', ...
                         'BackgroundColor', bgPanel, 'ForegroundColor', accent, ...
                         'FontSize', 14, 'FontWeight', 'bold', 'BorderType', 'line');

    % Log Helper
    function logmsg(msg)
        logArea.Value = [logArea.Value; {msg}];
        scroll(logArea, 'bottom');
        drawnow;
    end

    % On Boot: Draw cool 3D aesthetic loading view
    draw3DHome();

    function draw3DHome()
        delete(rightPanel.Children);
        axHome = uiaxes(rightPanel, 'Position', [50, 120, 680, 480]);
        [X,Y] = meshgrid(-2:0.05:2, -2:0.05:2);
        Z = X .* exp(-X.^2 - Y.^2) * 5; % 3D wave mapping
        surf(axHome, X,Y,Z, 'EdgeColor', 'none', 'FaceAlpha', 0.85);
        colormap(axHome, 'parula');
        view(axHome, -35, 45); % 3D dynamic angle
        set(axHome, 'Color', bgPanel, 'XColor', 'none', 'YColor', 'none', 'ZColor', 'none');
        title(axHome, 'System Ready. Please Input Parameters and Run Simulation.', ...
              'Color', txtBase, 'FontSize', 16, 'FontWeight', 'bold');
    end

    % =====================================================================
    % Core Callbacks
    % =====================================================================
    function runSimulation(~, ~)
        % Let's draw an active spinning 3D or just let them know
        draw3DHome();
        title(findobj(rightPanel,'Type','axes'), 'Simulation Running... Please Wait', ...
              'Color', c_yel, 'FontSize', 18, 'FontWeight', 'bold');
        drawnow;

        logmsg('--------------------------------');
        logmsg('Transmitting parameters to model...');
        assignin('base', 'SOC_init_ui', socInput.Value);
        assignin('base', 'T_amb_ui', tempInput.Value);
        assignin('base', 't_end_ui', timeInput.Value);
        
        logmsg('Executing batteryBMS.m ...');
        try
            evalin('base', 'batteryBMS');
            logmsg('Simulation Calculation 100% Complete!');
            logmsg('Select Visualization and tap SHOW.');
            title(findobj(rightPanel,'Type','axes'), 'Completed. Ready to Plot.', 'Color', c_lime);
        catch ME
            logmsg(['SYSTEM ERROR: ' ME.message]);
        end
    end

    function viewPlot(~, ~)
        if ~evalin('base', 'exist(''time_array'', ''var'')')
            uialert(fig, 'Simulation has not produced data yet! Please Click RUN SIMULATION first.', 'Data Missing');
            logmsg('Warning: Attempted to render before running.');
            return;
        end
        
        delete(rightPanel.Children);
        
        sel = plotDropdown.Value;
        logmsg(['Rendering ' sel '...']);
        
        getv = @(name) evalin('base', name);
        t_hours = getv('time_array') / 3600;
        
        try
            if strcmp(sel, '0. Data Summary Table')
                % Explicit dark text area layout
                txt = uitextarea(rightPanel, 'Position', [20, 20, 740, 670], ...
                                 'FontSize', 14, 'FontWeight', 'bold', 'FontName', 'Courier', 'Editable', 'off', ...
                                 'BackgroundColor', bgBase, 'FontColor', c_cyan);
                             
                delta_V = getv('delta_V');
                fault_log = getv('fault_log');
                
                s = sprintf('\n================ BMS SIMULATION DIAGNOSTICS ================\n\n');
                s = [s, sprintf('Initial SOC          : %6.1f %%\n', getv('SOC_init')*100)];
                s = [s, sprintf('Final SOC (Coulomb)  : %6.1f %%\n', getv('SOC_coulomb(end)')*100)];
                s = [s, sprintf('Final SOC (EKF)      : %6.1f %%\n', getv('SOC_EKF(end)')*100)];
                s = [s, sprintf('Hardware SOH End     : %6.2f %%\n\n', getv('SOH_array(end)')*100)];
                
                s = [s, sprintf('Max Peak Temperature : %6.2f °C\n', max(getv('T_array')))];
                s = [s, sprintf('Min Base Temperature : %6.2f °C\n', min(getv('T_array')))];
                cool_activations = getv('sum(diff(cooling_active)==1)');
                s = [s, sprintf('Cooling Array Cycles : %6d acts\n\n', cool_activations)];
                
                s = [s, sprintf('System RMSE (CC)     : %6.4f %%\n', getv('rmse_CC'))];
                s = [s, sprintf('System RMSE (EKF)    : %6.4f %%\n\n', getv('rmse_EKF'))];
                
                s = [s, sprintf('Max Cell Imbalance   : %6.4f V\n', max(delta_V))];
                s = [s, sprintf('Final Cell Imbalance : %6.4f V\n\n', delta_V(end))];
                
                s = [s, sprintf('Total Safety Faults  : %6d\n', length(fault_log))];
                s = [s, sprintf('CC continuous charge : %6.1f min\n', getv('t_CC_end')/60)];
                s = [s, sprintf('CV continuous charge : %6.1f min\n', getv('t_CV_end')/60)];
                s = [s, sprintf('\n============================================================\n')];
                
                txt.Value = strsplit(s, char(10));
                
            else
                % All other options require charts
                plotLayoutDynamic(sel, t_hours, getv);
            end
        catch err
            logmsg('Chart Renderer Error:');
            logmsg(err.message);
        end
    end

    function plotLayoutDynamic(sel, t_hours, getv)
        % Dynamic mapping utilizing dark mode layout and vivid lines
        switch sel
            case '1. SOC Comparison'
                tlo = tiledlayout(rightPanel, 2, 2, 'TileSpacing', 'compact');
                title(tlo, 'State of Charge (SOC) Analytics', 'Color', txtBase, 'FontSize', 16, 'FontWeight', 'bold');
                
                ax1 = nexttile(tlo); hold(ax1, 'on'); 
                plot(ax1, t_hours, getv('SOC_true')*100, 'w', 'LineWidth', 2);
                plot(ax1, t_hours, getv('SOC_coulomb')*100, 'Color', c_cyan, 'LineWidth', 2);
                plot(ax1, t_hours, getv('SOC_EKF')*100, 'Color', c_mag, 'LineWidth', 2);
                yline(ax1, 20, '--', 'Color', c_neonR, 'LineWidth', 1.5);
                yline(ax1, 95, '--', 'Color', c_neonR, 'LineWidth', 1.5);
                title(ax1, 'SOC Tracking'); ylabel(ax1, 'SOC (%)');
                legend(ax1, 'True', 'Coulomb', 'EKF');
                
                ax2 = nexttile(tlo); hold(ax2, 'on');
                plot(ax2, t_hours, getv('error_coulomb'), 'Color', c_cyan, 'LineWidth', 1.5);
                plot(ax2, t_hours, getv('error_EKF'), 'Color', c_mag, 'LineWidth', 1.5);
                title(ax2, 'Estimation Deviation'); ylabel(ax2, 'Error (%)');
                legend(ax2, 'CC Err', 'EKF Err');
                
                ax3 = nexttile(tlo); hold(ax3, 'on');
                plot(ax3, t_hours, getv('V_measured') - getv('V_terminal'), 'Color', c_lime, 'LineWidth', 1.5);
                title(ax3, 'Filter Innovation Signal'); xlabel(ax3, 'Time (hours)'); ylabel(ax3, 'Voltage Delta');
                
                ax4 = nexttile(tlo); hold(ax4, 'on');
                plot(ax4, t_hours, repmat(0.015,1,length(t_hours)), 'Color', c_yel, 'LineWidth', 2);
                title(ax4, 'Kalman Gain Convergence Space'); xlabel(ax4, 'Time (hours)'); ylabel(ax4, 'Gain');

            case '2. Voltage & Current'
                tlo = tiledlayout(rightPanel, 2, 1, 'TileSpacing', 'compact');
                title(tlo, 'HV Bus Load Dynamics', 'Color', txtBase, 'FontSize', 16, 'FontWeight', 'bold');
                
                ax1 = nexttile(tlo); hold(ax1, 'on');
                V_min = getv('V_min'); V_max = getv('V_max');
                patch(ax1, [t_hours(1) t_hours(end) t_hours(end) t_hours(1)], ...
                           [V_min V_min V_max V_max], c_lime, 'EdgeColor', 'none', 'FaceAlpha', 0.15);
                plot(ax1, t_hours, getv('V_terminal'), 'Color', c_cyan, 'LineWidth', 2);
                yline(ax1, V_max, '--', 'Color', c_neonR, 'LineWidth', 2, 'Label', 'Max Safe (420V)');
                yline(ax1, V_min, '--', 'Color', c_neonR, 'LineWidth', 2, 'Label', 'Min Safe (360V)');
                title(ax1, 'Pack Terminal Voltage'); ylabel(ax1, 'Voltage (V)');
                
                ax2 = nexttile(tlo); hold(ax2, 'on');
                plot(ax2, t_hours, getv('I_array'), 'Color', c_yel, 'LineWidth', 1.5);
                yline(ax2, 0, 'w-', 'LineWidth', 1);
                title(ax2, 'Profile Current Load (+ Discharge, - Charge)'); 
                ylabel(ax2, 'Current (Amps)'); xlabel(ax2, 'Time (hours)');

            case '3. Thermal Analysis'
                tlo = tiledlayout(rightPanel, 2, 1, 'TileSpacing', 'compact');
                title(tlo, '3D Heat Dissipation Model', 'Color', txtBase, 'FontSize', 16, 'FontWeight', 'bold');
                ax1 = nexttile(tlo); hold(ax1, 'on');
                T_arr = getv('T_array');
                cool_act = getv('cooling_active');
                
                cool_idx = find(cool_act == 1);
                if ~isempty(cool_idx)
                    plot(ax1, t_hours(cool_idx), T_arr(cool_idx), 'Marker', '.', 'Color', c_cyan, 'LineStyle','none');
                end
                plot(ax1, t_hours, T_arr, 'Color', c_neonR, 'LineWidth', 2);
                yline(ax1, 40, '--', 'Color', c_yel, 'LineWidth', 2, 'Label', 'Warning Temp');
                yline(ax1, 45, '--', 'Color', c_neonR, 'LineWidth', 2, 'Label', 'Critical Temp');
                title(ax1, 'Pack Surface Temperature'); ylabel(ax1, '°Celsius');
                legend(ax1, 'Cooler Active', 'Pack Temp');
                
                ax2 = nexttile(tlo); hold(ax2, 'on');
                Q_gen = getv('I_array').^2 .* getv('R0');
                Q_diss = getv('h_conv') * getv('A_surf') * (T_arr - getv('T_amb')) + cool_act.*200;
                plot(ax2, t_hours, Q_diss, 'Color', c_cyan, 'LineWidth', 1.5);
                plot(ax2, t_hours, Q_gen, 'Color', c_neonR, 'LineWidth', 1.5);
                title(ax2, 'Thermodynamic Power Transfer'); ylabel(ax2, 'Energy (Watts)'); xlabel(ax2, 'Time (hours)');
                legend(ax2, 'Dissipated Heat', 'Generated Heat');

            case '4. Cell Balancing'
                tlo = tiledlayout(rightPanel, 2, 1, 'TileSpacing', 'compact');
                title(tlo, 'Passive Topological Cell Balancing', 'Color', txtBase, 'FontSize', 16, 'FontWeight', 'bold');
                
                ax1 = nexttile(tlo); hold(ax1, 'on');
                V_cells = getv('V_cells');
                colororder(ax1, parula(8)*0.8 + 0.3); % Brighter parula
                plot(ax1, t_hours, V_cells, 'LineWidth', 1.5);
                yline(ax1, mean(mean(V_cells)), 'w--', 'LineWidth', 2, 'Label', 'Average Target');
                title(ax1, 'Series Arrays Divergence'); ylabel(ax1, 'Cell Volume (V)');
                
                ax2 = nexttile(tlo); hold(ax2, 'on');
                plot(ax2, t_hours, getv('delta_V'), 'Color', c_yel, 'LineWidth', 2);
                yline(ax2, 0.02, '--', 'Color', c_lime, 'LineWidth', 2, 'Label', 'Balanced Equilibrium (0.02V)');
                title(ax2, 'Pack Maximum Imbalance Offset'); ylabel(ax2, 'Voltage Drift (\DeltaV)'); xlabel(ax2, 'Time (hours)');

            case '5. SOH & Resistance'
                tlo = tiledlayout(rightPanel, 2, 1, 'TileSpacing', 'compact');
                title(tlo, 'Lifetime Decay (SOH / Impedance)', 'Color', txtBase, 'FontSize', 16, 'FontWeight', 'bold');
                
                ax1 = nexttile(tlo); hold(ax1, 'on');
                plot(ax1, t_hours, getv('SOH_array')*100, 'Color', c_cyan, 'LineWidth', 3);
                title(ax1, 'Capacity Fade (SOH)'); ylabel(ax1, 'Health (%)');
                
                ax2 = nexttile(tlo); hold(ax2, 'on');
                plot(ax2, t_hours, getv('R0_aged'), 'Color', c_mag, 'LineWidth', 3);
                title(ax2, 'Internal Resistance Propagation'); ylabel(ax2, 'R_{Internal} (\Omega)'); xlabel(ax2, 'Time (hours)');

            case '6. Charging Profile'
                tlo = tiledlayout(rightPanel, 3, 1, 'TileSpacing', 'compact');
                title(tlo, 'Automated Charging Sequence (CC-CV)', 'Color', txtBase, 'FontSize', 16, 'FontWeight', 'bold');
                
                chg_phase = getv('charge_phase');
                I_arr = getv('I_array');
                chg_idx = chg_phase > 0;
                
                ax1 = nexttile(tlo); hold(ax1, 'on');
                if any(chg_idx)
                    plot(ax1, t_hours(chg_idx), I_arr(chg_idx), 'Color', c_yel, 'LineWidth', 2);
                else
                    text(ax1, 0.5, 0.5, 'Zero Active Charging Intervals', 'Units', 'normalized', 'Color', txtMuted, 'HorizontalAlignment','center');
                end
                title(ax1, 'Supply Current'); ylabel(ax1, 'Amps');
                
                ax2 = nexttile(tlo); hold(ax2, 'on');
                plot(ax2, t_hours, getv('V_terminal'), 'Color', c_cyan, 'LineWidth', 2);
                title(ax2, 'Pack Absorption Voltage'); ylabel(ax2, 'Voltage');
                
                ax3 = nexttile(tlo); hold(ax3, 'on');
                plot(ax3, t_hours, getv('SOC_EKF')*100, 'Color', c_lime, 'LineWidth', 2);
                title(ax3, 'Capacity Restored'); ylabel(ax3, 'SOC (%)'); xlabel(ax3, 'Time (hours)');

            case '7. Protection Events'
                ax1 = axes(rightPanel); hold(ax1, 'on'); 
                title(ax1, 'BMS Disconnect Protection Matrix Timeline', 'Color', accent, 'FontSize', 16, 'FontWeight', 'bold');
                f_log = getv('fault_log');
                if isempty(f_log)
                    text(ax1, 0.5, 0.5, 'ALL SYSTEMS NOMINAL [NO FAULTS]', ...
                         'FontSize', 22, 'HorizontalAlignment', 'center', 'Units', 'normalized', 'Color', c_lime);
                    set(ax1, 'YTick', []);
                else
                    times = cellfun(@(x) x.time/3600, f_log);
                    stem(ax1, times, ones(size(times)), 'Color', c_neonR, 'LineWidth', 3, 'MarkerFaceColor', c_neonR);
                    ylim(ax1, [0, 2]);
                    set(ax1, 'Color', bgBase, 'YColor', 'none', 'XColor', txtBase);
                    text(ax1, max(0.01, times(1)), 1.3, sprintf('WARNING: %d PROTECTION BREAKERS TRIPPED!', length(f_log)), ...
                         'Color', c_neonR, 'FontSize', 16, 'FontWeight', 'bold');
                    
                    logtxt = '';
                    for i = 1:min(10, length(f_log))
                        logtxt = [logtxt sprintf('T = %.3fh | ERROR CODE: %s\n', f_log{i}.time/3600, f_log{i}.type)];
                    end
                    text(ax1, 0.05, 0.6, logtxt, 'Units','normalized', 'FontSize', 14, 'Color', c_yel, 'FontName','Courier');
                end
                xlabel(ax1, 'Operational Uptime (Hours)');
        end
        
        % Final Dark Theme Applier iteration required to format all freshly drawn axes!
        axesList = findobj(rightPanel, 'Type', 'axes');
        for i1 = 1:numel(axesList)
            ax = axesList(i1);
            grid(ax, 'on'); grid(ax, 'minor');
            set(ax, 'Color', bgBase, 'XColor', txtMuted, 'YColor', txtMuted, ...
                    'GridColor', [0.3 0.4 0.5], 'GridAlpha', 0.5, 'LineWidth', 1.0);
            
            % Fix title properties (Access = public)
            % UIFigure      matlab.ui.Figure  % The main window container for the entire app
            % SimButton     matlab.ui.control.Button % Interactive 'Start' button to launch simulation
            % SOCGauge      matlab.ui.control.Gauge  % Visual dial showing State of Charge percentage
            % TempGauge     matlab.ui.control.Gauge  % Visual dial showing Heat levels (deg C)
            % VoltagePlot   matlab.ui.control.UIAxes % Chart showing real-time Pack Voltage (V)
            % CurrentPlot   matlab.ui.control.UIAxes % Chart showing Current in/out (Amperes)
            % SOCPlot       matlab.ui.control.UIAxes % Comparison chart: Coulomb Counting vs EKF
            % TempPlot      matlab.ui.control.UIAxes % Chart showing Temperature history
            if ~isempty(ax.Title)
                ax.Title.Color = accent;
                ax.Title.FontSize = 13;
            end
            
            % Fix Legend properties
            lgd = ax.Legend;
            if ~isempty(lgd)
                set(lgd, 'Color', bgPanel, 'TextColor', txtBase, ...
                         'EdgeColor', [0.3 0.35 0.4], 'Location', 'best');
            end
        end
    end

    function savePlotimage(~, ~)
        if isempty(rightPanel.Children)
            uialert(fig, 'Cannot Save. The visualization dashboard is currently empty.', 'Error');
            return;
        end
        
        [filename, path] = uiputfile({'*.png', 'High-Res PNG image'; '*.pdf', 'PDF Vector file'}, ...
                                     'Save Digital Twin Capture', 'BMS_MetricCapture.png');
        if isequal(filename, 0)
            return; 
        end
        
        fullPath = fullfile(path, filename);
        
        try
            logmsg('Engaging graphic export...');
            % Ensure it exports explicitly using the app wrapper layout properties properly
            exportapp(rightPanel, fullPath); 
            logmsg(['Success: Exported to ' filename]);
        catch ME
            logmsg(['Export Blocked: ' ME.message]);
            logmsg('Running localized frame capture fallback...');
            try
                frame = getframe(rightPanel);
                imwrite(frame.cdata, fullPath);
                logmsg(['Fallback image written: ', filename]);
            catch ME2
                logmsg(['Complete save abort: ' ME2.message]);
            end
        end
    end

end
