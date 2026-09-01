clc; 
clear vars; 
throttle = 1:1:100; 
n = (8.45/6.36); 
kv = 980; 
V = 11.1; 
rpm = V*kv*(throttle/100); 
sf = rpm/60; 
bpf = 2*sf; 
eigenmode = (1:10)';
eigenfrequency = [68.7618;
                  68.7901;
                  68.8065;
                  68.8456;
                  90.7853;
                  90.7971;
                  90.8342;
                  90.859;
                  233.996;
                  236.063];
figure(1);
clf;
hold on; grid on; box on;

% Plot Horizontal Eigenfrequency Lines
for k = 1:length(eigenfrequency)
    if k == 1
        yline(eigenfrequency(k), 'b--', 'LineWidth', 1.2, ...
            'DisplayName', 'Frame Eigenmodes');
    else
        yline(eigenfrequency(k), 'b--', 'LineWidth', 1.2, ...
            'HandleVisibility', 'off'); % Hide duplicate legend entries
    end
end

% Plot Excitation Rays
plot(rpm, sf, 'r-.', 'LineWidth', 1.8, 'DisplayName', '1X Shaft Frequency (N=1)');
plot(rpm, bpf, 'g-',  'LineWidth', 2.0, 'DisplayName', '2X BPF Ray (2-Blade Prop, N=2)');

%% 3. AXES & FORMATTING
title('Drone Campbell Diagram', 'FontSize', 12, 'FontWeight', 'bold');
xlabel('Motor Speed (RPM)', 'FontSize', 11, 'FontWeight', 'bold');
ylabel('Frequency (Hz)', 'FontSize', 11, 'FontWeight', 'bold');

xlim([min(rpm), max(rpm)]);
ylim([0, max(eigenfrequency) * 1.15]);

legend('Location', 'northwest');
hold off;

n_modes = length(eigenfrequency);
crossing_rpm_1x = nan(n_modes,1);
crossing_rpm_2x = nan(n_modes,1);

for k = 1:n_modes
    f = eigenfrequency(k);
    
    % 1X shaft frequency crossing (sf = f)
    if f >= min(sf) && f <= max(sf)
        crossing_rpm_1x(k) = interp1(sf, rpm, f, 'linear');
    end
    
    % 2X BPF crossing (bpf = f)
    if f >= min(bpf) && f <= max(bpf)
        crossing_rpm_2x(k) = interp1(bpf, rpm, f, 'linear');
    end
end

% Convert crossing RPMs back to throttle %
crossing_throttle_1x = interp1(rpm, throttle, crossing_rpm_1x, 'linear');
crossing_throttle_2x = interp1(rpm, throttle, crossing_rpm_2x, 'linear');

% Print results table
fprintf('\n=== Resonance Crossing Points ===\n');
fprintf('%-6s %-14s %-12s %-10s %-12s %-10s\n', ...
    'Mode', 'Eigenfreq(Hz)', '1X RPM', '1X Thr%%', '2X RPM', '2X Thr%%');
for k = 1:n_modes
    fprintf('%-6d %-14.4f %-12.1f %-10.2f %-12.1f %-10.2f\n', ...
        k, eigenfrequency(k), crossing_rpm_1x(k), crossing_throttle_1x(k), ...
        crossing_rpm_2x(k), crossing_throttle_2x(k));
end
fprintf('(NaN = that mode is never crossed within the 1-100%% throttle range)\n\n');

% Overlay crossing markers on the existing figure without disturbing it
figure(1);
hold on;
plot(crossing_rpm_1x, eigenfrequency, 'o', 'MarkerSize', 8, ...
    'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k', ...
    'DisplayName', '1X Crossings', 'LineStyle', 'none');
plot(crossing_rpm_2x, eigenfrequency, 's', 'MarkerSize', 8, ...
    'MarkerFaceColor', 'g', 'MarkerEdgeColor', 'k', ...
    'DisplayName', '2X Crossings', 'LineStyle', 'none');
legend('Location', 'northwest');
hold off;