% Code 63: prepare the port-generated Kolmogorov record (Protocol 63).
% Analysis snapshots 1-2000 = port files 101-2100. Fitting 1-1600,
% validation 1601-2000. Files 2101-3000 are never read here.
% Same construction as Codes 1, 30, 36, 37 and 46: uncentered [u; w],
% Fourier/POD basis along grid dimension 2, total real rank 50 allocated by
% fitting energy, exact piDMD block operators on 50-pair windows.
clear; clc;
cfg.version = 1; cfg.protocol = 'PROTOCOL_63_port_prepare.md';
cfg.k = 256; cfg.r = 50; cfg.dimension = 2; cfg.w = 50; cfg.p = 5;
cfg.n_development = 2000; cfg.n_fit = 1600; cfg.first_file = 101;
cfg.origins = 1600:20:1980; cfg.horizons = [1 5 10 20]; cfg.batch = 50;
cfg.test_evaluated = false; cfg.test_files_read = false;
root = fullfile(getenv('HOME'),'Documents','MATLAB','drive_mirror');
out = fullfile(root,'port_record_63'); if ~isfolder(out), mkdir(out); end
k = cfg.k; nq = k/2+1; n = cfg.n_development; nf = cfg.n_fit; H = max(cfg.horizons);
weights = 2*ones(nq,1); weights([1 end]) = 1;
assert(cfg.first_file+n-1 <= 2100,'Would read test files.');

% ------------------------------------------------ pass 1: fitting Gram matrices
G = cell(nq,1); for j = 1:nq, G{j} = complex(zeros(2*k)); end
energy = zeros(1,n); parseval = zeros(1,nf);
fprintf('Pass 1: fitting snapshots 1-%d...\n',nf);
for first = 1:cfg.batch:nf
    last = min(first+cfg.batch-1,nf); Q = readSnapshots(root,cfg,first:last,k);
    energy(first:last) = sum(Q.^2,1);
    F = fft(reshape(Q,k,k,2,[]),[],cfg.dimension)/sqrt(k);
    for j = 1:nq
        X = modeBlock(F,j,cfg.dimension,k); if weights(j) == 1, X = real(X); end
        G{j} = G{j}+X*X'; parseval(first:last) = parseval(first:last)+weights(j)*sum(abs(X).^2,1);
    end
    if mod(last,400) == 0, fprintf('  through %d\n',last); end
end
parseval_error = norm(parseval-energy(1:nf))/norm(energy(1:nf));
assert(parseval_error < 1e-9,'Fourier normalization check failed.');
s = cell(nq,1); U = cell(nq,1);
for j = 1:nq
    [V,D] = eig((G{j}+G{j}')/2); [d,order] = sort(real(diag(D)),'descend');
    s{j} = sqrt(max(d,0)); U{j} = V(:,order);
end
clear G
counts = allocateRanks(s,weights,cfg.r); selected = find(counts > 0)';
blocks = {}; wts = zeros(0,1); shift = zeros(cfg.r); next = 1;
for jf = selected
    m = counts(jf); factor = 2-double(weights(jf) == 1);
    rows = next:next+factor*m-1; next = rows(end)+1;
    indices = numel(wts)+(1:factor*m*m);
    blocks{end+1} = struct('rows',rows,'m',m,'real_mode',weights(jf) == 1, ...
        'frequency_index',jf,'indices',indices,'U',U{jf}(:,1:m)); %#ok<SAGROW>
    wts = [wts;factor*ones(factor*m*m,1)]; %#ok<AGROW>
    phase = -2*pi*(jf-1)/k;
    if weights(jf) == 1, shift(rows,rows) = cos(phase)*eye(m);
    else, shift(rows,rows) = [cos(phase)*eye(m),-sin(phase)*eye(m);sin(phase)*eye(m),cos(phase)*eye(m)]; end
end
assert(next-1 == cfg.r);
block_table = table(selected'-1,counts(selected),2-double(weights(selected) == 1),'VariableNames', ...
    {'wavenumber','POD_modes','real_factor'});

% ------------------------------------------- pass 2: coefficients for 1-2000
B = zeros(cfg.r,n); keep = nf:n; Qkeep = zeros(2*k*k,numel(keep));
fprintf('Pass 2: projecting snapshots 1-%d...\n',n);
for first = 1:cfg.batch:n
    last = min(first+cfg.batch-1,n); idx = first:last; Q = readSnapshots(root,cfg,idx,k);
    energy(idx) = sum(Q.^2,1);
    F = fft(reshape(Q,k,k,2,[]),[],cfg.dimension)/sqrt(k);
    for t = 1:numel(blocks)
        b = blocks{t}; X = modeBlock(F,b.frequency_index,cfg.dimension,k);
        if b.real_mode, B(b.rows,idx) = real(b.U'*real(X));
        else, c = b.U'*X; B(b.rows,idx) = sqrt(2)*[real(c);imag(c)]; end
    end
    [tf,loc] = ismember(idx,keep); Qkeep(:,loc(tf)) = Q(:,tf);
    if mod(last,400) == 0, fprintf('  through %d\n',last); end
end
residual = cleanEnergy(energy-sum(B.^2,1),energy);
captured_fit = 1-sum(residual(1:nf))/sum(energy(1:nf));
captured_val = 1-sum(residual(nf+1:n))/sum(energy(nf+1:n));
Qat = @(t) Qkeep(:,t-nf+1);

% ------------------------------------------------------------- geometry
no = numel(cfg.origins); Gm = struct;
Gm.field_energy = zeros(1,H,no); Gm.persistence_energy = Gm.field_energy;
Gm.projection_energy = Gm.field_energy; Gm.unresolved_energy = Gm.field_energy;
for j = 1:no
    o = cfg.origins(j); target = o+(1:H);
    Gm.field_energy(1,:,j) = energy(target);
    Gm.persistence_energy(1,:,j) = sum((Qat(o)-Qkeep(:,target-nf+1)).^2,1);
    Gm.projection_energy(1,:,j) = residual(target);
    Gm.unresolved_energy(1,:,j) = cleanEnergy(Gm.persistence_energy(1,:,j) ...
        -sum((B(:,o)-B(:,target)).^2,1),energy(target));
end
target = nf+1:n;
Gm.rolling_field_energy = reshape(energy(target),1,1,[]);
Gm.rolling_persistence_energy = reshape(sum((Qkeep(:,target-nf)-Qkeep(:,target-nf+1)).^2,1),1,1,[]);
Gm.rolling_projection_energy = reshape(residual(target),1,[]);
Gm.rolling_unresolved_energy = cleanEnergy(reshape(Gm.rolling_persistence_energy,1,[]) ...
    -sum((B(:,target-1)-B(:,target)).^2,1),energy(target));
clear Qkeep

% --------------------------------------------------- window operators
C = struct; C.name = 'Port record: Dim 2 piDMD, w=50'; C.kind = "piDMD";
C.r = cfg.r; C.q = numel(wts); C.dimension = cfg.dimension; C.B = B;
C.blocks = blocks; C.weights = wts; C.shift = shift; C.geometry = Gm;
C.window_pairs = cfg.w; C.operator_end_snapshots = cfg.w+1:n;
nops = numel(C.operator_end_snapshots); fitcols = find(C.operator_end_snapshots <= nf);
C.fit_targets = cfg.p+1:numel(fitcols);
C.coefficients = zeros(C.q,nops); C.spectra = complex(zeros(C.r,nops));
C.condition = zeros(1,nops); C.identified = zeros(1,nops); C.fit_error = zeros(1,nops);
fprintf('Fitting %d window operators...\n',nops);
for j = 1:nops
    e = C.operator_end_snapshots(j);
    [p,c,id,res] = fitWindow(C,e-cfg.w,e);
    C.coefficients(:,j) = p; C.condition(j) = c; C.identified(j) = id; C.fit_error(j) = res;
    C.spectra(:,j) = coefficientSpectrum(C,p);
end
A = decode(C,C.coefficients(:,end));
shift_error = norm(A*shift-shift*A,'fro')/max(1,norm(A,'fro'));
packing_error = abs(norm(A,'fro')-sqrt(sum(C.weights.*C.coefficients(:,end).^2)))/max(1,norm(A,'fro'));
assert(shift_error < 1e-10 && packing_error < 1e-10 && all(C.identified == C.r),'Operator checks failed.');
C.scales.mu = mean(C.coefficients(:,fitcols),2);
C.scales.sigma = max(std(C.coefficients(:,fitcols),0,2),1e-6);
z = (C.coefficients(:,fitcols)-C.scales.mu)./C.scales.sigma;
C.scales.delta = max(std(diff(z,1,2),0,2),1e-3);
[C.frozen,C.diagnostic,C.rolling_previous,C.rolling_diagnostic] = baselines(C,cfg);

summary_table = table(captured_fit,captured_val,parseval_error,shift_error,packing_error, ...
    max(C.condition(fitcols)),max(C.condition),C.frozen(end,2),C.frozen(end,4),C.diagnostic(end,4), ...
    C.frozen(end,6),C.frozen(end,7),'VariableNames',{'energy_captured_fit','energy_captured_validation', ...
    'parseval_error','shift_error','packing_error','max_condition_fit','max_condition_all', ...
    'frozen_spectrum_RMSE','frozen_standard_Q','measured_operator_standard_Q','persistence_Q','projection_Q'});
horizon_table = array2table([cfg.horizons(:) C.frozen(:,[2 4]) C.diagnostic(:,4) C.frozen(:,6:7)], ...
    'VariableNames',{'steps','frozen_spectrum_RMSE','frozen_standard_Q','measured_operator_standard_Q', ...
    'persistence_Q','projection_Q'});
saved_cfg = cfg;
save(fullfile(out,'window_050.mat'),'C','saved_cfg','block_table','summary_table','horizon_table','-v7.3');
writetable(summary_table,fullfile(out,'summary_table.csv'));
writetable(horizon_table,fullfile(out,'horizon_table.csv'));
writetable(block_table,fullfile(out,'block_table.csv'));
disp(block_table); disp(summary_table); disp(horizon_table);
fprintf('Code 63 finished. Prepared case: %s\n',fullfile(out,'window_050.mat'));

% =============================================================== helpers
function Q = readSnapshots(root,cfg,idx,k)
Q = zeros(2*k*k,numel(idx));
for t = 1:numel(idx)
    f = idx(t)+cfg.first_file-1; assert(f >= cfg.first_file && f <= 2100);
    if f <= 1101, folder = fullfile(root,'diff_port','bin'); else, folder = fullfile(root,'diff_port','part2','bin'); end
    fid = fopen(fullfile(folder,sprintf('bin%05d',f)),'rb','ieee-le'); assert(fid >= 0);
    head = fread(fid,1,'uint32'); data = fread(fid,3*k*k,'double'); tail = fread(fid,1,'uint32'); fclose(fid);
    assert(head == 3*k*k*8 && tail == head && numel(data) == 3*k*k);
    data = reshape(data,k,k,3); u = data(:,:,1); w = data(:,:,3); Q(:,t) = [u(:);w(:)];
end
end

function block = modeBlock(F,j,dimension,k)
if dimension == 1, block = reshape(F(j,:,:,:),2*k,[]); else, block = reshape(F(:,j,:,:),2*k,[]); end
end

function [p,condition,identified,residual] = fitWindow(C,first,last)
    X=C.B(:,first:last-1);
    Y=C.B(:,first+1:last);

    if C.kind=="ordinary"
        [A,condition,identified]=leastSquares(X,Y);
        p=A(:);
        residual=norm(Y-A*X,'fro')/max(norm(Y,'fro'),eps);
    else
        p=zeros(C.q,1);
        condition=0;
        identified=0;
        squared_error=0;

        for j=1:numel(C.blocks)
            b=C.blocks{j};
            m=b.m;

            if b.real_mode
                x=X(b.rows,:);
                y=Y(b.rows,:);
                weight=1;
            else
                x=(X(b.rows(1:m),:) ...
                    +1i*X(b.rows(m+1:end),:))/sqrt(2);

                y=(Y(b.rows(1:m),:) ...
                    +1i*Y(b.rows(m+1:end),:))/sqrt(2);

                weight=2;
            end

            [A,c,id]=leastSquares(x,y);

            if b.real_mode
                p(b.indices)=real(A(:));
            else
                p(b.indices)=[real(A(:));imag(A(:))];
            end

            condition=max(condition,c);
            identified=identified+weight*id;
            squared_error=squared_error+weight*norm(y-A*x,'fro')^2;
        end

        residual=sqrt(squared_error)/max(norm(Y,'fro'),eps);
    end
end

function A = decode(C,p)
    if C.kind=="ordinary"
        A=reshape(p,C.r,C.r);
        return
    end

    A=zeros(C.r);

    for j=1:numel(C.blocks)
        b=C.blocks{j};
        m=b.m;
        values=p(b.indices);
        re=reshape(values(1:m*m),m,m);

        if b.real_mode
            A(b.rows,b.rows)=re;
        else
            im=reshape(values(m*m+1:end),m,m);
            A(b.rows,b.rows)=[re,-im;im,re];
        end
    end
end

function e = coefficientSpectrum(C,p)
    if C.kind=="ordinary"
        e=eig(reshape(p,C.r,C.r));
        return
    end

    e=complex(zeros(C.r,1));
    next=1;

    for j=1:numel(C.blocks)
        b=C.blocks{j};
        m=b.m;
        values=p(b.indices);
        A=reshape(values(1:m*m),m,m);

        if ~b.real_mode
            A=A+1i*reshape(values(m*m+1:end),m,m);
        end

        roots=eig(A);

        if ~b.real_mode
            roots=[roots;conj(roots)];
        end

        e(next:next+numel(roots)-1)=roots;
        next=next+numel(roots);
    end
end

function [A,condition,identified] = leastSquares(X,Y)
    [U,D,V]=svd(X,'econ');
    s=diag(D);
    keep=s>max(size(X))*eps(max(s));
    identified=sum(keep);

    A=((Y*V(:,keep))./s(keep)')*U(:,keep)';
    condition=Inf;

    if identified==size(X,1)
        condition=s(1)/s(end);
    end
end

function [frozen,diagnostic,previous,observed] = baselines(C,cfg)
    H=max(cfg.horizons);
    no=numel(cfg.origins);
    bf=zeros(C.r,H,no);
    bd=bf;
    truth=bf;
    op_error=zeros(1,H,no);
    spectral_error=op_error;

    for j=1:no
        o=cfg.origins(j);
        index=o-cfg.w;

        A0=decode(C,C.coefficients(:,index));
        sf=C.B(:,o);
        sd=sf;

        for h=1:H
            sf=A0*sf;
            sd=decode(C,C.coefficients(:,index+h))*sd;

            bf(:,h,j)=sf;
            bd(:,h,j)=sd;
            truth(:,h,j)=C.B(:,o+h);

            delta=C.coefficients(:,index) ...
                -C.coefficients(:,index+h);

            op_error(1,h,j)=sum(C.weights.*delta.^2);

            spectral_error(1,h,j)=matchCost( ...
                C.spectra(:,index),C.spectra(:,index+h));
        end
    end

    V=C.geometry;
    frozen=zeros(numel(cfg.horizons),7);
    diagnostic=frozen;

    for j=1:numel(cfg.horizons)
        h=cfg.horizons(j);

        frozen(j,:)=[ ...
            sqrt(sum(op_error(:,1:h,:),'all')/(C.r^2*h*no)), ...
            sqrt(sum(spectral_error(:,1:h,:),'all')/(C.r*h*no)), ...
            fieldMetrics(bf(:,1:h,:),truth(:,1:h,:), ...
            V.field_energy(:,1:h,:),V.projection_energy(:,1:h,:), ...
            V.unresolved_energy(:,1:h,:),V.persistence_energy(:,1:h,:))];

        diagnostic(j,:)=[0,0, ...
            fieldMetrics(bd(:,1:h,:),truth(:,1:h,:), ...
            V.field_energy(:,1:h,:),V.projection_energy(:,1:h,:), ...
            V.unresolved_energy(:,1:h,:),V.persistence_energy(:,1:h,:))];
    end

    target=cfg.n_fit+1:cfg.n_development;
    N=numel(target);
    bp=zeros(C.r,N);
    bo=bp;
    op=0;
    sp=0;

    for j=1:N
        index=target(j)-cfg.w;

        bp(:,j)=decode(C,C.coefficients(:,index-1)) ...
            *C.B(:,target(j)-1);

        bo(:,j)=decode(C,C.coefficients(:,index)) ...
            *C.B(:,target(j)-1);

        delta=C.coefficients(:,index)-C.coefficients(:,index-1);

        op=op+sum(C.weights.*delta.^2);
        sp=sp+matchCost(C.spectra(:,index-1),C.spectra(:,index));
    end

    previous=[sqrt(op/(C.r^2*N)),sqrt(sp/(C.r*N)), ...
        fieldMetrics(bp,C.B(:,target),V.rolling_field_energy, ...
        V.rolling_projection_energy,V.rolling_unresolved_energy, ...
        V.rolling_persistence_energy)];

    observed=[0,0, ...
        fieldMetrics(bo,C.B(:,target),V.rolling_field_energy, ...
        V.rolling_projection_energy,V.rolling_unresolved_energy, ...
        V.rolling_persistence_energy)];
end

function values = fieldMetrics( ...
        prediction,truth,energy,projection,unresolved,persistence)

    difference=prediction-truth;
    e=norm(difference(:));
    denominator=sqrt(sum(energy(:)));

    values=[ ...
        e/max(norm(truth(:)),eps), ...
        hypot(e,sqrt(sum(projection(:))))/denominator, ...
        hypot(e,sqrt(sum(unresolved(:))))/denominator, ...
        sqrt(sum(persistence(:)))/denominator, ...
        sqrt(sum(projection(:)))/denominator];
end

function value = matchCost(a,b)
    scale=max([1;abs(a);abs(b)]);
    cost=abs(a/scale-b.'/scale).^2;
    order=minimumAssignment(cost);
    difference=scale*abs(a/scale-b(order)/scale);
    value=sum(difference.^2);
end

function assignment = minimumAssignment(cost)
    n=size(cost,1);
    u=zeros(n+1,1);
    v=u;
    matching=u;
    way=u;

    for row=1:n
        matching(1)=row;
        column=1;
        minimum=Inf(n+1,1);
        used=false(n+1,1);

        while true
            used(column)=true;
            current=matching(column);
            candidates=find(~used(2:end))+1;

            reduced=cost(current,candidates-1)' ...
                -u(current+1)-v(candidates);

            better=reduced<minimum(candidates);
            improved=candidates(better);
            minimum(improved)=reduced(better);
            way(improved)=column;

            [delta,index]=min(minimum(candidates));
            next=candidates(index);
            active=find(used);

            u(matching(active)+1)=u(matching(active)+1)+delta;
            v(active)=v(active)-delta;
            minimum(~used)=minimum(~used)-delta;
            column=next;

            if matching(column)==0
                break
            end
        end

        while column~=1
            previous=way(column);
            matching(column)=matching(previous);
            column=previous;
        end
    end

    assignment=zeros(n,1);

    for j=2:n+1
        assignment(matching(j))=j-1;
    end
end

function e = cleanEnergy(e,reference)
    assert(all(e(:)>=-1e-9*max(reference(:))), ...
        'Projection energy check failed.');

    e=max(e,0);
end

function counts = allocateRanks(s,weights,budget)
    % Conjugate Fourier pairs cost two real dimensions per complex POD mode.
    singles = zeros(0,2); pairs = zeros(0,2);
    for j = 1:numel(s)
        keep = min(numel(s{j}),floor(budget/weights(j)));
        values = [s{j}(1:keep).^2,repmat(j,keep,1)];
        if weights(j) == 1, singles = [singles;values];
        else, pairs = [pairs;values]; end
    end
    [~,order] = sort(singles(:,1),'descend'); singles = singles(order,:);
    [~,order] = sort(pairs(:,1),'descend'); pairs = pairs(order,:);
    e1 = [0;cumsum(singles(:,1))]; e2 = [0;2*cumsum(pairs(:,1))];
    best = -Inf; chosen = [];
    for n1 = 0:min(budget,size(singles,1))
        n2 = (budget-n1)/2;
        if n2 ~= floor(n2) || n2 > size(pairs,1), continue; end
        score = e1(n1+1)+e2(n2+1);
        if score > best
            best = score; chosen = [singles(1:n1,2);pairs(1:n2,2)];
        end
    end
    assert(isfinite(best),'Cannot allocate the requested real dimension.');
    counts = accumarray(chosen,1,[numel(s),1]);
    assert(sum(weights.*counts) == budget);
end

