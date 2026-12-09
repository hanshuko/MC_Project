function [] = print_outputs(setVars, outputData, output_fid)

%% PRINT_OUTPUTS
% takes in outputData, prints to output file and generates plots 

%% Input / Output Data
file_name = setVars.problem_name;
cells = setVars.cells;
Q_region = setVars.Q_region;
Sigma_a = setVars.Sigma_a;
Sigma_s = setVars.Sigma_s;
num_histories = setVars.num_histories;
bc_left = setVars.bc_left;
bc_right = setVars.bc_right;

region_edges = outputData.region_edges;
region_lengths = diff(region_edges); % Region lengths from region edges
cell_x_centers = outputData.cell_x_centers;
cell_x_edges = outputData.cell_x_edges;
leakage_count = outputData.leakage_count;
absorption_count = outputData.absorption_count;
avg_scatter_count = outputData.avg_scatter_count;
net_current = outputData.net_current;
flux = outputData.flux;
std_flux = outputData.std_flux;
rel_err_flux = outputData.rel_err_flux;
std_current = outputData.std_current;
rel_err_current = outputData.rel_err_current;

% net_current_response = outputData.net_current_response;
% flux_response = outputData.flux_response;

%% Print simulation inputs to output file
fprintf(output_fid, '\nRUN DETAILS:\n');
fprintf(output_fid, 'Number of histories: %d\n', num_histories);
fprintf(output_fid, 'Boundary conditions: left = %s, right = %s\n', bc_left, bc_right);

if isfield(outputData, 'rng_seed') && ~isempty(outputData.rng_seed)
    fprintf(output_fid, 'RNG seed (start): %d\n', outputData.rng_seed);
else
    fprintf(output_fid, 'RNG seed (start): (not specified)\n');
end

for regionIndex = 1:numel(cells)
    fprintf(output_fid, '\nREGION %d:\n', regionIndex);

    fprintf(output_fid, 'Geometry: ');
    fprintf(output_fid, 'Length = %g, Cells = %d\n', region_lengths(regionIndex), cells(regionIndex));
   
    fprintf(output_fid, 'Materials: ');
    fprintf(output_fid, 'Q = %g, Sigma_a = %g, Sigma_s = %g\n', Q_region(regionIndex), Sigma_a(regionIndex), Sigma_s(regionIndex));
end

%% Print simulation outputs to output file
fprintf(output_fid, '\nLEAKAGE / ABSORPTION / SCATTERING RESULTS:\n');
fprintf(output_fid, 'Left leakage (J at x=0): %g\n', net_current(1));
fprintf(output_fid, 'Right leakage (J at x=L): %g\n', net_current(end));
fprintf(output_fid, 'Leakage Count: %d\n', leakage_count);
fprintf(output_fid, 'Absorption Count: %d\n', absorption_count);
fprintf(output_fid, 'Average Scatter Count: %g\n', avg_scatter_count);

x_target = 5;
i_left  = find(cell_x_centers < x_target, 1, 'last');
i_right = find(cell_x_centers > x_target, 1, 'first');
flux_at_5 = interp1(cell_x_centers([i_left i_right]), flux([i_left i_right]), x_target);
fprintf('\nFlux at x = %g (interpolated): %g\n', x_target, flux_at_5);
fprintf(output_fid, '\nFlux at x = %g (interpolated): %g\n', x_target, flux_at_5);

fprintf(output_fid, '\nFLUX RESULTS:\n');
fprintf(output_fid, 'Cell Center\t Flux\t Standard Deviation\t Relative Error\n');
for i = 1:numel(flux)
    fprintf(output_fid, '%g\t\t\t %g\t %g\t\t %g\n', cell_x_centers(i), flux(i), std_flux(i), rel_err_flux(i));
end

fprintf(output_fid, '\nNET CURRENT RESULTS:\n');
fprintf(output_fid, 'Cell Edges\t Net Current\t Standard Deviation\t Relative Error\n');
for i = 1:numel(net_current)
    fprintf(output_fid, '%g\t\t\t %g\t\t %g\t\t\t %g\n', cell_x_edges(i), net_current(i), std_current(i), rel_err_current(i));
end

if isfield(outputData, 'rng_seed') && ~isempty(outputData.rng_seed)
    fprintf(output_fid, '\nRUN CONTINUATION INFO:\n');
    fprintf(output_fid, 'rng type: %s\n', outputData.saved_rng_state.Type);
    fprintf(output_fid, 'rng state:\n');
    fprintf(output_fid, '%u\n', outputData.saved_rng_state.State);
end


%% Plot
figure(1)
subplot(2,2,1)
hold on; grid on; box on;
errorbar(cell_x_centers, flux, std_flux, 'LineWidth', 1.5);
% plot(cell_x_centers, flux, 'LineWidth', 2);
% plot(cell_x_centers, flux_response, 'LineWidth', 2);
xlabel('x');
ylabel('Flux [n/(cm^2\cdot s)]');
title('Flux Distribution');
for ii = 1:length(region_edges)
    xline(region_edges(ii), '--k', 'LineWidth', 1);
end
% legend('Flux', 'Region boundaries', 'Location', 'best');

% Save figure
fig_name = ['Outputs/Figures/', file_name, '.jpeg'];
saveas(gcf, fig_name);

figure(1)
subplot(2,2,2)
hold on; grid on; box on;
errorbar(cell_x_edges, net_current, std_current, 'LineWidth', 1.5);
% plot(cell_x_edges, net_current, 'LineWidth', 2);
% plot(cell_x_edges, net_current_response, 'LineWidth', 2);
yline(0, '--k');
xlabel('x');
ylabel('Net current [n/(cm^2\cdot s)]');
title('Net Current Distribution');
for ii = 1:length(region_edges)
    xline(region_edges(ii), '--k', 'LineWidth', 1);
end

figure(1)
subplot(2,2,3)
hold on; grid on; box on;
plot(cell_x_centers, rel_err_flux.*100, 'LineWidth', 2);
xlabel('x')
ylabel('Relative Error (%)');
title('Flux Relative Error');

figure(1)
subplot(2,2,4)
hold on; grid on; box on;
plot(cell_x_edges, rel_err_current.*100, 'LineWidth', 2);
xlabel('x')
ylabel('Relative Error (%)');
title('Net Current Relative Error');


