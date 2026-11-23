close all
clear
clc

% Starts an execution timer 
start_time = tic;

inputData = read_inputs('input_file_format.txt');
outputData = mc_solver(inputData);

% opens output text file for writing
fid = fopen('Outputs/output.txt', 'w');

print_version

% Print run details to output file and command window
end_time = toc(start_time);
fprintf(fid, 'Execution time: %f seconds\n', end_time);
fprintf('Execution time: %f seconds\n', end_time);

% Close the output file
fclose(fid);