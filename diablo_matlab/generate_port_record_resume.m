% Resume the port record after an interruption. Finds the last BIN file
% written under drive_mirror/diff_port, restarts from it (the streamfunction
% is recomputed from vorticity, as at the original start), and writes the
% remaining files into a new part folder with continuing numbers.
here = fileparts(mfilename('fullpath')); addpath(here);
root = fullfile(getenv('HOME'),'Documents','MATLAB','drive_mirror','diff_port');
total = 3000;
files = [dir(fullfile(root,'bin','bin*')); dir(fullfile(root,'part*','bin','bin*'))];
numbers = cellfun(@(s) str2double(s(4:end)),{files.name});
[last,i] = max(numbers);
assert(all(ismember(1:last,numbers)),'Missing files before %d.',last);
if last >= total, fprintf('Record already complete.\n'); return; end
cfg = diablo_config('case1'); op = diablo_operators(cfg);
f = read_diablo_bin(fullfile(files(i).folder,files(i).name),cfg.nx,cfg.nz);
state.omega = diablo_transform('forward',f.omega,op);
state.psi = -state.omega.*op.inverse_k2; state.psi(1,1) = 0;
state.u_hat = diablo_transform('forward',f.u,op); state.w_hat = diablo_transform('forward',f.w,op);
state.theta = complex(zeros(op.shape)); state.step = 0; state.time = 0;
k = 2; while isfolder(fullfile(root,sprintf('part%d',k))), k = k+1; end
cfg.n_steps = 100*(total-last); cfg.save_every = 100;
cfg.write_fortran = false; cfg.write_bin = true; cfg.first_bin = last+1;
cfg.show_plots = false; cfg.plot_every = 0; cfg.progress_every = 5000;
cfg.output_folder = fullfile(root,sprintf('part%d',k));
fprintf('Resuming from file %d into %s\n',last,cfg.output_folder);
diablo_matlab(cfg,state);
fprintf('Port record complete through file %d.\n',total);
