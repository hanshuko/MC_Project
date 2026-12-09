close all
clear
clc

%% Sigma_s2 = 0.8; Sigma_s1 = 0.8, 0.9, 0.99, 0.999, 0.9999 Plots
% Files to read
files = {
    'Outputs/project_check_1.txt'
    'Outputs/project_check_2.txt'
    'Outputs/project_check_3.txt'
    'Outputs/project_check_4.txt'
    'Outputs/project_check_5.txt'
};

% Plot figure 
figure(1)
subplot(1,2,1)
hold on; grid on; box on;
for ii = 1:numel(files)
    [x, flux, Sigma_s1] = read_flux_table(files{ii});
    plot(x, flux, 'LineWidth', 1.5, 'DisplayName', num2str(Sigma_s1));
end
xlabel('x', 'FontSize', 11);
ylabel('Flux [n/(cm^2\cdot s)]', 'FontSize', 11);
ylim([0 180])
title('Flux Comparison \Sigma_{s2} = 0.8', 'FontSize', 11);
lgd = legend('Location', 'best', 'FontSize', 12);
title(lgd, '\Sigma_{s1}', 'FontSize', 11, 'FontWeight', 'bold')
xline(5,  '--k', 'DisplayName', 'Interface')

%% Sigma_s2 = 0.99; Sigma_s1 = 0.8, 0.9, 0.99, 0.999, 0.9999 Plots
% Files to read
files = {
    'Outputs/project_check_10.txt'
    'Outputs/project_check_9.txt'
    'Outputs/project_check_8.txt'
    'Outputs/project_check_7.txt'
    'Outputs/project_check_6.txt'
};

% Plot figure 
figure(1)
subplot(1,2,2)
hold on; grid on; box on;
for ii = 1:numel(files)
    [x, flux, Sigma_s1] = read_flux_table(files{ii});
    plot(x, flux, 'LineWidth', 1.5, 'DisplayName', num2str(Sigma_s1));
end
xlabel('x', 'FontSize', 11);
ylabel('Flux [n/(cm^2\cdot s)]', 'FontSize', 11);
title('Flux Comparison \Sigma_{s2} = 0.99', 'FontSize', 11);
lgd = legend('Location', 'best', 'FontSize', 12);
title(lgd, '\Sigma_{s1}', 'FontSize', 11, 'FontWeight', 'bold')
xline(5,  '--k', 'DisplayName', 'Interface')

%% Functions
function [x, flux, Sigma_s1] = read_flux_table(filename)
    lines = readlines(filename);
    
    start = find(contains(lines, 'FLUX RESULTS:'));
    stop  = find(contains(lines, 'NET CURRENT RESULTS:'));
    data_lines = lines(start+2 : stop-2); 

    mat_line_idx = find(contains(lines, 'Materials:'), 1, 'first');
    mat_line = lines(mat_line_idx);        
    mat_vals = sscanf(mat_line, 'Materials: Q = %f, Sigma_a = %f, Sigma_s = %f');
    Sigma_s1 = mat_vals(3);
    
    x = zeros(numel(data_lines), 1);
    flux = zeros(numel(data_lines), 1);

    for i = 1:numel(data_lines)
        vals = sscanf(data_lines(i), '%f');
        x(i) = vals(1);
        flux(i) = vals(2);
    end
end