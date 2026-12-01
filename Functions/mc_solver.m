function outputData = mc_solver(inputData)

% Unpack inputData struct
N = inputData.num_histories;
region_Qs = inputData.Q_region;
region_edges = [0 inputData.xset];
region_lengths = diff(region_edges);

cell_dx = inputData.cell_dx;
cell_x = inputData.region_xvals;
Sigma_a = inputData.cell_Sigma_a;
Sigma_s = inputData.cell_Sigma_s;
Sigma_t = inputData.cell_Sigma_t;
cell_Q = inputData.cell_Q;

bc_left = inputData.bc_left;
bc_right = inputData.bc_right;

% Set seed if inputData.rng_seed is provided
if isfield(inputData, 'rng_seed') && ~isempty(inputData.rng_seed) && ~isnan(inputData.rng_seed)
    rng(inputData.rng_seed);
    outputData.rng_seed = inputData.rng_seed;
end

% Propability of birth in each region
P_region_birth_denom = region_lengths * region_Qs';
P_region_birth = (region_lengths .* region_Qs) ./ P_region_birth_denom;
P_region_birth_cum = cumsum(P_region_birth); % cumulative values

% Probability of absorption or scattering in each region
P_absorb = Sigma_a ./ Sigma_t;
P_scatter = Sigma_s ./ Sigma_t;

% Initialize counts and tallies
leakage_count = 0;
absorption_count = 0;
scatter_count = 0;

current_tally = zeros(1, length(Sigma_t)+1);
current_tally_sq = zeros(1, length(Sigma_t)+1);
flux_tally = zeros(1, length(Sigma_t));
flux_tally_sq = zeros(1, length(Sigma_t));

for ii = 1:N

    % Initialize scores
    current_score = zeros(1, length(Sigma_t)+1);
    flux_score = zeros(1, length(Sigma_t));

    % Sample neutron position (x)
    % Determine region of birth
    region_now = find(rand() <= P_region_birth_cum, 1, 'first');
    % Dertermine x location in region
    x_now = rand() * region_lengths(region_now) + sum(region_lengths(1:region_now-1));
    % Determine cell location
    cell_now = find(x_now < cell_x, 1) - 1;
    % Sample neutron direction (mu)
    mu_now = 2 * rand() - 1;

    neutron_alive = 1;

    while neutron_alive == 1

        % Distance to closest boundary
        if mu_now < 0
            dist2_bound = x_now - cell_x(cell_now);
            bound_x = cell_x(cell_now);
            bound_ind = cell_now;
        else
            dist2_bound = cell_x(cell_now+1) - x_now;
            bound_x = cell_x(cell_now+1);
            bound_ind = cell_now + 1;
        end
    
        % Sample distance to collision
        s_now = -log(rand()) / Sigma_t(cell_now);
        s_now_xdir = s_now * abs(mu_now);

        % Check new position
        if s_now_xdir > dist2_bound % neutron has reached cell boundary
            if bound_x == 0 % neutron is at L bc
                if strcmpi(bc_left,'r') % reflective bc
                    mu_now = -mu_now; 
                    x_now = bound_x;
                    continue
                else % vacuum bc
                    current_score(1,bound_ind) = current_score(1,bound_ind) + sign(mu_now); % Score neutron crossings
                    neutron_alive = 0; % neutron leaked out of system, end history
                    leakage_count = leakage_count + 1;
                    continue
                end
            elseif bound_x == region_edges(end) % neutron is at R bc
                if strcmpi(bc_right,'r') % reflective bc
                    mu_now = -mu_now; 
                    x_now = bound_x;
                    continue
                else % vacuum bc
                    current_score(1,bound_ind) = current_score(1,bound_ind) + sign(mu_now); % Score neutron crossings
                    neutron_alive = 0; % neutron leaked out of system, end history
                    leakage_count = leakage_count + 1;
                    continue
                end
            else % neutron proceeds to next cell
                current_score(1,bound_ind) = current_score(1,bound_ind) + sign(mu_now); % Score neutron crossings
                x_now = bound_x;
                cell_now = cell_now + sign(mu_now);
                continue
            end
         
        else % neutron remains in same cell with collision - sample scattering or absorption
            % Score track length
            flux_score(cell_now) = flux_score(cell_now) + (1/Sigma_t(cell_now));
            x_now = x_now + s_now_xdir * sign(mu_now); % new location
            if rand() < P_scatter(cell_now)
                mu_now = 2 * rand() - 1; % neurton scatters with new angle
                scatter_count = scatter_count + 1;
                continue
            else 
                neutron_alive = 0; % neutron absorption, end history
                absorption_count = absorption_count + 1; 
                continue
            end
        end
          
    end

    % End of a neutron history due to leakage or absorption
    current_tally = current_tally + current_score; % sum of scores from each history 
    current_tally_sq = current_tally_sq + current_score.^2; % sum of scores squared from each history 
    flux_tally = flux_tally + flux_score; 
    flux_tally_sq = flux_tally_sq + flux_score.^2; 
end

%% Check
N_check = leakage_count + absorption_count;
if N_check == N
    fprintf('Monte Carlo simulated successfully...\n\n')
else
    warning('History check failed: N = %d, leakage = %d, absorption = %d', N, leakage_count, absorption_count)  
end

%% Stats calculations
% Current and flux calculations [n / (cm^2 * s)]
net_current = P_region_birth_denom * current_tally / N; 
% net_current_response = current_tally / N; 
flux = P_region_birth_denom * flux_tally ./ N ./ cell_dx;
% flux_response = flux_tally ./ N ./ cell_dx;

% Relative error R and standard deviation of the mean
rel_err_flux = sqrt(flux_tally_sq ./ (flux_tally.^2) - 1/N);
std_flux = flux .* rel_err_flux;

rel_err_current = sqrt(current_tally_sq ./ (current_tally.^2) - 1/N);
std_current = abs(net_current) .* rel_err_current;

%% Pack output data
outputData.region_edges = region_edges;
outputData.cell_x_centers = 0.5 * (cell_x(1:end-1) + cell_x(2:end));
outputData.cell_x_edges = cell_x; 

outputData.leakage_count = leakage_count;
outputData.absorption_count = absorption_count;
outputData.avg_scatter_count = scatter_count / N;

outputData.net_current = net_current;
outputData.flux = flux;

outputData.std_flux = std_flux;
outputData.rel_err_flux = rel_err_flux;
outputData.std_current = std_current;
outputData.rel_err_current = rel_err_current;

% Set seed if inputData.rng_seed is provided
if isfield(inputData, 'rng_seed') && ~isempty(inputData.rng_seed) && ~isnan(inputData.rng_seed)
    outputData.saved_rng_state = rng;
end

% outputData.net_current_response = net_current_response;
% outputData.flux_response = flux_response;

