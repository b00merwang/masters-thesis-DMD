% Code 65: untouched test on the port record (PROTOCOL_65_port_test.md,
% committed d308d8c before any test file was read). Uses the Code 64 fits
% unchanged; no refitting or selection. Port files 2101-3000 = analysis
% snapshots 2001-2900, projected onto the Code 63 basis. Run once.
clear; clc;
root = fullfile(getenv('HOME'),'Documents','MATLAB','drive_mirror');
P63 = fullfile(root,'port_record_63');
S = load(fullfile(P63,'window_050.mat'),'C','saved_cfg'); C = S.C; c63 = S.saved_cfg;
R = load(fullfile(P63,'forecasters_64','kolmogorov_flow_64_port_forecasters_results.mat'), ...
    'models','m0','bs','lin_choice','quad_choice');
assert(isequal(R.lin_choice,[2 0.1]) && isequal(R.quad_choice,[1 1e3]),'Code 64 fits changed.');
cfg.protocol = 'PROTOCOL_65_port_test.md'; cfg.protocol_commit = 'd308d8c';
cfg.window = 50; cfg.origins = 2000:20:2880; cfg.horizons = [1 5 10 20];
cfg.first_file = c63.first_file; cfg.n_test_last = 2900; cfg.primary_wins = 30;
out = fullfile(P63,'test_65'); if ~isfolder(out), mkdir(out); end
k = 256; w = cfg.window; r = C.r; q = C.q; H = max(cfg.horizons); no = numel(cfg.origins);
n0 = size(C.B,2); assert(n0 == 2000);

% ---------------------------------------------- project the test snapshots
B = [C.B zeros(r,cfg.n_test_last-n0)]; energy = zeros(1,cfg.n_test_last);
fprintf('Projecting test snapshots %d-%d (files %d-%d)...\n',n0+1,cfg.n_test_last, ...
    n0+cfg.first_file,cfg.n_test_last+cfg.first_file-1);
for first = n0+1:50:cfg.n_test_last
    idx = first:min(first+49,cfg.n_test_last); Q = readSnapshots(root,cfg,idx,k);
    energy(idx) = sum(Q.^2,1); B(:,idx) = projectBlocks(C,Q,k);
end
Q = readSnapshots(root,cfg,n0,k); energy(n0) = sum(Q.^2,1);
check_origin = relative(projectBlocks(C,Q,k),C.B(:,n0));
assert(check_origin < 1e-10,'Projection does not reproduce Code 63 at snapshot 2000.');
residual = max(energy-sum(B.^2,1),0);

% ------------------------------------------------------------- geometry
Gm.field_energy = zeros(1,H,no); Gm.persistence_energy = Gm.field_energy;
Gm.projection_energy = Gm.field_energy; Gm.unresolved_energy = Gm.field_energy;
for j = 1:no
    o = cfg.origins(j); t = o+(1:H); Qo = readSnapshots(root,cfg,o,k); Qt = readSnapshots(root,cfg,t,k);
    Gm.field_energy(1,:,j) = energy(t); Gm.projection_energy(1,:,j) = residual(t);
    Gm.persistence_energy(1,:,j) = sum((Qo-Qt).^2,1);
    Gm.unresolved_energy(1,:,j) = max(Gm.persistence_energy(1,:,j)-sum((B(:,o)-B(:,t)).^2,1),0);
end
Ct = C; Ct.B = B;

% ------------------------------------------------ measured window operators
ends = n0:cfg.n_test_last; coef = zeros(q,numel(ends)); spec = complex(zeros(r,numel(ends)));
for i = 1:numel(ends)
    coef(:,i) = fitWindowStates(Ct,B(:,ends(i)-w:ends(i))); spec(:,i) = coefficientSpectrum(Ct,coef(:,i));
end
ci = @(e) e-n0+1;
V.P = zeros(q,H,no); V.B = zeros(r,H,no); V.spectra = complex(zeros(r,H,no)); V.geometry = Gm;
frozen_P = zeros(q,H,no);
for j = 1:no
    o = cfg.origins(j);
    V.P(:,:,j) = coef(:,ci(o+(1:H))); V.B(:,:,j) = B(:,o+(1:H)); V.spectra(:,:,j) = spec(:,ci(o+(1:H)));
    frozen_P(:,:,j) = repmat(coef(:,ci(o)),1,H);
end
frozen = scoreForecast(frozen_P,advance(Ct,frozen_P,cfg.origins),V,Ct,cfg);
measured = scoreForecast(V.P,advance(Ct,V.P,cfg.origins),V,Ct,cfg);
pers = originPersistence(V);

% ------------------------------------------------------- forecasts (once)
U = (B-R.m0)./R.bs; models = R.models;
names = ["Linear delay (d = 2, lambda = 0.1) [primary]";"Quadratic OpInf (lambda1 = 1, lambda2 = 1000)"; ...
    "NN state step, ensemble of 5";"Innovation zero (e = 0)"];
rows = zeros(0,6); horizon_rows = zeros(0,numel(cfg.horizons)); per_origin = zeros(0,no); allP = cell(4,1);
for m = 1:4
    P = zeros(q,H,no); Bm = zeros(r,H,no);
    for j = 1:no
        o = cfg.origins(j); states = B(:,1:o); Us = U(:,1:o);
        for h = 1:H
            if m == 4
                bnext = decode(Ct,fitWindowStates(Ct,states(:,end-w:end)))*states(:,end); unext = (bnext-R.m0)./R.bs;
            else
                unext = stepModel(models{m},Us); bnext = R.m0+R.bs.*unext;
            end
            states(:,end+1) = bnext; Us(:,end+1) = unext; %#ok<AGROW>
            P(:,h,j) = fitWindowStates(Ct,states(:,end-w:end)); Bm(:,h,j) = bnext;
        end
    end
    allP{m} = P; Bop = advance(Ct,P,cfg.origins);
    mo = scoreForecast(P,Bop,V,Ct,cfg); ms = scoreForecast(P,Bm,V,Ct,cfg);
    eo = originQ(Bop,V); es = originQ(Bm,V);
    rows(end+1,:) = [mo(end,[1 2 4]) sum(eo < pers) ms(end,4) sum(es < pers)]; %#ok<AGROW>
    horizon_rows(end+1,:) = mo(:,4)'; per_origin(end+1,:) = eo; %#ok<AGROW>
end
ef = originQ(advance(Ct,frozen_P,cfg.origins),V); em = originQ(advance(Ct,V.P,cfg.origins),V);
rows = [rows; frozen(end,[1 2 4]) sum(ef < pers) NaN NaN; measured(end,[1 2 4]) sum(em < pers) NaN NaN];
names = [names;"Frozen DMD";"Measured future operators (diagnostic)"];
summary_table = array2table(rows,'VariableNames',{'operator_RMSE','spectrum_RMSE','standard_Q_operator_driven', ...
    'origins_beating_persistence','standard_Q_state_model','state_model_origins_beating_persistence'});
summary_table = addvars(summary_table,names,'Before',1,'NewVariableNames','method');
summary_table.persistence_Q = repmat(frozen(end,6),height(summary_table),1);
horizon_table = array2table([cfg.horizons(:) horizon_rows' frozen(:,4) measured(:,4) frozen(:,6) frozen(:,7)], ...
    'VariableNames',{'steps','linear_Q','quadratic_Q','nn_state_step_Q','innovation_zero_Q','frozen_Q', ...
    'measured_operator_Q','persistence_Q','projection_Q'});
origin_table = array2table([cfg.origins(:) per_origin' ef' em' pers'],'VariableNames',{'origin','linear', ...
    'quadratic','nn_state_step','innovation_zero','frozen','measured_operators','persistence'});
primary_mean = rows(1,3); primary_wins = rows(1,4);
primary_table = table(primary_mean,frozen(end,6),primary_wins,no,primary_mean < frozen(end,6), ...
    primary_wins >= cfg.primary_wins,primary_mean < frozen(end,6) && primary_wins >= cfg.primary_wins, ...
    'VariableNames',{'linear_field_error','persistence_field_error','origins_beating_persistence', ...
    'n_origins','mean_below_persistence','at_least_30_of_45','confirmed'});

future = 0;
for j = 1:no
    o = cfg.origins(j); Ualt = U; Ualt(:,o+1:end) = 123;
    for m = 1:3, future = max(future,norm(stepModel(models{m},U(:,1:o))-stepModel(models{m},Ualt(:,1:o)))); end
end
assert(future == 0,'A forecast used data after its origin.');
verification_table = table(check_origin,future,'VariableNames',{'projection_vs_code63','future_input_difference'});

save(fullfile(out,'kolmogorov_flow_65_port_test_results.mat'),'cfg','summary_table','horizon_table', ...
    'origin_table','primary_table','verification_table','allP','-v7');
for n = {'summary_table','horizon_table','origin_table','primary_table','verification_table'}
    writetable(eval(n{1}),fullfile(out,[n{1} '.csv']));
end
disp(primary_table); disp(summary_table); disp(horizon_table); disp(verification_table);
fprintf('Code 65 finished (untouched test, run once). Results in %s\n',out);

% =============================================================== helpers
function e = originQ(B,V)
G = V.geometry; no = size(B,3); e = zeros(1,no);
for j = 1:no
    d = B(:,:,j)-V.B(:,:,j);
    if all(isfinite(d(:)))
        e(j) = hypot(norm(d(:)),sqrt(sum(G.projection_energy(:,:,j),'all')))/sqrt(sum(G.field_energy(:,:,j),'all'));
    else, e(j) = Inf; end
end
end

function e = originPersistence(V)
G = V.geometry; no = size(V.B,3); e = zeros(1,no);
for j = 1:no, e(j) = sqrt(sum(G.persistence_energy(:,:,j),'all')/sum(G.field_energy(:,:,j),'all')); end
end

function v = gap(x,frozen,measured)
v = 100*(frozen-x)/(frozen-measured);
end

function F = delayFeatures(U,n,d)
F = [1; reshape(U(:,n:-1:n-d+1),[],1)];
end

function F = quadFeatures(u)
r = numel(u); [i,j] = find(triu(true(r))); F = [1; u; u(i).*u(j)];
end

function M = fitLinear(U,d,lambda,last)
n = 5:last-1; F = zeros(1+size(U,1)*d,numel(n));
for k = 1:numel(n), F(:,k) = delayFeatures(U,n(k),d); end
Y = U(:,n+1); R = lambda*eye(size(F,1)); R(1,1) = 0;
M = struct('kind',"linear",'d',d,'W',(Y*F')/(F*F'+R));
end

function M = fitQuadratic(U,l1,l2,last)
r = size(U,1); n = 5:last-1; F = zeros(1+r+r*(r+1)/2,numel(n));
for k = 1:numel(n), F(:,k) = quadFeatures(U(:,n(k))); end
Y = U(:,n+1); R = diag([0; l1*ones(r,1); l2*ones(r*(r+1)/2,1)]);
M = struct('kind',"quadratic",'d',1,'W',(Y*F')/(F*F'+R));
end

function u = stepModel(M,U)
n = size(U,2);
switch M.kind
    case "linear", u = M.W*delayFeatures(U,n,M.d);
    case "quadratic", u = M.W*quadFeatures(U(:,n));
    case "persistence", u = U(:,n);
    case "nn"
        x = dlarray([U(:,n);U(:,n-1)],"CB"); v = zeros(size(U,1),numel(M.nets));
        for s = 1:numel(M.nets), v(:,s) = double(extractdata(forward(M.nets{s},x))); end
        u = U(:,n)+mean(v,2);
end
end

function e = holdoutScore(M,U,B,m0,bs,cfg)
e = 0;
for o = cfg.holdout_origins
    Us = U(:,1:o); pred = zeros(size(U,1),cfg.holdout_steps);
    for h = 1:cfg.holdout_steps
        u = stepModel(M,Us); Us(:,end+1) = u; pred(:,h) = m0+bs.*u; %#ok<AGROW>
    end
    if ~all(isfinite(pred(:))), e = Inf; return; end
    truth = B(:,o+1:o+cfg.holdout_steps); e = e+norm(pred-truth,'fro')/norm(truth,'fro')/numel(cfg.holdout_origins);
end
end

function [net,best_it,best_score] = trainNN(U,last,seed,cfg,fixed_iterations,B,m0,bs)
r = size(U,1); n = 5:last-1;
X = dlarray([U(:,n);U(:,n-1)],"CB"); Y = dlarray(U(:,n+1)-U(:,n),"CB");
rng(seed);
layers = [featureInputLayer(2*r,Normalization="none"); fullyConnectedLayer(cfg.nn_width); tanhLayer
    fullyConnectedLayer(r,WeightsInitializer="zeros",BiasInitializer="zeros")];
net = dlupdate(@double,dlnetwork(layers)); state = lbfgsState(HistorySize=20);
lossf = @(model) dlfeval(@nnLoss,model,X,Y,cfg.nn_l2);
best = net; best_it = 0; best_score = holdoutScore(struct('kind',"nn",'nets',{{net}},'d',2),U,B,m0,bs,cfg);
iterations = cfg.nn_max_iterations; if ~isempty(fixed_iterations), iterations = fixed_iterations; end
for it = 1:iterations
    [net,state] = lbfgsupdate(net,lossf,state,LineSearchMethod="strong-wolfe",MaxNumLineSearchIterations=40,NumLossFunctionOutputs=2);
    if string(state.LineSearchStatus) == "failed", break; end
    if isempty(fixed_iterations) && mod(it,cfg.nn_check_every) == 0
        sc = holdoutScore(struct('kind',"nn",'nets',{{net}},'d',2),U,B,m0,bs,cfg);
        if sc < best_score, best = net; best_it = it; best_score = sc; end
    end
end
if isempty(fixed_iterations), net = best; fprintf('  NN seed %d: iteration %d, holdout %.4g\n',seed,best_it,best_score); end
end

function [loss,gradients] = nnLoss(net,X,Y,l2)
loss = mean((forward(net,X)-Y).^2,'all');
for k = 1:height(net.Learnables)
    if strcmp(net.Learnables.Parameter{k},'Weights'), loss = loss+0.5*l2*sum(net.Learnables.Value{k}.^2,'all'); end
end
gradients = dlgradient(loss,net.Learnables);
end

function B = advance(C,P,origins)
H = size(P,2); no = size(P,3); B = NaN(C.r,H,no);
for j = 1:no
    state = C.B(:,origins(j));
    for h = 1:H
        if any(~isfinite(P(:,h,j))), break; end
        state = decode(C,P(:,h,j))*state; B(:,h,j) = state;
    end
end
end

function [p,condition] = fitWindowStates(C,Bw)
% Code 46 fitWindow applied to a supplied state window (shift-constrained blocks).
X = Bw(:,1:end-1); Y = Bw(:,2:end); p = zeros(C.q,1); condition = 0;
for j = 1:numel(C.blocks)
    b = C.blocks{j}; m = b.m;
    if b.real_mode, x = X(b.rows,:); y = Y(b.rows,:);
    else
        x = (X(b.rows(1:m),:)+1i*X(b.rows(m+1:end),:))/sqrt(2);
        y = (Y(b.rows(1:m),:)+1i*Y(b.rows(m+1:end),:))/sqrt(2);
    end
    [U,D,Vv] = svd(x,'econ'); sd = diag(D); keep = sd > max(size(x))*eps(max(sd));
    A = ((y*Vv(:,keep))./sd(keep)')*U(:,keep)';
    if sum(keep) == size(x,1), condition = max(condition,sd(1)/sd(end)); else, condition = Inf; end
    if b.real_mode, p(b.indices) = real(A(:)); else, p(b.indices) = [real(A(:));imag(A(:))]; end
end
end

function d = relative(a,b)
d = norm(a(:)-b(:))/max(1,norm(b(:)));
end

% ----- unchanged scoring helpers from Code 47 -----

% ----- unchanged scoring helpers from Code 47 -----
function metrics = scoreForecast(P,B,V,C,cfg)
    H = size(V.P,2); no = size(V.P,3);
    prediction = reshape(P,C.q,[]); target = reshape(V.spectra,C.r,[]);
    errors = Inf(1,size(prediction,2)); last = []; roots = [];
    for j = 1:size(prediction,2)
        p = prediction(:,j);
        if any(~isfinite(p)), continue; end
        if ~isequal(p,last), roots = coefficientSpectrum(C,p); last = p; end
        if all(isfinite(roots)), errors(j) = matchCost(target(:,j),roots); end
    end
    errors = reshape(errors,1,H,no); G = V.geometry;
    metrics = Inf(numel(cfg.horizons),7);
    for j = 1:numel(cfg.horizons)
        h = cfg.horizons(j); difference = P(:,1:h,:)-V.P(:,1:h,:);
        if all(isfinite(difference(:)))
            metrics(j,1) = sqrt(sum(C.weights.*difference.^2,'all')/(C.r^2*h*no));
        end
        metrics(j,2) = sqrt(sum(errors(:,1:h,:),'all')/(C.r*h*no));
        field = B(:,1:h,:)-V.B(:,1:h,:);
        if all(isfinite(field(:)))
            metrics(j,3:7) = fieldMetrics(B(:,1:h,:),V.B(:,1:h,:), ...
                G.field_energy(:,1:h,:),G.projection_energy(:,1:h,:), ...
                G.unresolved_energy(:,1:h,:),G.persistence_energy(:,1:h,:));
        else
            energy = sum(G.field_energy(:,1:h,:),'all');
            metrics(j,6) = sqrt(sum(G.persistence_energy(:,1:h,:),'all')/energy);
            metrics(j,7) = sqrt(sum(G.projection_energy(:,1:h,:),'all')/energy);
        end
    end
end

function A = decode(C,p)
    if C.kind == "ordinary", A = reshape(p,C.r,C.r); return; end
    A = zeros(C.r);
    for j = 1:numel(C.blocks)
        b = C.blocks{j}; m = b.m; values = p(b.indices);
        re = reshape(values(1:m*m),m,m);
        if b.real_mode, A(b.rows,b.rows) = re;
        else
            im = reshape(values(m*m+1:end),m,m);
            A(b.rows,b.rows) = [re,-im;im,re];
        end
    end
end

function e = coefficientSpectrum(C,p)
    if C.kind == "ordinary", e = eig(reshape(p,C.r,C.r)); return; end
    e = complex(zeros(C.r,1)); next = 1;
    for j = 1:numel(C.blocks)
        b = C.blocks{j}; m = b.m; values = p(b.indices);
        A = reshape(values(1:m*m),m,m);
        if ~b.real_mode, A = A+1i*reshape(values(m*m+1:end),m,m); end
        roots = eig(A);
        if ~b.real_mode, roots = [roots;conj(roots)]; end
        e(next:next+numel(roots)-1) = roots; next = next+numel(roots);
    end
end

function values = fieldMetrics(prediction,truth,energy,projection,unresolved,persistence)
    difference = prediction-truth; e = norm(difference(:)); denominator = sqrt(sum(energy(:)));
    values = [e/max(norm(truth(:)),eps),hypot(e,sqrt(sum(projection(:))))/denominator, ...
        hypot(e,sqrt(sum(unresolved(:))))/denominator, ...
        sqrt(sum(persistence(:)))/denominator,sqrt(sum(projection(:)))/denominator];
end

function value = matchCost(a,b)
    scale = max([1;abs(a);abs(b)]); cost = abs(a/scale-b.'/scale).^2;
    order = minimumAssignment(cost); difference = scale*abs(a/scale-b(order)/scale);
    value = sum(difference.^2);
end

function assignment = minimumAssignment(cost)
    n = size(cost,1); u = zeros(n+1,1); v = u; matching = u; way = u;
    for row = 1:n
        matching(1) = row; column = 1; minimum = Inf(n+1,1); used = false(n+1,1);
        while true
            used(column) = true; current = matching(column);
            candidates = find(~used(2:end))+1;
            reduced = cost(current,candidates-1)'-u(current+1)-v(candidates);
            better = reduced < minimum(candidates); improved = candidates(better);
            minimum(improved) = reduced(better); way(improved) = column;
            [delta,index] = min(minimum(candidates)); next = candidates(index);
            active = find(used); u(matching(active)+1) = u(matching(active)+1)+delta;
            v(active) = v(active)-delta; minimum(~used) = minimum(~used)-delta;
            column = next; if matching(column) == 0, break; end
        end
        while column ~= 1
            previous = way(column); matching(column) = matching(previous); column = previous;
        end
    end
    assignment = zeros(n,1);
    for j = 2:n+1, assignment(matching(j)) = j-1; end
end
function Q = readSnapshots(root,cfg,idx,k)
Q = zeros(2*k*k,numel(idx));
for t = 1:numel(idx)
    f = idx(t)+cfg.first_file-1; assert(f >= 101 && f <= 3000);
    if f <= 1101, folder = fullfile(root,'diff_port','bin'); else, folder = fullfile(root,'diff_port','part2','bin'); end
    fid = fopen(fullfile(folder,sprintf('bin%05d',f)),'rb','ieee-le'); assert(fid >= 0);
    head = fread(fid,1,'uint32'); data = fread(fid,3*k*k,'double'); tail = fread(fid,1,'uint32'); fclose(fid);
    assert(head == 3*k*k*8 && tail == head && numel(data) == 3*k*k);
    data = reshape(data,k,k,3); u = data(:,:,1); w = data(:,:,3); Q(:,t) = [u(:);w(:)];
end
end

function Bq = projectBlocks(C,Q,k)
F = fft(reshape(Q,k,k,2,[]),[],C.dimension)/sqrt(k); Bq = zeros(C.r,size(Q,2));
for t = 1:numel(C.blocks)
    b = C.blocks{t};
    if C.dimension == 1, X = reshape(F(b.frequency_index,:,:,:),2*k,[]); else, X = reshape(F(:,b.frequency_index,:,:),2*k,[]); end
    if b.real_mode, Bq(b.rows,:) = real(b.U'*real(X)); else, c = b.U'*X; Bq(b.rows,:) = sqrt(2)*[real(c);imag(c)]; end
end
end

