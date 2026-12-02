% Code 52: exact versus soft shift structure, using one fixed window.
% Baddoo et al. (2023), section 5, motivates soft physics penalties.
% Our penalty is squared Frobenius distance to the existing piDMD class.
% Rank 50, window 200, same basis, origins, fields and spectral references.
% Five strengths x four origins. No NN, window sweep or test evaluation.
clear; clc;
make_plots=true;
base=pwd;
if isfolder('/MATLAB Drive'), base='/MATLAB Drive'; end
source=fullfile(base,'kolmogorov_high_rank_results','pidmd_shift', ...
    'rank_sweep_36','selected_windows_37','coupling_42', ...
    'window_audit_46','window_audit.mat');
source=locateFile(source,'Select window_audit.mat from Code 46');
M=load(source,'cfg','case_files');
k=find(M.cfg.windows==200); assert(isscalar(k));
case_file=M.case_files{k};
if ~isfile(case_file), case_file=fullfile(fileparts(source),'window_200.mat'); end
case_file=locateFile(case_file,'Select window_200.mat from Code 46');
S=load(case_file,'C','saved_cfg'); C0=S.C;
cfg.version=1; cfg.r=50; cfg.w=200;
cfg.betas=[0 0.01 1 100 Inf];
cfg.origins=[320 340 360 380]; cfg.horizons=[1 5 10 20];
cfg.validation_targets=321:400;
cfg.penalty='||Y-A*X||_F^2 + tau*||A-projectHard(A)||_F^2';
cfg.tau='beta*||X||_F^2/r; Inf means the exact constraint';
cfg.selection='Minimum pooled 20-step standard field error; more constrained wins ties';
cfg.spectral_reference='Fixed unregularized 200-pair piDMD targets from Code 46';
cfg.field_improvement_goal=0.10; cfg.spectrum_improvement_goal=0.10;
cfg.minimum_origin_wins=3; cfg.test_evaluated=false;
assert(isequaln(S.saved_cfg,M.cfg) && C0.r==cfg.r && C0.q==246 ...
    && C0.window_pairs==cfg.w && C0.dimension==2 && string(C0.kind)=="piDMD" ...
    && isequal(size(C0.B),[50 400]) && C0.full_rank_all_windows ...
    && isequal(cfg.origins,M.cfg.origins) && isequal(cfg.horizons,M.cfg.horizons));
info=dir(case_file); source_stamp=[info.bytes info.datenum];
out=fullfile(fileparts(source),'soft_shift_52');
if ~isfolder(out), mkdir(out); end
H=max(cfg.horizons); no=numel(cfg.origins); nc=numel(cfg.betas);
target=(1:H)'+cfg.origins;
assert(isequal(target(:)',cfg.validation_targets));
V.B=reshape(C0.B(:,target(:)),cfg.r,H,no); V.geometry=C0.geometry;
[found,index]=ismember(target(:),C0.operator_end_snapshots); assert(all(found));
V.spectra=reshape(C0.spectra(:,index),cfg.r,H,no);
V.A=zeros(cfg.r,cfg.r,H,no);
for j=1:no
    for h=1:H, V.A(:,:,h,j)=decode(C0,C0.coefficients(:,index((j-1)*H+h))); end
end
[found,index]=ismember(cfg.origins,C0.operator_end_snapshots); assert(all(found));
hard_A=zeros(cfg.r,cfg.r,no);
for j=1:no, hard_A(:,:,j)=decode(C0,C0.coefficients(:,index(j))); end
b0=C0.B(:,cfg.origins);
hard_B=forecastStates(hard_A,b0,H);
[hard_metrics,hard_origins]=scoreOperators(hard_A,hard_B,V,cfg);
baseline_difference=relative(hard_metrics,C0.frozen);
assert(baseline_difference<1e-8,'Code 46 baseline was not reproduced.');
G=C0.geometry;
persistence_origins=reshape(sqrt(sum(G.persistence_energy,2)./sum(G.field_energy,2)),[],1);
strong=min(hard_metrics(end,4),hard_metrics(end,6));
baseline_origins=hard_origins; baseline_policy="Exact piDMD";
if hard_metrics(end,6)<=hard_metrics(end,4)
    baseline_origins=persistence_origins; baseline_policy="Field persistence";
end
field_goal=(1-cfg.field_improvement_goal)*strong;
spectrum_goal=(1-cfg.spectrum_improvement_goal)*hard_metrics(end,2);
[T,groups]=complexCoordinates(C0);
results=cell(nc,1); result_files=cell(nc,1);
fprintf('Five cases x four autonomous origins. Rank 50, window 200.\n');
fprintf('Beta 0: ordinary DMD. Beta Inf: exact existing piDMD.\n');
fprintf('Finite penalties allow departures from the exact shift structure.\n');
fprintf('Only the four origin windows are fitted. No NN or test scoring.\n');
for a=1:nc
    beta=cfg.betas(a); path=fullfile(out,sprintf('strength_%d.mat',a));
    result_files{a}=path;
    if isfile(path)
        saved=load(path,'R'); R=saved.R;
        assert(R.finished && isequaln(R.cfg,cfg) && R.beta==beta ...
            && isequal(R.source_stamp,source_stamp),'Cached settings or source changed.');
        fprintf('Reusing beta %.2g.\n',beta);
    else
        A=zeros(cfg.r,cfg.r,no); diagnostics=zeros(no,13);
        for j=1:no
            o=cfg.origins(j);
            X=C0.B(:,o-cfg.w:o-1); Y=C0.B(:,o-cfg.w+1:o);
            [A(:,:,j),d]=softFit(X,Y,beta,T,groups,C0);
            masked=C0.B; masked(:,o+1:end)=NaN;
            causal=max(relative(X,masked(:,o-cfg.w:o-1)), ...
                relative(Y,masked(:,o-cfg.w+1:o)));
            diagnostics(j,:)=[d.data_rank,d.raw_condition,d.solve_condition, ...
                d.fit_error,d.outside_fraction,d.commutator,d.spectral_radius, ...
                d.normal_error,d.independent_error,d.realness_error, ...
                d.projection_error,causal,d.tau];
            fprintf('  Beta %.2g, origin %d: fit %.4g, outside fraction %.4g.\n', ...
                beta,o,d.fit_error,d.outside_fraction);
        end
        assert(all(diagnostics(:,1)==cfg.r) && max(diagnostics(:,8))<1e-7 ...
            && max(diagnostics(:,9))<1e-7 && max(diagnostics(:,10))<1e-8 ...
            && max(diagnostics(:,11))<1e-10 && max(diagnostics(:,12))==0);
        B=forecastStates(A,b0,H);
        [metrics,origin_error,origin_spectrum]=scoreOperators(A,B,V,cfg);
        R=struct('cfg',cfg,'beta',beta,'source_stamp',source_stamp, ...
            'A',A,'B',B,'metrics',metrics,'origin_error',origin_error, ...
            'origin_spectrum',origin_spectrum,'diagnostics',diagnostics,'finished',true);
        save(path,'R','-v7.3');
    end
    results{a}=R;
end
exact=find(isinf(cfg.betas)); ordinary=find(cfg.betas==0);
exact_operator_difference=relative(results{exact}.A,hard_A);
exact_metric_difference=relative(results{exact}.metrics,C0.frozen);
assert(exact_operator_difference<1e-8 && exact_metric_difference<1e-8, ...
    'The exact-constraint control did not reproduce Code 46.');
rows=zeros(nc,13); numeric=zeros(nc,13);
origin_rows=zeros(nc*no,6); horizon_rows=zeros(nc*numel(cfg.horizons),8);
names=repmat("Soft shift",nc,1); names(ordinary)="Ordinary DMD"; names(exact)="Exact piDMD";
best=exact;
for a=nc:-1:1
    R=results{a}; f=R.metrics(end,:); d=R.diagnostics;
    parameters=cfg.r^2; if isinf(R.beta), parameters=C0.q; end
    wins=sum(R.origin_error<baseline_origins-1e-12);
    rows(a,:)=[R.beta,parameters,f(1:2),f(4:5), ...
        100*(1-f(4)/strong),100*(1-f(2)/hard_metrics(end,2)),wins, ...
        f(4)<=field_goal+1e-12 && wins>=cfg.minimum_origin_wins, ...
        f(2)<=spectrum_goal+1e-12,max(d(:,5)),max(d(:,7))];
    numeric(a,:)=[R.beta,min(d(:,1)),max(d(:,2:12),[],1)];
    for j=1:no
        origin_rows((a-1)*no+j,:)=[R.beta,cfg.origins(j),R.origin_error(j), ...
            hard_origins(j),persistence_origins(j),R.origin_spectrum(j)];
    end
    for h=1:numel(cfg.horizons)
        f0=R.metrics(h,:);
        horizon_rows((a-1)*numel(cfg.horizons)+h,:)=[R.beta,cfg.horizons(h), ...
            f0(1:2),f0(4:5),f0(6:7)];
    end
    if f(4)<results{best}.metrics(end,4)-1e-12, best=a; end
end
forecast_table=array2table(rows,'VariableNames',{'beta','operator_parameters', ...
    'reference_operator_RMSE','reference_spectrum_RMSE','standard_Q','preserved_Q', ...
    'field_gain_pct','spectrum_gain_pct','origin_wins','field_goal_met', ...
    'spectrum_goal_met','max_outside_fraction','max_abs_eigenvalue'});
forecast_table.model=names;
forecast_table.field_goal_met=logical(forecast_table.field_goal_met);
forecast_table.spectrum_goal_met=logical(forecast_table.spectrum_goal_met);
selected_table=forecast_table(best,:);
verification_table=array2table(numeric,'VariableNames',{'beta','minimum_window_rank', ...
    'max_raw_condition','max_solve_condition','max_window_fit_error', ...
    'max_outside_fraction','max_shift_commutator','max_abs_eigenvalue', ...
    'normal_equation_error','independent_solve_difference','realness_error', ...
    'projection_identity_error','future_window_difference'});
origin_table=array2table(origin_rows,'VariableNames',{'beta','origin_snapshot', ...
    'standard_Q','exact_pidmd_Q','persistence_Q','reference_spectrum_RMSE'});
horizon_table=array2table(horizon_rows,'VariableNames',{'beta','steps', ...
    'reference_operator_RMSE','reference_spectrum_RMSE','standard_Q', ...
    'preserved_Q','persistence_Q','projection_Q'});
benchmark_table=table(strong,field_goal,hard_metrics(end,2),spectrum_goal, ...
    cfg.minimum_origin_wins,baseline_policy,'VariableNames',{'strong_existing_baseline_Q', ...
    'field_error_goal','exact_reference_spectrum_RMSE','spectrum_error_goal', ...
    'required_origin_wins','baseline_policy'});
reproduction_table=table(baseline_difference,exact_operator_difference, ...
    exact_metric_difference,'VariableNames',{'baseline_difference', ...
    'exact_operator_difference','exact_metric_difference'});
disp(benchmark_table)
disp(forecast_table)
disp(selected_table)
disp(verification_table)
disp(reproduction_table)
% Print these before plotting, where a callback may have a different workspace.
display_betas=[cfg.betas(best) Inf];
disp(origin_table(ismember(origin_table.beta,display_betas),:))
disp(horizon_table(ismember(horizon_table.beta,display_betas),:))
save(fullfile(out,'soft_shift_comparison.mat'),'cfg','source','case_file', ...
    'source_stamp','result_files','benchmark_table','forecast_table','selected_table', ...
    'verification_table','origin_table','horizon_table','reproduction_table','-v7.3');
for name={'benchmark_table','forecast_table','selected_table', ...
        'verification_table','origin_table','horizon_table','reproduction_table'}
    writetable(eval(name{1}),fullfile(out,[name{1} '.csv']));
end
fprintf('\nSaved Code 52 in %s\n',out);
fprintf('Both controls use the same rank-50 basis and 200-pair windows.\n');
fprintf('Spectral scores use fixed Code 46 piDMD targets, not ground-truth dynamics.\n');
fprintf('Soft fits may violate exact shift commutation. No conservation law is claimed.\n');
fprintf('Validation only. No NN, future-operator reconstruction or test scoring.\n');
if selected_table.field_goal_met
    fprintf('The field goal passed in validation. Freeze choices before fresh testing.\n');
else
    fprintf('The field goal was not met. Do not automatically expand the grid.\n');
end
if make_plots
    plotSaved52(out,cfg,forecast_table,selected_table,origin_table,benchmark_table);
end

function [T,groups]=complexCoordinates(C)
T=complex(zeros(C.r)); groups=zeros(C.r,1); next=0;
for j=1:numel(C.blocks)
    b=C.blocks{j}; m=b.m; next=next+1;
    if b.real_mode
        T(b.rows,b.rows)=eye(m); groups(b.rows)=next;
    else
        T(b.rows,b.rows)=[eye(m),1i*eye(m);eye(m),-1i*eye(m)]/sqrt(2);
        groups(b.rows(1:m))=next; next=next+1; groups(b.rows(m+1:end))=next;
    end
end
assert(all(groups>0) && norm(T*T'-eye(C.r),'fro')<1e-12);
end

function P=projectHard(A,C)
P=zeros(C.r);
for j=1:numel(C.blocks)
    b=C.blocks{j}; m=b.m; D=A(b.rows,b.rows);
    if b.real_mode
        P(b.rows,b.rows)=D;
    else
        re=(D(1:m,1:m)+D(m+1:end,m+1:end))/2;
        im=(D(m+1:end,1:m)-D(1:m,m+1:end))/2;
        P(b.rows,b.rows)=[re,-im;im,re];
    end
end
end

function [A,d]=softFit(X,Y,beta,T,groups,C)
s=svd(X,'econ'); d.data_rank=sum(s>max(size(X))*eps(max(s)));
assert(d.data_rank==C.r,'The ordinary-DMD control is not fully identified.');
d.raw_condition=s(1)/s(end); d.solve_condition=0; d.independent_error=0;
d.tau=beta*norm(X,'fro')^2/C.r; imaginary=0;
if beta==0
    [A,d.solve_condition,d.independent_error]=solveLS(X,Y);
else
    xc=T*X; yc=T*Y; F=complex(zeros(C.r));
    for g=unique(groups)'
        rows=find(groups==g);
        if isinf(beta)
            x=xc(rows,:); y=yc(rows,:);
            [F(rows,rows),condition,error]=solveLS(x,y);
        else
            penalty=diag(double(groups~=g));
            x=[xc,sqrt(d.tau)*penalty]; y=[yc(rows,:),zeros(numel(rows),C.r)];
            [F(rows,:),condition,error]=solveLS(x,y);
        end
        d.solve_condition=max(d.solve_condition,condition);
        d.independent_error=max(d.independent_error,error);
    end
    a=T'*F*T; imaginary=norm(imag(a),'fro')/max(1,norm(a,'fro')); A=real(a);
end
P=projectHard(A,C); outside=A-P; normal=(A*X-Y)*X';
if isinf(beta), normal=projectHard(normal,C); else, normal=normal+d.tau*outside; end
d.normal_error=norm(normal,'fro')/max(1,norm(Y*X','fro'));
d.realness_error=imaginary; d.fit_error=norm(Y-A*X,'fro')/max(norm(Y,'fro'),eps);
d.outside_fraction=norm(outside,'fro')/max(norm(A,'fro'),eps);
d.commutator=norm(A*C.shift-C.shift*A,'fro')/max(1,norm(A,'fro'));
d.spectral_radius=max(abs(eig(A)));
mask=groups==groups'; F=T*A*T';
d.projection_error=relative(P,real(T'*(F.*mask)*T));
end

function [A,condition,error]=solveLS(X,Y)
[U,S,V]=svd(X,'econ'); s=diag(S);
assert(all(s>max(size(X))*eps(max(s))),'An augmented solve lost row rank.');
A=((Y*V)./s')*U'; condition=s(1)/s(end);
independent=Y/X; error=relative(A,independent);
end

function B=forecastStates(A,state,H)
r=size(A,1); no=size(A,3); B=NaN(r,H,no);
for h=1:H
    for j=1:no
        if all(isfinite(state(:,j))), state(:,j)=A(:,:,j)*state(:,j);
        else, state(:,j)=NaN; end
    end
    B(:,h,:)=reshape(state,r,1,no);
end
end

function [metrics,origin_error,origin_spectrum]=scoreOperators(A,B,V,cfg)
r=cfg.r; H=size(V.B,2); no=size(V.B,3); G=V.geometry;
op=zeros(1,H,no); sp=op;
for j=1:no
    roots=eig(A(:,:,j));
    for h=1:H
        op(1,h,j)=norm(A(:,:,j)-V.A(:,:,h,j),'fro')^2;
        sp(1,h,j)=matchCost(roots,V.spectra(:,h,j));
    end
end
metrics=Inf(numel(cfg.horizons),7);
for k=1:numel(cfg.horizons)
    h=cfg.horizons(k);
    metrics(k,1:2)=[sqrt(sum(op(:,1:h,:),'all')/(r^2*h*no)), ...
        sqrt(sum(sp(:,1:h,:),'all')/(r*h*no))];
    if all(isfinite(B(:,1:h,:)),'all')
        metrics(k,3:7)=fieldMetrics(B(:,1:h,:),V.B(:,1:h,:), ...
            G.field_energy(:,1:h,:),G.projection_energy(:,1:h,:), ...
            G.unresolved_energy(:,1:h,:),G.persistence_energy(:,1:h,:));
    else
        energy=sum(G.field_energy(:,1:h,:),'all');
        metrics(k,6:7)=[sqrt(sum(G.persistence_energy(:,1:h,:),'all')/energy), ...
            sqrt(sum(G.projection_energy(:,1:h,:),'all')/energy)];
    end
end
origin_error=originField(B,V);
origin_spectrum=reshape(sqrt(sum(sp,2)/(r*H)),[],1);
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

function d=relative(a,b)
if ~isequal(size(a),size(b)) || any(~isfinite(a(:))) || any(~isfinite(b(:)))
    d=Inf;
else
    d=norm(a(:)-b(:))/max(1,norm(b(:)));
end
end

function path=locateFile(path,message)
if isfile(path), return; end
[name,folder]=uigetfile('*.mat',message);
assert(~isequal(name,0),'No file selected.'); path=fullfile(folder,name);
end

function e=originField(B,V)
no=size(B,3); e=Inf(no,1); G=V.geometry;
for j=1:no
    d=B(:,:,j)-V.B(:,:,j);
    if all(isfinite(d(:)))
        e(j)=hypot(norm(d,'fro'),sqrt(sum(G.projection_energy(:,:,j),'all'))) ...
            /sqrt(sum(G.field_energy(:,:,j),'all'));
    end
end
end

function report=plotSaved52(folder,cfg,F,S,O,B)
% Plot saved tables directly. No FIG reopening and no model calculations.
labels=string(F.beta);
labels(F.beta==0)="0: ordinary";
labels(isinf(F.beta))="Inf: exact";
rows=cell(0,5);
for number=1:3
    f=[];
    try
        f=figure('Visible','off','HandleVisibility','off', ...
            'Color','w','Position',[50 80 1000 480], ...
            'MenuBar','none','ToolBar','none');
        cleanup=onCleanup(@()deleteFigure52(f));
        ax=axes('Parent',f); hold(ax,'on');
        if number==1
            plot(ax,1:height(F),F.standard_Q,'o-', ...
                'DisplayName','Frozen fitted operator');
            yline(ax,B.strong_existing_baseline_Q,'k--', ...
                'DisplayName','Stronger existing baseline');
            yline(ax,B.field_error_goal,'k:', ...
                'DisplayName','10% field-improvement goal');
            xticks(ax,1:height(F)); xticklabels(ax,labels);
            xlabel(ax,'Shift penalty beta');
            ylabel(ax,'20-step standard full-field error');
            title(ax,sprintf('Rank %d, window %d',cfg.r,cfg.w));
        elseif number==2
            plot(ax,1:height(F),F.reference_spectrum_RMSE,'o-', ...
                'DisplayName','Fixed-reference spectral error');
            yline(ax,B.exact_reference_spectrum_RMSE,'k--', ...
                'DisplayName','Exact piDMD baseline');
            yline(ax,B.spectrum_error_goal,'k:', ...
                'DisplayName','10% spectral-improvement goal');
            xticks(ax,1:height(F)); xticklabels(ax,labels);
            xlabel(ax,'Shift penalty beta');
            ylabel(ax,'20-step spectral RMSE against fixed piDMD targets');
        else
            selected=sortrows(O(O.beta==S.beta,:),'origin_snapshot');
            ordinary=sortrows(O(O.beta==0,:),'origin_snapshot');
            exact=sortrows(O(isinf(O.beta),:),'origin_snapshot');
            plot(ax,selected.origin_snapshot,selected.standard_Q,'o-', ...
                'DisplayName','Field-selected case');
            plot(ax,ordinary.origin_snapshot,ordinary.standard_Q,'d--', ...
                'DisplayName','Ordinary DMD');
            plot(ax,exact.origin_snapshot,exact.standard_Q,'s--', ...
                'DisplayName','Exact piDMD');
            plot(ax,selected.origin_snapshot,selected.persistence_Q,'k:', ...
                'DisplayName','Field persistence');
            xlabel(ax,'Origin snapshot');
            ylabel(ax,'20-step standard full-field error');
            title(ax,sprintf('Selected beta %.2g',S.beta));
        end
        grid(ax,'on'); legend(ax,'Location','best');
        rows=[rows;exportNative52(f,folder,number)]; %#ok<AGROW>
    catch ME
        rows(end+1,:)={number,'figure','',false,ME.message}; %#ok<AGROW>
        fprintf(2,'Figure %d failed: %s\n',number,ME.message);
    end
    deleteFigure52(f);
    clear cleanup
end
report=cell2table(rows,'VariableNames', ...
    {'figure_index','format','filename','success','message'});
pdfs=strcmp(report.format,'pdf') & report.success;
if any(pdfs)
    try
        zip_file=fullfile(folder,'overleaf_plots_52.zip');
        zip(zip_file,report.filename(pdfs),folder);
        fprintf('Saved ZIP with %d of 3 PDFs: %s\n',sum(pdfs),zip_file);
    catch ME
        fprintf(2,'ZIP export failed: %s\n',ME.message);
    end
end
writetable(report,fullfile(folder,'plot_export_log.csv'));
disp(report(:,{'figure_index','format','success'}))
fprintf('Figure files and export log: %s\n',folder);
end

function rows=exportNative52(f,folder,index)
% Export the original hidden figure directly using MATLAB print/savefig.
set(f,'Units','inches'); position=get(f,'Position');
set(f,'PaperUnits','inches','PaperPosition',[0 0 position(3:4)], ...
    'PaperSize',position(3:4));
drawnow nocallbacks
formats={'pdf','png','fig'};
rows=cell(numel(formats),5);
for k=1:numel(formats)
    format=formats{k};
    name=sprintf('kolmogorov_flow_52_soft_shift__figure_%02d.%s',index,format);
    path=fullfile(folder,name); success=false; message='';
    try
        if strcmp(format,'pdf')
            print(f,path,'-dpdf','-vector');
        elseif strcmp(format,'png')
            print(f,path,'-dpng','-r180');
        else
            savefig(f,path);
        end
        info=dir(path);
        assert(~isempty(info) && info.bytes>0,'Export did not create a nonempty file.');
        success=true;
        fprintf('Saved %s\n',path);
    catch ME
        message=ME.message;
        fprintf(2,'Could not export %s: %s\n',name,message);
    end
    rows(k,:)={index,format,name,success,message};
end
end

function deleteFigure52(f)
if ~isempty(f) && isgraphics(f,'figure'), delete(f); end
end
