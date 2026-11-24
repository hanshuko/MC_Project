function [] = print_version(setVars, output_fid)

%% PRINT_VERSION 
% takes in inputData, extracts data, and prints version data of currently
% running code to command window and output file

% Unpack data
problem_name = setVars.problem_name;
problem_des = setVars.problem_description;

% Print version data to command window
authorName = 'Hanshu Kotta';
versionNumber = 'v1.0';
fprintf('ANALOG 1D (SLAB) MONTE CARLO SIMULATION FOR MONOENERGETIC NEUTRON TRANSPORT\n\n');
fprintf('***************************************************************************\n');
fprintf('Author: %s\nVersion: %s\n', authorName, versionNumber);
fprintf('Problem: %s\nDescription: %s\n', problem_name, problem_des);
fprintf('Date and time: %s\n', datetime());
fprintf('***************************************************************************\n');

% Print version data to output file
fprintf(output_fid, 'ANALOG 1D (SLAB) MONTE CARLO SIMULATION FOR MONOENERGETIC NEUTRON TRANSPORT\n\n');
fprintf(output_fid, '***************************************************************************\n');
fprintf(output_fid, 'Author: %s\nCode Version: %s\n', authorName, versionNumber);
fprintf(output_fid, 'MATLAB Version: R2025b\n');
fprintf(output_fid, 'Date and time: %s\n', datetime());
fprintf(output_fid, 'Problem: %s\nDescription: %s\n', problem_name, problem_des);
fprintf(output_fid, 'Execution Time: PENDING\n');
fprintf(output_fid, '***************************************************************************\n');
