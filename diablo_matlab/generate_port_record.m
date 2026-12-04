% Generate a new, self-consistent Kolmogorov record with the MATLAB Diablo port.
% Starts from the last original BIN file (bin01500), advances with the case1
% settings, and writes one physical [u, omega, w] BIN file every 100 steps
% (0.2 time units, the spacing measured in bin_stride_check.m).
% Output: drive_mirror/diff_port/ (outside the repository). See
% kolmogorov_flow/PROTOCOL_62_port_record.md for how the files will be used.
here = fileparts(mfilename('fullpath')); addpath(here);
cfg = diablo_config('case1'); op = diablo_operators(cfg);
src = fullfile(getenv('HOME'),'Documents','MATLAB','drive_mirror','diff','bin01500');
f = read_diablo_bin(src,cfg.nx,cfg.nz);
state.omega = diablo_transform('forward',f.omega,op);
state.psi = -state.omega.*op.inverse_k2; state.psi(1,1) = 0;
state.u_hat = diablo_transform('forward',f.u,op); state.w_hat = diablo_transform('forward',f.w,op);
state.theta = complex(zeros(op.shape)); state.step = 0; state.time = 0;
n_snapshots = 3000;
cfg.n_steps = 100*n_snapshots; cfg.save_every = 100;
cfg.write_fortran = false; cfg.write_bin = true; cfg.first_bin = 1;
cfg.show_plots = false; cfg.plot_every = 0; cfg.progress_every = 5000;
cfg.output_folder = fullfile(getenv('HOME'),'Documents','MATLAB','drive_mirror','diff_port');
[state,history] = diablo_matlab(cfg,state);
fprintf('Port record complete: %d BIN files in %s\n',n_snapshots,fullfile(cfg.output_folder,'bin'));
