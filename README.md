# MC_Project
Nuclear Reactor Physics - Analog 1D (Slab) Monte Carlo for Monoenergetic Neutron Transport

# Input File Details:

Run Details: This section specifies the simulation settings
  problem_name defines the name used for the output file
  problem_description provides a brief description of the problem
  num_histories sets the total number of neutron histories simulated
  rng_seed optionally specifies the random number generator seed to allow reproducibility between runs
  
Geometry: The geometry section defines the dimensions of the slab 
  L_slab specifies the total slab length in centimeters
  interface defines the locations of material interfaces along the slab; These locations divide the slab into separate material regions
  If no interfaces are specified, the problem consists of a single material region  
  
Materials: This section defines the spatial discretization and material properties of each region
  cells specifies the number of cells assigned to each region
  Sigma_a and Sigma_s define the macroscopic absorption and scattering cross sections, respectively, in units of inverse centimeters
  Q_region specifies the isotropic neutron source strength in each region
  The number of entries in these parameters corresponds to the number of material regions, with each entry assigned to its respective region
  
Boundary Conditions: The final section specifies the boundary condition at each outer edge of the slab 
  bc_left and bc_right define the left and right boundary condition
  A value of v specifies a vacuum boundary, where neutrons leaving the slab are terminated, while r specifies a reflective boundary, where neutrons are reflected back into the slab

* Do not use brackets to surround the values
* Do not surround problem name and description with quotations
* Ensure the input file is saved as .txt within the Inputs folder

# Solver Run Details:
* Open main.m
* Replace input_fileName with the name of the user defined input text file using single quotations
* Run main.m

# Output Details:
* Version details will be printed to the command window and a 4 panel figure will be populated
* Version details and solver outputs will be stored as a text file within the Outputs folder; Figures sub-folder will contain the flux cuve only

The output text file provides a summary of the simulation setup, execution details, and neutron transport results. It begins with general run information, including the problem name and description, code and MATLAB versions, execution time, number of neutron histories, boundary conditions, and random number generator seed. It lists the geometry and material properties for each region, followed by overall simulation results, including neutron leakage, absorption count, average number of scattering events, and the interpolated flux at a specified location. The Flux Results and Net Current Results tables report the calculated flux at each cell center and net current at each cell edge, respectively, along with their corresponding standard deviations and relative errors. Finally, the output includes the random number generator state, which allows the simulation to be continued from where the previous run ended.


