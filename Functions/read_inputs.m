function [inputData, setVars] = read_inputs(file_name)

%% READ_INPUTS 
% takes in file_name, extracts data, checks for any user input errors, 
% and packs data to struct inputData

%% Read txt file from Inputs folder
% file_name = 'input_file_format.txt';
input_file = fullfile('Inputs', file_name);
if ~isfile(input_file)
    error('File name does not exist in Inputs folder, check for typo');
end

% Initialize vars that may be left blank
interface = [];
rng_seed = [];

lines = readlines(input_file);

for ii = 1:numel(lines)
    % Drop # comments and blank lines
    line = extractBefore([char(lines(ii)) '#'], '#'); % Extract info before comment symbol
    line = strtrim(line); % Remove leading and trailing whitespace from strings
    if isempty(line) || ~contains(line, '=') 
        continue; % break and continue to next line (ii)
    end

    % Extract string information and trim leading and trailing spaces
    key = strtrim(extractBefore(line, '='));
    val = strtrim(extractAfter(line, '='));

    switch key
        case 'problem_name'
            problem_name = val; 
        case 'problem_description'
            problem_description = val;
        case 'num_histories'
            num_histories = str2double(val);
        case 'rng_seed'
            if isempty(val)
                rng_seed = [];
            else
                rng_seed = str2double(val);
            end
        case 'L_slab'
            L_slab = str2double(val);
        case 'interface'
            if isempty(val)
                interface = [];
            else
                interface = sscanf(val, '%f')';
            end
        case 'cells'
            cells = sscanf(val, '%f')';
        case 'Sigma_a'
            Sigma_a = sscanf(val, '%f')';
        case 'Sigma_s'
            Sigma_s = sscanf(val, '%f')';
        case 'Q_region'
            Q_region = sscanf(val, '%f')';
        case 'bc_left'
            bc_left = val;
        case 'bc_right'
            bc_right = val;
        case 'tally_flux'
            tally_flux = strcmpi(val, 'true');
        otherwise
            warning('Unrecognized input variable: %s', key);
    end
end

%% Error Checking
% Check that region arrays have equal lengths
lens = [numel(cells), numel(Q_region), numel(Sigma_a), numel(Sigma_s)];
if any(lens ~= lens(1)) % check if any elements are 1 and return bool
    error('Input error: cells, Q_region, Sigma_a, and Sigma_s must all have equal lengths');
end

% If interface is not empty, require strictly increasing values in (0, L_slab)
if ~isempty(interface)
    if any(diff(interface) <= 0) || any(interface <= 0) || any(interface >= L_slab)
        error('Input error: interface must be strictly increasing and satisfy 0 < interface < L_slab');
    end
end

% Check number of cells and interface inputs
if numel(cells) ~= numel(interface) + 1
    error('Input error: number of regions in cells must equal numel(interface) + 1');
end

% Bourdary condition inputs can only be of two options
if ~ismember(lower(bc_left), {'v', 'r'})
    error('Input error: bc_left must be v (vacuum) or r (reflective)');
end
if ~ismember(lower(bc_right), {'v', 'r'})
    error('Input error: bc_right must be v (vacuum) or r (reflective)');
end

% Values that must be non negative
if any(Sigma_a < 0) || any(Sigma_s < 0)
    error('Input error: Sigma_a and Sigma_s must not contain negative values');
end
if L_slab <= 0
    error('Input error: Length of slab must be a positive value');
end
if any(Q_region < 0)
    error('Input error: Q_region must not contain negative values');
end
if any(Sigma_a + Sigma_s <= 0)
    error('Input error: Combination of Sigma_a and Sigma_s at each region must be greater than 0');
end

% Ensure all required inputs were provided
requiredVariables = {'problem_name','problem_description','num_histories', ...
    'L_slab','cells','Q_region','Sigma_a','Sigma_s','bc_left','bc_right','tally_flux'};
for variableName = requiredVariables
    if ~exist(variableName{1}, 'var') % check if variable exixts in workspace
        error('Missing required input variable: %s', variableName{1});
    end
end

fprintf('Input file validated successfully\n\n');

%% Save Data
xset = [interface L_slab];
region_xvals = zeros(1, sum(cells)+1);
region_start_xval = 0;
region_start_length = 1;
for jj = 1:numel(cells)
    region_end_xval = xset(jj);
    region_end_length = region_start_length + cells(jj);
    
    region_xvals(region_start_length:region_end_length) = linspace(region_start_xval, region_end_xval, cells(jj)+1);
    
    cell_Sigma_a(region_start_length:region_end_length-1) = Sigma_a(jj);
    cell_Sigma_s(region_start_length:region_end_length-1) = Sigma_s(jj);
    cell_Sigma_t(region_start_length:region_end_length-1) = Sigma_a(jj) + Sigma_s(jj);
    cell_Q(region_start_length:region_end_length-1) = Q_region(jj);
    
    region_start_xval = region_end_xval;
    region_start_length = region_end_length;
end

cell_dx = diff(region_xvals);

% pack all data into a struct
inputData.problem_name = problem_name;
inputData.problem_description = problem_description;

inputData.region_xvals = region_xvals;
inputData.cell_Sigma_a = cell_Sigma_a;
inputData.cell_Sigma_s = cell_Sigma_s;
inputData.cell_Sigma_t = cell_Sigma_t;
inputData.cell_Q = cell_Q;
inputData.cell_dx = cell_dx;

inputData.problem_name = problem_name;
inputData.problem_description = problem_description;
inputData.num_histories = num_histories;
inputData.rng_seed = rng_seed;
inputData.bc_left = bc_left;
inputData.bc_right = bc_right;
inputData.tally_flux = tally_flux;
inputData.cells = cells;
inputData.Q_region = Q_region;
inputData.xset = xset;
inputData.interface = interface;

% Pack requiredVariables
setVars.problem_name = problem_name;
setVars.problem_description = problem_description;
setVars.num_histories = num_histories;
setVars.L_slab = L_slab;
setVars.cells = cells;
setVars.Q_region = Q_region;
setVars.Sigma_a = Sigma_a;
setVars.Sigma_s = Sigma_s;
setVars.bc_left = bc_left;
setVars.bc_right = bc_right;
setVars.tally_flux = tally_flux;


