% Code 52 replot: saved tables only. No fitting or forecasts are rerun.
clear; clc;
base=pwd;
if isfolder('/MATLAB Drive'), base='/MATLAB Drive'; end
source=fullfile(base,'kolmogorov_high_rank_results','pidmd_shift', ...
    'rank_sweep_36','selected_windows_37','coupling_42', ...
    'window_audit_46','soft_shift_52','soft_shift_comparison.mat');
source=locateFile(source,'Select soft_shift_comparison.mat from Code 52');
S=load(source,'cfg','forecast_table','selected_table','origin_table', ...
    'horizon_table','benchmark_table','reproduction_table');
disp(S.forecast_table)
disp(S.selected_table)
display_betas=[S.selected_table.beta Inf];
disp(S.origin_table(ismember(S.origin_table.beta,display_betas),:))
disp(S.horizon_table(ismember(S.horizon_table.beta,display_betas),:))
disp(S.reproduction_table)
plotSaved52(fileparts(source),S.cfg,S.forecast_table,S.selected_table, ...
    S.origin_table,S.benchmark_table);
fprintf('Code 52 replot finished. Saved numerical results were not changed.\n');


function path=locateFile(path,message)
if isfile(path), return; end
[name,folder]=uigetfile('*.mat',message);
assert(~isequal(name,0),'No file selected.'); path=fullfile(folder,name);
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
