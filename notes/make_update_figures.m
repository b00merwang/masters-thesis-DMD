% Two summary figures for the advisor update, from saved CSVs only (no reruns).
% 1. Irrational flow, Code 18: field error at the 8 confirmation origins.
% 2. Kolmogorov, Codes 58 and 60: 20-step field error by method.
here = fileparts(mfilename('fullpath')); root = fileparts(here);
out = fullfile(here,'figures'); if ~isfolder(out), mkdir(out); end
TEXT = [25 25 25]/255; TEXT2 = [102 102 102]/255; GRID = [230 230 230]/255;
BLUE = hex('#257de0'); ORANGE = hex('#f47230'); AQUA = hex('#00b894'); YELLOW = hex('#f2a600');

% ------------------------------------------------------------- figure 1
T = readtable(fullfile(root,'kinematic_irrational_long','confirm_18','origin_table.csv'),'TextType','string');
series = {"State NN One-step: ensemble","Network with state input (ensemble)",BLUE,'o';
    "Field persistence","Persistence",ORANGE,'s';
    "Operator-history NN Recursive-5: ensemble (Code 10)","Network on operator history",AQUA,'^';
    "Frozen sliding-window DMD","Frozen DMD",YELLOW,'d'};
f = figure('Visible','off','Theme','light','Color','w','Position',[100 100 720 470]);
ax = axes(f); hold(ax,'on');
h = gobjects(size(series,1),1);
for k = size(series,1):-1:1
    S = sortrows(T(T.method == series{k,1},:),'origin_time');
    h(k) = plot(ax,S.origin_time,S.relative_field_error,'-','Color',series{k,3},'LineWidth',2, ...
        'Marker',series{k,4},'MarkerSize',7,'MarkerFaceColor',series{k,3},'MarkerEdgeColor','w');
end
set(ax,'YScale','log','XTick',40:2:54,'Box','off','XColor',TEXT2,'YColor',TEXT2,'FontSize',10, ...
    'YGrid','on','GridColor',GRID,'GridAlpha',1);
xlabel(ax,'Forecast start time (8 untouched test origins)','Color',TEXT);
ylabel(ax,'Field error over 59 steps (log scale)','Color',TEXT);
title(ax,'Irrational flow: the state-input ensemble beats persistence at all 8 origins', ...
    'FontWeight','normal','FontSize',11,'Color',TEXT,'HorizontalAlignment','left','Units','normalized','Position',[0 1.02 0]);
legend(ax,h,series(:,2),'Location','southoutside','NumColumns',2,'Box','off','FontSize',9);
exportgraphics(f,fullfile(out,'irrational_confirmation.png'),'Resolution',200);
close(f);

% ------------------------------------------------------------- figure 2
K58 = readtable(fullfile(root,'kolmogorov_flow','innovation_58','summary_table.csv'),'TextType','string');
K60 = readtable(fullfile(root,'kolmogorov_flow','rollout_quadratic_60','summary_table.csv'),'TextType','string');
pick = @(T,pattern) T.standard_Q_operator_driven(find(startsWith(T.method,pattern) | contains(T.method,pattern),1));
names = ["Frozen DMD";"Linear state model";"Quadratic state model";"Quadratic, multi-step trained";"Exact future operators (ideal)"];
values = [pick(K58,"Frozen DMD"); pick(K58,"Linear"); pick(K58,"Quadratic"); ...
    pick(K60,"rollout-trained"); pick(K58,"Measured future operators")];
persistence = K58.persistence_Q(1);
f = figure('Visible','off','Theme','light','Color','w','Position',[100 100 720 400]);
ax = axes(f); hold(ax,'on');
values = flipud(values); names = flipud(names); y = 1:numel(values);
b = barh(ax,y,values,0.6,'FaceColor','flat','EdgeColor','none');
b.CData = repmat(BLUE,numel(values),1); b.CData(1,:) = hex('#b6d5f8');   % ideal bar, drawn first
xline(ax,persistence,'--','Color',TEXT,'LineWidth',1.2);
text(ax,persistence+0.005,0.25,sprintf('persistence %.3f',persistence),'FontSize',9,'Color',TEXT);
for k = 1:numel(values)
    if values(k) < persistence
        text(ax,values(k)-0.006,y(k),sprintf('%.3f',values(k)),'HorizontalAlignment','right','FontSize',9,'Color',TEXT);
    else
        text(ax,values(k)+0.006,y(k),sprintf('%.3f',values(k)),'FontSize',9,'Color',TEXT);
    end
end
set(ax,'YTick',y,'YTickLabel',names,'XLim',[0 0.62],'YLim',[0 numel(values)+0.6], ...
    'Box','off','XColor',TEXT2,'YColor',TEXT2,'FontSize',10,'XGrid','on','GridColor',GRID,'GridAlpha',1, ...
    'TickLength',[0 0]);
xlabel(ax,'20-step field error, Kolmogorov validation record (lower is better)','Color',TEXT);
title(ax,{'Kolmogorov: best operator forecasts get about halfway,','but not past persistence'}, ...
    'FontWeight','normal','FontSize',11,'Color',TEXT);
exportgraphics(f,fullfile(out,'kolmogorov_operator_forecasts.png'),'Resolution',200);
close(f);
fprintf('Saved figures in %s\n',out);

function c = hex(s)
c = sscanf(s(2:end),'%2x%2x%2x',[1 3])/255;
end
