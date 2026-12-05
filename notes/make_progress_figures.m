% make_progress_figures.m: thesis progress figures for the meeting (one PDF).
% Reads saved result tables; the Kolmogorov stage summary uses the 20-step
% errors recorded in PROTOCOL_58/60, 64, 67, 73, 74 (validation or test).
R = fullfile(userpath,'masters-thesis-DMD'); D = fullfile(userpath,'drive_mirror');
pdf = fullfile(R,'notes','figures','thesis_progress.pdf'); if isfile(pdf), delete(pdf); end
newfig = @() figure('Color','w','Position',[100 100 900 560]);

%% 1. Overview: error relative to persistence
O = readtable(fullfile(R,'kinematic_irrational_long','confirm_18','origin_table.csv'));
m = @(name) mean(O.relative_field_error(strcmp(O.method,name)));
irr = [m('Operator-history NN Recursive-5: ensemble (Code 10)'), m('State NN One-step: ensemble')]/m('Field persistence');
kol = [0.435/0.399, 0.491/0.490, 0.529/0.490, 0.469/0.511, 0.527/0.571];
f = newfig(); try, f.Theme = 'light'; catch, end
tiledlayout(1,2,'TileSpacing','compact');
nexttile; bar(categorical({'History NN','State-input NN'},{'History NN','State-input NN'}),irr); hold on
yline(1,'k--','Persistence'); ylim([0 3]); ylabel('Field error / persistence error'); grid on
title('Irrational flow (untouched data)');
text(1:2,irr+0.08,compose('%.2f',irr),'HorizontalAlignment','center');
nexttile; c = categorical({'Original record','Extended, rank 50','Extended, rank 200','Long runs: validation','Long runs: TEST'}, ...
    {'Original record','Extended, rank 50','Extended, rank 200','Long runs: validation','Long runs: TEST'});
bar(c,kol); hold on; yline(1,'k--','Persistence'); ylim([0 1.3]); grid on
title('Kolmogorov flow: best learned forecast, 4 time units');
text(1:5,kol+0.04,compose('%.2f',kol),'HorizontalAlignment','center');
sgtitle('Progress: below 1 means the forecast beats persistence');
exportgraphics(f,pdf,'ContentType','vector','BackgroundColor','white','Append',true); close(f);

%% 2. Irrational confirmation per origin
names = {'Field persistence','Operator-history NN Recursive-5: ensemble (Code 10)','State NN One-step: ensemble'};
labels = {'Persistence',['History NN (' char(195) ' history in)'],['State-input NN (' char(195) ' + states in)']};
f = newfig(); try, f.Theme = 'light'; catch, end
mk = {'-^','-s','-o'};
for i = 1:3
    S = O(strcmp(O.method,names{i}),:); semilogy(S.origin_time,S.relative_field_error,mk{i},'LineWidth',1.5); hold on
end
grid on; xlabel('Forecast origin (time)'); ylabel('Relative field error');
legend(labels,'Location','best','Interpreter','none');
title('Irrational flow, confirmatory test (Code 18): state-input NN beats persistence at 8 of 8 origins');
exportgraphics(f,pdf,'ContentType','vector','BackgroundColor','white','Append',true); close(f);

%% 3. Twin runs
T = readtable(fullfile(D,'twin_test','twin_table.csv')); t = 0.2*T.snapshots_ahead;
f = newfig(); try, f.Theme = 'light'; catch, end
semilogy(t,T.persistence_change,'-','LineWidth',1.8); hold on
semilogy(t,T.A_vs_B1,'-',t,T.A_vs_B2,'-',t,T.B1_vs_B2,'-','LineWidth',1.2);
grid on; xlabel('Time ahead (time units)'); ylabel('Relative velocity difference');
legend({'How much the flow changes','Run A vs B1','Run A vs B2','Run B1 vs B2'},'Location','southeast');
title('Kolmogorov flow is predictable: runs with different forcing noise stay within 1%');
exportgraphics(f,pdf,'ContentType','vector','BackgroundColor','white','Append',true); close(f);

%% 4. Rank
K = readtable(fullfile(D,'extended_63','rank_check.csv'));
f = newfig(); try, f.Theme = 'light'; catch, end
plot(K.rank,K.validation_discarded,'-o','LineWidth',1.5); hold on
yline(0.106,'k--','Change per snapshot (0.2 time units)'); grid on
xlabel('Retained rank'); ylabel('Fraction of the field discarded (validation)');
title('Rank 50 hides more of the flow than changes in one step; rank 200 does not');
exportgraphics(f,pdf,'ContentType','vector','BackgroundColor','white','Append',true); close(f);

%% 5. Learning curve (rank 200)
LC = readtable(fullfile(D,'long_71','learning_curve.csv')); LC = LC(LC.rank == 200,:);
sp = unique(LC.span_time_units); a = zeros(numel(sp),3);
for i = 1:numel(sp)
    S = LC(LC.span_time_units == sp(i),:); nn = S(strcmp(S.model,'NN'),:); li = S(strcmp(S.model,'linear'),:);
    a(i,:) = [min(nn.holdout_ratio_1) min(nn.holdout_ratio_20) min(li.holdout_ratio_20)];
end
f = newfig(); try, f.Theme = 'light'; catch, end
semilogx(sp,a(:,1),'-o',sp,a(:,2),'-s',sp,a(:,3),'-^','LineWidth',1.5); hold on
yline(1,'k--','Repeat last snapshot'); grid on; xticks(sp); xticklabels(compose('%d',round(sp))); xlim([200 4500])
xlabel('Training data (time units)'); ylabel('Forecast error / repeat-last error');
legend({'Best NN, 1 step','Best NN, 20 steps','Best linear, 20 steps'},'Location','northeast');
title('More independent data makes the flow learnable (Code 71, forward holdout)');
exportgraphics(f,pdf,'ContentType','vector','BackgroundColor','white','Append',true); close(f);

%% 6. Untouched Kolmogorov test
T4 = readtable(fullfile(D,'long_74','test_table.csv')); t = [1 5 10 20]*0.2; Q = T4{:,2:5};
f = newfig(); try, f.Theme = 'light'; catch, end
plot(t,Q(2,:),'-o',t,Q(1,:),'-s',t,Q(6,:),'-^',t,Q(5,:),'--d',t,Q(4,:),':x','LineWidth',1.5); hold on
yline(Q(7,1),'k:','Projection floor'); ylim([0 0.9]); xlim([0 4.2]); grid on
xlabel('Forecast horizon (time units)'); ylabel('Relative field error');
legend({['NN snapshot model + ' char(195) ' refit'],['Linear snapshot model + ' char(195) ' refit'],'Persistence', ...
    ['Measured future ' char(195)],'Frozen DMD (5.09 at 4 time units)'},'Location','northwest','Interpreter','none');
title('Kolmogorov untouched test (run 4): NN beats persistence at 200 of 234 origins');
exportgraphics(f,pdf,'ContentType','vector','BackgroundColor','white','Append',true); close(f);
disp(pdf)
