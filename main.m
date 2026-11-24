close all
clear
clc

input_fileName = 'project_check_12.txt';

% Starts an execution timer 
start_time = tic;

% Read inputData and verify
[inputData, setVars] = read_inputs(input_fileName);

% Run MC simulation
outputData = mc_solver(inputData);

% Open output text file for writing
output_fileName = ['Outputs/' inputData.problem_name '.txt']; 
output_fid = fopen(output_fileName, 'w');

% Print version data
print_version(setVars, output_fid)

% Print output data
print_outputs(setVars, outputData, output_fid)

% Print run details to output file and command window
end_time = toc(start_time);
fprintf('\nExecution time: %f seconds\n', end_time);

% Close the output file
fclose(output_fid);

% Replace PENDING placeholder in the header with measured runtime
file_text = fileread(output_fileName);
file_text = strrep(file_text, 'Execution Time: PENDING', sprintf('Execution Time: %f seconds', end_time));
output_fid = fopen(output_fileName, 'w');
fprintf(output_fid, '%s', file_text);
fclose(output_fid);